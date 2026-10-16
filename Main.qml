import QtQuick
import QtQuick.Controls
import QtQuick.Controls.Basic as Basic
import taskanri

ApplicationWindow {
    visible: true
    width: 600
    height: 480
    title: "タスク管理"

    Column {
        anchors.fill: parent
        anchors.margins: 12
        spacing: 8

        Basic.Button {
            id: addButton
            text: "タスク追加"
            width: 148
            height: 48
            font.pixelSize: 16
            font.weight: Font.DemiBold
            contentItem: Text {
                text: addButton.text
                font: addButton.font
                color: "#245c3b"
                horizontalAlignment: Text.AlignHCenter
                verticalAlignment: Text.AlignVCenter
            }
            background: Rectangle {
                radius: 8
                color: addButton.down ? "#c6e7ce" : addButton.hovered ? "#e0f1e4" : "#eaf5ec"
                border.color: addButton.activeFocus ? "#4f8b63" : "#b7d9bf"
                border.width: 1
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
            height: controlsRow.implicitHeight

            Row {
                id: controlsRow
                anchors.left: parent.left
                anchors.verticalCenter: parent.verticalCenter
                spacing: 8

                Text {
                    height: sortBox.height
                    text: "並び順"
                    verticalAlignment: Text.AlignVCenter
                }

                ComboBox {
                    id: sortBox
                    model: ["期限順", "ID順", "タイトル順", "優先度順"]
                    currentIndex: 0
                    onActivated: taskVM.sortTasks(currentIndex, sortControls.ascending)
                }

                Button {
                    id: sortDirectionButton
                    height: sortBox.height
                    text: sortControls.ascending ? "昇順 ↑" : "降順 ↓"
                    onClicked: {
                        sortControls.ascending = !sortControls.ascending
                        taskVM.sortTasks(sortBox.currentIndex, sortControls.ascending)
                    }
                }

                Text {
                    height: filterBox.height
                    text: "表示"
                    verticalAlignment: Text.AlignVCenter
                }

                ComboBox {
                    id: filterBox
                    height: sortBox.height
                    model: ListModel {
                        ListElement { label: "すべて"; value: 0 }
                        ListElement { label: "未完了"; value: 1 }
                        ListElement { label: "完了"; value: 2 }
                    }
                    textRole: "label"
                    valueRole: "value"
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
                    width: 32
                    text: "ID"
                    font.bold: true
                    verticalAlignment: Text.AlignVCenter
                }
                Text {
                    width: parent.width - 412
                    text: "タスク"
                    font.bold: true
                    verticalAlignment: Text.AlignVCenter
                }
                Text {
                    width: 92
                    text: "期限"
                    font.bold: true
                    verticalAlignment: Text.AlignVCenter
                }
                Text {
                    width: 68
                    text: "優先度"
                    font.bold: true
                    horizontalAlignment: Text.AlignHCenter
                    verticalAlignment: Text.AlignVCenter
                }
                Text {
                    width: 88
                    text: "状態"
                    font.bold: true
                    verticalAlignment: Text.AlignVCenter
                }
                Text {
                    width: 102
                    text: "操作"
                    font.bold: true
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

                onDeleteClicked: taskVM.deleteTask(taskId)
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
            if (editing) {
                taskVM.applyEdit(taskTitle, taskDeadline, taskPriority)
            } else {
                taskVM.addTask(taskTitle, taskDeadline, taskPriority)
            }
        }
    }
}
