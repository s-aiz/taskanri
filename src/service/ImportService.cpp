#include "ImportService.h"

#include "TaskJsonCodec.h"

bool ImportService::importTasks(const QByteArray &data, QList<Task> &tasks, QString *error) const {
    return TaskJsonCodec::decode(data, tasks, error);
}
