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

    Component {
        id: attachedPageWithText
        Page {
            objectName: "attached"
            property string text
        }
    }

    Component {
        id: noForwardPage
        Page { forwardNavigation: false }
    }

    // harbour-foilnotes attaches its second page when the first one is active and cannot go forward yet
    Component {
        id: attachingPage
        Page {
            objectName: "attaching"
            onStatusChanged: {
                if (status === PageStatus.Active && !forwardNavigation)
                    window.pageStack.pushAttached(attachedPage)
            }
        }
    }

    ApplicationWindow {
        id: window
        anchors.fill: parent
        initialPage: firstPage
    }

    TestCase {
        name: "ForwardSwipe"
        when: windowShown

        function init() {
            tryVerify(function() { return window.pageStack.currentPage !== null })
        }

        function cleanup() {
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

        // harbour-spokentimer passes its settings and timer to the attached settings page
        function test_attachedPageGetsProperties() {
            window.pageStack.pushAttached(attachedPageWithText, { text: "passed" })
            mouseDrag(window, 360, 300, -250, 0)
            tryCompare(window.pageStack, "depth", 2)
            compare(window.pageStack.currentPage.text, "passed")
        }

        function test_rightSwipeStays() {
            window.pageStack.pushAttached(attachedPage)
            mouseDrag(window, 120, 300, 250, 0)
            wait(100)
            compare(window.pageStack.depth, 1)
        }

        function test_forwardNavigationOff() {
            window.pageStack.push(noForwardPage, {}, PageStackAction.Immediate)
            window.pageStack.pushAttached(attachedPage)
            mouseDrag(window, 360, 300, -250, 0)
            wait(100)
            compare(window.pageStack.depth, 2)
        }

        function test_forwardNavigationFollowsAttachedPage() {
            var page = window.pageStack.currentPage
            verify(!page.forwardNavigation)
            window.pageStack.pushAttached(attachedPage)
            verify(page.forwardNavigation)
            window.pageStack.popAttached()
            verify(!page.forwardNavigation)
        }

        function test_attachedPageStaysAfterBack() {
            window.pageStack.pushAttached(attachedPage)
            mouseDrag(window, 360, 300, -250, 0)
            tryCompare(window.pageStack, "depth", 2)
            window.pageStack.pop(undefined, PageStackAction.Immediate)
            tryCompare(window.pageStack, "depth", 1)
            // Not a double click
            wait(500)
            mouseDrag(window, 360, 300, -250, 0)
            tryCompare(window.pageStack, "depth", 2)
            compare(window.pageStack.currentPage.objectName, "attached")
        }

        function test_pageAttachesWhenActive() {
            window.pageStack.push(attachingPage, {}, PageStackAction.Immediate)
            tryCompare(window.pageStack, "busy", false)
            tryVerify(function() { return window.pageStack.currentPage.forwardNavigation })
            mouseDrag(window, 360, 300, -250, 0)
            tryCompare(window.pageStack, "depth", 3)
            compare(window.pageStack.currentPage.objectName, "attached")
        }
    }
}
