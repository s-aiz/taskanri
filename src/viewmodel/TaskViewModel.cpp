#include "TaskViewModel.h"

TaskViewModel::TaskViewModel(QObject *parent)
    : QObject(parent)
{}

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