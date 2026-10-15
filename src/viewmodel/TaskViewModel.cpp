#include "TaskViewModel.h"

TaskViewModel::TaskViewModel(QObject *parent)
    : QObject(parent)
{
    m_model.addTask({m_nextId++, "買い物リストを作る", false});
    m_model.addTask({m_nextId++, "Qt Quickの画面を確認する", true});
    m_model.addTask({m_nextId++, "タスク管理アプリを完成させる", false});
}

TaskListModel* TaskViewModel::model() {
    return &m_model;
}

void TaskViewModel::addTask(QString title) {
    Task t { m_nextId++, title, false };
    m_model.addTask(t);
}

void TaskViewModel::deleteTask(int id) {
    m_model.removeTask(id);
}

void TaskViewModel::startEdit(int row) {
    m_editingRow = row;
}

QString TaskViewModel::editingTitle() const {
    if (m_editingRow < 0) return "";
    return m_model.getTask(m_editingRow).title;
}

void TaskViewModel::applyEdit(QString title) {
    if (m_editingRow < 0) return;

    Task t = m_model.getTask(m_editingRow);
    t.title = title;

    m_model.updateTask(t);
    m_editingRow = -1;
}