import QtQuick
import QtTest
import Sailfish.Silica

Item {
    id: root
    width: 480
    height: 800

    Column {
        width: parent.width

        ValueButton {
            id: date
            label: "Date"
            value: "10 Dec 2026"
        }
        ValueButton {
            id: described
            label: "Time"
            value: "12:00"
            description: "A description that explains the value below the label and the value"
        }
        ValueButton {
            id: next
            label: "Next"
        }
    }

    TestCase {
        name: "ValueButton"
        when: windowShown

        // Label and value on one row, as in Silica
        function test_labelAndValueOnOneRow() {
            var flow = date.children[1].children[0]
            var label = flow.children[0]
            var value = flow.children[1]
            compare(label.y, value.y)
            verify(value.x > label.x + label.width - 1)
        }

        // The text fits in the button: the next button no longer overlaps it
        function test_heightFitsText() {
            var column = described.children[1]
            verify(described.height >= column.height)
            verify(next.y >= described.y + described.height)
        }
    }
}
