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
            id: narrow
            width: 200
            label: "A long label of a narrow value button"
            value: "A long value of a narrow value button"
        }
        ValueButton {
            id: next
            label: "Next"
        }
    }

    TestCase {
        name: "ValueButton"
        when: windowShown

        // At a large scale (Display > Scaling 2) long texts end with an ellipsis inside the button
        function test_longTextFits() {
            var column = null
            for (var i = 0; i < narrow.children.length; i++) {
                if (narrow.children[i] instanceof Column) {
                    column = narrow.children[i]
                }
            }
            verify(column.children[0].truncated)
            verify(column.children[1].truncated)
            for (var j = 0; j < 2; j++) {
                var label = column.children[j]
                verify(label.mapToItem(narrow, label.contentWidth, 0).x <= narrow.width - Theme.horizontalPageMargin)
            }
        }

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
