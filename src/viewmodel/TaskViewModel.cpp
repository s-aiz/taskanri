#include "TaskViewModel.h"
#include "../service/TaskFileAccess.h"
#include "../service/TaskDatabasePersistence.h"
#include <QVariantMap>

TaskViewModel::TaskViewModel(TaskDatabasePersistence &databasePersistence, QObject *parent)
    : QObject(parent)
    , m_databasePersistence(databasePersistence)
{
    m_fileAccess = createTaskFileAccess(this);
    connect(m_fileAccess, &TaskFileAccess::importDataReady,
            this, &TaskViewModel::handleImportData);
    connect(m_fileAccess, &TaskFileAccess::importFailed, this, [this](const QString &error) {
        setErrorMessage(error);
        emit importFinished(false);
    });
    connect(&m_databasePersistence, &TaskDatabasePersistence::syncStarted,
            this, [this]() { setPersistencePending(true); });
    connect(&m_databasePersistence, &TaskDatabasePersistence::syncFinished,
            this, [this](bool success, const QString &error) {
                setPersistencePending(false);
                if (!success) {
                    setErrorMessage(QStringLiteral("ブラウザー内への保存に失敗しました: %1").arg(error));
                }
            });

    m_filteredModel.setSourceModel(&m_model);

    bool isNewDatabase = false;
    QString error;
    if (!m_repository.initialize(&isNewDatabase, &error)) {
        setErrorMessage(error);
        return;
    }

    if (isNewDatabase) {
        QList<Task> sampleTasks = {
            {0, "買い物リストを作る", false, QDate::currentDate().addDays(2), 1},
            {0, "Qt Quickの画面を確認する", true, QDate::currentDate().addDays(5), 3},
            {0, "タスク管理アプリを完成させる", false, QDate::currentDate().addDays(10), 2}
        };
        for (Task &task : sampleTasks) {
            if (!m_repository.insertTask(task, &error)) {
                setErrorMessage(error);
                return;
            }
        }
    }

    QList<Task> tasks;
    if (!m_repository.loadTasks(tasks, &error)) {
        setErrorMessage(error);
        return;
    }
    for (const Task &task : tasks) {
        m_model.addTask(task);
    }
    m_model.sortTasks(m_sortOrder, m_sortAscending);
    m_databasePersistence.sync();
}

TaskFilterProxyModel* TaskViewModel::model() {
    return &m_filteredModel;
}

bool TaskViewModel::addTask(QString title, QString deadline, int priority) {
    if (priority < 0 || priority > 3) {
        setErrorMessage("優先度が不正です。");
        return false;
    }
    Task task { 0, title, false, QDate::fromString(deadline, Qt::ISODate), priority };
    QString error;
    if (!m_repository.insertTask(task, &error)) {
        setErrorMessage(error);
        return false;
    }
    m_model.addTask(task);
    m_model.sortTasks(m_sortOrder, m_sortAscending);
    setErrorMessage(QString());
    m_databasePersistence.sync();
    return true;
}

bool TaskViewModel::exportTasks() {
    QList<Task> tasks;
    QString error;
    if (!m_repository.loadTasks(tasks, &error)) {
        setErrorMessage(error);
        return false;
    }
    const QByteArray data = m_exportService.exportTasks(tasks);
    const TaskFileAccess::ExportResult result = m_fileAccess->saveExport(data, "tasks.json", &error);
    if (result == TaskFileAccess::ExportResult::Failed) {
        setErrorMessage(error);
        return false;
    }
    setErrorMessage(QString());
    return result == TaskFileAccess::ExportResult::Saved;
}

void TaskViewModel::importTasks() {
    setErrorMessage(QString());
    m_fileAccess->requestImport();
}

void TaskViewModel::handleImportData(const QByteArray &data) {
    QList<Task> tasks;
    QString error;
    if (!m_importService.importTasks(data, tasks, &error)
        || !m_repository.replaceTasks(tasks, &error)) {
        setErrorMessage(error);
        emit importFinished(false);
        return;
    }

    m_model.replaceTasks(tasks);
    m_model.sortTasks(m_sortOrder, m_sortAscending);
    setErrorMessage(QString());
    m_databasePersistence.sync();
    emit importFinished(true);
}

void TaskViewModel::deleteTask(int id) {
    QString error;
    if (!m_repository.removeTask(id, &error)) {
        setErrorMessage(error);
        return;
    }
    m_model.removeTask(id);
    setErrorMessage(QString());
    m_databasePersistence.sync();
}

