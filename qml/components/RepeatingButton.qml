import QtQuick
import taskanri

BaseButton {
    id: root

    signal repeatTriggered

    property int initialDelay: 500
    property int repeatInterval: 120

    onPressed: {
        repeatTriggered()
        initialDelayTimer.restart()
    }

    onReleased: stopRepeatTimers()
    onCanceled: stopRepeatTimers()
    onVisibleChanged: {
        if (!visible)
            stopRepeatTimers()
    }

    function stopRepeatTimers() {
        initialDelayTimer.stop()
        repeatTimer.stop()
    }

    Timer {
        id: initialDelayTimer
        interval: root.initialDelay
        repeat: false
        onTriggered: repeatTimer.start()
    }

    Timer {
        id: repeatTimer
        interval: root.repeatInterval
        repeat: true
        onTriggered: root.repeatTriggered()
    }
}
