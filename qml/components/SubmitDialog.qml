import QtQuick
import QtQuick.Controls
import QtQuick.Controls.Basic as Basic
import taskanri

BaseDialog {
    id: dlg

    property bool editing: false
    property string text: ""
    property string deadline: ""
    property int priority: 0
    property string errorMessage: ""
    property var calendarMonth: new Date(new Date().getFullYear(), new Date().getMonth(), 1)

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
            width: parent.width
            height: 44
            placeholderText: "タスク名"
            color: Theme.colors.text
            placeholderTextColor: Theme.colors.text
            property bool composingSnapshotValid: false
            property string textBeforeComposition: ""
            property int cursorBeforeComposition: 0
            property string lastPreeditText: ""
            property bool restoringComposition: false

            // TEMPORARY WASM IME workaround: Qt WASM can remove existing text
            // while composing. Keep the last stable text/cursor and rebuild it
            // with the committed preedit when composition ends.

            background: Rectangle {
                radius: 6
                color: Theme.colors.surface
                border.color: input.activeFocus ? Theme.colors.primary : Theme.colors.secondary
                border.width: 1
            }

            function saveStableInputState() {
                if (!inputMethodComposing && !composingSnapshotValid) {
                    textBeforeComposition = text
                    cursorBeforeComposition = cursorPosition
                }
            }
            function restoreCompositionText() {
                if (!composingSnapshotValid || lastPreeditText.length === 0)
                    return

                const prefix = textBeforeComposition.slice(0, cursorBeforeComposition)
                const suffix = textBeforeComposition.slice(cursorBeforeComposition)
                const restoredText = prefix + lastPreeditText + suffix
                restoringComposition = true
                text = restoredText
                cursorPosition = prefix.length + lastPreeditText.length
                textBeforeComposition = restoredText
                cursorBeforeComposition = cursorPosition
                restoringComposition = false
                composingSnapshotValid = false
                lastPreeditText = ""
            }

            onTextChanged: {
                if (!wasmBuild || (!inputMethodComposing && !restoringComposition))
                    dlg.errorMessage = ""
                if (wasmBuild)
                    saveStableInputState()
            }
            onPreeditTextChanged: {
                if (wasmBuild && preeditText.length > 0) {
                    if (!composingSnapshotValid) {
                        composingSnapshotValid = true
                        lastPreeditText = ""
                    }
                    lastPreeditText = preeditText
                }
            }
            onInputMethodComposingChanged: {
                if (!wasmBuild)
                    return
                if (inputMethodComposing) {
                    if (!composingSnapshotValid) {
                        textBeforeComposition = text
                        cursorBeforeComposition = cursorPosition
                        composingSnapshotValid = true
                    }
                } else if (composingSnapshotValid) {
                    Qt.callLater(restoreCompositionText)
                }
            }
            onCursorPositionChanged: if (wasmBuild) saveStableInputState()
            onSelectionStartChanged: if (wasmBuild) saveStableInputState()
            onSelectionEndChanged: if (wasmBuild) saveStableInputState()
            onActiveFocusChanged: if (wasmBuild) saveStableInputState()
        }

        Row {
            width: parent.width
            spacing: 8

            BaseButton {
                id: calendarButton
                width: 44
                height: 44
                bgColor: Theme.colors.surface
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
                onClicked: dlg.openCalendar()
            }
            Rectangle {
                width: parent.width - 52
                height: 44
                radius: 6
                color: "transparent"

                Text {
                    id: deadlineInput
                    anchors.fill: parent
                    anchors.leftMargin: 12
                    anchors.rightMargin: 12
                    verticalAlignment: Text.AlignVCenter
                    text: dlg.deadline
                    color: Theme.colors.text
                    elide: Text.ElideRight
                }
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
                color: priorityInput.hovered ? Qt.darker(Theme.colors.surface, 1.05) : Theme.colors.surface
                border.color: Theme.colors.secondary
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
                              ? Qt.darker(Theme.colors.surface, 1.05) : Theme.colors.surface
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

            BaseButton {
                id: submitButton
                text: "OK"
                textColor: Theme.onPrimary
                bgColor: Theme.colors.primary
                onClicked: {
                    var dateText = deadlineInput.text.trim()
                    if (!dlg.isValidDate(dateText)) {
                        dlg.errorMessage = "期限はYYYY-MM-DD形式で入力してください"
                        return
                    }
                    dlg.submit(input.text, dateText, priorityInput.currentIndex)
                }
            }
            BaseButton {
                id: cancelButton
                text: "Cancel"
                onClicked: {
                    input.restoringComposition = true
                    input.text = dlg.text
                    input.cursorPosition = input.text.length
                    input.composingSnapshotValid = false
                    input.lastPreeditText = ""
                    input.textBeforeComposition = dlg.text
                    input.cursorBeforeComposition = input.text.length
                    input.restoringComposition = false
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

                BaseButton {
                    id: previousMonthButton
                    width: 36
                    height: 36
                    text: "‹"
                    bgColor: Theme.colors.surface
                    borderWidth: 0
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

                BaseButton {
                    id: nextMonthButton
                    width: 36
                    height: 36
                    text: "›"
                    bgColor: Theme.colors.surface
                    borderWidth: 0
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
                                  : dlg.formatCalendarDate(dayButton.dateValue) === dlg.deadline ? Theme.onPrimary
                                  : dayButton.hovered ? Theme.onPrimary : Theme.colors.text
                            horizontalAlignment: Text.AlignHCenter
                            verticalAlignment: Text.AlignVCenter
                        }
                        background: Rectangle {
                            radius: 5
                            color: !dayButton.enabled ? "transparent"
                                  : dlg.formatCalendarDate(dayButton.dateValue) === dlg.deadline ? Theme.colors.primary
                                  : dayButton.hovered ? Theme.colors.primary : Theme.colors.surface
                        }
                        onClicked: dlg.selectCalendarDate(dateValue)
                    }
                }
            }

            Row {
                width: parent.width
                height: 36
                spacing: 8

                BaseButton {
                    id: todayButton
                    height: 36
                    text: "今日"
                    textColor: Theme.onPrimary
                    bgColor: Theme.colors.primary
                    onClicked: dlg.selectCalendarDate(new Date())
                }
                Item {
                    width: parent.width - 216
                    height: 1
                }
                BaseButton {
                    id: clearDeadlineButton
                    height: 36
                    text: "期限なし"
                    onClicked: dlg.clearDeadline()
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
