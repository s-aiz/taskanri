#include "TaskListModel.h"

TaskListModel::TaskListModel(QObject *parent)
    : QAbstractListModel(parent)
{}

int TaskListModel::rowCount(const QModelIndex &) const {
    return m_tasks.size();
}

QVariant TaskListModel::data(const QModelIndex &index, int role) const {
    const Task &task = m_tasks[index.row()];

    switch (role) {
    case IdRole: return task.id;
    case TitleRole: return task.title;
    case CompletedRole: return task.completed;
    case DeadlineRole: return task.deadline.isValid() ? task.deadline.toString(Qt::ISODate) : QString();
    }
    return {};
}

QHash<int, QByteArray> TaskListModel::roleNames() const {
    return {
        {IdRole, "id"},
        {TitleRole, "title"},
        {CompletedRole, "completed"},
        {DeadlineRole, "deadline"}
    };
}

void TaskListModel::addTask(const Task& task) {
    beginInsertRows(QModelIndex(), m_tasks.size(), m_tasks.size());
    m_tasks.append(task);
    endInsertRows();
}

void TaskListModel::removeTask(int id) {
    for (int i = 0; i < m_tasks.size(); ++i) {
        if (m_tasks[i].id == id) {
            beginRemoveRows(QModelIndex(), i, i);
            m_tasks.removeAt(i);
            endRemoveRows();
            return;
        }
    }
}

void TaskListModel::updateTask(const Task& task) {
    for (int i = 0; i < m_tasks.size(); ++i) {
        if (m_tasks[i].id == task.id) {
            m_tasks[i] = task;
            emit dataChanged(index(i), index(i));
            return;
        }
    }
}

Task TaskListModel::getTask(int row) const {
    return m_tasks[row];
}