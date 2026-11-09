#include "ImportService.h"

#include "TaskJsonCodec.h"
#include <QDir>
#include <QFile>

bool ImportService::importTasks(QList<Task> &tasks, QString *error) const {
    const QString filePath = QDir::current().filePath("tasks.json");
    QFile file(filePath);
    if (!file.open(QIODevice::ReadOnly)) {
        if (error) *error = QString("インポートファイルを開けません: %1").arg(file.errorString());
        return false;
    }

    const QByteArray json = file.readAll();
    if (file.error() != QFileDevice::NoError) {
        if (error) *error = QString("インポートファイルを読み込めません: %1").arg(file.errorString());
        return false;
    }
    return TaskJsonCodec::decode(json, tasks, error);
}
