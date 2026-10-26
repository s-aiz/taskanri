#include <cstdlib>
#include <QGuiApplication>
#include <QQmlApplicationEngine>
#include <QQmlContext>

#include "src/viewmodel/TaskViewModel.h"

int main(int argc, char *argv[])
{
    QGuiApplication app(argc, argv);
    app.setOrganizationName("Taskanri");
    app.setOrganizationDomain("com.taskanri.app");
    app.setApplicationName("Taskanri");

    TaskViewModel vm;

    QQmlApplicationEngine engine;
    engine.rootContext()->setContextProperty("taskVM", &vm);

    engine.loadFromModule("taskanri", "Main");
    if (engine.rootObjects().isEmpty()) {
        return EXIT_FAILURE;
    }

    return app.exec();
}
