#include "TaskFileAccess.h"

#include <QDir>
#include <QFile>
#include <QFileDevice>
#include <QFileDialog>
#include <QSaveFile>

class NativeTaskFileAccess : public TaskFileAccess
{
public:
    using TaskFileAccess::TaskFileAccess;

    void requestImport() override {
        const QString fileName = QFileDialog::getOpenFileName(
            nullptr,
            QStringLiteral("タスクのインポート"),
            QDir::currentPath(),
            QStringLiteral("JSON ファイル (*.json)"));
        if (fileName.isEmpty())
            return;

        QFile file(fileName);
        if (!file.open(QIODevice::ReadOnly)) {
            emit importFailed(QString("インポートファイルを開けません: %1").arg(file.errorString()));
            return;
        }

        const QByteArray data = file.readAll();
        if (file.error() != QFileDevice::NoError) {
            emit importFailed(QString("インポートファイルを読み込めません: %1").arg(file.errorString()));
            return;
        }
        emit importDataReady(data);
    }

    ExportResult saveExport(const QByteArray &data, const QString &fileName, QString *error) override {
        const QString selectedFileName = QFileDialog::getSaveFileName(
            nullptr,
            QStringLiteral("タスクのエクスポート"),
            QDir::current().filePath(fileName),
            QStringLiteral("JSON ファイル (*.json)"));
        if (selectedFileName.isEmpty())
            return ExportResult::Cancelled;

        QSaveFile file(selectedFileName);
        if (!file.open(QIODevice::WriteOnly)) {
            if (error) *error = QString("エクスポートファイルを開けません: %1").arg(file.errorString());
            return ExportResult::Failed;
        }

        if (file.write(data) != data.size()) {
            if (error) *error = QString("エクスポートファイルを書き込めません: %1").arg(file.errorString());
            file.cancelWriting();
            return ExportResult::Failed;
        }
        if (!file.commit()) {
            if (error) *error = QString("エクスポートファイルを保存できません: %1").arg(file.errorString());
            return ExportResult::Failed;
        }
        return ExportResult::Saved;
    }
};

TaskFileAccess *createTaskFileAccess(QObject *parent) {
    return new NativeTaskFileAccess(parent);
}
