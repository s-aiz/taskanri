#pragma once

#include <QByteArray>
#include <QJsonDocument>
#include <QList>
#include <QString>
#include "../model/Task.h"

class TaskJsonCodec
{
public:
    static QJsonDocument encode(const QList<Task> &tasks);
    static bool decode(const QByteArray &json, QList<Task> &tasks, QString *error);
};
