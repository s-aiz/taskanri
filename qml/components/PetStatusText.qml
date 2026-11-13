import QtQuick
import taskanri

Text {
    id: root

    property bool animated: false

    color: Theme.colors.text
    horizontalAlignment: Text.AlignRight
    verticalAlignment: Text.AlignTop

    onAnimatedChanged: {
        if (!animated)
            opacity = 1
    }

    SequentialAnimation {
        running: root.animated
        loops: Animation.Infinite

        NumberAnimation {
            target: root
            property: "opacity"
            to: 0
            duration: 2300
            easing.type: Easing.InOutQuad
        }
        NumberAnimation {
            target: root
            property: "opacity"
            to: 1
            duration: 2300
            easing.type: Easing.InOutQuad
        }
    }
}
