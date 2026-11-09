#pragma once

#include <QList>
#include <QString>
#include "../model/Task.h"

class ImportService
{
public:
    bool importTasks(QList<Task> &tasks, QString *error) const;
};
