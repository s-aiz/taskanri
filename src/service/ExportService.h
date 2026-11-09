#pragma once

#include <QList>
#include <QString>
#include "../model/Task.h"

class ExportService
{
public:
    bool exportTasks(const QList<Task> &tasks, QString *error) const;
};
