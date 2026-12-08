import QtQuick
import taskanri

Item {
    id: root

    property string petState: "sleep"
    property string drowsyDestination: "walk"
    property double stateDeadline: 0
    property string prejumpDestination: "jump"

    function resetPet() {
        stateTimer.stop()
        idleTimer.stop()
        petState = "sleep"
        drowsyDestination = "walk"
        prejumpDestination = "jump"
        stateDeadline = 0
        petSprite.characterX = petSprite.maximumX
        petSprite.jumpOffset = 0
        petSprite.facingRight = false
        petSprite.verticalScale = 1
    }

    function startStateTimer(duration, destination) {
        stateDeadline = Date.now() + duration
        if (destination !== undefined)
            prejumpDestination = destination
        stateTimer.interval = duration
        stateTimer.restart()
    }

    readonly property int transitionDuration: 5000
    readonly property int foodDuration: 7000
    readonly property int prejumpDuration: 1000

    function handlePetClick() {
        idleTimer.restart()
        if (petState === "sleep") {
            beginDrowsy("prejump")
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

    function enterPrejump(destination) {
        prejumpDestination = destination
        petState = "prejump"
        startStateTimer(prejumpDuration, destination)
    }

    function finishJump() {
        enterPrejump("walk")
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
        onJumpAnimationFinished: root.finishJump()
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
                if (root.drowsyDestination === "prejump")
                    root.enterPrejump("jump")
                else
                    root.petState = root.drowsyDestination
            } else if (root.petState === "watch") {
                root.petState = "walk"
            } else if (root.petState === "food") {
                root.petState = "walk"
            } else if (root.petState === "prejump") {
                root.petState = root.prejumpDestination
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
