import QtQuick
import QtTest
import Sailfish.Silica

// pageStack stays valid in a page that was taken off the stack, as in Silica: harbour-ostos calls pageStack.clear()
// and then pageStack.push() in the same handler of the page
Item {
    id: root
    width: 480
    height: 800

    Component {
        id: firstPage
        Page { objectName: "first" }
    }

    Component {
        id: editPage
        Page {
            objectName: "edit"
            function done() {
                pageStack.clear()
                pageStack.push(firstPage)
            }
        }
    }

    ApplicationWindow {
        id: window
        anchors.fill: parent
        initialPage: firstPage
    }

    TestCase {
        name: "PageStackAfterClear"
        when: windowShown

        function test_clearThenPush() {
            tryCompare(window.pageStack, "busy", false)
            var page = window.pageStack.push(editPage)
            tryCompare(window.pageStack, "busy", false)
            compare(window.pageStack.depth, 2)
            page.done()
            tryCompare(window.pageStack, "busy", false)
            compare(window.pageStack.depth, 1)
            compare(window.pageStack.currentPage.objectName, "first")
        }
    }
}
