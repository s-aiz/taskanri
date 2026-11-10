import taskanri

ConfirmDialog {
    id: dlg
    title: "削除確認"
    messageText: "削除しますか？"
    confirmText: "Delete"
    onConfirmed: taskVM.deleteTask(appWindow.pendingDeleteTaskId)

    onClosed: appWindow.pendingDeleteTaskId = -1
}
