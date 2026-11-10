import QtQuick
import taskanri

Item {
    id: root

    property string text: ""

    width: 380
    height: speechText.implicitHeight + 28

    Rectangle {
        id: bubble
        anchors.fill: parent
        anchors.bottomMargin: 8
        radius: 12
        color: Theme.colors.surface
        border.color: Theme.colors.secondary
        border.width: 1

        Text {
            id: speechText
            anchors.fill: parent
            anchors.margins: 10
            text: root.text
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
        anchors.horizontalCenter: bubble.horizontalCenter
        y: bubble.y + bubble.height - 7
        rotation: 45
        color: Theme.colors.surface
        border.color: Theme.colors.secondary
        border.width: 1
        z: -1
    }
}
