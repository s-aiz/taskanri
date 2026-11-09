#pragma once

#include <QSqlDatabase>
#include <QString>
#include <QList>
#include "../model/Task.h"

class TaskRepository
{
public:
    TaskRepository();
    ~TaskRepository();

    bool initialize(bool *isNewDatabase, QString *error);
    bool loadTasks(QList<Task> &tasks, QString *error) const;
    bool replaceTasks(QList<Task> &tasks, QString *error);
    bool insertTask(Task &task, QString *error);
    bool updateTask(const Task &task, QString *error);
    bool removeTask(int id, QString *error);

private:
    void setError(QString *error, const QString &message) const;

    QString m_connectionName;
    QSqlDatabase m_database;
};