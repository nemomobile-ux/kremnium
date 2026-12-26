// SPDX-License-Identifier: LGPL-2.1-or-later
import QtQuick
import QtTest
import Sailfish.Silica

// The window is the root: Page.pageStack finds the ApplicationWindow among the window's root items
ApplicationWindow {
    id: window
    width: 480
    height: 800

    // harbour-fahrplan2 MainPage: attaches the results page when the first page becomes active
    initialPage: Component {
        Page {
            id: mainPage
            objectName: "main"
            onStatusChanged: {
                if (status === PageStatus.Active)
                    pageStack.pushAttached(resultsPage)
            }
        }
    }

    Component {
        id: resultsPage
        Page { objectName: "results" }
    }

    // harbour-sailmines: a board that scrolls only sideways, with buttons on it
    Component {
        id: boardPage
        Page {
            property alias board: board
            Flickable {
                id: board
                anchors.fill: parent
                contentWidth: width * 2
                contentHeight: height
                Grid {
                    columns: 10
                    Repeater {
                        model: 100
                        MouseArea {
                            width: 80
                            height: 80
                        }
                    }
                }
            }
        }
    }

    function findIndicator(item) {
        for (var i = 0; i < item.children.length; i++) {
            var child = item.children[i]
            if (child.objectName === "forwardIndicator")
                return child
            var found = findIndicator(child)
            if (found)
                return found
        }
        return null
    }

    TestCase {
        name: "PageNavigation"
        when: windowShown

        function test_1_attachedFromInitialPage() {
            tryVerify(function() { return window.pageStack.currentPage !== null })
            var page = window.pageStack.currentPage
            compare(page.objectName, "main")
            tryVerify(function() { return page.forwardNavigation })
            verify(page.canNavigateForward)
            mouseDrag(window, 360, 300, -250, 0)
            tryCompare(window.pageStack, "depth", 2)
            compare(window.pageStack.currentPage.objectName, "results")
            window.pageStack.pop(undefined, PageStackAction.Immediate)
            tryCompare(window.pageStack, "busy", false)
        }

        // As in Silica, a hint shows that a page is attached; canNavigateForward stops the swipe and hides it
        function test_2_indicator() {
            var page = window.pageStack.currentPage
            var indicator = window.findIndicator(page)
            verify(indicator)
            tryVerify(function() { return indicator.visible })
            verify(indicator.width > 0)
            compare(indicator.x, page.width - indicator.width / 2)
            page.canNavigateForward = false
            verify(!indicator.visible)
            wait(500)
            mouseDrag(window, 360, 300, -250, 0)
            wait(300)
            compare(window.pageStack.depth, 1)
            page.canNavigateForward = true
            verify(indicator.visible)
            window.pageStack.popAttached()
            verify(!indicator.visible)
        }

        // The back swipe leaves the drag to content that scrolls sideways
        function test_3_sidewaysFlickablePans() {
            var page = window.pageStack.push(boardPage, {}, PageStackAction.Immediate)
            tryCompare(window.pageStack, "busy", false)
            mouseDrag(window, 400, 300, -250, 0)
            tryVerify(function() { return page.board.contentX > 100 })
            page.board.contentX = 200
            mouseDrag(window, 300, 300, 150, 0)
            wait(300)
            compare(window.pageStack.depth, 2)
            verify(page.board.contentX < 200)
        }
    }
}
