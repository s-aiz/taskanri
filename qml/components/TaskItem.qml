import QtQuick
import QtQuick.Controls

Rectangle {
    property string title
    property int taskId
    property string deadline
    property bool completed: false
    property int rowIndex

    signal deleteClicked
    signal editClicked
    signal completionToggled(int id, bool isCompleted)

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
            width: parent.width - 390
            text: title
            elide: Text.ElideRight
            verticalAlignment: Text.AlignVCenter
        }
        Text {
            width: 110
            text: deadline.length > 0 ? deadline : "なし"
            verticalAlignment: Text.AlignVCenter
        }
        CheckBox {
            width: 108
            checked: completed
            text: checked ? "完了" : "未完了"
            onToggled: completionToggled(taskId, checked)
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