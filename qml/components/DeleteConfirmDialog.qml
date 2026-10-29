import QtQuick
import QtQuick.Controls
import QtQuick.Controls.Basic as Basic
import taskanri

BaseDialog {
    id: dlg
    title: "タスクの削除"

    contentItem: Column {
        width: parent.width
        spacing: 16

        Text {
            width: parent.width
            text: "このタスクを削除しますか？"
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

            Basic.Button {
                id: deleteCancelButton
                width: 100
                height: 42
                text: "Cancel"
                contentItem: Text {
                    text: deleteCancelButton.text
                    font: deleteCancelButton.font
                    color: Theme.colors.text
                    horizontalAlignment: Text.AlignHCenter
                    verticalAlignment: Text.AlignVCenter
                }
                background: Rectangle {
                    radius: 6
                    color: deleteCancelButton.down ? Qt.darker(Theme.colors.surface, 1.2)
                        : deleteCancelButton.hovered ? Qt.darker(Theme.colors.surface, 1.05)
                                             : Theme.white
                    border.color: Theme.colors.secondary
                    border.width: 1
                }
                onClicked: dlg.close()
            }

            Basic.Button {
                id: deleteConfirmButton
                width: 100
                height: 42
                text: "Delete"
                font.weight: Font.DemiBold
                contentItem: Text {
                    text: deleteConfirmButton.text
                    font: deleteConfirmButton.font
                    color: Theme.onPrimary
                    horizontalAlignment: Text.AlignHCenter
                    verticalAlignment: Text.AlignVCenter
                }
                background: Rectangle {
                    radius: 6
                    color: deleteConfirmButton.down ? Qt.darker(Theme.colors.primary, 1.12)
                        : deleteConfirmButton.hovered ? Qt.lighter(Theme.colors.primary, 1.12)
                                            : Theme.colors.primary
                }
                onClicked: {
                    taskVM.deleteTask(appWindow.pendingDeleteTaskId)
                    dlg.close()
                }
            }
        }
    }

    onClosed: appWindow.pendingDeleteTaskId = -1
}
