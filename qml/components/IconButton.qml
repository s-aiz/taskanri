import QtQuick
import QtQuick.Controls
import QtQuick.Controls.Basic as Basic

Basic.Button {
    id: btn
    property string iconSource: ""
    width: 48
    height: 48
    Accessible.name: ""
    ToolTip.visible: hovered
    ToolTip.delay: 1000
    ToolTip.text: ""
    ToolTip.timeout: 3000
    contentItem: Item {
        Image {
            anchors.centerIn: parent
            width: 24
            height: 24
            sourceSize: Qt.size(48, 48)
            source: iconSource
            fillMode: Image.PreserveAspectFit
        }
    }
    background: Rectangle {
        radius: 8
        color: btn.down ? Qt.darker(Theme.colors.primary, 1.12)
              : btn.hovered ? Qt.lighter(Theme.colors.primary, 1.12)
                                    : Theme.colors.primary
    }
}
