import QtQuick
import QtTest
import Sailfish.Silica

Item {
    id: root
    width: 480
    height: 800

    SilicaGridView {
        id: grid
        anchors.fill: parent
        cellWidth: 240
        cellHeight: 200
        model: 2
        // As in the Silica component gallery: the delegate sets no size.
        delegate: GridItem {
            objectName: "cell" + index
        }
    }

    GridItem {
        id: outside
    }

    TestCase {
        name: "GridItem"
        when: windowShown

        function test_fillsCell() {
            var cell = findChild(grid, "cell0")
            verify(cell)
            compare(cell.width, 240)
            compare(cell.height, 200)
            grid.cellWidth = 160
            compare(cell.width, 160)
        }

        function test_sizeOutsideGrid() {
            compare(outside.width, Theme.itemSizeExtraLarge)
            compare(outside.height, Theme.itemSizeExtraLarge)
        }
    }
}
