#pragma once

#include <QByteArray>
#include <QList>
#include <QString>
#include "../model/Task.h"

class ImportService
{
public:
    bool importTasks(const QByteArray &data, QList<Task> &tasks, QString *error) const;
};
