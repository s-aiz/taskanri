#pragma once

#include <QJsonDocument>
#include <QList>
#include "../model/Task.h"

class TaskJsonCodec
{
public:
    static QJsonDocument encode(const QList<Task> &tasks);
};
