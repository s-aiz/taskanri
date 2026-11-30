#pragma once

#include <QByteArray>
#include <QObject>
#include <QString>

class TaskFileAccess : public QObject
{
    Q_OBJECT

public:
    enum class ExportResult {
        Saved,
        Cancelled,
        Failed
    };

    using QObject::QObject;

    virtual void requestImport() = 0;
    virtual ExportResult saveExport(const QByteArray &data, const QString &fileName, QString *error) = 0;

signals:
    void importDataReady(const QByteArray &data);
    void importFailed(const QString &error);
};

TaskFileAccess *createTaskFileAccess(QObject *parent);
