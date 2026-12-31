import QtQuick
import QtTest
import Sailfish.Silica

// A horizontal SilicaListView scrolls sideways; with SnapOneItem a swipe turns one page and with StrictlyEnforceRange
// that page is the current item (harbour-books book pages)
Item {
    id: root
    width: 480
    height: 400

    SilicaListView {
        id: view
        anchors.fill: parent
        orientation: ListView.Horizontal
        snapMode: ListView.SnapOneItem
        highlightRangeMode: ListView.StrictlyEnforceRange
        preferredHighlightBegin: 0
        preferredHighlightEnd: width
        spacing: 10
        model: 5
        delegate: Rectangle {
            width: view.width
            height: view.height
            color: index % 2 ? "gray" : "white"
        }
    }

    TestCase {
        name: "ListViewHorizontal"
        when: windowShown

        function init() {
            view.contentX = 0
        }

        // In steps, so that the flickable starts a drag
        function swipe(x, dx) {
            mousePress(view, x, 200)
            for (let i = 1; i <= 10; i++)
                mouseMove(view, x + dx * i / 10, 200)
            mouseRelease(view, x + dx, 200)
        }

        function test_flicksSideways() {
            compare(view.flickableDirection, Flickable.HorizontalFlick)
            compare(view.contentWidth, 5 * 480 + 4 * 10)
            compare(view.contentHeight, 400)
        }

        function test_swipeTurnsOnePage() {
            swipe(400, -200)
            tryCompare(view, "contentX", 490)
            compare(view.currentIndex, 1)
            swipe(400, -200)
            tryCompare(view, "contentX", 980)
            compare(view.currentIndex, 2)
            compare(view.currentItem.ListView.isCurrentItem, true)
            swipe(100, 200)
            tryCompare(view, "contentX", 490)
            compare(view.currentIndex, 1)
        }

        function test_shortSwipeStays() {
            swipe(400, -40)
            tryCompare(view, "contentX", 0)
        }
    }
}
