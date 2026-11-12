import QtQuick
import taskanri

Item {
    id: root

    property string petState: "sleep"

    height: 48
    PetSprite {
        id: petSprite
        anchors.fill: parent
        petState: root.petState
    }

    Text {
        id: sleepText
        x: Math.max(0, petSprite.characterLeft - width)
        y: petSprite.characterTop
        text: "Zzz..."
        color: Theme.colors.text
        visible: root.petState === "sleep"
        horizontalAlignment: Text.AlignRight
        verticalAlignment: Text.AlignTop

        SequentialAnimation on opacity {
            running: root.petState === "sleep"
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
}
