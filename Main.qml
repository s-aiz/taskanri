import QtQuick
import QtQuick.Controls
import QtQuick.Controls.Basic as Basic
import taskanri

ApplicationWindow {
    id: appWindow

    font.family: mPlus1pFont.status === FontLoader.Ready ? mPlus1pFont.name : "sans-serif"
    visible: true
    width: 600
    height: 480
    title: "タスク管理"
    property bool compactLayout: width < 560
    property int pendingDeleteTaskId: -1
    color: Theme.colors.background

    FontLoader {
        id: mPlus1pFont
        source: "qrc:/qt/qml/taskanri/qml/assets/fonts/MPLUS1p-Regular.ttf"
        onStatusChanged: {
            if (status === FontLoader.Error)
                console.error("Failed to load the bundled M PLUS 1p font")
        }
    }

    Column {
        anchors.fill: parent
        anchors.margins: 12
        spacing: 8

        Row {
            id: topActions
            width: parent.width
            height: 96
            spacing: 8

            IconButton {
                id: addButton
                anchors.verticalCenter: parent.verticalCenter
                Accessible.name: "タスク追加"
                ToolTip.text: "タスク追加"
                iconSource: "qrc:/qt/qml/taskanri/qml/assets/icons/add.svg"
                onClicked: submitdlg.openCreate()
            }

            IconButton {
                id: settingsButton
                anchors.verticalCenter: parent.verticalCenter
                Accessible.name: "設定"
                ToolTip.text: "設定"
                iconSource: "qrc:/qt/qml/taskanri/qml/assets/icons/gear.svg"
                onClicked: settingsDialog.open()
            }



            Item {
                id: petArea
                width: Math.max(0, parent.width - addButton.width - settingsButton.width
                                - topActions.spacing * 3)
                height: parent.height

                PetCharacter {
                    id: pet
                    anchors.fill: parent
                    visible: Theme.settings.petEnabled
                    onVisibleChanged: {
                        if (visible)
                            resetPet()
                    }
                }
            }
        }

        Text {
            id: errorLabel
            width: parent.width
            text: taskVM.errorMessage
            color: Theme.colors.text
            wrapMode: Text.Wrap
            visible: text.length > 0
        }

        Item {
            id: sortControls
            property bool ascending: true
            width: parent.width
            height: controlsFlow.implicitHeight + 12

            Rectangle {
                anchors.fill: parent
                radius: 8
                color: Theme.colors.surface
                border.color: Theme.colors.secondary
                border.width: 1
            }

            Flow {
                id: controlsFlow
                anchors.left: parent.left
                anchors.leftMargin: 10
                anchors.right: parent.right
                anchors.rightMargin: 10
                anchors.verticalCenter: parent.verticalCenter
                spacing: 8

                Row {
                    id: sortGroup
                    spacing: 8

                    Item {
                        width: 24
                        height: sortBox.height
                        Accessible.name: "並び順"

                        Image {
                            anchors.centerIn: parent
                            width: 18
                            height: 18
                            sourceSize: Qt.size(36, 36)
                            source: "qrc:/qt/qml/taskanri/qml/assets/icons/sort.svg"
                            fillMode: Image.PreserveAspectFit
                        }
                    }

                    Basic.ComboBox {
                        id: sortBox
                        width: appWindow.compactLayout
                               ? Math.max(96, Math.min(160, controlsFlow.width - 80)) : 160
                        height: 40
                        model: taskVM.sortOptions
                        textRole: "label"
                        valueRole: "value"
                        currentIndex: 0
                        hoverEnabled: true
                        background: Rectangle {
                            radius: 6
                            color: sortBox.hovered ? Qt.darker(Theme.colors.surface, 1.05) : Theme.colors.surface
                            border.color: Theme.colors.secondary
                            border.width: 1
                        }
                        contentItem: Text {
                            leftPadding: 10
                            rightPadding: sortBox.indicator.width + sortBox.spacing
                            text: sortBox.displayText
                            color: Theme.colors.text
                            verticalAlignment: Text.AlignVCenter
                        }
                        delegate: Basic.ItemDelegate {
                            id: sortOption
                            width: sortBox.width
                            highlighted: sortBox.highlightedIndex === index
                            contentItem: Text {
                                text: modelData.label
                                color: Theme.colors.text
                                elide: Text.ElideRight
                                verticalAlignment: Text.AlignVCenter
                            }
                            background: Rectangle {
                                color: sortOption.highlighted || sortOption.hovered
                                       ? Qt.darker(Theme.colors.surface, 1.05) : Theme.colors.surface
                            }
                        }
                        onActivated: taskVM.sortTasks(currentValue, sortControls.ascending)
                    }

                    Basic.Button {
                        id: sortDirectionButton
                        width: 40
                        height: 40
                        Accessible.name: sortControls.ascending ? "昇順" : "降順"
                        Accessible.description: "ソート方向を切り替え"
                        contentItem: Item {
                            Image {
                                anchors.centerIn: parent
                                width: 18
                                height: 18
                                sourceSize: Qt.size(36, 36)
                                source: "qrc:/qt/qml/taskanri/qml/assets/icons/arrows.svg"
                                fillMode: Image.PreserveAspectFit
                            }
                        }
                        background: Rectangle {
                            radius: 8
                            color: sortDirectionButton.down ? Qt.darker(Theme.colors.surface, 1.2)
                                   : sortDirectionButton.hovered
                                     ? Qt.darker(Theme.colors.surface, 1.05) : "transparent"
                        }
                        onClicked: {
                            sortControls.ascending = !sortControls.ascending
                            taskVM.sortTasks(sortBox.currentValue, sortControls.ascending)
                        }
                    }
                }

                Row {
                    id: filterGroup
                    spacing: 8

                    Item {
                        width: 24
                        height: filterBox.height
                        Accessible.name: "表示フィルター"

                        Image {
                            anchors.centerIn: parent
                            width: 18
                            height: 18
                            sourceSize: Qt.size(36, 36)
                            source: "qrc:/qt/qml/taskanri/qml/assets/icons/filter.svg"
                            fillMode: Image.PreserveAspectFit
                        }
                    }

                    Basic.ComboBox {
                        id: filterBox
                        width: appWindow.compactLayout
                               ? Math.max(120, controlsFlow.width - 32) : 136
                        height: 40
                        model: taskVM.filterOptions
                        textRole: "label"
                        valueRole: "value"
                        hoverEnabled: true
                        background: Rectangle {
                            radius: 6
                            color: filterBox.hovered ? Qt.darker(Theme.colors.surface, 1.05) : Theme.colors.surface
                            border.color: Theme.colors.secondary
                            border.width: 1
                        }
                        contentItem: Text {
                            leftPadding: 10
                            rightPadding: filterBox.indicator.width + filterBox.spacing
                            text: filterBox.displayText
                            color: Theme.colors.text
                            verticalAlignment: Text.AlignVCenter
                        }
                        delegate: Basic.ItemDelegate {
                            id: filterOption
                            width: filterBox.width
                            highlighted: filterBox.highlightedIndex === index
                            contentItem: Text {
                                text: modelData.label
                                color: Theme.colors.text
                                elide: Text.ElideRight
                                verticalAlignment: Text.AlignVCenter
                            }
                            background: Rectangle {
                                color: filterOption.highlighted || filterOption.hovered
                                       ? Qt.darker(Theme.colors.surface, 1.05) : Theme.colors.surface
                            }
                        }
                        onActivated: taskVM.setFilterMode(currentValue)
                    }
                }
            }
        }

        Rectangle {
            id: tableHeader
            width: parent.width
            height: appWindow.compactLayout ? 0 : 38
            visible: !appWindow.compactLayout
            color: Theme.colors.secondary

            Row {
                anchors.fill: parent
                anchors.leftMargin: 8
                anchors.rightMargin: 8
                spacing: 6

                Text {
                    width: parent.width - 348
                    height: parent.height
                    text: "タスク"
                    font.bold: true
                    color: Theme.onSecondary
                    horizontalAlignment: Text.AlignHCenter
                    verticalAlignment: Text.AlignVCenter
                }
                Text {
                    width: 92
                    height: parent.height
                    text: "期限"
                    font.bold: true
                    color: Theme.onSecondary
                    horizontalAlignment: Text.AlignHCenter
                    verticalAlignment: Text.AlignVCenter
                }
                Text {
                    width: 68
                    height: parent.height
                    text: "優先度"
                    font.bold: true
                    color: Theme.onSecondary
                    horizontalAlignment: Text.AlignHCenter
                    verticalAlignment: Text.AlignVCenter
                }
                Text {
                    width: 44
                    height: parent.height
                    text: "完了"
                    font.bold: true
                    color: Theme.onSecondary
                    horizontalAlignment: Text.AlignHCenter
                    verticalAlignment: Text.AlignVCenter
                }
                Text {
                    width: 120
                    height: parent.height
                    text: "操作"
                    font.bold: true
                    color: Theme.onSecondary
                    horizontalAlignment: Text.AlignHCenter
                    verticalAlignment: Text.AlignVCenter
                }
            }
        }

        ListView {
            width: parent.width
            height: parent.height - topActions.height - errorLabel.height - sortControls.height - tableHeader.height - 32
            clip: true
            spacing: 1
            model: taskVM.model

            ScrollBar.vertical: Basic.ScrollBar {
                id: taskScrollBar
                width: 8
                policy: ScrollBar.AsNeeded
                hoverEnabled: true

                background: Item {}

                contentItem: Rectangle {
                    radius: width / 2
                    color: Theme.colors.primary
                    opacity: taskScrollBar.hovered ? 0.78 : 0.38
                    visible: taskScrollBar.size < 1.0

                    Behavior on opacity {
                        NumberAnimation { duration: 160 }
                    }
                }
            }

            delegate: TaskItem {
                width: ListView.view.width

                title: model.title
                taskId: model.id
                deadline: model.deadline
                priority: model.priority
                completed: model.completed
                rowIndex: index

                onDeleteClicked: {
                    appWindow.pendingDeleteTaskId = taskId
                    deleteconfirmdlg.open()
                }
                onCompletionToggled: (id, isCompleted) => {
                    taskVM.setTaskCompleted(id, isCompleted)
                    if (isCompleted)
                        pet.handleTaskCompleted()
                }

                onEditClicked: {
                    taskVM.startEdit(taskId)
                    submitdlg.openEdit(taskVM.editingTitle(), taskVM.editingDeadline(), taskVM.editingPriority())
                }
                onFocusModeRequested: (taskTitle) => focusModeDialog.openForTask(taskTitle)
                compactLayout: appWindow.compactLayout
            }
        }
    }

    SubmitDialog {
        id: submitdlg

        onSubmit: (taskTitle, taskDeadline, taskPriority) => {
            const saved = editing
                    ? taskVM.applyEdit(taskTitle, taskDeadline, taskPriority)
                    : taskVM.addTask(taskTitle, taskDeadline, taskPriority)
            if (saved) {
                submitdlg.errorMessage = ""
                submitdlg.close()
            } else {
                submitdlg.errorMessage = taskVM.errorMessage || "タスクを保存できませんでした。"
            }
        }
    }

    DeleteConfirmDialog {
        id: deleteconfirmdlg
    }

    FocusModeDialog {
        id: focusModeDialog
    }

    SettingsDialog {
        id: settingsDialog

        onImportRequested: importConfirmDialog.open()
        onExportRequested: exportConfirmDialog.open()
        onThemeSelectionRequested: themeSelectionDialog.open()
    }

    ThemeSelectionDialog {
        id: themeSelectionDialog
    }

    ConfirmDialog {
        id: importConfirmDialog
        title: "タスクのインポート"
        messageText: "タスクをインポートしますか？"
        onConfirmed: {
            Qt.callLater(function() {
                taskVM.importTasks()
            })
        }
    }

    ConfirmDialog {
        id: exportConfirmDialog
        title: "タスクのエクスポート"
        messageText: "タスクをエクスポートしますか？"
        onConfirmed: {
            Qt.callLater(function() {
                if (taskVM.exportTasks()) {
                    messageDialog.title = exportConfirmDialog.title
                    messageDialog.messageText = "オーケー、やっとくわ。一応ファイル確認しとき"
                    messageDialog.open()
                }
            })
        }
    }

    Connections {
        target: taskVM
        function onImportFinished(success) {
            if (!success)
                return

            messageDialog.title = importConfirmDialog.title
            messageDialog.messageText = "タスクを取り込みました"
            messageDialog.open()
        }
    }

    MessageDialog {
        id: messageDialog
    }
}
