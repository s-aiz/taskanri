import QtQuick
import taskanri

BaseDialog {
    id: root

    title: ""
    property string messageText: ""
    property string confirmText: "OK"
    property string cancelText: "Cancel"

    signal confirmed
    signal cancelled

    contentItem: Column {
        width: parent.width
        spacing: 16

        Text {
            width: parent.width
            text: root.messageText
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
                text: root.confirmText
                textColor: Theme.onPrimary
                bgColor: Theme.colors.primary
                onClicked: {
                    root.confirmed()
                    root.close()
                }
            }

            BaseButton {
                text: root.cancelText
                onClicked: {
                    root.close()
                    root.cancelled()
                }
            }
        }
    }
}
