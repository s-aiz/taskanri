import QtQuick
import QtQuick.Controls
import taskanri

ApplicationWindow {
    visible: true
    width: 400
    height: 600

    Column {
        anchors.fill: parent

        Button {
            text: "追加"
            onClicked: dialog.openCreate()
        }

        ListView {
            anchors.fill: parent
            model: taskVM.model

            delegate: TaskItem {
                width: parent.width

                title: model.title
                taskId: model.id
                rowIndex: index

                onDeleteClicked: taskVM.deleteTask(taskId)

                onEditClicked: {
                    taskVM.startEdit(rowIndex)
                    dialog.openEdit(taskVM.editingTitle())
                }
            }
        }
    }

    TaskDialog {
        id: dialog

        onSubmit: {
            if (editing) {
                taskVM.applyEdit(text)
            } else {
                taskVM.addTask(text)
            }
        }
    }
}
