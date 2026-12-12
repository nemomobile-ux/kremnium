import QtQuick 2.0
import QtTest 1.0
import Sailfish.Silica 1.0

Item {
    id: root
    width: 480
    height: 800

    property int topClicks: 0
    property int bottomClicks: 0
    property int bottomDelayedClicks: 0

    Page {
        anchors.fill: parent

        SilicaFlickable {
            id: flickable
            anchors.fill: parent
            contentHeight: 300

            PullDownMenu {
                id: pullDownMenu
                MenuItem {
                    id: topItem
                    text: "Top"
                    onClicked: root.topClicks++
                }
                MenuItem {
                    id: bottomItem
                    text: "Bottom"
                    onClicked: root.bottomClicks++
                    onDelayedClick: root.bottomDelayedClicks++
                }
            }
        }
    }

    TestCase {
        name: "PullDownMenu"
        when: windowShown

        function cleanup() {
            pullDownMenu.hide()
            root.topClicks = 0
            root.bottomClicks = 0
            root.bottomDelayedClicks = 0
        }

        function test_shortPullHighlightsBottomItem() {
            // Only the lower part of the menu is visible after a short pull
            pullDownMenu.active = true
            flickable.contentY = -Theme.itemSizeSmall * 0.8
            compare(pullDownMenu._highlightedItem, bottomItem)
        }

        function test_fullPullStaysOpen() {
            // Released at full pull: the menu stays open and nothing runs; a tap runs the item and closes the menu
            pullDownMenu.active = true
            flickable.contentY = -pullDownMenu.height
            pullDownMenu._release()
            verify(pullDownMenu.active)
            verify(pullDownMenu._open)
            compare(flickable.topMargin, pullDownMenu.height)
            compare(root.topClicks + root.bottomClicks, 0)
            topItem.clicked(null)
            compare(root.topClicks, 1)
            verify(!pullDownMenu.active)
            compare(flickable.topMargin, 0)
        }

        function test_fullDragStaysOpen() {
            // A finger starts on the content (contentY 0) and pulls past the whole menu
            var x = flickable.width / 2
            var y = 100
            var steps = 20
            var distance = pullDownMenu.height * 2 + 100
            mousePress(flickable, x, y)
            for (var i = 1; i <= steps; ++i) {
                mouseMove(flickable, x, y + distance * i / steps)
                wait(20)
            }
            verify(pullDownMenu.active)
            mouseRelease(flickable, x, y + distance)
            verify(pullDownMenu._open)
            compare(root.topClicks + root.bottomClicks, 0)
        }

        function test_releaseOverItemEmitsClicked() {
            // Apps react to onClicked (and some to onDelayedClick) of the item chosen by releasing the pull
            pullDownMenu.active = true
            flickable.contentY = -Theme.itemSizeSmall * 0.8
            pullDownMenu._release()
            compare(root.bottomClicks, 1)
            compare(root.bottomDelayedClicks, 1)
            compare(root.topClicks, 0)
            verify(!pullDownMenu.active)
        }
    }
}
