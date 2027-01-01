// SPDX-License-Identifier: LGPL-2.1-or-later
import QtQuick
import QtTest
import Sailfish.Silica

// The initial page becomes active while the window loads. Its pageStack then has the functions of Silica's page stack
// too: harbour-spokentimer attaches its settings when pageStack.nextPage(page) is null, harbour-zollstock calls
// pageStack.pop(pageStack.previousPage()).
Item {
    id: root
    width: 480
    height: 800

    property var activeErrors: []
    property var activeNext: undefined
    property var activePrevious: undefined
    property var activeFound: undefined

    Component {
        id: attachedPage
        Page { objectName: "attached" }
    }

    Component {
        id: firstPage
        Page {
            id: page
            objectName: "first"
            onStatusChanged: {
                if (status !== PageStatus.Active || root.activeNext !== undefined)
                    return
                try {
                    root.activeNext = pageStack.nextPage(page)
                    root.activePrevious = pageStack.previousPage()
                    root.activeFound = pageStack.find(function(p) { return p === page })
                    pageStack.pop(pageStack.previousPage())
                    if (root.activeNext === null)
                        pageStack.pushAttached(attachedPage)
                } catch (e) {
                    root.activeErrors = root.activeErrors.concat([e.toString()])
                }
            }
        }
    }

    ApplicationWindow {
        id: window
        anchors.fill: parent
        initialPage: firstPage
    }

    TestCase {
        name: "InitialPageStack"
        when: windowShown

        function test_functionsWhileTheFirstPageActivates() {
            tryVerify(function() { return root.activeNext !== undefined || root.activeErrors.length > 0 })
            compare(root.activeErrors, [])
            compare(root.activeNext, null, "nothing above the first page")
            compare(root.activePrevious, null, "nothing below the first page")
            compare(root.activeFound.objectName, "first")
            compare(window.pageStack.depth, 1)
        }

        function test_attachedPageIsOneSwipeAway() {
            tryCompare(window.pageStack, "busy", false)
            mouseDrag(window, 360, 300, -250, 0)
            tryCompare(window.pageStack, "depth", 2)
            compare(window.pageStack.currentPage.objectName, "attached")
            window.pageStack.pop(undefined, PageStackAction.Immediate)
            tryCompare(window.pageStack, "depth", 1)
        }
    }
}
