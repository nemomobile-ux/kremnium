import QtQuick
import QtTest
import Sailfish.Silica

// As in Silica, a swipe to the left goes to the page attached with pushAttached (harbour-fahrplan2: the journey
// results next to the main page)
Item {
    id: root
    width: 480
    height: 800

    Component {
        id: firstPage
        Page { }
    }

    Component {
        id: attachedPage
        Page { objectName: "attached" }
    }

    ApplicationWindow {
        id: window
        anchors.fill: parent
        initialPage: firstPage
    }

    TestCase {
        name: "ForwardSwipe"
        when: windowShown

        function cleanup() {
            window.pageStack.currentPage.forwardNavigation = true
            while (window.pageStack.depth > 1)
                window.pageStack.pop(undefined, PageStackAction.Immediate)
            tryCompare(window.pageStack, "busy", false)
            window.pageStack.popAttached()
        }

        function test_leftSwipeGoesForward() {
            window.pageStack.pushAttached(attachedPage)
            mouseDrag(window, 360, 300, -250, 0)
            tryCompare(window.pageStack, "depth", 2)
            compare(window.pageStack.currentPage.objectName, "attached")
        }

        function test_rightSwipeStays() {
            window.pageStack.pushAttached(attachedPage)
            mouseDrag(window, 120, 300, 250, 0)
            wait(100)
            compare(window.pageStack.depth, 1)
        }

        function test_forwardNavigationOff() {
            window.pageStack.currentPage.forwardNavigation = false
            window.pageStack.pushAttached(attachedPage)
            mouseDrag(window, 360, 300, -250, 0)
            wait(100)
            compare(window.pageStack.depth, 1)
        }
    }
}
