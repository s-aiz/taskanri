#pragma once

#include <QHash>
#include <QSortFilterProxyModel>

class TaskFilterProxyModel : public QSortFilterProxyModel
{
    Q_OBJECT
public:
    explicit TaskFilterProxyModel(QObject *parent = nullptr);

    enum FilterMode {
        AllTasks = 0,
        IncompleteTasks,
        CompletedTasks
    };
    Q_ENUM(FilterMode)

    void setFilterMode(int filterMode);

protected:
    bool filterAcceptsRow(int sourceRow, const QModelIndex &sourceParent) const override;

private:
    FilterMode m_filterMode = AllTasks;
    mutable QHash<int, bool> m_filterAcceptance;
};