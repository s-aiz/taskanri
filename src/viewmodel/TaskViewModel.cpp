#include "TaskViewModel.h"

TaskViewModel::TaskViewModel(QObject *parent)
    : QObject(parent)
{
    m_model.addTask({m_nextId++, "買い物リストを作る", false, QDate::currentDate().addDays(2)});
    m_model.addTask({m_nextId++, "Qt Quickの画面を確認する", true, QDate::currentDate().addDays(5)});
    m_model.addTask({m_nextId++, "タスク管理アプリを完成させる", false, QDate::currentDate().addDays(10)});
}

TaskListModel* TaskViewModel::model() {
    return &m_model;
}

void TaskViewModel::addTask(QString title, QString deadline) {
    Task t { m_nextId++, title, false, QDate::fromString(deadline, Qt::ISODate) };
    m_model.addTask(t);
}

void TaskViewModel::deleteTask(int id) {
    m_model.removeTask(id);
}

void TaskViewModel::setTaskCompleted(int id, bool completed) {
    for (int row = 0; row < m_model.rowCount(); ++row) {
        Task task = m_model.getTask(row);
        if (task.id == id) {
            task.completed = completed;
            m_model.updateTask(task);
            return;
        }
    }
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

    m_model.updateTask(t);
    m_editingRow = -1;
}