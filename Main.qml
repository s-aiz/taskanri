import QtQuick
import QtQuick.Controls
import QtQuick.Controls.Basic as Basic
import taskanri

ApplicationWindow {
    id: appWindow

    visible: true
    width: 600
    height: 480
    title: "タスク管理"
    property int pendingDeleteTaskId: -1
    color: Theme.colors.background

    Column {
        anchors.fill: parent
        anchors.margins: 12
        spacing: 8

        Row {
            id: topActions
            width: parent.width
            height: 48
            spacing: 8

            Basic.Button {
                id: addButton
                width: 48
                height: 48
                Accessible.name: "タスク追加"
                contentItem: Item {
                    Image {
                        anchors.centerIn: parent
                        width: 24
                        height: 24
                        sourceSize: Qt.size(48, 48)
                        source: "qml/assets/icons/add.svg"
                        fillMode: Image.PreserveAspectFit
                    }
                }
                background: Rectangle {
                    radius: 8
                    color: addButton.down ? Qt.darker(Theme.colors.primary, 1.12)
                          : addButton.hovered ? Qt.lighter(Theme.colors.primary, 1.12)
                                               : Theme.colors.primary
                }
                onClicked: dialog.openCreate()
            }

            Item {
                width: 156
                height: parent.height

                Row {
                    anchors.verticalCenter: parent.verticalCenter
                    spacing: 8

                    Basic.Button {
                        id: themeButton
                        width: 48
                        height: 48
                        Accessible.name: "テーマ変更"
                        contentItem: Item {
                            Image {
                                anchors.centerIn: parent
                                width: 24
                                height: 24
                                sourceSize: Qt.size(48, 48)
                                source: "qml/assets/icons/palette.svg"
                                fillMode: Image.PreserveAspectFit
                            }
                        }
                        background: Rectangle {
                            radius: 8
                            color: themeButton.down ? Qt.darker(Theme.colors.primary, 1.12)
                                  : themeButton.hovered ? Qt.lighter(Theme.colors.primary, 1.12)
                                                        : Theme.colors.primary
                        }
                        onClicked: Theme.nextTheme()
                    }

                    Text {
                        width: 48
                        height: 48
                        text: Theme.currentName
                        color: Theme.colors.text
                        font.pixelSize: 11
                        verticalAlignment: Text.AlignVCenter
                        elide: Text.ElideRight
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
            height: controlsRow.implicitHeight + 12

            Rectangle {
                anchors.fill: parent
                radius: 8
                color: Theme.colors.surface
                border.color: Theme.colors.secondary
                border.width: 1
            }

            Row {
                id: controlsRow
                anchors.left: parent.left
                anchors.leftMargin: 10
                anchors.verticalCenter: parent.verticalCenter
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
                        source: "qml/assets/icons/sort.svg"
                        fillMode: Image.PreserveAspectFit
                    }
                }

                Basic.ComboBox {
                    id: sortBox
                    width: 160
                    height: 40
                    model: taskVM.sortOptions
                    textRole: "label"
                    valueRole: "value"
                    currentIndex: 0
                    hoverEnabled: true
                    background: Rectangle {
                        radius: 6
                        color: sortBox.hovered ? Qt.lighter(Theme.colors.accent, 1.35) : Theme.colors.surface
                        border.color: sortBox.activeFocus ? Theme.colors.primary : Theme.colors.secondary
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
                                   ? Qt.lighter(Theme.colors.accent, 1.25) : Theme.colors.surface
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
                            source: "qml/assets/icons/arrows.svg"
                            fillMode: Image.PreserveAspectFit
                        }
                    }
                    background: Rectangle {
                        radius: 8
                        color: sortDirectionButton.down ? Qt.lighter(Theme.colors.secondary, 1.4)
                            : sortDirectionButton.hovered || sortDirectionButton.activeFocus
                              ? Qt.lighter(Theme.colors.accent, 1.25) : "transparent"
                    }
                    onClicked: {
                        sortControls.ascending = !sortControls.ascending
                        taskVM.sortTasks(sortBox.currentValue, sortControls.ascending)
                    }
                }

                Item {
                    width: 24
                    height: filterBox.height
                    Accessible.name: "表示フィルター"

                    Image {
                        anchors.centerIn: parent
                        width: 18
                        height: 18
                        sourceSize: Qt.size(36, 36)
                        source: "qml/assets/icons/filter.svg"
                        fillMode: Image.PreserveAspectFit
                    }
                }

                Basic.ComboBox {
                    id: filterBox
                    width: 136
                    height: 40
                    model: taskVM.filterOptions
                    textRole: "label"
                    valueRole: "value"
                    hoverEnabled: true
                    background: Rectangle {
                        radius: 6
                        color: filterBox.hovered ? Qt.lighter(Theme.colors.accent, 1.35) : Theme.colors.surface
                        border.color: filterBox.activeFocus ? Theme.colors.primary : Theme.colors.secondary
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
                                   ? Qt.lighter(Theme.colors.accent, 1.25) : Theme.colors.surface
                        }
                    }
                    onActivated: taskVM.setFilterMode(currentValue)
                }

            }
        }

        Rectangle {
            id: tableHeader
            width: parent.width
            height: 38
            color: Theme.colors.secondary

            Row {
                anchors.fill: parent
                anchors.leftMargin: 8
                anchors.rightMargin: 8
                spacing: 6

                Text {
                    width: 36
                    height: parent.height
                    text: "ID"
                    font.bold: true
                    color: Theme.onSecondary
                    horizontalAlignment: Text.AlignHCenter
                    verticalAlignment: Text.AlignVCenter
                }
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
                    width: 78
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
                    deleteConfirmDialog.open()
                }
                onCompletionToggled: (id, isCompleted) => taskVM.setTaskCompleted(id, isCompleted)

                onEditClicked: {
                    taskVM.startEdit(taskId)
                    dialog.openEdit(taskVM.editingTitle(), taskVM.editingDeadline(), taskVM.editingPriority())
                }
            }
        }
    }

    TaskDialog {
        id: dialog

        onSubmit: (taskTitle, taskDeadline, taskPriority) => {
            const saved = editing
                    ? taskVM.applyEdit(taskTitle, taskDeadline, taskPriority)
                    : taskVM.addTask(taskTitle, taskDeadline, taskPriority)
            if (saved) {
                dialog.errorMessage = ""
                dialog.close()
            } else {
                dialog.errorMessage = taskVM.errorMessage || "タスクを保存できませんでした。"
            }
        }
    }

    Basic.Dialog {
        id: deleteConfirmDialog
        parent: Overlay.overlay
        x: (parent.width - width) / 2
        y: (parent.height - height) / 2
        title: "タスクの削除"
        modal: true
        width: 340
        padding: 20

        header: Basic.Label {
            text: deleteConfirmDialog.title
            leftPadding: 20
            rightPadding: 20
            topPadding: 18
            bottomPadding: 8
            color: Theme.colors.text
            font.pixelSize: 18
            font.weight: Font.DemiBold
        }

        background: Rectangle {
            color: Theme.colors.surface
            radius: 10
            border.color: Theme.colors.secondary
            border.width: 1
        }

        contentItem: Column {
            width: parent.width
            spacing: 16

            Text {
                width: parent.width
                text: "このタスクを削除しますか？"
                color: Theme.colors.text
                wrapMode: Text.Wrap
            }

            Row {
                width: parent.width
                spacing: 8

                Item {
                    width: parent.width - 216
                    height: 1
                }

                Basic.Button {
                    id: deleteCancelButton
                    width: 100
                    height: 42
                    text: "Cancel"
                    contentItem: Text {
                        text: deleteCancelButton.text
                        font: deleteCancelButton.font
                        color: Theme.colors.text
                        horizontalAlignment: Text.AlignHCenter
                        verticalAlignment: Text.AlignVCenter
                    }
                    background: Rectangle {
                        radius: 6
                        color: deleteCancelButton.down ? Qt.lighter(Theme.colors.secondary, 1.35)
                            : deleteCancelButton.hovered ? Qt.lighter(Theme.colors.accent, 1.3)
                                                 : Theme.colors.surface
                        border.color: Theme.colors.secondary
                        border.width: 1
                    }
                    onClicked: deleteConfirmDialog.close()
                }

                Basic.Button {
                    id: deleteConfirmButton
                    width: 100
                    height: 42
                    text: "Delete"
                    font.weight: Font.DemiBold
                    contentItem: Text {
                        text: deleteConfirmButton.text
                        font: deleteConfirmButton.font
                        color: Theme.onPrimary
                        horizontalAlignment: Text.AlignHCenter
                        verticalAlignment: Text.AlignVCenter
                    }
                    background: Rectangle {
                        radius: 6
                        color: deleteConfirmButton.down ? Qt.darker(Theme.colors.primary, 1.12)
                            : deleteConfirmButton.hovered ? Qt.lighter(Theme.colors.primary, 1.12)
                                                : Theme.colors.primary
                    }
                    onClicked: {
                        taskVM.deleteTask(appWindow.pendingDeleteTaskId)
                        deleteConfirmDialog.close()
                    }
                }
            }
        }

        onClosed: appWindow.pendingDeleteTaskId = -1
    }
}
