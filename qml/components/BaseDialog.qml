import QtQuick
import QtQuick.Controls
import QtQuick.Controls.Basic as Basic
import taskanri

Basic.Dialog {
    id: root
    title: ""
    modal: true
    parent: Overlay.overlay
    x: (parent.width - width) / 2
    y: (parent.height - height) / 2
    width: 380
    padding: 20

    header: Basic.Label {
        text: root.title
        leftPadding: 20
        rightPadding: 20
        topPadding: 18
        bottomPadding: 8
        color: Theme.colors.text
        font.pixelSize: 20
        font.weight: Font.DemiBold
    }

    background: Rectangle {
        color: Theme.colors.surface
        radius: 10
        border.color: Theme.colors.secondary
        border.width: 1
    }
}
