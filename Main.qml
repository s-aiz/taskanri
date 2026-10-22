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

    Column {
        anchors.fill: parent
        anchors.margins: 12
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
                color: addButton.down ? "#2e6c46" : addButton.hovered ? "#3f8057" : "#4b8b62"
            }
            onClicked: dialog.openCreate()
        }

        Text {
            id: errorLabel
            width: parent.width
            text: taskVM.errorMessage
            color: "#b91c1c"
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
                color: "#f4f8f4"
                border.color: "#e1ebe2"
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
                    width: 136
                    height: 40
                    model: taskVM.sortOptions
                    textRole: "label"
                    valueRole: "value"
                    currentIndex: 0
                    hoverEnabled: true
                    background: Rectangle {
                        radius: 6
                        color: sortBox.hovered ? "#f7fbf7" : "#ffffff"
                        border.color: sortBox.activeFocus ? "#6d9f7b" : "#d4e1d6"
                        border.width: 1
                    }
                    delegate: Basic.ItemDelegate {
                        id: sortOption
                        width: sortBox.width
                        highlighted: sortBox.highlightedIndex === index
                        contentItem: Text {
                            text: modelData
                            color: "#244530"
                            elide: Text.ElideRight
                            verticalAlignment: Text.AlignVCenter
                        }
                        background: Rectangle {
                            color: sortOption.highlighted || sortOption.hovered ? "#e3f1e6" : "#ffffff"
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
                        color: sortDirectionButton.down ? "#d7e9db"
                              : sortDirectionButton.hovered || sortDirectionButton.activeFocus ? "#eaf4ec" : "transparent"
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
                    width: 112
                    height: 40
                    model: taskVM.filterOptions
                    textRole: "label"
                    valueRole: "value"
                    hoverEnabled: true
                    background: Rectangle {
                        radius: 6
                        color: filterBox.hovered ? "#f7fbf7" : "#ffffff"
                        border.color: filterBox.activeFocus ? "#6d9f7b" : "#d4e1d6"
                        border.width: 1
                    }
                    delegate: Basic.ItemDelegate {
                        id: filterOption
                        width: filterBox.width
                        highlighted: filterBox.highlightedIndex === index
                        contentItem: Text {
                            text: model.label
                            color: "#244530"
                            elide: Text.ElideRight
                            verticalAlignment: Text.AlignVCenter
                        }
                        background: Rectangle {
                            color: filterOption.highlighted || filterOption.hovered ? "#e3f1e6" : "#ffffff"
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
            color: "#e5e7eb"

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
                    horizontalAlignment: Text.AlignHCenter
                    verticalAlignment: Text.AlignVCenter
                }
                Text {
                    width: parent.width - 348
                    height: parent.height
                    text: "タスク"
                    font.bold: true
                    horizontalAlignment: Text.AlignHCenter
                    verticalAlignment: Text.AlignVCenter
                }
                Text {
                    width: 92
                    height: parent.height
                    text: "期限"
                    font.bold: true
                    horizontalAlignment: Text.AlignHCenter
                    verticalAlignment: Text.AlignVCenter
                }
                Text {
                    width: 68
                    height: parent.height
                    text: "優先度"
                    font.bold: true
                    horizontalAlignment: Text.AlignHCenter
                    verticalAlignment: Text.AlignVCenter
                }
                Text {
                    width: 44
                    height: parent.height
                    text: "完了"
                    font.bold: true
                    horizontalAlignment: Text.AlignHCenter
                    verticalAlignment: Text.AlignVCenter
                }
                Text {
                    width: 78
                    height: parent.height
                    text: "操作"
                    font.bold: true
                    horizontalAlignment: Text.AlignHCenter
                    verticalAlignment: Text.AlignVCenter
                }
            }
        }

        ListView {
            width: parent.width
            height: parent.height - addButton.height - errorLabel.height - sortControls.height - tableHeader.height - 32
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
            color: "#183b2a"
            font.pixelSize: 18
            font.weight: Font.DemiBold
        }

        background: Rectangle {
            color: "#ffffff"
            radius: 10
            border.color: "#d9e6dc"
            border.width: 1
        }

        contentItem: Column {
            width: parent.width
            spacing: 16

            Text {
                width: parent.width
                text: "このタスクを削除しますか？"
                color: "#334155"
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
                        color: "#476052"
                        horizontalAlignment: Text.AlignHCenter
                        verticalAlignment: Text.AlignVCenter
                    }
                    background: Rectangle {
                        radius: 6
                        color: deleteCancelButton.down ? "#e4ebe6"
                              : deleteCancelButton.hovered ? "#f0f4f1" : "#f7f9f7"
                        border.color: "#d6e0d8"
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
                        color: "#ffffff"
                        horizontalAlignment: Text.AlignHCenter
                        verticalAlignment: Text.AlignVCenter
                    }
                    background: Rectangle {
                        radius: 6
                        color: deleteConfirmButton.down ? "#2e6c46"
                              : deleteConfirmButton.hovered ? "#3f8057" : "#4b8b62"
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
