import QtQuick
import QtTest
import Sailfish.Silica

Item {
    id: root
    width: 480
    height: 800

    // A main page that is a Dialog, as in harbour-ostos: a swipe to the left opens the next page, a swipe to the right
    // does nothing (backNavigation: false)
    Component {
        id: mainDialog
        Dialog {
            objectName: "main"
            backNavigation: false
            acceptDestination: nextPage
            acceptDestinationAction: PageStackAction.Push
            acceptDestinationProperties: ({ "objectName": "next" })
        }
    }
    Component {
        id: nextPage
        Page { }
    }
    Component {
        id: replacingDialog
        Dialog {
            objectName: "replacing"
            acceptDestination: nextPage
            acceptDestinationAction: PageStackAction.Replace
        }
    }

    ApplicationWindow {
        id: window
        anchors.fill: parent
        initialPage: mainDialog
    }

    TestCase {
        name: "DialogDestination"
        when: windowShown

        function cleanup() {
            while (window.pageStack.depth > 1)
                window.pageStack.pop(undefined, PageStackAction.Immediate)
            tryCompare(window.pageStack, "busy", false)
        }

        function test_acceptPushesDestination() {
            var main = window.pageStack.currentPage
            compare(main.objectName, "main")
            main.accept()
            tryCompare(window.pageStack, "depth", 2)
            compare(window.pageStack.currentPage.objectName, "next")
            compare(main.acceptDestinationInstance, window.pageStack.currentPage)
        }

        function test_swipes() {
            var main = window.pageStack.currentPage
            // To the right: no reject, the main page stays
            mouseDrag(main, 120, 400, 250, 0)
            tryCompare(window.pageStack, "busy", false)
            compare(window.pageStack.depth, 1)
            compare(window.pageStack.currentPage, main)
            // To the left: the destination is pushed on top of the main page
            mouseDrag(main, 360, 400, -250, 0)
            tryCompare(window.pageStack, "depth", 2)
            compare(window.pageStack.currentPage.objectName, "next")
        }

        function test_forwardNavigationOff() {
            var main = window.pageStack.currentPage
            main.forwardNavigation = false
            mouseDrag(main, 360, 400, -250, 0)
            tryCompare(window.pageStack, "busy", false)
            compare(window.pageStack.depth, 1)
            main.forwardNavigation = true
        }

        function test_acceptReplaces() {
            var dialog = window.pageStack.push(replacingDialog)
            tryCompare(window.pageStack, "busy", false)
            compare(window.pageStack.depth, 2)
            dialog.accept()
            tryCompare(window.pageStack, "busy", false)
            compare(window.pageStack.depth, 2)
            verify(window.pageStack.currentPage.objectName !== "replacing")
        }
    }
}
