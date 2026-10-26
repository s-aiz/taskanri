import QtQuick
import QtQuick.Controls
import QtQuick.Controls.Basic as Basic
import taskanri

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
        color: Theme.colors.text
        font.pixelSize: 20
        font.weight: Font.DemiBold
    }

    background: Rectangle {
        color: Theme.colors.surface
        radius: 10
        border.color: Theme.colors.secondary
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
            color: Theme.colors.text
            placeholderTextColor: Theme.colors.text
            background: Rectangle {
                radius: 6
                color: Theme.colors.surface
                border.color: input.activeFocus ? Theme.colors.primary : Theme.colors.secondary
                border.width: 1
            }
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
                color: Theme.colors.text
                placeholderTextColor: Theme.colors.text
                background: Rectangle {
                    radius: 6
                    color: Theme.colors.surface
                    border.color: deadlineInput.activeFocus ? Theme.colors.primary : Theme.colors.secondary
                    border.width: 1
                }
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
                      color: calendarButton.down ? Qt.lighter(Theme.colors.secondary, 1.45)
                          : calendarButton.hovered ? Qt.lighter(Theme.colors.secondary, 1.75)
                                           : Theme.colors.surface
                      border.color: calendarButton.activeFocus ? Theme.colors.primary : Theme.colors.secondary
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
            contentItem: Text {
                leftPadding: 10
                rightPadding: priorityInput.indicator.width + priorityInput.spacing
                text: priorityInput.displayText
                color: Theme.colors.text
                verticalAlignment: Text.AlignVCenter
                elide: Text.ElideRight
            }
            background: Rectangle {
                radius: 6
                color: priorityInput.hovered ? Qt.lighter(Theme.colors.accent, 1.35) : Theme.colors.surface
                border.color: priorityInput.activeFocus ? Theme.colors.primary : Theme.colors.secondary
                border.width: 1
            }
            delegate: Basic.ItemDelegate {
                id: priorityOption
                width: priorityInput.width
                highlighted: priorityInput.highlightedIndex === index
                contentItem: Text {
                    text: modelData
                    color: Theme.colors.text
                    elide: Text.ElideRight
                    verticalAlignment: Text.AlignVCenter
                }
                background: Rectangle {
                          color: priorityOption.highlighted || priorityOption.hovered
                              ? Qt.lighter(Theme.colors.accent, 1.25) : Theme.colors.surface
                }
            }
        }

        Text {
            width: parent.width
            text: dlg.errorMessage
            color: Theme.onAccent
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
                    color: Theme.colors.text
                    horizontalAlignment: Text.AlignHCenter
                    verticalAlignment: Text.AlignVCenter
                }
                background: Rectangle {
                    radius: 6
                      color: cancelButton.down ? Qt.lighter(Theme.colors.secondary, 1.35)
                          : cancelButton.hovered ? Qt.lighter(Theme.colors.secondary, 1.65)
                                         : Theme.colors.surface
                      border.color: Theme.colors.secondary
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
                    color: Theme.onPrimary
                    horizontalAlignment: Text.AlignHCenter
                    verticalAlignment: Text.AlignVCenter
                }
                background: Rectangle {
                    radius: 6
                      color: submitButton.down ? Qt.darker(Theme.colors.primary, 1.12)
                          : submitButton.hovered ? Qt.lighter(Theme.colors.primary, 1.12)
                                         : Theme.colors.primary
                }
                onClicked: {
                    var dateText = deadlineInput.text.trim()
                    if (!dlg.isValidDate(dateText)) {
                        dlg.errorMessage = "期限はYYYY-MM-DD形式で入力してください"
                        return
                    }
                    dlg.submit(input.text, dateText, priorityInput.currentIndex)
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
            color: Theme.colors.surface
            radius: 10
            border.color: Theme.colors.secondary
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
                    id: previousMonthButton
                    width: 36
                    height: 36
                    text: "‹"
                    contentItem: Text {
                        text: previousMonthButton.text
                        color: Theme.colors.text
                        horizontalAlignment: Text.AlignHCenter
                        verticalAlignment: Text.AlignVCenter
                    }
                    background: Rectangle {
                        radius: 6
                        color: previousMonthButton.down || previousMonthButton.hovered
                               ? Qt.lighter(Theme.colors.accent, 1.3) : Theme.colors.surface
                    }
                    onClicked: dlg.changeCalendarMonth(-1)
                }

                Basic.Label {
                    width: parent.width - 88
                    height: parent.height
                    text: dlg.calendarMonth.getFullYear() + "年" + (dlg.calendarMonth.getMonth() + 1) + "月"
                    color: Theme.colors.text
                    font.pixelSize: 16
                    font.weight: Font.DemiBold
                    horizontalAlignment: Text.AlignHCenter
                    verticalAlignment: Text.AlignVCenter
                }

                Basic.Button {
                    id: nextMonthButton
                    width: 36
                    height: 36
                    text: "›"
                    contentItem: Text {
                        text: nextMonthButton.text
                        color: Theme.colors.text
                        horizontalAlignment: Text.AlignHCenter
                        verticalAlignment: Text.AlignVCenter
                    }
                    background: Rectangle {
                        radius: 6
                        color: nextMonthButton.down || nextMonthButton.hovered
                               ? Qt.lighter(Theme.colors.accent, 1.3) : Theme.colors.surface
                    }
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
                        color: Theme.colors.text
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
                                                                    : dlg.formatCalendarDate(dayButton.dateValue) === dlg.deadline
                                                                        ? Theme.onPrimary : Theme.colors.text
                            horizontalAlignment: Text.AlignHCenter
                            verticalAlignment: Text.AlignVCenter
                        }
                        background: Rectangle {
                            radius: 5
                            color: !dayButton.enabled ? "transparent"
                                  : dlg.formatCalendarDate(dayButton.dateValue) === dlg.deadline ? Theme.colors.primary
                                  : dayButton.hovered ? Qt.lighter(Theme.colors.accent, 1.25) : Theme.colors.surface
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
                    id: clearDeadlineButton
                    width: 100
                    height: 36
                    text: "期限なし"
                    contentItem: Text {
                        text: clearDeadlineButton.text
                        color: Theme.colors.text
                        horizontalAlignment: Text.AlignHCenter
                        verticalAlignment: Text.AlignVCenter
                    }
                    background: Rectangle {
                        radius: 6
                        color: clearDeadlineButton.down || clearDeadlineButton.hovered
                               ? Qt.lighter(Theme.colors.accent, 1.25) : Theme.colors.surface
                        border.color: Theme.colors.secondary
                        border.width: 1
                    }
                    onClicked: dlg.clearDeadline()
                }

                Item {
                    width: parent.width - 216
                    height: 1
                }

                Basic.Button {
                    id: todayButton
                    width: 100
                    height: 36
                    text: "今日"
                    contentItem: Text {
                        text: todayButton.text
                        color: Theme.onPrimary
                        horizontalAlignment: Text.AlignHCenter
                        verticalAlignment: Text.AlignVCenter
                    }
                    background: Rectangle {
                        radius: 6
                        color: todayButton.down ? Qt.darker(Theme.colors.primary, 1.12)
                              : todayButton.hovered ? Qt.lighter(Theme.colors.primary, 1.12)
                                                    : Theme.colors.primary
                    }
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
