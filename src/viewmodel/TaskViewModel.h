#pragma once
#include <QByteArray>
#include <QObject>
#include <QVariantList>
#include "../model/TaskFilterProxyModel.h"
#include "../model/TaskListModel.h"
#include "../repository/TaskRepository.h"
#include "../service/ExportService.h"
#include "../service/ImportService.h"

class TaskFileAccess;
class TaskDatabasePersistence;

class TaskViewModel : public QObject
{
    Q_OBJECT
    Q_PROPERTY(TaskFilterProxyModel* model READ model CONSTANT)
    Q_PROPERTY(QString errorMessage READ errorMessage NOTIFY errorMessageChanged)
    Q_PROPERTY(bool persistencePending READ persistencePending NOTIFY persistencePendingChanged)
    Q_PROPERTY(QVariantList sortOptions READ sortOptions CONSTANT)
    Q_PROPERTY(QVariantList filterOptions READ filterOptions CONSTANT)

public:
    enum SortOrder {
        SortByDeadline = TaskListModel::DeadlineOrder,
        SortById = TaskListModel::IdOrder,
        SortByTitle = TaskListModel::TitleOrder,
        SortByPriority = TaskListModel::PriorityOrder
    };
    Q_ENUM(SortOrder)

    enum FilterMode {
        ShowAllTasks = TaskFilterProxyModel::AllTasks,
        ShowIncompleteTasks = TaskFilterProxyModel::IncompleteTasks,
        ShowCompletedTasks = TaskFilterProxyModel::CompletedTasks
    };
    Q_ENUM(FilterMode)

    explicit TaskViewModel(TaskDatabasePersistence &databasePersistence, QObject *parent = nullptr);

    TaskFilterProxyModel* model();

    Q_INVOKABLE bool addTask(QString title, QString deadline, int priority);
    Q_INVOKABLE void importTasks();
    Q_INVOKABLE bool exportTasks();
    Q_INVOKABLE void deleteTask(int id);
    Q_INVOKABLE void setTaskCompleted(int id, bool completed);
    Q_INVOKABLE void sortTasks(int sortOrder, bool ascending);
    Q_INVOKABLE void setFilterMode(int filterMode);

    Q_INVOKABLE void startEdit(int taskId);
    Q_INVOKABLE bool applyEdit(QString title, QString deadline, int priority);

    Q_INVOKABLE QString editingTitle() const;
    Q_INVOKABLE QString editingDeadline() const;
    Q_INVOKABLE int editingPriority() const;
    QString errorMessage() const;
    bool persistencePending() const;
    QVariantList sortOptions() const;
    QVariantList filterOptions() const;

signals:
    void errorMessageChanged();
    void persistencePendingChanged();
    void importFinished(bool success);

private:
    void handleImportData(const QByteArray &data);
    void setErrorMessage(const QString &message);
    void setPersistencePending(bool pending);

    TaskRepository m_repository;
    ExportService m_exportService;
    ImportService m_importService;
    TaskFileAccess *m_fileAccess = nullptr;
    TaskDatabasePersistence &m_databasePersistence;
    TaskListModel m_model;
    TaskFilterProxyModel m_filteredModel;
    int m_editingTaskId = -1;
    TaskListModel::SortOrder m_sortOrder = TaskListModel::DeadlineOrder;
    bool m_sortAscending = true;
    QString m_errorMessage;
    bool m_persistencePending = false;
};