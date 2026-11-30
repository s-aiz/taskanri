#include "TaskFileAccess.h"

#include <QFileDialog>
#include <QPointer>

class WasmTaskFileAccess : public TaskFileAccess
{
public:
    using TaskFileAccess::TaskFileAccess;

    void requestImport() override {
        const QPointer<WasmTaskFileAccess> guard(this);
        QFileDialog::getOpenFileContent(
            "JSON files (*.json)",
            [guard](const QString &fileName, const QByteArray &data) {
                if (!guard || fileName.isEmpty())
                    return;
                emit guard->importDataReady(data);
            });
    }

    ExportResult saveExport(const QByteArray &data, const QString &fileName, QString *) override {
        QFileDialog::saveFileContent(data, fileName);
        return ExportResult::Saved;
    }
};

TaskFileAccess *createTaskFileAccess(QObject *parent) {
    return new WasmTaskFileAccess(parent);
}
