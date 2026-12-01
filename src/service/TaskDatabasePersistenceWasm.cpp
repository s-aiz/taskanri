#include "TaskDatabasePersistence.h"

#include <QDir>
#include <QMetaObject>
#include <QPointer>
#include <QStandardPaths>

#include <stdint.h>
#include <emscripten.h>

EM_JS_DEPS(taskanri_idbfs_dependencies, "$FS,$IDBFS,$UTF8ToString");

EM_JS(void, mountAndLoadPersistentData, (const char *mountPath, uintptr_t handle), {
    const path = UTF8ToString(mountPath);
    try {
        FS.mount(IDBFS, {}, path);
    } catch (error) {
        _taskanriIdbfsInitializationCompleted(handle, 0);
        return;
    }

    try {
        FS.syncfs(true, function(error) {
            _taskanriIdbfsInitializationCompleted(handle, error ? 0 : 1);
        });
    } catch (error) {
        _taskanriIdbfsInitializationCompleted(handle, 0);
    }
});

EM_JS(void, syncPersistentData, (uintptr_t handle), {
    try {
        FS.syncfs(false, function(error) {
            _taskanriIdbfsSyncCompleted(handle, error ? 0 : 1);
        });
    } catch (error) {
        _taskanriIdbfsSyncCompleted(handle, 0);
    }
});

class WasmTaskDatabasePersistence : public TaskDatabasePersistence
{
public:
    using TaskDatabasePersistence::TaskDatabasePersistence;

    static QPointer<WasmTaskDatabasePersistence> active() {
        return activePersistence;
    }

    ~WasmTaskDatabasePersistence() override {
        if (activePersistence == this)
            activePersistence.clear();
    }

    void initialize() override {
        if (m_initializationStarted)
            return;
        m_initializationStarted = true;

        const QString dataPath = QStandardPaths::writableLocation(QStandardPaths::AppDataLocation);
        if (dataPath.isEmpty() || !QDir().mkpath(dataPath)) {
            emit initialized(false, QStringLiteral("アプリのデータ保存先を作成できません。"));
            return;
        }

        activePersistence = this;
        const QByteArray pathUtf8 = dataPath.toUtf8();
        mountAndLoadPersistentData(pathUtf8.constData(),
                                   reinterpret_cast<uintptr_t>(this));
    }

    void sync() override {
        if (!m_initialized) {
            emit syncFinished(false, QStringLiteral("ブラウザー内ストレージが初期化されていません。"));
            return;
        }

        if (m_syncInProgress) {
            m_syncRequested = true;
            return;
        }

        m_syncInProgress = true;
        emit syncStarted();
        startSync();
    }

    void completeInitialization(bool success, const QString &error) {
        if (success)
            m_initialized = true;
        emit initialized(success, error);
    }

    void completeSync(bool success, const QString &error) {
        if (m_syncRequested) {
            m_syncRequested = false;
            startSync();
            return;
        }

        m_syncInProgress = false;
        emit syncFinished(success, error);
    }

private:
    void startSync() {
        syncPersistentData(reinterpret_cast<uintptr_t>(this));
    }

    static QPointer<WasmTaskDatabasePersistence> activePersistence;
    bool m_initializationStarted = false;
    bool m_initialized = false;
    bool m_syncInProgress = false;
    bool m_syncRequested = false;
};

QPointer<WasmTaskDatabasePersistence> WasmTaskDatabasePersistence::activePersistence;

extern "C" {

EMSCRIPTEN_KEEPALIVE
void taskanriIdbfsInitializationCompleted(uintptr_t handle, int success) {
    QPointer<WasmTaskDatabasePersistence> persistence =
        WasmTaskDatabasePersistence::active();
    if (!persistence || reinterpret_cast<uintptr_t>(persistence.data()) != handle)
        return;

    const QString errorMessage = success
        ? QString()
        : QStringLiteral("IndexedDBからデータを復元できませんでした。ブラウザーのストレージ設定を確認してください。");
    QMetaObject::invokeMethod(
        persistence.data(),
        [persistence, success, errorMessage]() {
            if (persistence)
                persistence->completeInitialization(success != 0, errorMessage);
        },
        Qt::QueuedConnection);
}

EMSCRIPTEN_KEEPALIVE
void taskanriIdbfsSyncCompleted(uintptr_t handle, int success) {
    QPointer<WasmTaskDatabasePersistence> persistence =
        WasmTaskDatabasePersistence::active();
    if (!persistence || reinterpret_cast<uintptr_t>(persistence.data()) != handle)
        return;

    const QString errorMessage = success
        ? QString()
        : QStringLiteral("IndexedDBへの保存に失敗しました。ブラウザーのストレージ容量や利用設定を確認してください。");
    QMetaObject::invokeMethod(
        persistence.data(),
        [persistence, success, errorMessage]() {
            if (persistence)
                persistence->completeSync(success != 0, errorMessage);
        },
        Qt::QueuedConnection);
}

}

TaskDatabasePersistence *createTaskDatabasePersistence(QObject *parent) {
    return new WasmTaskDatabasePersistence(parent);
}
