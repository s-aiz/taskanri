#include "TaskRepository.h"

#include <QDir>
#include <QSqlError>
#include <QSqlQuery>
#include <QStandardPaths>
#include <QUuid>

TaskRepository::TaskRepository()
    : m_connectionName(QUuid::createUuid().toString(QUuid::WithoutBraces)),
      m_database(QSqlDatabase::addDatabase("QSQLITE", m_connectionName))
{}

TaskRepository::~TaskRepository() {
    m_database.close();
    m_database = QSqlDatabase();
    QSqlDatabase::removeDatabase(m_connectionName);
}

bool TaskRepository::initialize(bool *isNewDatabase, QString *error) {
    const QString dataPath = QStandardPaths::writableLocation(QStandardPaths::AppDataLocation);
    if (dataPath.isEmpty() || !QDir().mkpath(dataPath)) {
        setError(error, "アプリのデータ保存先を作成できません。");
        return false;
    }

    m_database.setDatabaseName(dataPath + "/tasks.sqlite3");
    if (!m_database.open()) {
        setError(error, m_database.lastError().text());
        return false;
    }

    QSqlQuery versionQuery(m_database);
    if (!versionQuery.exec("PRAGMA user_version") || !versionQuery.next()) {
        setError(error, versionQuery.lastError().text());
        return false;
    }

    const int schemaVersion = versionQuery.value(0).toInt();
    if (schemaVersion > 2) {
        setError(error, "データベースのバージョンが新しいため、このアプリでは開けません。");
        return false;
    }
    if (isNewDatabase) *isNewDatabase = schemaVersion == 0;

    if (schemaVersion == 0) {
        if (!m_database.transaction()) {
            setError(error, m_database.lastError().text());
            return false;
        }

        QSqlQuery createTable(m_database);
        const bool tableCreated = createTable.exec(
            "CREATE TABLE tasks ("
            "id INTEGER PRIMARY KEY AUTOINCREMENT, "
            "title TEXT NOT NULL, "
            "completed INTEGER NOT NULL DEFAULT 0, "
            "deadline TEXT NOT NULL DEFAULT '', "
            "priority INTEGER NOT NULL DEFAULT 0 CHECK(priority BETWEEN 0 AND 3)"
            ")");
        QSqlQuery setVersion(m_database);
        const bool versionSet = tableCreated && setVersion.exec("PRAGMA user_version = 2");
        if (!tableCreated || !versionSet || !m_database.commit()) {
            const QString message = !tableCreated ? createTable.lastError().text()
                                  : !versionSet ? setVersion.lastError().text()
                                                : m_database.lastError().text();
            m_database.rollback();
            setError(error, message);
            return false;
        }
    } else if (schemaVersion == 1) {
        if (!m_database.transaction()) {
            setError(error, m_database.lastError().text());
            return false;
        }

        QSqlQuery addPriority(m_database);
        const bool columnAdded = addPriority.exec(
            "ALTER TABLE tasks ADD COLUMN priority INTEGER NOT NULL DEFAULT 0 "
            "CHECK(priority BETWEEN 0 AND 3)");
        QSqlQuery setVersion(m_database);
        const bool versionSet = columnAdded && setVersion.exec("PRAGMA user_version = 2");
        if (!columnAdded || !versionSet || !m_database.commit()) {
            const QString message = !columnAdded ? addPriority.lastError().text()
                                  : !versionSet ? setVersion.lastError().text()
                                                : m_database.lastError().text();
            m_database.rollback();
            setError(error, message);
            return false;
        }
    }

    return true;
}

bool TaskRepository::loadTasks(QList<Task> &tasks, QString *error) const {
    QSqlQuery query(m_database);
    if (!query.exec("SELECT id, title, completed, deadline, priority FROM tasks ORDER BY id")) {
        setError(error, query.lastError().text());
        return false;
    }

    QList<Task> loadedTasks;
    while (query.next()) {
        loadedTasks.append({
            query.value(0).toInt(),
            query.value(1).toString(),
            query.value(2).toBool(),
            QDate::fromString(query.value(3).toString(), Qt::ISODate),
            query.value(4).toInt()
        });
    }
    tasks = loadedTasks;
    return true;
}

bool TaskRepository::replaceTasks(QList<Task> &tasks, QString *error) {
    if (!m_database.transaction()) {
        setError(error, m_database.lastError().text());
        return false;
    }

    QSqlQuery clearQuery(m_database);
    if (!clearQuery.exec("DELETE FROM tasks")) {
        const QString message = clearQuery.lastError().text();
        m_database.rollback();
        setError(error, message);
        return false;
    }

    for (Task &task : tasks) {
        if (!insertTask(task, error)) {
            m_database.rollback();
            return false;
        }
    }

    if (!m_database.commit()) {
        const QString message = m_database.lastError().text();
        m_database.rollback();
        setError(error, message);
        return false;
    }
    return true;
}

bool TaskRepository::insertTask(Task &task, QString *error) {
    QSqlQuery query(m_database);
    query.prepare("INSERT INTO tasks (title, completed, deadline, priority) "
                  "VALUES (:title, :completed, :deadline, :priority)");
    query.bindValue(":title", task.title);
    query.bindValue(":completed", task.completed);
    query.bindValue(":deadline", task.deadline.isValid()
                                      ? task.deadline.toString(Qt::ISODate)
                                      : QStringLiteral(""));
    query.bindValue(":priority", task.priority);
    if (!query.exec()) {
        setError(error, query.lastError().text());
        return false;
    }
    task.id = query.lastInsertId().toInt();
    return true;
}

bool TaskRepository::updateTask(const Task &task, QString *error) {
    QSqlQuery query(m_database);
    query.prepare("UPDATE tasks SET title = :title, completed = :completed, "
                  "deadline = :deadline, priority = :priority WHERE id = :id");
    query.bindValue(":title", task.title);
    query.bindValue(":completed", task.completed);
    query.bindValue(":deadline", task.deadline.isValid()
                                      ? task.deadline.toString(Qt::ISODate)
                                      : QStringLiteral(""));
    query.bindValue(":priority", task.priority);
    query.bindValue(":id", task.id);
    if (!query.exec()) {
        setError(error, query.lastError().text());
        return false;
    }
    if (query.numRowsAffected() == 0) {
        setError(error, "更新対象のタスクが見つかりません。");
        return false;
    }
    return true;
}

bool TaskRepository::removeTask(int id, QString *error) {
    QSqlQuery query(m_database);
    query.prepare("DELETE FROM tasks WHERE id = :id");
    query.bindValue(":id", id);
    if (!query.exec()) {
        setError(error, query.lastError().text());
        return false;
    }
    if (query.numRowsAffected() == 0) {
        setError(error, "削除対象のタスクが見つかりません。");
        return false;
    }
    return true;
}

void TaskRepository::setError(QString *error, const QString &message) const {
    if (error) *error = message;
}