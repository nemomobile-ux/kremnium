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

        // The text fits in the button: the next button no longer overlaps it
        function test_heightFitsText() {
            var column = null
            for (var i = 0; i < described.children.length; i++) {
                if (described.children[i] instanceof Column) {
                    column = described.children[i]
                }
            }
            compare(column.children[1].text, "12:00")
            verify(described.height >= column.height)
            verify(next.y >= described.y + described.height)
        }
    }
}
