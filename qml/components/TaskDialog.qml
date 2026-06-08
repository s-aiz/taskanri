import QtQuick
import QtQuick.Controls

Dialog {
    id: dlg

    property bool editing: false
    property string text: ""

    signal submit(string text)

    Column {
        spacing: 10
        padding: 10

        TextField {
            id: input
            text: dlg.text
        }

        Row {
            Button {
                text: "OK"
                onClicked: {
                    dlg.submit(input.text)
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
        open()
    }

    function openEdit(t) {
        editing = true
        text = t
        open()
    }
}
