import QtQuick
import QtTest
import Sailfish.Silica

// A Dialog emits opened() once when it is pushed, as in Silica (harbour-ostos fills its edit page in onOpened)
Item {
    id: root
    width: 480
    height: 800

    Component {
        id: mainDialog
        Dialog {
            objectName: "main"
            property int openedCount: 0
            onOpened: openedCount++
        }
    }

    Component {
        id: pushedDialog
        Dialog {
            property int openedCount: 0
            onOpened: openedCount++
        }
    }

    Component {
        id: plainPage
        Page { }
    }

    ApplicationWindow {
        id: window
        anchors.fill: parent
        initialPage: mainDialog
    }

    TestCase {
        name: "DialogOpened"
        when: windowShown

        function test_initialPage() {
            tryCompare(window.pageStack, "busy", false)
            compare(window.pageStack.currentPage.objectName, "main")
            compare(window.pageStack.currentPage.openedCount, 1)
        }

        function test_pushedOnceOnly() {
            var dialog = window.pageStack.push(pushedDialog)
            tryCompare(window.pageStack, "busy", false)
            compare(dialog.openedCount, 1)
            // Back from a page on top of it: no second opened()
            window.pageStack.push(plainPage)
            tryCompare(window.pageStack, "busy", false)
            window.pageStack.pop()
            tryCompare(window.pageStack, "busy", false)
            compare(window.pageStack.currentPage, dialog)
            compare(dialog.openedCount, 1)
            window.pageStack.pop()
            tryCompare(window.pageStack, "busy", false)
        }
    }
}
