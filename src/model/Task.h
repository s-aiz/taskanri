#pragma once
#include <QDate>
#include <QString>

struct Task {
    int id;
    QString title;
    bool completed;
    QDate deadline;
    int priority;
};
