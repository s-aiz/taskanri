#include "ExportService.h"

#include "TaskJsonCodec.h"

QByteArray ExportService::exportTasks(const QList<Task> &tasks) const {
    return TaskJsonCodec::encode(tasks).toJson(QJsonDocument::Indented);
}
