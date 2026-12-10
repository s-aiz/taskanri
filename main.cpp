#include <cstdlib>
#include <QApplication>
#include <QCoreApplication>
#include <QIcon>
#include <QQmlApplicationEngine>
#include <QQmlContext>
#include <memory>

#include "src/service/TaskDatabasePersistence.h"
#include "src/viewmodel/TaskViewModel.h"

int main(int argc, char *argv[])
{
    QApplication app(argc, argv);
    app.setWindowIcon(QIcon(QStringLiteral(
        ":/qt/qml/taskanri/qml/assets/icons/kokeko.ico")));
    app.setOrganizationName("Taskanri");
    app.setOrganizationDomain("com.taskanri.app");
    app.setApplicationName("Taskanri");

    std::unique_ptr<TaskViewModel> vm;
    QQmlApplicationEngine engine;
#ifdef TASKANRI_WASM_BUILD
    engine.rootContext()->setContextProperty("wasmBuild", true);
#else
    engine.rootContext()->setContextProperty("wasmBuild", false);
#endif
    TaskDatabasePersistence *databasePersistence = createTaskDatabasePersistence(&app);
    bool startupFailed = false;
    bool eventLoopRunning = false;
    QObject::connect(databasePersistence, &TaskDatabasePersistence::initialized,
                     &app, [&](bool success, const QString &error) {
        if (success) {
            vm = std::make_unique<TaskViewModel>(*databasePersistence);
            engine.rootContext()->setContextProperty("taskVM", vm.get());
            engine.loadFromModule("taskanri", "Main");
        } else {
            engine.rootContext()->setContextProperty("startupStorageError", error);
            engine.loadFromModule("taskanri", "StorageStartupError");
        }

        if (engine.rootObjects().isEmpty()) {
            startupFailed = true;
            if (eventLoopRunning)
                QCoreApplication::exit(EXIT_FAILURE);
        }
    });

    databasePersistence->initialize();
    if (startupFailed)
        return EXIT_FAILURE;

    eventLoopRunning = true;
    return app.exec();
}
