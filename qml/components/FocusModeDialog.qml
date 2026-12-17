import QtQuick
import QtQuick.Controls.Basic as Basic
import taskanri

BaseDialog {
    id: root

    property string taskTitle: ""
    property int durationMinutes: 10
    property int durationSeconds: durationMinutes * 60
    property int remainingSeconds: durationSeconds
    property string sessionState: "idle"
    readonly property real remainingFraction: durationSeconds > 0
                                               ? remainingSeconds / durationSeconds : 0

    width: Math.min(440, parent.width - 24)
    title: "タスク消化モード"

    function openForTask(title) {
        taskTitle = title
        sessionState = "idle"
        remainingSeconds = durationSeconds
        open()
    }

    function startSession() {
        remainingSeconds = durationSeconds
        sessionState = "running"
        timer.start()
    }

    function adjustDuration(delta) {
        const nextValue = Math.max(durationSelector.from,
                                   Math.min(durationSelector.to, durationSelector.value + delta))
        durationSelector.value = nextValue
        durationMinutes = durationSelector.value
    }

    function formatTime(seconds) {
        var minutes = Math.floor(seconds / 60)
        var remainder = seconds % 60
        return (minutes < 10 ? "0" : "") + minutes + ":"
                + (remainder < 10 ? "0" : "") + remainder
    }

    function speechForState() {
        switch (sessionState) {
        case "running":
            return "とにかくやれ！"
        case "expired":
            return "おわったか？"
        case "completed":
            return "よくやった！"
        default:
            return taskTitle + "の準備はいいか？"
        }
    }

    contentItem: Item {
        implicitWidth: contentColumn.implicitWidth
        implicitHeight: contentColumn.implicitHeight

        CompletionEffects {
            id: completionEffects
            active: root.sessionState === "completed"
            z: 0
        }

        Column {
            id: contentColumn
            width: parent.width
            spacing: 10
            z: 1

            CharacterSpeechBubble {
                anchors.horizontalCenter: parent.horizontalCenter
                width: Math.min(380, parent.width)
                text: root.speechForState()
            }

            Rectangle {
                width: parent.width
                height: 12
                visible: root.sessionState === "running" || root.sessionState === "expired"
                radius: height / 2
                color: Theme.colors.background

                Rectangle {
                    width: parent.width * root.remainingFraction
                    height: parent.height
                    radius: height / 2
                    color: Theme.colors.primary
                }
            }
            Rectangle {
                width: 1
                height: 12
                color: "transparent"
                // 吹き出しと衝突回避用スペース
            }

            MotivationalCharacter {
                anchors.horizontalCenter: parent.horizontalCenter
                imageSource: "qrc:/qt/qml/taskanri/qml/assets/images/kokeko.png"
                bouncing: root.sessionState === "running" || root.sessionState === "completed"
                celebrating: root.sessionState === "completed"
            }

            Row {
                anchors.horizontalCenter: parent.horizontalCenter
                visible: root.sessionState === "idle"
                spacing: 6

                RepeatingButton {
                    id: minusTenButton
                    width: 54
                    height: 40
                    text: "-10"
                    Accessible.name: "10分減らす"
                    onRepeatTriggered: root.adjustDuration(-10)
                }

                Basic.SpinBox {
                    id: durationSelector
                    width: Math.min(140, Math.max(0, contentColumn.width
                                                  - minusTenButton.width
                                                  - plusTenButton.width
                                                  - parent.spacing * 2))
                    height: 40
                    from: 1
                    to: 180
                    value: root.durationMinutes
                    editable: false
                    Accessible.name: "タイマー時間（分）"
                    onValueModified: root.durationMinutes = value
                    down.indicator: RepeatingButton {
                        x: 0
                        y: 0
                        width: 36
                        height: durationSelector.height
                        text: "−"
                        Accessible.name: "1分減らす"
                        onRepeatTriggered: root.adjustDuration(-1)
                    }
                    up.indicator: RepeatingButton {
                        x: durationSelector.width - width
                        y: 0
                        width: 36
                        height: durationSelector.height
                        text: "+"
                        Accessible.name: "1分増やす"
                        onRepeatTriggered: root.adjustDuration(1)
                    }
                    background: Rectangle {
                        radius: 6
                        color: Theme.colors.surface
                        border.color: Theme.colors.secondary
                        border.width: 1
                    }
                    contentItem: Text {
                        text: durationSelector.value + " 分"
                        color: Theme.colors.text
                        horizontalAlignment: Text.AlignHCenter
                        verticalAlignment: Text.AlignVCenter
                        leftPadding: 36
                        rightPadding: 36
                    }
                }

                RepeatingButton {
                    id: plusTenButton
                    width: 54
                    height: 40
                    text: "+10"
                    Accessible.name: "10分増やす"
                    onRepeatTriggered: root.adjustDuration(10)
                }
            }

            Text {
                anchors.horizontalCenter: parent.horizontalCenter
                visible: root.sessionState === "running" || root.sessionState === "expired"
                text: root.formatTime(root.remainingSeconds)
                color: Theme.colors.text
                font.pixelSize: 32
                font.bold: true
            }

            Row {
                anchors.horizontalCenter: parent.horizontalCenter
                spacing: 8

                BaseButton {
                    visible: root.sessionState === "idle"
                    text: "はじめ！"
                    textColor: Theme.onPrimary
                    bgColor: Theme.colors.primary
                    onClicked: root.startSession()
                }

                BaseButton {
                    visible: root.sessionState === "running" || root.sessionState === "expired"
                    text: "やめる"
                    onClicked: root.close()
                }

                BaseButton {
                    visible: root.sessionState === "running" || root.sessionState === "expired"
                    text: "おわり！"
                    textColor: Theme.onPrimary
                    bgColor: Theme.colors.primary
                    onClicked: {
                        timer.stop()
                        root.sessionState = "completed"
                    }
                }

                BaseButton {
                    visible: root.sessionState === "completed"
                    text: "閉じる"
                    onClicked: root.close()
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
            if (root.remainingSeconds === 0) {
                stop()
                root.sessionState = "expired"
            }
        }
    }

    onClosed: {
        timer.stop()
        sessionState = "idle"
        remainingSeconds = durationSeconds
    }
}
