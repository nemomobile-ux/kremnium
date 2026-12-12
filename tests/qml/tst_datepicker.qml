import QtQuick
import QtTest
import Sailfish.Silica

Item {
    id: root
    width: 480
    height: 800

    Component {
        id: firstPage
        Page { }
    }
    Component {
        id: dialogComponent
        DatePickerDialog { }
    }

    ApplicationWindow {
        id: window
        anchors.fill: parent
        initialPage: firstPage
    }

    TestCase {
        name: "DatePicker"
        when: windowShown

        function test_pickAndAccept() {
            // BudgetBook's Add Bill: push the dialog, read dialog.date in onAccepted
            var dialog = window.pageStack.push(dialogComponent, { "date": new Date(2026, 11, 12, 15, 30) })
            verify(dialog)
            tryCompare(window.pageStack, "busy", false)
            compare(dialog.year, 2026)
            compare(dialog.month, 12)
            compare(dialog.day, 12)

            var grid = findChild(dialog, "monthGrid")
            verify(grid)
            compare(grid.month, 11)
            // December 2026 starts on a Tuesday: the cell of the 24th is in the fifth row in every locale
            grid.clicked(new Date(2026, 11, 24))
            compare(dialog.day, 24)
            compare(dialog.date.getHours(), 15)

            var acceptedDate = null
            dialog.accepted.connect(function() { acceptedDate = dialog.date })
            dialog.accept()
            verify(acceptedDate)
            compare(acceptedDate.getDate(), 24)
            tryCompare(window.pageStack, "depth", 1)
        }
    }
}
