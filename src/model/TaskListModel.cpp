#include "TaskListModel.h"
#include <algorithm>

TaskListModel::TaskListModel(QObject *parent)
    : QAbstractListModel(parent)
{}

int TaskListModel::rowCount(const QModelIndex &parent) const {
    if (parent.isValid()) return 0;
    return m_tasks.size();
}

QVariant TaskListModel::data(const QModelIndex &index, int role) const {
    if (!index.isValid() || index.model() != this || index.column() != 0
        || index.row() < 0 || index.row() >= m_tasks.size()) {
        return {};
    }

    const Task &task = m_tasks[index.row()];

    switch (role) {
    case IdRole: return task.id;
    case TitleRole: return task.title;
    case CompletedRole: return task.completed;
    case DeadlineRole: return task.deadline.isValid() ? task.deadline.toString(Qt::ISODate) : QString();
    case PriorityRole: return task.priority;
    }
    return {};
}

QHash<int, QByteArray> TaskListModel::roleNames() const {
    return {
        {IdRole, "id"},
        {TitleRole, "title"},
        {CompletedRole, "completed"},
        {DeadlineRole, "deadline"},
        {PriorityRole, "priority"}
    };
}

void TaskListModel::addTask(const Task& task) {
    beginInsertRows(QModelIndex(), m_tasks.size(), m_tasks.size());
    m_tasks.append(task);
    endInsertRows();
}

void TaskListModel::replaceTasks(const QList<Task> &tasks) {
    beginResetModel();
    m_tasks = tasks;
    endResetModel();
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

void TaskListModel::sortTasks(SortOrder sortOrder, bool ascending) {
    beginResetModel();
    std::stable_sort(m_tasks.begin(), m_tasks.end(), [sortOrder, ascending](const Task &left, const Task &right) {
        if (sortOrder == IdOrder) {
            return ascending ? left.id < right.id : left.id > right.id;
        }
        if (sortOrder == TitleOrder) {
            const int titleOrder = QString::compare(left.title, right.title, Qt::CaseInsensitive);
            if (titleOrder == 0) return left.id < right.id;
            return ascending ? titleOrder < 0 : titleOrder > 0;
        }
        if (sortOrder == PriorityOrder) {
            if (left.priority != right.priority) {
                return ascending ? left.priority < right.priority : left.priority > right.priority;
            }
            return left.id < right.id;
        }

        if (left.deadline.isValid() != right.deadline.isValid()) {
            return left.deadline.isValid();
        }
        if (left.deadline != right.deadline) {
            return ascending ? left.deadline < right.deadline : left.deadline > right.deadline;
        }
        return left.id < right.id;
    });
    endResetModel();
}

bool TaskListModel::getTask(int row, Task &task) const {
    if (row < 0 || row >= m_tasks.size()) return false;
    task = m_tasks.at(row);
    return true;
}