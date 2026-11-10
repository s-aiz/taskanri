import QtQuick
import taskanri

BaseDialog {
    id: root

    property string taskTitle: ""
    property int durationSeconds: 10 * 60
    property int remainingSeconds: durationSeconds
    property bool started: false

    width: 440
    title: "タスク消化モード"

    function openForTask(title) {
        taskTitle = title
        started = false
        remainingSeconds = durationSeconds
        open()
    }

    function formatTime(seconds) {
        var minutes = Math.floor(seconds / 60)
        var remainder = seconds % 60
        return (minutes < 10 ? "0" : "") + minutes + ":"
                + (remainder < 10 ? "0" : "") + remainder
    }

    contentItem: Column {
        width: parent.width
        spacing: 12

        MotivationalCharacter {
            anchors.horizontalCenter: parent.horizontalCenter
            imageSource: "qrc:/qt/qml/taskanri/qml/assets/icons/kokeko.svg"
            speech: root.started ? "とにかくやれ！" : root.taskTitle + "の準備はいいか？"
            bouncing: timer.running
        }

        Text {
            width: parent.width
            visible: root.started
            text: root.formatTime(root.remainingSeconds)
            color: Theme.colors.text
            font.pixelSize: 32
            font.bold: true
            horizontalAlignment: Text.AlignHCenter
        }

        Row {
            anchors.horizontalCenter: parent.horizontalCenter
            spacing: 8

            BaseButton {
                visible: !root.started
                text: "はじめ！"
                textColor: Theme.onPrimary
                bgColor: Theme.colors.primary
                onClicked: {
                    root.started = true
                    root.remainingSeconds = root.durationSeconds
                    timer.start()
                }
            }

            BaseButton {
                visible: root.started
                text: "やめる"
                onClicked: {
                    timer.stop()
                    root.close()
                }
            }

            BaseButton {
                visible: root.started
                text: "おわり！"
                textColor: Theme.onPrimary
                bgColor: Theme.colors.primary
                onClicked: {
                    timer.stop()
                    root.close()
                }
            }
        }
    }

    Timer {
        id: timer
        interval: 1000
        repeat: true
        onTriggered: {
            if (root.remainingSeconds > 0)
                root.remainingSeconds -= 1
            if (root.remainingSeconds === 0)
                stop()
        }
    }

    onClosed: {
        timer.stop()
        started = false
        remainingSeconds = durationSeconds
    }
}
