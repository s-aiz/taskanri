#pragma once
#include <QAbstractListModel>
#include "Task.h"

class TaskListModel : public QAbstractListModel
{
    Q_OBJECT
public:
    explicit TaskListModel(QObject *parent = nullptr);

    enum Roles {
        IdRole = Qt::UserRole + 1,
        TitleRole,
        CompletedRole,
        DeadlineRole,
        PriorityRole
    };

    int rowCount(const QModelIndex &parent = QModelIndex()) const override;
    QVariant data(const QModelIndex &index, int role) const override;
    QHash<int, QByteArray> roleNames() const override;

    void addTask(const Task& task);
    void updateTask(const Task& task);
    void removeTask(int id);
    void sortTasks(int sortOrder, bool ascending);
    Task getTask(int row) const;

private:
    QList<Task> m_tasks;
};