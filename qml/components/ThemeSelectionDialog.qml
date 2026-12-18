import QtQuick
import QtQuick.Controls
import QtQuick.Controls.Basic as Basic
import taskanri

BaseDialog {
    id: root

    title: "テーマ選択"
    width: Math.min(420, parent.width - 24)

    contentItem: Column {
        width: parent.width
        spacing: 12

        GridView {
            id: themeGrid
            property real itemGap: 8
            property real minimumCellWidth: 76
            property int columnCount: Math.max(1, Math.floor(
                (width + itemGap) / (minimumCellWidth + itemGap)))

            width: parent.width
            height: Math.min(contentHeight, 300)
            cellWidth: (width - (columnCount - 1) * itemGap) / columnCount
            cellHeight: 82
            contentHeight: Math.ceil(count / columnCount) * cellHeight
            clip: true
            model: Theme.themeOrder
            boundsBehavior: Flickable.OvershootBounds

            delegate: Item {
                required property string modelData
                width: themeGrid.cellWidth
                height: themeGrid.cellHeight

                Column {
                    anchors.centerIn: parent
                    spacing: 3

                    IconButton {
                        id: themeButton
                        anchors.horizontalCenter: parent.horizontalCenter
                        iconSource: "qrc:/qt/qml/taskanri/qml/assets/icons/palette.svg"
                        Accessible.name: modelData
                        Accessible.description: Theme.currentName === modelData
                                              ? "現在選択中のテーマ" : "テーマを選択"
                        ToolTip.visible: false
                        background: Rectangle {
                            radius: 8
                            color: themeButton.down ? Qt.darker(themeButton.themePalette.primary, 1.12)
                                  : themeButton.hovered ? Qt.lighter(themeButton.themePalette.primary, 1.12)
                                                        : themeButton.themePalette.primary
                            border.width: Theme.currentName === modelData ? 2 : 0
                            border.color: themeButton.themePalette.secondary
                        }
                        onClicked: {
                            Theme.settings.themeName = modelData
                            root.close()
                        }

                        readonly property var themePalette: Theme.palettes[modelData]
                    }

                    Text {
                        width: themeGrid.cellWidth
                        text: modelData
                        color: Qt.rgba(
                            Theme.onBackground.r,
                            Theme.onBackground.g,
                            Theme.onBackground.b,
                            0.5)
                        font.pixelSize: 11
                        font.weight: Font.Medium
                        font.letterSpacing: 2.5
                        horizontalAlignment: Text.AlignHCenter
                        font.underline: Theme.currentName === modelData ? true : false
                        elide: Text.ElideRight
                    }
                }
            }
        }

        Row {
            width: parent.width
            layoutDirection: Qt.RightToLeft

            BaseButton {
                text: "閉じる"
                onClicked: root.close()
            }
        }
    }
}
