import QtQuick
import QtQuick.Controls

ApplicationWindow {
    visible: true
    width: 440
    height: 240
    title: "データを読み込めません"

    Column {
        anchors.centerIn: parent
        width: parent.width - 40
        spacing: 12

        Text {
            width: parent.width
            text: "ブラウザー内のタスクデータを読み込めませんでした。データを保護するため、空の状態では起動しません。"
            wrapMode: Text.Wrap
        }

        Text {
            width: parent.width
            text: startupStorageError
            wrapMode: Text.Wrap
            color: "firebrick"
        }

        Button {
            anchors.horizontalCenter: parent.horizontalCenter
            text: "閉じる"
            onClicked: Qt.quit()
        }
    }
}
