#include "TaskViewModel.h"

TaskViewModel::TaskViewModel(QObject *parent)
    : QObject(parent)
{
    bool isNewDatabase = false;
    QString error;
    if (!m_repository.initialize(&isNewDatabase, &error)) {
        setErrorMessage(error);
        return;
    }

    if (isNewDatabase) {
        QList<Task> sampleTasks = {
            {0, "買い物リストを作る", false, QDate::currentDate().addDays(2)},
            {0, "Qt Quickの画面を確認する", true, QDate::currentDate().addDays(5)},
            {0, "タスク管理アプリを完成させる", false, QDate::currentDate().addDays(10)}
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

TaskListModel* TaskViewModel::model() {
    return &m_model;
}

void TaskViewModel::addTask(QString title, QString deadline) {
    Task task { 0, title, false, QDate::fromString(deadline, Qt::ISODate) };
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
    if (sortOrder < 0 || sortOrder > 2) return;
    m_sortOrder = sortOrder;
    m_sortAscending = ascending;
    m_model.sortTasks(m_sortOrder, m_sortAscending);
}

void TaskViewModel::startEdit(int row) {
    m_editingRow = row;
}

QString TaskViewModel::editingTitle() const {
    if (m_editingRow < 0) return "";
    return m_model.getTask(m_editingRow).title;
}

QString TaskViewModel::editingDeadline() const {
    if (m_editingRow < 0) return "";
    const QDate deadline = m_model.getTask(m_editingRow).deadline;
    return deadline.isValid() ? deadline.toString(Qt::ISODate) : QString();
}

void TaskViewModel::applyEdit(QString title, QString deadline) {
    if (m_editingRow < 0) return;

    Task t = m_model.getTask(m_editingRow);
    t.title = title;
    t.deadline = QDate::fromString(deadline, Qt::ISODate);

    QString error;
    if (!m_repository.updateTask(t, &error)) {
        setErrorMessage(error);
        return;
    }
    m_model.updateTask(t);
    m_model.sortTasks(m_sortOrder, m_sortAscending);
    m_editingRow = -1;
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