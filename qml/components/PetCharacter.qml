import QtQuick
import taskanri

Item {
    id: root

    property string petState: "sleep"
    property string drowsyDestination: "walk"

    function handlePetClick() {
        idleTimer.restart()
        if (petState === "sleep") {
            beginDrowsy("walk")
        } else if (petState === "walk") {
            petState = "watch"
            stateTimer.restart()
        }
    }

    function beginDrowsy(destination) {
        drowsyDestination = destination
        petState = "drowsy"
        stateTimer.restart()
    }

    height: 48
    PetSprite {
        id: petSprite
        anchors.fill: parent
        petState: root.petState
        onPetClicked: root.handlePetClick()
    }

    Timer {
        id: stateTimer
        interval: 5000
        repeat: false
        onTriggered: {
            if (root.petState === "drowsy")
                root.petState = root.drowsyDestination
            else if (root.petState === "watch")
                root.petState = "walk"
        }
    }

    Timer {
        id: idleTimer
        interval: 300000
        repeat: false
        onTriggered: {
            if (root.petState === "walk")
                root.beginDrowsy("sleep")
        }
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
