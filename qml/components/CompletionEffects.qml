import QtQuick
import QtQuick.Particles

Item {
    id: root

    property bool active: false

    function startEffect() {
        system.stop()
        system.reset()
        system.start()
    }

    function stopAndReset() {
        system.stop()
        system.reset()
    }

    anchors.fill: parent
    clip: true

    onActiveChanged: {
        if (active)
            startEffect()
        else
            stopAndReset()
    }

    ParticleSystem {
        id: system
        anchors.fill: parent
        running: false

        Emitter {
            anchors.fill: parent
            enabled: root.active
            emitRate: 32
            lifeSpan: 2600
            lifeSpanVariation: 500
            size: 12
            sizeVariation: 5
            velocity: AngleDirection {
                angle: 90
                angleVariation: 55
                magnitude: 105
                magnitudeVariation: 45
            }
            acceleration: AngleDirection {
                angle: 90
                magnitude: 70
            }
        }

        ImageParticle {
            source: "qrc:/qt/qml/taskanri/qml/assets/effects/confetti.svg"
            color: "#F59E0B"
            colorVariation: 0.8
            entryEffect: ImageParticle.Fade
        }
    }
}
