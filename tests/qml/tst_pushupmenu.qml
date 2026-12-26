import QtQuick 2.0
import QtTest 1.0
import Sailfish.Silica 1.0

Item {
    id: root
    width: 480
    height: 800

    property int itemClicks: 0

    Page {
        id: page
        anchors.fill: parent

        SilicaFlickable {
            id: flickable
            anchors.fill: parent
            contentHeight: 300

            PushUpMenu {
                id: pushUpMenu
                MenuItem {
                    id: menuItem
                    text: "Item"
                    onClicked: root.itemClicks++
                }
            }
        }
    }

    TestCase {
        name: "PushUpMenu"
        when: windowShown

        function cleanup() {
            pushUpMenu.hide()
            root.itemClicks = 0
        }

        function test_attachesToFlickable() {
            compare(flickable.pushUpMenu, pushUpMenu)
            compare(pushUpMenu.flickable, flickable)
            compare(pushUpMenu.parent, flickable.contentItem)
        }

        function test_sitsBelowContent() {
            // Content shorter than the view: the menu starts at the bottom of the view.
            compare(pushUpMenu.y, flickable.height)
            flickable.contentHeight = 1200
            compare(pushUpMenu.y, 1200)
            flickable.contentHeight = 300
        }

        function test_releaseOverItemEmitsClicked() {
            pushUpMenu.active = true
            pushUpMenu._highlightedItem = menuItem
            pushUpMenu._activate()
            compare(root.itemClicks, 1)
            verify(!pushUpMenu.active)
        }

        function test_dragRunsItem() {
            // A finger starts on the content and pushes up past the item; releasing runs it
            var x = flickable.width / 2
            var y = flickable.height - 100
            var steps = 20
            var distance = pushUpMenu.height + 200
            mousePress(flickable, x, y)
            for (var i = 1; i <= steps; ++i) {
                mouseMove(flickable, x, y - distance * i / steps)
                wait(20)
            }
            verify(pushUpMenu.active)
            mouseRelease(flickable, x, y - distance)
            compare(root.itemClicks, 1)
            verify(!pushUpMenu.active)
        }

        function test_showAndHide() {
            pushUpMenu.show()
            verify(pushUpMenu.active)
            verify(pushUpMenu.visible)
            compare(pushUpMenu._pull, pushUpMenu.height)
            pushUpMenu.hide()
            verify(!pushUpMenu.active)
            compare(pushUpMenu._pull, 0)
        }

        function test_pageNavigationProperties() {
            verify(page.backNavigation)
            // As in Silica, off without an attached page
            verify(!page.forwardNavigation)
            page.forwardNavigation = true
            verify(page.forwardNavigation)
        }
    }
}
