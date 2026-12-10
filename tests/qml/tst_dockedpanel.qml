import QtQuick
import QtTest
import Sailfish.Silica

Item {
    id: root
    width: 480
    height: 800

    DockedPanel {
        id: bottomPanel
        width: parent.width
        height: 100
    }
    DockedPanel {
        id: topPanel
        width: parent.width
        height: 100
        dock: Dock.Top
    }
    DockedPanel {
        id: rightPanel
        width: 80
        height: parent.height
        dock: Dock.Right
    }

    TestCase {
        name: "DockedPanel"
        when: windowShown

        // A closed panel covered the top of the page (the page header)
        function test_closedIsHidden() {
            verify(!bottomPanel.visible)
            verify(!topPanel.visible)
            compare(bottomPanel.visibleSize, 0)
        }

        function test_openAtDockEdge() {
            bottomPanel.open = true
            topPanel.open = true
            rightPanel.open = true
            verify(bottomPanel.visible)
            compare(bottomPanel.y, root.height - 100)
            compare(topPanel.y, 0)
            compare(rightPanel.x, root.width - 80)
            compare(bottomPanel.visibleSize, 100)
            bottomPanel.hide()
            verify(!bottomPanel.visible)
        }
    }
}
