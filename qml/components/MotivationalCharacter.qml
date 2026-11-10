import QtQuick
import taskanri

Item {
    id: root

    property url imageSource: ""
    property string speech: ""
    property bool bouncing: false

    width: 220
    height: Math.max(240, characterImage.y + characterImage.height + 8)

    Rectangle {
        id: speechBubble
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.top: parent.top
        width: Math.min(parent.width, speechLabel.implicitWidth + 32)
        height: speechLabel.implicitHeight + 20
        radius: 12
        color: Theme.colors.surface
        border.color: Theme.colors.secondary
        border.width: 1

        Text {
            id: speechLabel
            anchors.fill: parent
            anchors.margins: 10
            text: root.speech
            color: Theme.colors.text
            font.pixelSize: 17
            font.bold: true
            horizontalAlignment: Text.AlignHCenter
            verticalAlignment: Text.AlignVCenter
            wrapMode: Text.Wrap
        }
    }

    Rectangle {
        width: 14
        height: 14
        anchors.horizontalCenter: speechBubble.horizontalCenter
        y: speechBubble.y + speechBubble.height - 7
        rotation: 45
        color: Theme.colors.surface
        border.color: Theme.colors.secondary
        border.width: 1
        z: -1
    }

    Image {
        id: characterImage
        property real bounceOffset: 0
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.top: speechBubble.bottom
        anchors.topMargin: 12
        width: 160
        height: 160
        source: root.imageSource
        sourceSize: Qt.size(320, 320)
        fillMode: Image.PreserveAspectFit
        transform: Translate {
            y: characterImage.bounceOffset
        }

        SequentialAnimation {
            running: root.bouncing
            loops: Animation.Infinite

            NumberAnimation {
                target: characterImage
                property: "bounceOffset"
                to: -20
                duration: 180
                easing.type: Easing.OutQuad
            }
            NumberAnimation {
                target: characterImage
                property: "bounceOffset"
                to: 0
                duration: 220
                easing.type: Easing.InQuad
            }
            PauseAnimation { duration: 120 }
        }

        Connections {
            target: root
            function onBouncingChanged() {
                if (!root.bouncing)
                    characterImage.bounceOffset = 0
            }
        }
    }
}
