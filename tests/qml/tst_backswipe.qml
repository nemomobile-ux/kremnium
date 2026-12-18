import QtQuick
import QtTest
import Sailfish.Silica

Item {
    id: root
    width: 480
    height: 800

    property int buttonClicks: 0

    Component {
        id: firstPage
        Page { }
    }

    Component {
        id: secondPage
        Page {
            property alias slider: slider
            property alias list: list

            Button {
                objectName: "button"
                y: 100
                anchors.horizontalCenter: parent.horizontalCenter
                text: "Button"
                onClicked: root.buttonClicks++
            }
            Slider {
                id: slider
                y: 200
                width: parent.width
                minimumValue: 0
                maximumValue: 100
                value: 0
            }
            SilicaListView {
                id: list
                y: 350
                width: parent.width
                height: 400
                model: 50
                delegate: ListItem {
                    Label { text: "Item " + index }
                }
            }
        }
    }

    Component {
        id: lockedPage
        Page { backNavigation: false }
    }

    ApplicationWindow {
        id: window
        anchors.fill: parent
        initialPage: firstPage
    }

    TestCase {
        name: "BackSwipe"
        when: windowShown

        function init() {
            root.buttonClicks = 0
            window.pageStack.push(secondPage, {}, PageStackAction.Immediate)
            tryCompare(window.pageStack, "depth", 2)
            tryCompare(window.pageStack, "busy", false)
        }

        function cleanup() {
            while (window.pageStack.depth > 1)
                window.pageStack.pop(undefined, PageStackAction.Immediate)
            tryCompare(window.pageStack, "busy", false)
        }

        // As in Silica, a swipe to the right anywhere on the page goes back, not only from the screen edge
        function test_swipeInsidePage() {
            mouseDrag(window, 120, 300, 250, 0)
            tryCompare(window.pageStack, "depth", 1)
        }

        function test_swipeOnListItem() {
            mouseDrag(window, 120, 500, 250, 0)
            tryCompare(window.pageStack, "depth", 1)
        }

        function test_shortSwipeStays() {
            mouseDrag(window, 120, 300, 40, 0)
            wait(100)
            compare(window.pageStack.depth, 2)
        }

        function test_leftSwipeStays() {
            mouseDrag(window, 360, 300, -250, 0)
            wait(100)
            compare(window.pageStack.depth, 2)
        }

        function test_verticalFlickStays() {
            var list = window.pageStack.currentPage.list
            mouseDrag(window, 240, 700, 0, -250)
            wait(100)
            compare(window.pageStack.depth, 2)
            verify(list.contentY > 0)
        }

        function test_tapStillClicks() {
            var button = findChild(window.pageStack.currentPage, "button")
            mouseClick(button)
            compare(root.buttonClicks, 1)
            compare(window.pageStack.depth, 2)
        }

        function test_sliderDragStays() {
            var slider = window.pageStack.currentPage.slider
            mouseDrag(slider, 60, slider.height / 4, 250, 0)
            wait(100)
            compare(window.pageStack.depth, 2)
            verify(slider.value > 0)
        }

        // Slow drag from x 120 to x 120 + dx: 3 px per 20 ms, so the release is not a flick
        function slowDrag(dx) {
            mousePress(window, 120, 300)
            for (var moved = 3; moved <= dx; moved += 3)
                mouseMove(window, 120 + moved, 300, 20, Qt.LeftButton)
        }

        // The page follows the finger and the previous page shows under it; a short drag slides the page back in
        function test_pageFollowsFinger() {
            var page = window.pageStack.currentPage
            slowDrag(60)
            verify(page.x > 20)
            verify(page.x <= 60)
            var previous = window.pageStack._backPreviousPage
            verify(previous)
            verify(previous.visible)
            mouseRelease(window, 180, 300)
            tryCompare(page, "x", 0)
            compare(window.pageStack.depth, 2)
            compare(window.pageStack.currentPage, page)
            // Hidden when the animation ends, which can be after x has reached 0
            tryCompare(previous, "visible", false)
        }

        // A slow drag past the threshold goes back on release
        function test_slowLongDragGoesBack() {
            slowDrag(240)
            mouseRelease(window, 360, 300)
            tryCompare(window.pageStack, "depth", 1)
            compare(window.pageStack.currentPage.x, 0)
        }

        function test_backNavigationOff() {
            window.pageStack.push(lockedPage, {}, PageStackAction.Immediate)
            tryCompare(window.pageStack, "depth", 3)
            mouseDrag(window, 120, 300, 250, 0)
            wait(100)
            compare(window.pageStack.depth, 3)
        }
    }
}
