#include "TaskDatabasePersistence.h"

class NativeTaskDatabasePersistence : public TaskDatabasePersistence
{
public:
    using TaskDatabasePersistence::TaskDatabasePersistence;

    void initialize() override {
        emit initialized(true, QString());
    }

    void sync() override {
        emit syncFinished(true, QString());
    }
};

TaskDatabasePersistence *createTaskDatabasePersistence(QObject *parent) {
    return new NativeTaskDatabasePersistence(parent);
}
