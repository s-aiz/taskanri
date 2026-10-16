import QtQuick
import QtQuick.Controls
import QtQuick.Controls.Basic as Basic

Basic.Dialog {
    id: dlg

    property bool editing: false
    property string text: ""
    property string deadline: ""
    property int priority: 0
    property string errorMessage: ""

    signal submit(string text, string deadline, int priority)

    title: editing ? "タスクを編集" : "タスクを追加"
    modal: true
    width: 380
    padding: 20

    header: Basic.Label {
        text: dlg.title
        leftPadding: 20
        rightPadding: 20
        topPadding: 18
        bottomPadding: 8
        color: "#183b2a"
        font.pixelSize: 20
        font.weight: Font.DemiBold
    }

    background: Rectangle {
        color: "#ffffff"
        radius: 10
        border.color: "#d9e6dc"
        border.width: 1
    }

    function isValidDate(value) {
        if (value.length === 0)
            return true

        var match = /^(\d{4})-(\d{2})-(\d{2})$/.exec(value)
        if (!match)
            return false

        var year = Number(match[1])
        var month = Number(match[2])
        var day = Number(match[3])
        var date = new Date(0)
        date.setUTCHours(0, 0, 0, 0)
        date.setUTCFullYear(year, month - 1, day)
        return date.getUTCFullYear() === year
                && date.getUTCMonth() === month - 1
                && date.getUTCDate() === day
    }

    contentItem: Column {
        width: parent.width
        spacing: 12

        Basic.TextField {
            id: input
            text: dlg.text
            width: parent.width
            height: 44
            placeholderText: "タスク名"
            onTextChanged: dlg.errorMessage = ""
        }

        Basic.TextField {
            id: deadlineInput
            text: dlg.deadline
            width: parent.width
            height: 44
            placeholderText: "期限 (YYYY-MM-DD、任意)"
            onTextChanged: dlg.errorMessage = ""
        }

        Basic.ComboBox {
            id: priorityInput
            width: parent.width
            height: 44
            model: ["なし", "★", "★★", "★★★"]
            currentIndex: dlg.priority
            hoverEnabled: true
            background: Rectangle {
                radius: 6
                color: priorityInput.hovered ? "#f7fbf7" : "#ffffff"
                border.color: priorityInput.activeFocus ? "#6d9f7b" : "#d4e1d6"
                border.width: 1
            }
            delegate: Basic.ItemDelegate {
                id: priorityOption
                width: priorityInput.width
                highlighted: priorityInput.highlightedIndex === index
                contentItem: Text {
                    text: modelData
                    color: "#244530"
                    elide: Text.ElideRight
                    verticalAlignment: Text.AlignVCenter
                }
                background: Rectangle {
                    color: priorityOption.highlighted || priorityOption.hovered ? "#e3f1e6" : "#ffffff"
                }
            }
        }

        Text {
            width: parent.width
            text: dlg.errorMessage
            color: "#b91c1c"
            wrapMode: Text.Wrap
            visible: text.length > 0
        }

        Row {
            width: parent.width
            spacing: 8

            Item {
                width: parent.width - 216
                height: 1
            }

            Basic.Button {
                id: cancelButton
                width: 100
                height: 42
                text: "キャンセル"
                contentItem: Text {
                    text: cancelButton.text
                    font: cancelButton.font
                    color: "#476052"
                    horizontalAlignment: Text.AlignHCenter
                    verticalAlignment: Text.AlignVCenter
                }
                background: Rectangle {
                    radius: 6
                    color: cancelButton.down ? "#e4ebe6" : cancelButton.hovered ? "#f0f4f1" : "#f7f9f7"
                    border.color: "#d6e0d8"
                    border.width: 1
                }
                onClicked: {
                    dlg.close()
                }
            }

            Basic.Button {
                id: submitButton
                width: 100
                height: 42
                text: "保存"
                font.weight: Font.DemiBold
                contentItem: Text {
                    text: submitButton.text
                    font: submitButton.font
                    color: "#ffffff"
                    horizontalAlignment: Text.AlignHCenter
                    verticalAlignment: Text.AlignVCenter
                }
                background: Rectangle {
                    radius: 6
                    color: submitButton.down ? "#2e6c46" : submitButton.hovered ? "#3f8057" : "#4b8b62"
                }
                onClicked: {
                    var dateText = deadlineInput.text.trim()
                    if (!dlg.isValidDate(dateText)) {
                        dlg.errorMessage = "期限はYYYY-MM-DD形式で入力してください"
                        return
                    }
                    dlg.submit(input.text, dateText, priorityInput.currentIndex)
                    dlg.close()
                }
            }
        }
    }

    function openCreate() {
        editing = false
        text = ""
        deadline = ""
        priority = 0
        errorMessage = ""
        input.text = ""
        deadlineInput.text = ""
        priorityInput.currentIndex = 0
        open()
    }

    function openEdit(t, d, p) {
        editing = true
        text = t
        deadline = d
        priority = p
        errorMessage = ""
        input.text = t
        deadlineInput.text = d
        priorityInput.currentIndex = p
        open()
    }
}
