import QtQuick
import taskanri

BaseDialog {
    id: root

    property string messageText: ""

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

            Item {
                width: parent.width - 108
                height: 1
            }

            BaseButton {
                text: "OK"
                onClicked: root.close()
            }
        }
    }
}
