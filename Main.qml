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
                    model: ["期限順", "ID順", "タイトル順", "優先度順"]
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
                    onActivated: taskVM.sortTasks(currentIndex, sortControls.ascending)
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
                        taskVM.sortTasks(sortBox.currentIndex, sortControls.ascending)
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
                    model: ListModel {
                        ListElement { label: "すべて"; value: 0 }
                        ListElement { label: "未完了"; value: 1 }
                        ListElement { label: "完了"; value: 2 }
                    }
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
