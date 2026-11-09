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
    Q_ENUM(Roles)

    enum SortOrder {
        DeadlineOrder = 0,
        IdOrder,
        TitleOrder,
        PriorityOrder
    };
    Q_ENUM(SortOrder)

    int rowCount(const QModelIndex &parent = QModelIndex()) const override;
    QVariant data(const QModelIndex &index, int role) const override;
    QHash<int, QByteArray> roleNames() const override;

    void addTask(const Task& task);
    void replaceTasks(const QList<Task> &tasks);
    void updateTask(const Task& task);
    void removeTask(int id);
    void sortTasks(SortOrder sortOrder, bool ascending);
    bool getTask(int row, Task &task) const;

private:
    QList<Task> m_tasks;
};