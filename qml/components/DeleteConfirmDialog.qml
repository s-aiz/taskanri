import QtQuick
import QtQuick.Controls
import QtQuick.Controls.Basic as Basic
import taskanri

BaseDialog {
    id: dlg
    title: "削除確認"

    contentItem: Column {
        width: parent.width
        spacing: 16

        Text {
            width: parent.width
            text: "削除しますか？"
            color: Theme.colors.text
            wrapMode: Text.Wrap
        }

        Row {
            width: parent.width
            spacing: 8

            Item {
                width: parent.width - 216
                height: 1
            }

            BaseButton {
                id: deleteConfirmButton
                text: "Delete"
                textColor: Theme.onPrimary
                bgColor: Theme.colors.primary
                onClicked: {
                    taskVM.deleteTask(appWindow.pendingDeleteTaskId)
                    dlg.close()
                }
            }
            BaseButton {
                id: deleteCancelButton
                text: "Cancel"
                onClicked: dlg.close()
            }
        }
    }

    onClosed: appWindow.pendingDeleteTaskId = -1
}
