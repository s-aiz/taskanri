import QtQuick
import taskanri

Item {
    id: root

    property string petState: "sleep"
    property string drowsyDestination: "walk"
    property double stateDeadline: 0

    function startStateTimer(duration) {
        stateDeadline = Date.now() + duration
        stateTimer.interval = duration
        stateTimer.restart()
    }

    readonly property int transitionDuration: 5000
    readonly property int foodDuration: 7000

    function handlePetClick() {
        idleTimer.restart()
        if (petState === "sleep") {
            beginDrowsy("walk")
        } else if (petState === "walk") {
            petState = "watch"
            startStateTimer(transitionDuration)
        }
    }

    function beginDrowsy(destination) {
        drowsyDestination = destination
        petState = "drowsy"
        startStateTimer(transitionDuration)
    }

    function handleTaskCompleted() {
        idleTimer.restart()
        if (petState === "walk" || petState === "watch") {
            petState = "food"
            startStateTimer(foodDuration)
        }
    }

    height: 96
    PetSprite {
        id: petSprite
        anchors.fill: parent
        petState: root.petState
        onPetClicked: root.handlePetClick()
    }

    Timer {
        id: stateTimer
        interval: root.transitionDuration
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
            } else if (root.petState === "food") {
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

    PetStatusText {
        id: statusText
        x: Math.max(0, petSprite.characterLeft - width)
        y: petSprite.characterTop
        text: root.petState === "sleep" ? "Zzz..." : "♪"
        visible: root.petState === "sleep" || root.petState === "food"
        animated: root.petState === "sleep"
    }
}
