// SPDX-License-Identifier: LGPL-2.1-or-later
import QtQuick
import QtTest
import Sailfish.Silica

// As in Silica, the header of a SilicaListView is above the content origin. harbour-ownkeepass keeps its header
// outside the list and moves it with "y: -contentY - height".
Item {
    id: root
    width: 480
    height: 800

    Item {
        id: outsideHeader
        y: -list.contentY - height
        z: 1
        width: parent.width
        height: 100
    }

    SilicaListView {
        id: list
        anchors.fill: parent
        model: 30
        header: Item {
            width: list.width
            height: outsideHeader.height
        }
        delegate: Item {
            width: list.width
            height: 50
        }

        PullDownMenu {
            id: menu
            MenuItem { text: "Top" }
            MenuItem { text: "Bottom" }
        }
    }

    TestCase {
        name: "ListViewHeader"
        when: windowShown

        function cleanup() {
            menu.hide()
        }

        function test_headerAboveOrigin() {
            compare(list.contentY, -100)
            compare(outsideHeader.y, 0)
            compare(list.headerItem.mapToItem(root, 0, 0).y, 0)
            compare(list.contentHeight, 30 * 50)
        }

        function test_menuAboveHeader() {
            menu.show()
            compare(menu.mapToItem(root, 0, 0).y, 0)
            compare(outsideHeader.y, menu.height)
            menu.hide()
            compare(list.contentY, -100)
            compare(outsideHeader.y, 0)
        }

        function test_scrollToTop() {
            list.contentY = 500
            list.scrollToTop()
            compare(outsideHeader.y, 0)
        }

        function test_pullHighlightsFromHeader() {
            menu.active = true
            list.contentY = -100 - Theme.itemSizeSmall * 0.8
            verify(menu._highlightedItem !== null)
            compare(menu._highlightedItem.text, "Bottom")
        }
    }
}
