import QtQuick
import taskanri

Item {
    id: root

    property url imageSource: ""
    property bool bouncing: false
    property bool celebrating: false

    width: 180
    height: 180

    Image {
        id: characterImage
        property real bounceOffset: 0
        property real horizontalOffset: 0
        anchors.fill: parent
        source: root.imageSource
        sourceSize: Qt.size(360, 360)
        fillMode: Image.PreserveAspectFit
        transform: Translate {
            x: characterImage.horizontalOffset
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

        SequentialAnimation {
            running: root.celebrating
            loops: Animation.Infinite

            NumberAnimation {
                target: characterImage
                property: "horizontalOffset"
                to: -28
                duration: 460
                easing.type: Easing.OutCurve
            }
            PauseAnimation { duration: 120 }
            NumberAnimation {
                target: characterImage
                property: "horizontalOffset"
                to: 0
                duration: 460
                easing.type: Easing.Linear
            }
            NumberAnimation {
                target: characterImage
                property: "horizontalOffset"
                to: 28
                duration: 460
                easing.type: Easing.OutCurve
            }
            PauseAnimation { duration: 120 }
            NumberAnimation {
                target: characterImage
                property: "horizontalOffset"
                to: 0
                duration: 460
                easing.type: Easing.Linear
            }
        }

        Connections {
            target: root
            function onBouncingChanged() {
                if (!root.bouncing)
                    characterImage.bounceOffset = 0
            }
            function onCelebratingChanged() {
                if (!root.celebrating)
                    characterImage.horizontalOffset = 0
            }
        }
    }
}
