import QtQuick
import QtQuick.Controls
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

        Button {
            id: addButton
            text: "追加"
            onClicked: dialog.openCreate()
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
                    text: "ID"
                    font.bold: true
                    verticalAlignment: Text.AlignVCenter
                }
                Text {
                    width: parent.width - 390
                    text: "タスク"
                    font.bold: true
                    verticalAlignment: Text.AlignVCenter
                }
                Text {
                    width: 110
                    text: "期限"
                    font.bold: true
                    verticalAlignment: Text.AlignVCenter
                }
                Text {
                    width: 108
                    text: "状態"
                    font.bold: true
                    verticalAlignment: Text.AlignVCenter
                }
                Text {
                    width: 112
                    text: "操作"
                    font.bold: true
                    verticalAlignment: Text.AlignVCenter
                }
            }
        }

        ListView {
            width: parent.width
            height: parent.height - addButton.height - tableHeader.height - 16
            clip: true
            spacing: 1
            model: taskVM.model

            delegate: TaskItem {
                width: ListView.view.width

                title: model.title
                taskId: model.id
                deadline: model.deadline
                completed: model.completed
                rowIndex: index

                onDeleteClicked: taskVM.deleteTask(taskId)
                onCompletionToggled: (id, isCompleted) => taskVM.setTaskCompleted(id, isCompleted)

                onEditClicked: {
                    taskVM.startEdit(rowIndex)
                    dialog.openEdit(taskVM.editingTitle(), taskVM.editingDeadline())
                }
            }
        }
    }

    TaskDialog {
        id: dialog

        onSubmit: (taskTitle, taskDeadline) => {
            if (editing) {
                taskVM.applyEdit(taskTitle, taskDeadline)
            } else {
                taskVM.addTask(taskTitle, taskDeadline)
            }
        }
    }
}
