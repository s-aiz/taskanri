import QtQuick
import QtQuick.Controls
import taskanri

BaseDialog {
    id: root

    title: "設定"
    width: Math.min(420, parent.width - 24)

    signal importRequested
    signal exportRequested
    signal themeSelectionRequested

    contentItem: Column {
        id: dialogContent
        width: parent.width
        spacing: 16

        Flickable {
            id: settingsViewport
            width: parent.width
            height: Math.min(settingsItems.implicitHeight, 300)
            contentWidth: width
            contentHeight: settingsItems.implicitHeight
            clip: true
            boundsBehavior: Flickable.StopAtBounds

            Column {
                id: settingsItems
                width: settingsViewport.width
                spacing: 18

                Column {
                    width: parent.width
                    spacing: 8

                    Text {
                        text: "データ"
                        color: Theme.colors.text
                    }

                    Row {
                        width: parent.width
                        spacing: 8

                        IconButton {
                            anchors.verticalCenter: parent.verticalCenter
                            Accessible.name: "タスクのインポート"
                            ToolTip.text: "タスクのインポート"
                            iconSource: "qrc:/qt/qml/taskanri/qml/assets/icons/import.svg"
                            onClicked: root.importRequested()
                        }

                        IconButton {
                            anchors.verticalCenter: parent.verticalCenter
                            Accessible.name: "タスクのエクスポート"
                            ToolTip.text: "タスクのエクスポート"
                            iconSource: "qrc:/qt/qml/taskanri/qml/assets/icons/export.svg"
                            onClicked: root.exportRequested()
                        }
                    }
                }

                Column {
                    width: parent.width
                    spacing: 8

                    Text {
                        text: "表示"
                        color: Theme.colors.text
                    }

                    Row {
                        width: parent.width
                        spacing: 8
                        IconButton {
                            anchors.verticalCenter: parent.verticalCenter
                            Accessible.name: "ペット表示切替"
                            ToolTip.text: "ペット表示切替"
                            iconSource: "qrc:/qt/qml/taskanri/qml/assets/icons/bird.svg"
                            onClicked: Theme.settings.petEnabled = !Theme.settings.petEnabled
                        }
                        IconButton {
                            anchors.verticalCenter: parent.verticalCenter
                            Accessible.name: "テーマ変更"
                            ToolTip.text: "テーマ変更"
                            iconSource: "qrc:/qt/qml/taskanri/qml/assets/icons/palette.svg"
                            onClicked: root.themeSelectionRequested()
                        }
                        Text {
                            id: themeName
                            width: 48
                            height: parent.height
                            text: Theme.currentName
                            color: Qt.rgba(
                                Theme.onBackground.r,
                                Theme.onBackground.g,
                                Theme.onBackground.b,
                                0.5)
                            font.pixelSize: 11
                            font.weight: Font.Medium
                            font.letterSpacing: 2.5
                            verticalAlignment: Text.AlignVCenter
                        }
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
