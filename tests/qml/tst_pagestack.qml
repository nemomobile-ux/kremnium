import QtQuick
import QtTest
import Sailfish.Silica

Item {
    id: root
    width: 480
    height: 800

    Component {
        id: firstPage
        Page { }
    }
    Component {
        id: otherPage
        Page { }
    }

    ApplicationWindow {
        id: window
        anchors.fill: parent
        initialPage: firstPage
    }

    TestCase {
        name: "PageStack"
        when: windowShown

        function test_failedPushKeepsStack() {
            // A page that fails to load must not leave an empty entry: the next page would show the first one through it
            var first = window.pageStack.currentPage
            ignoreWarning(new RegExp(".*NoSuchType is not a type.*"))
            var item = window.pageStack.push(Qt.resolvedUrl("data/BrokenPage.qml"))
            compare(item, null)
            compare(window.pageStack.depth, 1)
            compare(window.pageStack.currentPage, first)

            window.pageStack.push(otherPage)
            tryCompare(window.pageStack, "busy", false)
            compare(window.pageStack.depth, 2)
            tryCompare(first, "visible", false)
            window.pageStack.pop()
            tryCompare(window.pageStack, "depth", 1)
        }
    }
}
