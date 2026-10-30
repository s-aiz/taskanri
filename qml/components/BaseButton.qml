import QtQuick
import QtQuick.Controls.Basic as Basic

Basic.Button {
    id: btn
    width: 100
    height: 42
    text: ""
    property string textColor: Theme.colors.text
    property string bgColor: Theme.white
    property string borderColor: Theme.colors.secondary
    property int borderWidth: 1
    contentItem: Text {
        text: btn.text
        font: btn.font
        color: btn.textColor
        horizontalAlignment: Text.AlignHCenter
        verticalAlignment: Text.AlignVCenter
    }
    background: Rectangle {
        radius: 6
        color: btn.down ? Qt.darker(btn.bgColor, 1.2)
            : btn.hovered ? Qt.darker(btn.bgColor, 1.05)
                                 : btn.bgColor
        border.color: btn.borderColor
        border.width: btn.borderWidth
    }
}
