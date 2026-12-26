// SPDX-License-Identifier: LGPL-2.1-or-later
import QtQuick
import QtTest
import Sailfish.Silica

// harbour-nfcinteractor: a menu of 11 items and a MenuLabel; harbour-ownkeepass: a label as the last child
Item {
    id: root
    width: 480
    height: 1400

    property int topClicks: 0
    property int bottomClicks: 0

    Page {
        anchors.fill: parent

        SilicaFlickable {
            id: flickable
            anchors.fill: parent
            contentHeight: 300

            PullDownMenu {
                id: menu
                MenuItem {
                    id: topItem
                    text: "Top"
                    onClicked: root.topClicks++
                }
                MenuLabel { text: "Label" }
                Repeater {
                    model: 9
                    MenuItem { text: "Item " + index }
                }
                MenuItem {
                    id: bottomItem
                    text: "Bottom"
                    onClicked: root.bottomClicks++
                }
                MenuLabel {
                    id: lastLabel
                    text: "Last label"
                }
            }
        }
    }

    TestCase {
        name: "PullDownMenuLong"
        when: windowShown

        function cleanup() {
            menu.hide()
            root.topClicks = 0
            root.bottomClicks = 0
        }

        // Moves the finger down until the content is pulled by distance; returns the finger position
        function pull(distance) {
            var x = flickable.width / 2
            var y = 50
            mousePress(flickable, x, y)
            while (-flickable.contentY < distance && y < root.height - 10) {
                y += Math.min(10, distance + flickable.contentY)
                mouseMove(flickable, x, y)
                wait(5)
            }
            return y
        }

        function test_labelIsSkipped() {
            // The label is below the last item: a short pull chooses the last item, not the label
            menu.active = true
            flickable.contentY = -Theme.itemSizeSmall * 0.8
            compare(menu._highlightedItem, bottomItem)
            menu._release()
            compare(root.bottomClicks, 1)
            verify(!menu.active)
        }

        function test_dragShowsWholeMenu() {
            verify(menu.height + 100 < root.height)
            // The finger moves the menu by its own distance (not half of it): the whole menu comes out
            var y = pull(menu.height)
            verify(menu.active)
            verify(y < 50 + menu.height + 100)
            compare(-flickable.contentY, menu.height)
            mouseRelease(flickable, flickable.width / 2, y)
            verify(menu._open)
            compare(root.topClicks + root.bottomClicks, 0)
        }

        function test_dragHighlightsTopItem() {
            var y = pull(menu.height - Theme.paddingLarge - Theme.itemSizeSmall * 0.25)
            compare(menu._highlightedItem, topItem)
            mouseRelease(flickable, flickable.width / 2, y)
            compare(root.topClicks, 1)
            tryCompare(flickable, "contentY", 0)
            compare(flickable.topMargin, 0)
        }

        function test_tapOnOpenMenu() {
            menu.show()
            var pos = topItem.mapToItem(root, topItem.width / 2, topItem.height / 2)
            mouseClick(root, pos.x, pos.y)
            compare(root.topClicks, 1)
            verify(!menu.active)
            tryCompare(flickable, "contentY", 0)
        }
    }
}
