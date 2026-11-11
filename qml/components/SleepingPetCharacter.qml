import QtQuick
import taskanri

Item {
    id: root

    width: sleepText.implicitWidth + sleepingCharacter.width
    height: 48

    Text {
        id: sleepText
        text: "Zzz..."
        color: Theme.colors.text
        verticalAlignment: Text.AlignTop
        horizontalAlignment: Text.AlignRight

        SequentialAnimation on opacity {
            loops: Animation.Infinite

            NumberAnimation {
                to: 0
                duration: 2300
                easing.type: Easing.InOutQuad
            }
            NumberAnimation {
                to: 1
                duration: 2300
                easing.type: Easing.InOutQuad
            }
        }
    }

    Image {
        id: sleepingCharacter
        property real verticalScale: 1

        width: 160
        height: parent.height
        anchors.right: parent.right
        anchors.bottom: parent.bottom
        fillMode: Image.PreserveAspectFit
        source: "qrc:/qt/qml/taskanri/qml/assets/icons/sleepflat.svg"

        transform: Scale {
            origin.x: sleepingCharacter.width / 2
            origin.y: sleepingCharacter.height
            yScale: sleepingCharacter.verticalScale
        }

        SequentialAnimation on verticalScale {
            loops: Animation.Infinite

            NumberAnimation {
                to: 1.03
                duration: 2300
                easing.type: Easing.InQuad
            }
            NumberAnimation {
                to: 1.0
                duration: 2300
                easing.type: Easing.OutBounce
            }
        }
    }
}
