import QtQuick
import QtQuick.Controls
import QtQuick.Controls.Basic as Basic
import taskanri

Rectangle {
    id: root

    property string title
    property int taskId
    property string deadline
    property int priority: 0
    property bool completed: false
    property int rowIndex
    readonly property bool deadlineUrgent: {
        if (completed || deadline.length === 0) return false

        var parts = deadline.split("-")
        var dueDate = Date.UTC(Number(parts[0]), Number(parts[1]) - 1, Number(parts[2]))
        var today = new Date()
        var todayDate = Date.UTC(today.getFullYear(), today.getMonth(), today.getDate())
        return dueDate - todayDate <= 86400000
    }
    property int celebrationTrigger: 0
    property real checkScale: 1

    signal deleteClicked
    signal editClicked
    signal completionToggled(int id, bool isCompleted)

    height: 44
            color: completed ? Qt.lighter(Theme.colors.secondary, 1.65)
                : deadlineUrgent ? Qt.lighter(Theme.colors.accent, 1.55)
                : Theme.colors.surface

    Behavior on color {
        ColorAnimation { duration: 220 }
    }

    Behavior on checkScale {
        SpringAnimation { spring: 4; damping: 0.28 }
    }

    Row {
        anchors.fill: parent
        anchors.leftMargin: 8
        anchors.rightMargin: 8
        spacing: 6

        Text {
            width: 36
            height: parent.height
            text: taskId
            verticalAlignment: Text.AlignVCenter
        }
        Text {
            width: parent.width - 348
            height: parent.height
            text: title
            elide: Text.ElideRight
            color: Theme.colors.text
            font.strikeout: completed
            verticalAlignment: Text.AlignVCenter
        }
        Text {
            width: 92
            height: parent.height
            text: deadline.length > 0 ? deadline : "-"
            color: deadlineUrgent ? Theme.onAccent : Theme.colors.text
            font.bold: deadlineUrgent
            verticalAlignment: Text.AlignVCenter
        }
        Text {
            width: 68
            height: parent.height
            text: ["-", "★", "★★", "★★★"][priority]
            color: priority > 0 ? Theme.colors.accent : Theme.colors.text
            horizontalAlignment: Text.AlignHCenter
            verticalAlignment: Text.AlignVCenter
        }
        Basic.CheckBox {
            id: checkBox
            width: 44
            height: parent.height
            checked: completed
            Accessible.name: checked ? "完了" : "未完了"
            padding: 0
            indicator: Rectangle {
                id: checkIndicator
                width: 22
                height: 22
                x: (checkBox.width - width) / 2
                y: (checkBox.height - height) / 2
                radius: 6
                    color: checkBox.checked ? Theme.colors.primary
                        : checkBox.hovered ? Qt.lighter(Theme.colors.secondary, 1.75) : Theme.colors.surface
                    border.color: checkBox.checked ? Theme.colors.primary : Theme.colors.secondary
                border.width: 1.5

                Behavior on color {
                    ColorAnimation { duration: 140 }
                }

                transform: Scale {
                    origin.x: checkIndicator.width / 2
                    origin.y: checkIndicator.height / 2
                    xScale: root.checkScale
                    yScale: root.checkScale
                }

                Text {
                    anchors.centerIn: parent
                    text: "✓"
                    color: Theme.onPrimary
                    font.pixelSize: 16
                    font.weight: Font.Bold
                    visible: checkBox.checked
                }
            }
            onClicked: {
                completionToggled(taskId, checked)
                if (checked) {
                    root.celebrationTrigger += 1
                    root.checkScale = 1.32
                    celebrationTimer.restart()
                }
            }
        }
        Item {
            width: 36
            height: parent.height
            Basic.Button {
                id: editButton
                anchors.centerIn: parent
                width: 36
                height: 36
                Accessible.name: "編集"
                contentItem: Image {
                    source: "../assets/icons/edit.svg"
                    width: 18
                    height: 18
                    sourceSize: Qt.size(36, 36)
                    fillMode: Image.PreserveAspectFit
                    anchors.centerIn: parent
                }
                background: Rectangle {
                    radius: 8
                      color: editButton.down ? Qt.lighter(Theme.colors.secondary, 1.45)
                          : editButton.hovered || editButton.activeFocus
                            ? Qt.lighter(Theme.colors.secondary, 1.75) : "transparent"
                }
                onClicked: editClicked()
            }
        }
        Item {
            width: 36
            height: parent.height
            Basic.Button {
                id: deleteButton
                anchors.centerIn: parent
                width: 36
                height: 36
                Accessible.name: "削除"
                contentItem: Image {
                    source: "../assets/icons/delete.svg"
                    width: 18
                    height: 18
                    sourceSize: Qt.size(36, 36)
                    fillMode: Image.PreserveAspectFit
                    anchors.centerIn: parent
                }
                background: Rectangle {
                    radius: 8
                      color: deleteButton.down ? Qt.lighter(Theme.colors.accent, 1.25)
                          : deleteButton.hovered || deleteButton.activeFocus
                            ? Qt.lighter(Theme.colors.accent, 1.55) : "transparent"
                }
                onClicked: deleteClicked()
            }
        }
    }

    Item {
        id: celebrationLayer
        anchors.fill: parent
        z: 2
        clip: false

        Repeater {
            model: 9

            delegate: Rectangle {
                id: confetti
                property real angle: index * 40 * Math.PI / 180
                property point origin: checkBox.mapToItem(root, checkBox.width / 2, checkBox.height / 2)
                property real distance: 24 + (index % 3) * 8

                width: index % 3 === 0 ? 7 : 5
                height: index % 3 === 0 ? 7 : 9
                radius: index % 3 === 0 ? 4 : 1
                color: [Theme.colors.primary, Theme.colors.secondary, Theme.colors.accent][index % 3]
                x: origin.x - width / 2
                y: origin.y - height / 2
                opacity: 0

                Connections {
                    target: root
                    function onCelebrationTriggerChanged() {
                        if (root.celebrationTrigger === 0) return
                        confetti.x = confetti.origin.x - confetti.width / 2
                        confetti.y = confetti.origin.y - confetti.height / 2
                        confetti.rotation = 0
                        confetti.opacity = 1
                        burst.restart()
                    }
                }

                ParallelAnimation {
                    id: burst

                    NumberAnimation {
                        target: confetti
                        property: "x"
                        to: confetti.origin.x + Math.cos(confetti.angle) * confetti.distance - confetti.width / 2
                        duration: 520
                        easing.type: Easing.OutCubic
                    }
                    NumberAnimation {
                        target: confetti
                        property: "y"
                        to: confetti.origin.y + Math.sin(confetti.angle) * confetti.distance - confetti.height / 2
                        duration: 520
                        easing.type: Easing.OutCubic
                    }
                    NumberAnimation {
                        target: confetti
                        property: "rotation"
                        to: index % 2 === 0 ? 150 : -150
                        duration: 520
                    }
                    NumberAnimation {
                        target: confetti
                        property: "opacity"
                        to: 0
                        duration: 520
                        easing.type: Easing.InQuad
                    }
                }
            }
        }
    }

    Timer {
        id: celebrationTimer
        interval: 520
        onTriggered: root.checkScale = 1
    }
}
