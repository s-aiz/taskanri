#include "TaskFilterProxyModel.h"
#include "TaskListModel.h"
#include <QtGlobal>

TaskFilterProxyModel::TaskFilterProxyModel(QObject *parent)
    : QSortFilterProxyModel(parent)
{
    setDynamicSortFilter(true);
}

void TaskFilterProxyModel::setFilterMode(int filterMode) {
    if (filterMode < AllTasks || filterMode > CompletedTasks) return;

    const FilterMode newMode = static_cast<FilterMode>(filterMode);
    if (m_filterMode == newMode) return;

#if QT_VERSION >= QT_VERSION_CHECK(6, 10, 0)
    beginFilterChange();
    m_filterMode = newMode;
    endFilterChange(QSortFilterProxyModel::Direction::Rows);
#else
    m_filterMode = newMode;
    invalidateFilter();
#endif
}

bool TaskFilterProxyModel::filterAcceptsRow(int sourceRow, const QModelIndex &sourceParent) const {
    if (m_filterMode == AllTasks) return true;

    const QModelIndex sourceIndex = sourceModel()->index(sourceRow, 0, sourceParent);
    const bool completed = sourceModel()->data(sourceIndex, TaskListModel::CompletedRole).toBool();
    return m_filterMode == CompletedTasks ? completed : !completed;
}