import QtQuick
import QtQuick.Controls

Dialog {
    id: dlg

    property bool editing: false
    property string text: ""
    property string deadline: ""
    property int priority: 0
    property string errorMessage: ""

    signal submit(string text, string deadline, int priority)

    title: editing ? "タスクを編集" : "タスクを追加"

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

    Column {
        width: 280
        spacing: 10
        padding: 10

        TextField {
            id: input
            text: dlg.text
            width: parent.width - 20
            placeholderText: "タスク名"
            onTextChanged: dlg.errorMessage = ""
        }

        TextField {
            id: deadlineInput
            text: dlg.deadline
            width: parent.width - 20
            placeholderText: "期限 (YYYY-MM-DD、任意)"
            onTextChanged: dlg.errorMessage = ""
        }

        ComboBox {
            id: priorityInput
            width: parent.width - 20
            model: ["なし", "★", "★★", "★★★"]
            currentIndex: dlg.priority
        }

        Text {
            text: dlg.errorMessage
            color: "#b91c1c"
            visible: text.length > 0
        }

        Row {
            Button {
                text: "OK"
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
            Button {
                text: "Cancel"
                onClicked: dlg.close()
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