void TaskViewModel::setTaskCompleted(int id, bool completed) {
    for (int row = 0; row < m_model.rowCount(); ++row) {
        Task task;
        if (!m_model.getTask(row, task)) continue;
        if (task.id == id) {
            task.completed = completed;
            QString error;
            if (!m_repository.updateTask(task, &error)) {
                setErrorMessage(error);
                return;
            }
            m_model.updateTask(task);
            setErrorMessage(QString());
            m_databasePersistence.sync();
            return;
        }
    }
}

void TaskViewModel::sortTasks(int sortOrder, bool ascending) {
    if (sortOrder < SortByDeadline || sortOrder > SortByPriority) return;
    m_sortOrder = static_cast<TaskListModel::SortOrder>(sortOrder);
    m_sortAscending = ascending;
    m_model.sortTasks(m_sortOrder, m_sortAscending);
}

void TaskViewModel::setFilterMode(int filterMode) {
    switch (static_cast<FilterMode>(filterMode)) {
    case ShowAllTasks:
        m_filteredModel.setFilterMode(TaskFilterProxyModel::AllTasks);
        break;
    case ShowIncompleteTasks:
        m_filteredModel.setFilterMode(TaskFilterProxyModel::IncompleteTasks);
        break;
    case ShowCompletedTasks:
        m_filteredModel.setFilterMode(TaskFilterProxyModel::CompletedTasks);
        break;
    default:
        break;
    }
}

void TaskViewModel::startEdit(int taskId) {
    m_editingTaskId = -1;
    for (int row = 0; row < m_model.rowCount(); ++row) {
        Task task;
        if (m_model.getTask(row, task) && task.id == taskId) {
            m_editingTaskId = taskId;
            return;
        }
    }
}

QString TaskViewModel::editingTitle() const {
    for (int row = 0; row < m_model.rowCount(); ++row) {
        Task task;
        if (!m_model.getTask(row, task)) continue;
        if (task.id == m_editingTaskId) return task.title;
    }
    return "";
}

QString TaskViewModel::editingDeadline() const {
    for (int row = 0; row < m_model.rowCount(); ++row) {
        Task task;
        if (!m_model.getTask(row, task)) continue;
        if (task.id == m_editingTaskId) {
            return task.deadline.isValid() ? task.deadline.toString(Qt::ISODate) : QString();
        }
    }
    return "";
}

int TaskViewModel::editingPriority() const {
    for (int row = 0; row < m_model.rowCount(); ++row) {
        Task task;
        if (!m_model.getTask(row, task)) continue;
        if (task.id == m_editingTaskId) return task.priority;
    }
    return 0;
}

bool TaskViewModel::applyEdit(QString title, QString deadline, int priority) {
    if (priority < 0 || priority > 3) {
        setErrorMessage("優先度が不正です。");
        return false;
    }

    Task task;
    bool found = false;
    for (int row = 0; row < m_model.rowCount(); ++row) {
        if (m_model.getTask(row, task) && task.id == m_editingTaskId) {
            found = true;
            break;
        }
    }
    if (!found) {
        setErrorMessage("編集対象のタスクが見つかりません。");
        return false;
    }

    task.title = title;
    task.deadline = QDate::fromString(deadline, Qt::ISODate);
    task.priority = priority;

    QString error;
    if (!m_repository.updateTask(task, &error)) {
        setErrorMessage(error);
        return false;
    }
    m_model.updateTask(task);
    m_model.sortTasks(m_sortOrder, m_sortAscending);
    m_editingTaskId = -1;
    setErrorMessage(QString());
    m_databasePersistence.sync();
    return true;
}

QString TaskViewModel::errorMessage() const {
    return m_errorMessage;
}

bool TaskViewModel::persistencePending() const {
    return m_persistencePending;
}

void TaskViewModel::setPersistencePending(bool pending) {
    if (m_persistencePending == pending) return;
    m_persistencePending = pending;
    emit persistencePendingChanged();
}

QVariantList TaskViewModel::sortOptions() const {
    return {
        QVariantMap{{"label", "期限順"}, {"value", SortByDeadline}},
        QVariantMap{{"label", "ID順"}, {"value", SortById}},
        QVariantMap{{"label", "タイトル順"}, {"value", SortByTitle}},
        QVariantMap{{"label", "優先度順"}, {"value", SortByPriority}}
    };
}

QVariantList TaskViewModel::filterOptions() const {
    return {
        QVariantMap{{"label", "すべて"}, {"value", ShowAllTasks}},
        QVariantMap{{"label", "未完了"}, {"value", ShowIncompleteTasks}},
        QVariantMap{{"label", "完了"}, {"value", ShowCompletedTasks}}
    };
}

void TaskViewModel::setErrorMessage(const QString &message) {
    if (m_errorMessage == message) return;
    m_errorMessage = message;
    emit errorMessageChanged();
}