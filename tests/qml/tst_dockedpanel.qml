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
        Item {
            id: bottomFill
            anchors.fill: parent
        }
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
    // Content higher than the panel scrolls, as in a SilicaFlickable
    DockedPanel {
        id: tallPanel
        width: parent.width
        height: 100
        contentHeight: tallContent.height
        Column {
            id: tallContent
            width: parent.width
            Repeater {
                model: 4
                Rectangle { width: tallContent.width; height: 100; color: "red" }
            }
        }
    }
    // As in cooktimer DishInfoPanel
    DockedPanel {
        id: fitPanel
        width: parent.width
        height: 100
        contentHeight: height
        MouseArea {
            id: fitArea
            anchors.fill: parent
        }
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

        // The default of a Flickable: the size of the content is not set
        function test_contentSizeDefault() {
            compare(bottomPanel.contentHeight, -1)
            compare(bottomPanel.contentWidth, -1)
            // The content fills the panel
            compare(bottomFill.width, bottomPanel.width)
            compare(bottomFill.height, bottomPanel.height)
        }

        function test_tallContentScrolls() {
            tallPanel.open = true
            compare(tallPanel.contentHeight, 400)
            var start = tallContent.mapToItem(tallPanel, 0, 0).y
            compare(start, 0)
            mouseDrag(tallPanel, tallPanel.width / 2, 90, 0, -80)
            tryVerify(function() { return tallContent.mapToItem(tallPanel, 0, 0).y < -30 })
            tallPanel.open = false
        }

        function test_fittingContentStays() {
            fitPanel.open = true
            compare(fitArea.height, 100)
            compare(fitArea.width, fitPanel.width)
            mouseDrag(fitPanel, fitPanel.width / 2, 90, 0, -80)
            wait(100)
            compare(fitArea.mapToItem(fitPanel, 0, 0).y, 0)
            fitPanel.open = false
        }
    }
}
