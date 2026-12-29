import QtQuick
import QtTest
import Sailfish.Silica

// As in Silica, the first page has no page to go back to, so a sideways drag stays with its content
// (harbour-papocchio draws on a Canvas with a MouseArea that fills the page)
Item {
    id: root
    width: 480
    height: 800

    property int canceled: 0
    property real lastX: 0

    Component {
        id: drawingPage
        Page {
            MouseArea {
                anchors.fill: parent
                onMouseXChanged: root.lastX = mouseX
                onCanceled: root.canceled++
            }
        }
    }

    ApplicationWindow {
        id: window
        anchors.fill: parent
        initialPage: drawingPage
    }

    TestCase {
        name: "FirstPageDrag"
        when: windowShown

        function test_dragRightStaysWithContent() {
            tryCompare(window.pageStack, "depth", 1)
            mousePress(window, 100, 400)
            for (var moved = 10; moved <= 300; moved += 10)
                mouseMove(window, 100 + moved, 400, 10, Qt.LeftButton)
            mouseRelease(window, 400, 400)
            compare(root.canceled, 0)
            compare(root.lastX, 400)
            compare(window.pageStack.currentPage.x, 0)
        }
    }
}
