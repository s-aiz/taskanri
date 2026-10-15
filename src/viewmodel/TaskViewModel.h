#pragma once
#include <QObject>
#include "../model/TaskListModel.h"

class TaskViewModel : public QObject
{
    Q_OBJECT
    Q_PROPERTY(TaskListModel* model READ model CONSTANT)

public:
    explicit TaskViewModel(QObject *parent = nullptr);

    TaskListModel* model();

    Q_INVOKABLE void addTask(QString title);
    Q_INVOKABLE void deleteTask(int id);
    Q_INVOKABLE void setTaskCompleted(int id, bool completed);

    Q_INVOKABLE void startEdit(int row);
    Q_INVOKABLE void applyEdit(QString title);

    Q_INVOKABLE QString editingTitle() const;

private:
    TaskListModel m_model;
    int m_nextId = 1;
    int m_editingRow = -1;
};