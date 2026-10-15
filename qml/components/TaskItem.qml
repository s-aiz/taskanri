import QtQuick
import QtQuick.Controls

Rectangle {
    property string title
    property int taskId
    property bool completed: false
    property int rowIndex

    signal deleteClicked
    signal editClicked

    height: 44
    color: rowIndex % 2 === 0 ? "#ffffff" : "#f8fafc"

    Row {
        anchors.fill: parent
        anchors.leftMargin: 8
        anchors.rightMargin: 8
        spacing: 6

        Text {
            width: 36
            text: taskId
            verticalAlignment: Text.AlignVCenter
        }
        Text {
            width: parent.width - 250
            text: title
            elide: Text.ElideRight
            verticalAlignment: Text.AlignVCenter
        }
        Text {
            width: 80
            text: completed ? "完了" : "未完了"
            color: completed ? "#15803d" : "#475569"
            verticalAlignment: Text.AlignVCenter
        }
        Button {
            width: 53
            text: "編集"
            onClicked: editClicked()
        }
        Button {
            width: 53
            text: "削除"
            onClicked: deleteClicked()
        }
    }
}