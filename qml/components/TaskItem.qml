import QtQuick
import QtQuick.Controls

Row {
    property string title
    property int taskId
    property int rowIndex

    signal deleteClicked
    signal editClicked

    spacing: 10
    height: 50

    Text { text: title }

    Button {
        text: "編集"
        onClicked: editClicked()
    }

    Button {
        text: "削除"
        onClicked: deleteClicked()
    }
}