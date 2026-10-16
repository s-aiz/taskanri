#pragma once
#include <QObject>
#include "../model/TaskFilterProxyModel.h"
#include "../model/TaskListModel.h"
#include "../repository/TaskRepository.h"

class TaskViewModel : public QObject
{
    Q_OBJECT
    Q_PROPERTY(TaskFilterProxyModel* model READ model CONSTANT)
    Q_PROPERTY(QString errorMessage READ errorMessage NOTIFY errorMessageChanged)

public:
    explicit TaskViewModel(QObject *parent = nullptr);

    TaskFilterProxyModel* model();

    Q_INVOKABLE void addTask(QString title, QString deadline, int priority);
    Q_INVOKABLE void deleteTask(int id);
    Q_INVOKABLE void setTaskCompleted(int id, bool completed);
    Q_INVOKABLE void sortTasks(int sortOrder, bool ascending);
    Q_INVOKABLE void setFilterMode(int filterMode);

    Q_INVOKABLE void startEdit(int taskId);
    Q_INVOKABLE void applyEdit(QString title, QString deadline, int priority);

    Q_INVOKABLE QString editingTitle() const;
    Q_INVOKABLE QString editingDeadline() const;
    Q_INVOKABLE int editingPriority() const;
    QString errorMessage() const;

signals:
    void errorMessageChanged();

private:
    void setErrorMessage(const QString &message);

    TaskRepository m_repository;
    TaskListModel m_model;
    TaskFilterProxyModel m_filteredModel;
    int m_editingTaskId = -1;
    int m_sortOrder = 0;
    bool m_sortAscending = true;
    QString m_errorMessage;
};