#include "TaskViewModel.h"

TaskViewModel::TaskViewModel(QObject *parent)
    : QObject(parent)
{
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
}

TaskFilterProxyModel* TaskViewModel::model() {
    return &m_filteredModel;
}

void TaskViewModel::addTask(QString title, QString deadline, int priority) {
    if (priority < 0 || priority > 3) return;
    Task task { 0, title, false, QDate::fromString(deadline, Qt::ISODate), priority };
    QString error;
    if (!m_repository.insertTask(task, &error)) {
        setErrorMessage(error);
        return;
    }
    m_model.addTask(task);
    m_model.sortTasks(m_sortOrder, m_sortAscending);
    setErrorMessage(QString());
}

void TaskViewModel::deleteTask(int id) {
    QString error;
    if (!m_repository.removeTask(id, &error)) {
        setErrorMessage(error);
        return;
    }
    m_model.removeTask(id);
    setErrorMessage(QString());
}

void TaskViewModel::setTaskCompleted(int id, bool completed) {
    for (int row = 0; row < m_model.rowCount(); ++row) {
        Task task = m_model.getTask(row);
        if (task.id == id) {
            task.completed = completed;
            QString error;
            if (!m_repository.updateTask(task, &error)) {
                setErrorMessage(error);
                return;
            }
            m_model.updateTask(task);
            setErrorMessage(QString());
            return;
        }
    }
}

void TaskViewModel::sortTasks(int sortOrder, bool ascending) {
    if (sortOrder < 0 || sortOrder > 3) return;
    m_sortOrder = sortOrder;
    m_sortAscending = ascending;
    m_model.sortTasks(m_sortOrder, m_sortAscending);
}

void TaskViewModel::setFilterMode(int filterMode) {
    m_filteredModel.setFilterMode(filterMode);
}

void TaskViewModel::startEdit(int taskId) {
    m_editingTaskId = -1;
    for (int row = 0; row < m_model.rowCount(); ++row) {
        if (m_model.getTask(row).id == taskId) {
            m_editingTaskId = taskId;
            return;
        }
    }
}

QString TaskViewModel::editingTitle() const {
    for (int row = 0; row < m_model.rowCount(); ++row) {
        const Task task = m_model.getTask(row);
        if (task.id == m_editingTaskId) return task.title;
    }
    return "";
}

QString TaskViewModel::editingDeadline() const {
    for (int row = 0; row < m_model.rowCount(); ++row) {
        const Task task = m_model.getTask(row);
        if (task.id == m_editingTaskId) {
            return task.deadline.isValid() ? task.deadline.toString(Qt::ISODate) : QString();
        }
    }
    return "";
}

int TaskViewModel::editingPriority() const {
    for (int row = 0; row < m_model.rowCount(); ++row) {
        const Task task = m_model.getTask(row);
        if (task.id == m_editingTaskId) return task.priority;
    }
    return 0;
}

void TaskViewModel::applyEdit(QString title, QString deadline, int priority) {
    if (priority < 0 || priority > 3) return;

    Task task;
    bool found = false;
    for (int row = 0; row < m_model.rowCount(); ++row) {
        task = m_model.getTask(row);
        if (task.id == m_editingTaskId) {
            found = true;
            break;
        }
    }
    if (!found) return;

    task.title = title;
    task.deadline = QDate::fromString(deadline, Qt::ISODate);
    task.priority = priority;

    QString error;
    if (!m_repository.updateTask(task, &error)) {
        setErrorMessage(error);
        return;
    }
    m_model.updateTask(task);
    m_model.sortTasks(m_sortOrder, m_sortAscending);
    m_editingTaskId = -1;
    setErrorMessage(QString());
}

QString TaskViewModel::errorMessage() const {
    return m_errorMessage;
}

void TaskViewModel::setErrorMessage(const QString &message) {
    if (m_errorMessage == message) return;
    m_errorMessage = message;
    emit errorMessageChanged();
}