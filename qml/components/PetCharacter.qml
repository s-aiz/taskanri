import QtQuick
import taskanri

Item {
    id: root

    property string petState: "sleep"
    property string drowsyDestination: "walk"
    property double stateDeadline: 0

    function startStateTimer() {
        stateDeadline = Date.now() + stateDuration
        stateTimer.interval = stateDuration
        stateTimer.restart()
    }

    readonly property int stateDuration: 5000

    function handlePetClick() {
        idleTimer.restart()
        if (petState === "sleep") {
            beginDrowsy("walk")
        } else if (petState === "walk") {
            petState = "watch"
            startStateTimer()
        }
    }

    function beginDrowsy(destination) {
        drowsyDestination = destination
        petState = "drowsy"
        startStateTimer()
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
        interval: root.stateDuration
        repeat: false
        onTriggered: {
            const remainingTime = root.stateDeadline - Date.now()
            if (remainingTime > 0) {
                interval = remainingTime
                restart()
                return
            }

            if (root.petState === "drowsy") {
                root.petState = root.drowsyDestination
            } else if (root.petState === "watch") {
                root.petState = "walk"
            }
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
