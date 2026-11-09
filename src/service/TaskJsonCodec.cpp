#include "TaskJsonCodec.h"

#include <QJsonArray>
#include <QJsonObject>

QJsonDocument TaskJsonCodec::encode(const QList<Task> &tasks) {
    QJsonArray taskArray;
    for (const Task &task : tasks) {
        taskArray.append(QJsonObject{
            {"title", task.title},
            {"completed", task.completed},
            {"deadline", task.deadline.isValid() ? task.deadline.toString(Qt::ISODate) : QString()},
            {"priority", task.priority}
        });
    }

    return QJsonDocument(QJsonObject{
        {"formatVersion", 1},
        {"tasks", taskArray}
    });
}
