import QtQuick
import taskanri

Item {
    id: root

    property url imageSource: ""
    property bool bouncing: false

    width: 180
    height: 180

    Image {
        id: characterImage
        property real bounceOffset: 0
        anchors.fill: parent
        source: root.imageSource
        sourceSize: Qt.size(360, 360)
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
