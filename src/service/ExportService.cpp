#include "ExportService.h"

#include "TaskJsonCodec.h"
#include <QDir>
#include <QSaveFile>

bool ExportService::exportTasks(const QList<Task> &tasks, QString *error) const {
    const QString filePath = QDir::current().filePath("tasks.json");
    QSaveFile file(filePath);
    if (!file.open(QIODevice::WriteOnly)) {
        if (error) *error = QString("エクスポートファイルを開けません: %1").arg(file.errorString());
        return false;
    }

    const QByteArray data = TaskJsonCodec::encode(tasks).toJson(QJsonDocument::Indented);
    if (file.write(data) != data.size()) {
        if (error) *error = QString("エクスポートファイルを書き込めません: %1").arg(file.errorString());
        file.cancelWriting();
        return false;
    }
    if (!file.commit()) {
        if (error) *error = QString("エクスポートファイルを保存できません: %1").arg(file.errorString());
        return false;
    }
    return true;
}
