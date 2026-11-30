#pragma once

#include <QByteArray>
#include <QList>
#include "../model/Task.h"

class ExportService
{
public:
    QByteArray exportTasks(const QList<Task> &tasks) const;
};
