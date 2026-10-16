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

        Text {
            id: errorLabel
            width: parent.width
            text: taskVM.errorMessage
            color: "#b91c1c"
            wrapMode: Text.Wrap
            visible: text.length > 0
        }

        Row {
            id: sortControls
            property bool ascending: true
            width: parent.width
            spacing: 8

            Text {
                height: sortBox.height
                text: "並び順"
                verticalAlignment: Text.AlignVCenter
            }

            ComboBox {
                id: sortBox
                model: ["期限順", "ID順", "タイトル順"]
                currentIndex: 0
                onActivated: taskVM.sortTasks(currentIndex, sortControls.ascending)
            }

            Button {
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
            height: parent.height - addButton.height - errorLabel.height - sortControls.height - tableHeader.height - 32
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
                    taskVM.startEdit(taskId)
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
