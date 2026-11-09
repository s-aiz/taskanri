#include "TaskJsonCodec.h"

#include <QJsonArray>
#include <QJsonObject>
#include <QJsonParseError>
#include <cmath>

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

bool TaskJsonCodec::decode(const QByteArray &json, QList<Task> &tasks, QString *error) {
    QJsonParseError parseError;
    const QJsonDocument document = QJsonDocument::fromJson(json, &parseError);
    if (parseError.error != QJsonParseError::NoError) {
        if (error) *error = QString("JSON形式が不正です: %1").arg(parseError.errorString());
        return false;
    }
    if (!document.isObject()) {
        if (error) *error = "JSONのルート要素がオブジェクトではありません。";
        return false;
    }

    const QJsonObject root = document.object();
    const QJsonValue versionValue = root.value("formatVersion");
    if (!versionValue.isDouble() || versionValue.toDouble() != 1) {
        if (error) *error = "未対応のJSONフォーマットバージョンです。";
        return false;
    }

    const QJsonValue tasksValue = root.value("tasks");
    if (!tasksValue.isArray()) {
        if (error) *error = "JSONのtasksが配列ではありません。";
        return false;
    }

    QList<Task> decodedTasks;
    const QJsonArray taskArray = tasksValue.toArray();
    for (qsizetype index = 0; index < taskArray.size(); ++index) {
        const QJsonValue taskValue = taskArray.at(index);
        if (!taskValue.isObject()) {
            if (error) *error = QString("tasks[%1]の形式が不正です。").arg(index);
            return false;
        }

        const QJsonObject taskObject = taskValue.toObject();
        const QJsonValue titleValue = taskObject.value("title");
        const QJsonValue completedValue = taskObject.value("completed");
        const QJsonValue deadlineValue = taskObject.value("deadline");
        const QJsonValue priorityValue = taskObject.value("priority");
        if (!titleValue.isString() || !completedValue.isBool()
            || !deadlineValue.isString() || !priorityValue.isDouble()) {
            if (error) *error = QString("tasks[%1]に必須項目がないか、型が不正です。").arg(index);
            return false;
        }

        const QString deadlineText = deadlineValue.toString();
        const QDate deadline = deadlineText.isEmpty()
                                   ? QDate()
                                   : QDate::fromString(deadlineText, Qt::ISODate);
        if (!deadlineText.isEmpty()
            && (!deadline.isValid() || deadline.toString(Qt::ISODate) != deadlineText)) {
            if (error) *error = QString("tasks[%1].deadlineの日付形式が不正です。").arg(index);
            return false;
        }

        const double priorityNumber = priorityValue.toDouble();
        if (!std::isfinite(priorityNumber) || std::floor(priorityNumber) != priorityNumber
            || priorityNumber < 0 || priorityNumber > 3) {
            if (error) *error = QString("tasks[%1].priorityが範囲外です。").arg(index);
            return false;
        }

        decodedTasks.append({
            0,
            titleValue.toString(),
            completedValue.toBool(),
            deadline,
            static_cast<int>(priorityNumber)
        });
    }

    tasks = decodedTasks;
    return true;
}
