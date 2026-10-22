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
    property var calendarMonth: new Date(new Date().getFullYear(), new Date().getMonth(), 1)

    signal submit(string text, string deadline, int priority)

    title: editing ? "タスクを編集" : "タスクを追加"
    modal: true
    parent: Overlay.overlay
    x: (parent.width - width) / 2
    y: (parent.height - height) / 2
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

    function openCalendar() {
        var baseDate = new Date()
        if (deadline.length > 0) {
            var parts = deadline.split("-")
            baseDate = new Date(Number(parts[0]), Number(parts[1]) - 1, Number(parts[2]))
        }
        calendarMonth = new Date(baseDate.getFullYear(), baseDate.getMonth(), 1)
        calendarPopup.open()
    }

    function changeCalendarMonth(offset) {
        calendarMonth = new Date(calendarMonth.getFullYear(), calendarMonth.getMonth() + offset, 1)
    }

    function calendarDateForCell(cellIndex) {
        var firstWeekday = new Date(calendarMonth.getFullYear(), calendarMonth.getMonth(), 1).getDay()
        var date = new Date(calendarMonth.getFullYear(), calendarMonth.getMonth(), cellIndex - firstWeekday + 1)
        return date.getMonth() === calendarMonth.getMonth() ? date : null
    }

    function formatCalendarDate(date) {
        var month = String(date.getMonth() + 1)
        var day = String(date.getDate())
        if (month.length < 2) month = "0" + month
        if (day.length < 2) day = "0" + day
        return date.getFullYear() + "-" + month + "-" + day
    }

    function selectCalendarDate(date) {
        deadline = formatCalendarDate(date)
        deadlineInput.text = deadline
        calendarPopup.close()
    }

    function clearDeadline() {
        deadline = ""
        deadlineInput.text = ""
        calendarPopup.close()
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

        Row {
            width: parent.width
            spacing: 8

            Basic.TextField {
                id: deadlineInput
                text: dlg.deadline
                width: parent.width - 52
                height: 44
                readOnly: true
                placeholderText: "YYYY-MM-DD 期限 (任意)"
            }

            Basic.Button {
                id: calendarButton
                width: 44
                height: 44
                Accessible.name: "カレンダーから期限を選択"
                contentItem: Item {
                    Image {
                        anchors.centerIn: parent
                        source: "../assets/icons/calendar.svg"
                        width: 18
                        height: 18
                        sourceSize: Qt.size(36, 36)
                        fillMode: Image.PreserveAspectFit
                    }
                }
                background: Rectangle {
                    radius: 6
                    color: calendarButton.down ? "#dce9df"
                          : calendarButton.hovered ? "#edf4ef" : "#f5f8f5"
                    border.color: calendarButton.activeFocus ? "#91aa98" : "#ccd9ce"
                    border.width: 1
                }
                onClicked: dlg.openCalendar()
            }
        }

        Basic.ComboBox {
            id: priorityInput
            width: parent.width
            height: 44
            model: ["-", "★", "★★", "★★★"]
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
                text: "Cancel"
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
                text: "OK"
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

    Basic.Popup {
        id: calendarPopup
        parent: Overlay.overlay
        x: (parent.width - width) / 2
        y: (parent.height - height) / 2
        width: 340
        padding: 14
        modal: true
        focus: true
        closePolicy: Popup.CloseOnEscape | Popup.CloseOnPressOutside

        background: Rectangle {
            color: "#ffffff"
            radius: 10
            border.color: "#d9e6dc"
            border.width: 1
        }

        contentItem: Column {
            width: parent.width
            spacing: 8

            Row {
                width: parent.width
                height: 36
                spacing: 8

                Basic.Button {
                    width: 36
                    height: 36
                    text: "‹"
                    onClicked: dlg.changeCalendarMonth(-1)
                }

                Basic.Label {
                    width: parent.width - 88
                    height: parent.height
                    text: dlg.calendarMonth.getFullYear() + "年" + (dlg.calendarMonth.getMonth() + 1) + "月"
                    color: "#183b2a"
                    font.pixelSize: 16
                    font.weight: Font.DemiBold
                    horizontalAlignment: Text.AlignHCenter
                    verticalAlignment: Text.AlignVCenter
                }

                Basic.Button {
                    width: 36
                    height: 36
                    text: "›"
                    onClicked: dlg.changeCalendarMonth(1)
                }
            }

            Grid {
                id: calendarGrid
                width: parent.width
                columns: 7
                spacing: 4

                Repeater {
                    model: ["日", "月", "火", "水", "木", "金", "土"]

                    delegate: Text {
                        width: (calendarGrid.width - 24) / 7
                        height: 24
                        text: modelData
                        color: "#718078"
                        font.pixelSize: 12
                        font.weight: Font.DemiBold
                        horizontalAlignment: Text.AlignHCenter
                        verticalAlignment: Text.AlignVCenter
                    }
                }

                Repeater {
                    model: 42

                    delegate: Basic.Button {
                        id: dayButton
                        property var dateValue: dlg.calendarDateForCell(index)

                        width: (calendarGrid.width - 24) / 7
                        height: 32
                        text: dateValue === null ? "" : String(dateValue.getDate())
                        enabled: dateValue !== null
                        font.pixelSize: 13

                        contentItem: Text {
                            text: dayButton.text
                            font: dayButton.font
                            color: !dayButton.enabled ? "transparent"
                                  : dlg.formatCalendarDate(dayButton.dateValue) === dlg.deadline ? "#ffffff" : "#244530"
                            horizontalAlignment: Text.AlignHCenter
                            verticalAlignment: Text.AlignVCenter
                        }
                        background: Rectangle {
                            radius: 5
                            color: !dayButton.enabled ? "transparent"
                                  : dlg.formatCalendarDate(dayButton.dateValue) === dlg.deadline ? "#4b8b62"
                                  : dayButton.hovered ? "#e3f1e6" : "#ffffff"
                        }
                        onClicked: dlg.selectCalendarDate(dateValue)
                    }
                }
            }

            Row {
                width: parent.width
                height: 36
                spacing: 8

                Basic.Button {
                    width: 100
                    height: 36
                    text: "期限なし"
                    onClicked: dlg.clearDeadline()
                }

                Item {
                    width: parent.width - 216
                    height: 1
                }

                Basic.Button {
                    width: 100
                    height: 36
                    text: "今日"
                    onClicked: dlg.selectCalendarDate(new Date())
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
