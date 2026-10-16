#include "TaskFilterProxyModel.h"
#include "TaskListModel.h"

TaskFilterProxyModel::TaskFilterProxyModel(QObject *parent)
    : QSortFilterProxyModel(parent)
{
    setDynamicSortFilter(true);
}

void TaskFilterProxyModel::setFilterMode(int filterMode) {
    if (filterMode < AllTasks || filterMode > CompletedTasks) return;

    m_filterMode = static_cast<FilterMode>(filterMode);
    invalidateFilter();
}

bool TaskFilterProxyModel::filterAcceptsRow(int sourceRow, const QModelIndex &sourceParent) const {
    if (m_filterMode == AllTasks) return true;

    const QModelIndex sourceIndex = sourceModel()->index(sourceRow, 0, sourceParent);
    const bool completed = sourceModel()->data(sourceIndex, TaskListModel::CompletedRole).toBool();
    return m_filterMode == CompletedTasks ? completed : !completed;
}