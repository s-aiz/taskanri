import QtQuick

Item {
    id: root

    signal petClicked()
    signal jumpAnimationFinished()

    property string petState: "sleep"
    property real characterX: Math.max(0, width - characterImage.width)
    property real jumpOffset: 0
    property bool facingRight: false
    property int frameIndex: 0
    property real verticalScale: 1
    readonly property real maximumX: Math.max(0, width - characterImage.width)
    readonly property real characterLeft: characterImage.x
    readonly property real characterTop: characterImage.y

    function sourceForState() {
        switch (petState) {
        case "drowsy":
            return frameIndex === 0
                    ? "qrc:/qt/qml/taskanri/qml/assets/icons/sleepflat.png"
                    : "qrc:/qt/qml/taskanri/qml/assets/icons/awakeflat.png"
        case "walk":
            return frameIndex === 0
                    ? "qrc:/qt/qml/taskanri/qml/assets/icons/stand.png"
                    : "qrc:/qt/qml/taskanri/qml/assets/icons/step.png"
        case "watch":
            return frameIndex === 0
                    ? "qrc:/qt/qml/taskanri/qml/assets/icons/watch.png"
                    : "qrc:/qt/qml/taskanri/qml/assets/icons/stand.png"
        case "food":
            return frameIndex === 0
                    ? "qrc:/qt/qml/taskanri/qml/assets/icons/food1.png"
                    : "qrc:/qt/qml/taskanri/qml/assets/icons/food2.png"
        case "prejump":
            return "qrc:/qt/qml/taskanri/qml/assets/icons/prejump.png"
        case "jump":
            return "qrc:/qt/qml/taskanri/qml/assets/icons/jump.png"
        default:
            return "qrc:/qt/qml/taskanri/qml/assets/icons/sleepflat.png"
        }
    }

    onPetStateChanged: {
        frameIndex = 0
        if (petState === "walk") {
            facingRight = false
            walkCycle.restart()
        }
    }

    onMaximumXChanged: {
        if (characterX > maximumX)
            characterX = maximumX
    }

    Image {
        id: characterImage
        x: root.characterX
        y: root.jumpOffset
        width: parent.height * 2.3
        height: parent.height
        fillMode: Image.PreserveAspectFit
        source: root.sourceForState()
        transform: Scale {
            origin.x: characterImage.width / 2
            origin.y: characterImage.height
            xScale: root.facingRight ? -1 : 1
            yScale: root.petState === "sleep" ? root.verticalScale : 1
        }

        TapHandler {
            acceptedButtons: Qt.LeftButton
            onTapped: root.petClicked()
        }
    }

    SequentialAnimation {
        id: jumpAnimation
        running: root.petState === "jump"

        NumberAnimation {
            target: root
            property: "jumpOffset"
            to: -characterImage.height * 5
            duration: 1100
            easing.type: Easing.OutQuad
        }
        PauseAnimation {
            duration: 200
        }
        NumberAnimation {
            target: root
            property: "jumpOffset"
            to: 0
            duration: 1100
            easing.type: Easing.OutBounce
        }
        onFinished: root.jumpAnimationFinished()
    }

    SequentialAnimation on verticalScale {
        running: root.petState === "sleep"
        loops: Animation.Infinite

        NumberAnimation {
            to: 1.04
            duration: 2300
            easing.type: Easing.InQuad
        }
        NumberAnimation {
            to: 1.0
            duration: 2300
            easing.type: Easing.OutBounce
        }
    }

    Timer {
        interval: root.petState === "food" ? 300 : root.petState === "walk" ? 450 : 850
        repeat: true
        running: root.petState === "drowsy"
                 || root.petState === "walk"
                 || root.petState === "watch"
                 || root.petState === "food"
        onTriggered: root.frameIndex = 1 - root.frameIndex
    }

    SequentialAnimation {
        id: walkCycle
        running: root.petState === "walk"
        loops: Animation.Infinite

        NumberAnimation {
            target: root
            property: "characterX"
            to: 0
            duration: 7000
            easing.type: Easing.InOutQuad
        }
        PropertyAction {
            target: root
            property: "facingRight"
            value: true
        }
        NumberAnimation {
            target: root
            property: "characterX"
            to: root.maximumX
            duration: 7000
            easing.type: Easing.InOutQuad
        }
        PropertyAction {
            target: root
            property: "facingRight"
            value: false
        }
    }

    onWidthChanged: {
        if (petState === "walk") {
            if (characterX > maximumX)
                characterX = maximumX
            facingRight = false
            walkCycle.restart()
        }
    }
}
