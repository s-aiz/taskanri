import QtQuick
import QtQuick.Controls
import QtQuick.Controls.Basic as Basic
import QtQuick.Layouts
import taskanri

Rectangle {
    id: root

    property string title
    property int taskId
    property bool compactLayout: false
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
    property point celebrationOrigin: Qt.point(0, 0)

    function iconSourceForBackground(blackIcon, whiteIcon, buttonHovered, buttonDown) {
        var backgroundColor = root.color
        if (buttonDown)
            backgroundColor = Qt.darker(Theme.colors.surface, 1.2)
        else if (buttonHovered)
            backgroundColor = Qt.darker(Theme.colors.surface, 1.05)

        return Theme.readableText(backgroundColor.toString()) === "#FFFFFF"
                ? whiteIcon : blackIcon
    }

    signal deleteClicked
    signal editClicked
    signal completionToggled(int id, bool isCompleted)
    signal focusModeRequested(string taskTitle)

    height: compactLayout ? 102 : 44
    color: completed ? Qt.darker(Theme.colors.surface, 1.5)
           : deadlineUrgent ? Theme.colors.accent
           : rowIndex % 2 === 0 ? Theme.colors.surface : Qt.darker(Theme.colors.surface, 1.02)

    Behavior on color {
        ColorAnimation { duration: 220 }
    }

    Behavior on checkScale {
        SpringAnimation { spring: 4; damping: 0.28 }
    }

    GridLayout {
        id: taskLayout
        anchors.fill: parent
        anchors.leftMargin: 8
        anchors.rightMargin: 8
        anchors.topMargin: root.compactLayout ? 8 : 0
        anchors.bottomMargin: root.compactLayout ? 8 : 0
        columns: root.compactLayout ? 4 : 5
        columnSpacing: 6
        rowSpacing: 6

        Text {
            Layout.row: 0
            Layout.column: 0
            Layout.columnSpan: root.compactLayout ? 3 : 1
            Layout.fillWidth: true
            Layout.fillHeight: true
            Layout.minimumWidth: 80
            Layout.minimumHeight: 44
            Layout.preferredHeight: 44
            text: title
            wrapMode: root.compactLayout ? Text.Wrap : Text.NoWrap
            maximumLineCount: root.compactLayout ? 2 : 1
            elide: Text.ElideRight
            color: deadlineUrgent ? Theme.onAccent : Theme.colors.text
            font.strikeout: completed
            verticalAlignment: Text.AlignVCenter
        }
        Text {
            Layout.row: root.compactLayout ? 1 : 0
            Layout.column: root.compactLayout ? 0 : 1
            Layout.fillWidth: root.compactLayout
            Layout.minimumWidth: root.compactLayout ? 48 : 92
            Layout.preferredWidth: root.compactLayout ? 80 : 92
            Layout.minimumHeight: root.compactLayout ? 36 : 44
            Layout.preferredHeight: root.compactLayout ? 36 : 44
            text: deadline.length > 0 ? deadline : "-"
            elide: Text.ElideRight
            color: deadlineUrgent ? Theme.onAccent : Theme.colors.text
            font.bold: deadlineUrgent
            verticalAlignment: Text.AlignVCenter
        }
        Text {
            Layout.row: root.compactLayout ? 1 : 0
            Layout.column: root.compactLayout ? 1 : 2
            Layout.minimumWidth: root.compactLayout ? 52 : 68
            Layout.preferredWidth: root.compactLayout ? 52 : 68
            Layout.minimumHeight: root.compactLayout ? 36 : 44
            Layout.preferredHeight: root.compactLayout ? 36 : 44
            text: ["-", "★", "★★", "★★★"][priority]
            color: deadlineUrgent ? Theme.onAccent : Theme.colors.text
            horizontalAlignment: Text.AlignHCenter
            verticalAlignment: Text.AlignVCenter
        }
        Basic.CheckBox {
            id: checkBox
            Layout.row: 0
            Layout.column: 3
            Layout.minimumWidth: 44
            Layout.preferredWidth: 44
            Layout.minimumHeight: 44
            Layout.preferredHeight: 44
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
                    color: checkBox.hovered ? Qt.darker(Theme.colors.surface, 1.05) : Theme.colors.surface
                    border.color: Theme.colors.primary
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
                    color: Theme.colors.text
                    font.pixelSize: 16
                    font.weight: Font.Bold
                    visible: checkBox.checked
                }
            }
            onClicked: {
                completionToggled(taskId, checked)
                if (checked) {
                    root.celebrationOrigin = checkBox.mapToItem(
                                root, checkBox.width / 2, checkBox.height / 2)
                    root.celebrationTrigger += 1
                    root.checkScale = 1.32
                    celebrationTimer.restart()
                }
            }
        }
        Item {
            id: actionButtons
            Layout.row: root.compactLayout ? 1 : 0
            Layout.column: root.compactLayout ? 2 : 4
            Layout.columnSpan: root.compactLayout ? 2 : 1
            Layout.minimumWidth: 120
            Layout.preferredWidth: 120
            Layout.minimumHeight: 36
            Layout.preferredHeight: 36

            Row {
                anchors.fill: parent
                spacing: 6

                Basic.Button {
                    id: editButton
                    width: 36
                    height: 36
                    Accessible.name: "編集"
                    contentItem: Image {
                        source: root.iconSourceForBackground(
                                    "../assets/icons/edit.svg",
                                    "../assets/icons/edit-white.svg",
                                    editButton.hovered, editButton.down)
                        width: 18
                        height: 18
                        sourceSize: Qt.size(36, 36)
                        fillMode: Image.PreserveAspectFit
                        anchors.centerIn: parent
                    }
                    background: Rectangle {
                        radius: 8
                        color: editButton.down ? Qt.darker(Theme.colors.surface, 1.2)
                               : editButton.hovered ? Qt.darker(Theme.colors.surface, 1.05) : "transparent"
                    }
                    onClicked: editClicked()
                }

                Basic.Button {
                    id: focusModeButton
                    width: 36
                    height: 36
                    Accessible.name: "とにかくやれ！モード"
                    contentItem: Image {
                        source: root.iconSourceForBackground(
                                    "../assets/icons/kokeko.svg",
                                    "../assets/icons/kokeko-white.svg",
                                    focusModeButton.hovered, focusModeButton.down)
                        width: 18
                        height: 18
                        sourceSize: Qt.size(36, 36)
                        fillMode: Image.PreserveAspectFit
                        anchors.centerIn: parent
                    }
                    background: Rectangle {
                        radius: 8
                        color: focusModeButton.down ? Qt.darker(Theme.colors.surface, 1.2)
                               : focusModeButton.hovered
                                 ? Qt.darker(Theme.colors.surface, 1.05) : "transparent"
                    }
                    onClicked: focusModeRequested(root.title)
                }

                Basic.Button {
                    id: deleteButton
                    width: 36
                    height: 36
                    Accessible.name: "削除"
                    contentItem: Image {
                        source: root.iconSourceForBackground(
                                    "../assets/icons/delete.svg",
                                    "../assets/icons/delete-white.svg",
                                    deleteButton.hovered, deleteButton.down)
                        width: 18
                        height: 18
                        sourceSize: Qt.size(36, 36)
                        fillMode: Image.PreserveAspectFit
                        anchors.centerIn: parent
                    }
                    background: Rectangle {
                        radius: 8
                        color: deleteButton.down ? Qt.darker(Theme.colors.surface, 1.2)
                               : deleteButton.hovered
                                 ? Qt.darker(Theme.colors.surface, 1.05) : "transparent"
                    }
                    onClicked: deleteClicked()
                }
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
                property real distance: 24 + (index % 3) * 8

                width: index % 3 === 0 ? 7 : 5
                height: index % 3 === 0 ? 7 : 9
                radius: index % 3 === 0 ? 4 : 1
                color: ["#f97316", "#eab308", "#06b6d4", "#ec4899", "#84cc16"][index % 5]
                x: root.celebrationOrigin.x - width / 2
                y: root.celebrationOrigin.y - height / 2
                opacity: 0

                Connections {
                    target: root
                    function onCelebrationTriggerChanged() {
                        if (root.celebrationTrigger === 0) return
                        confetti.x = root.celebrationOrigin.x - confetti.width / 2
                        confetti.y = root.celebrationOrigin.y - confetti.height / 2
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
                        to: root.celebrationOrigin.x + Math.cos(confetti.angle) * confetti.distance - confetti.width / 2
                        duration: 520
                        easing.type: Easing.OutCubic
                    }
                    NumberAnimation {
                        target: confetti
                        property: "y"
                        to: root.celebrationOrigin.y + Math.sin(confetti.angle) * confetti.distance - confetti.height / 2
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
