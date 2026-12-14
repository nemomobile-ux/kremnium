import QtQuick
import QtTest
import Sailfish.Silica

Item {
    id: root
    width: 480
    height: 800

    // As in the Silica component gallery: a ButtonLayout in a Column, without a width.
    Column {
        id: column
        width: root.width

        Item {
            id: above
            width: column.width
            height: 10
        }

        ButtonLayout {
            id: layout

            Item { id: first; implicitWidth: 100; implicitHeight: 40 }
            Item { id: second; implicitWidth: 150; implicitHeight: 40 }
            Item { id: third; implicitWidth: 100; implicitHeight: 40; ButtonLayout.newLine: true }
        }
    }

    TestCase {
        name: "ButtonLayout"
        when: windowShown

        function test_fillsParentWidth() {
            tryCompare(layout, "width", column.width)
            // A zero-width item is skipped by Column: the layout must sit below the item above.
            tryCompare(layout, "y", above.height)
        }

        function test_rowsEqualWidthCentered() {
            tryCompare(first, "width", 150)
            compare(second.width, 150)
            compare(first.y, second.y)
            compare(first.x, (layout.width - 2 * 150 - 16) / 2)
            compare(second.x, first.x + 150 + 16)
        }

        function test_newLineCentered() {
            tryCompare(third, "y", first.y + 40 + 16)
            compare(third.x, (layout.width - 100) / 2)
            compare(layout.height, 2 * 40 + 16)
        }

        function test_wrapsWhenTooNarrow() {
            column.width = 200
            tryCompare(second, "y", first.y + 40 + 16)
            compare(second.x, 25)
            column.width = Qt.binding(function() { return root.width })
            tryCompare(second, "y", first.y)
        }
    }
}
