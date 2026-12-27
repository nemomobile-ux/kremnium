// SPDX-License-Identifier: LGPL-2.1-or-later
import QtQuick
import QtTest
import Sailfish.Silica

Item {
    id: root
    width: 480
    height: 400

    // harbour-foilnotes NotesGridView, harbour-books BooksShelfView
    SilicaGridView {
        id: grid
        anchors.fill: parent
        cellWidth: 160
        cellHeight: 100
        model: 30
        header: Item { height: 50 }
        delegate: Item {
            width: 160
            height: 100
        }
        moveDisplaced: Transition { }
        removeDisplaced: Transition { }
    }

    // harbour-books BooksBookView
    SilicaListView {
        id: list
        anchors.fill: parent
        visible: false
        model: 30
        header: Item { height: 50 }
        // harbour-tooterb MyList.qml reads footerItem
        footer: Item { height: 70 }
        delegate: Item {
            width: 480
            height: 100
        }
    }

    // harbour-books BooksLinkMenu
    Column {
        id: menu
        y: 100
        width: 300
        Repeater {
            model: 3
            Item {
                property bool highlighted
                width: 100
                height: 40
            }
        }
    }
    HighlightBar {
        id: bar
    }

    TestCase {
        name: "SilicaViews"
        when: windowShown

        // The coordinates are in the content of the view: the app adds contentX and contentY
        function test_gridIndexAt() {
            compare(grid.headerItem.height, 50)
            compare(grid.indexAt(10, 60), 0)
            compare(grid.indexAt(170, 160), 4)
            compare(grid.itemAt(170, 160), grid.itemAt(161, 151))
            compare(grid.indexAt(10, 10), -1, "the header")
        }

        function test_gridPositionViewAtIndex() {
            grid.positionViewAtIndex(12, GridView.Beginning)
            compare(grid.contentY, 450)
            compare(grid.indexAt(10, grid.contentY + 10), 12)
            grid.positionViewAtIndex(12, GridView.End)
            compare(grid.contentY, 150)
            grid.positionViewAtIndex(0, GridView.Visible)
            compare(grid.contentY, 50)
            grid.positionViewAtBeginning()
            compare(grid.contentY, 0)
        }

        function test_listFooterItem() {
            compare(list.footerItem.height, 70)
        }

        function test_listIndexAt() {
            compare(list.indexAt(10, 10), 0)
            compare(list.indexAt(10, 1210), 12)
            list.positionViewAtIndex(12, ListView.Beginning)
            compare(list.contentY, 1200)
            list.positionViewAtIndex(12, ListView.Center)
            compare(list.contentY, 1050)
            list.positionViewAtBeginning()
            compare(list.contentY, -50)
        }

        function test_highlightBar() {
            var item = menu.children[1]
            bar.highlight(item, menu)
            verify(bar.visible)
            verify(item.highlighted)
            compare(bar.y, 140)
            compare(bar.width, 300)
            compare(bar.height, 40)
            bar.clearHighlight()
            verify(!bar.visible)
            verify(!item.highlighted)
        }
    }
}
