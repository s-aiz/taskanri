#include "TaskFilterProxyModel.h"
#include "TaskListModel.h"
#include <QtGlobal>

TaskFilterProxyModel::TaskFilterProxyModel(QObject *parent)
    : QSortFilterProxyModel(parent)
{
    setDynamicSortFilter(false);
}

void TaskFilterProxyModel::setFilterMode(int filterMode) {
    if (filterMode < AllTasks || filterMode > CompletedTasks) return;

    const FilterMode newMode = static_cast<FilterMode>(filterMode);

#if QT_VERSION >= QT_VERSION_CHECK(6, 10, 0)
    beginFilterChange();
    m_filterMode = newMode;
    m_filterAcceptance.clear();
    endFilterChange(QSortFilterProxyModel::Direction::Rows);
#else
    m_filterMode = newMode;
    m_filterAcceptance.clear();
    invalidateFilter();
#endif
}

bool TaskFilterProxyModel::filterAcceptsRow(int sourceRow, const QModelIndex &sourceParent) const {
    if (m_filterMode == AllTasks) return true;

    const QModelIndex sourceIndex = sourceModel()->index(sourceRow, 0, sourceParent);
    const int taskId = sourceModel()->data(sourceIndex, TaskListModel::IdRole).toInt();
    const auto acceptance = m_filterAcceptance.constFind(taskId);
    if (acceptance != m_filterAcceptance.cend()) return acceptance.value();

    const bool completed = sourceModel()->data(sourceIndex, TaskListModel::CompletedRole).toBool();
    const bool accepted = m_filterMode == CompletedTasks ? completed : !completed;
    m_filterAcceptance.insert(taskId, accepted);
    return accepted;
}