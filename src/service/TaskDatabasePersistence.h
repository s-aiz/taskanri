#pragma once

#include <QObject>
#include <QString>

class TaskDatabasePersistence : public QObject
{
    Q_OBJECT

public:
    using QObject::QObject;

    virtual void initialize() = 0;
    virtual void sync() = 0;

signals:
    void initialized(bool success, const QString &error);
    void syncStarted();
    void syncFinished(bool success, const QString &error);
};

TaskDatabasePersistence *createTaskDatabasePersistence(QObject *parent);
