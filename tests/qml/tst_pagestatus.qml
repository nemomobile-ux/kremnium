import QtQuick
import QtTest
import Sailfish.Silica

Item {
    id: root
    width: 480
    height: 800

    property var firstStates: []
    property var secondStates: []

    Component {
        id: firstPage
        Page {
            onStatusChanged: root.firstStates.push(status)
        }
    }
    Component {
        id: secondPage
        Page {
            onStatusChanged: root.secondStates.push(status)
        }
    }

    ApplicationWindow {
        id: window
        anchors.fill: parent
        initialPage: firstPage
    }

    TestCase {
        name: "PageStatus"
        when: windowShown

        function test_pushUsesSilicaValues() {
            // Apps load data on PageStatus.Activating and react to PageStatus.Active when the page is shown
            var first = window.pageStack.currentPage
            compare(first.status, PageStatus.Active)
            root.firstStates = []
            var second = window.pageStack.push(secondPage)
            tryCompare(second, "status", PageStatus.Active)
            compare(first.status, PageStatus.Inactive)
            verify(root.secondStates.indexOf(PageStatus.Activating) >= 0)
            verify(root.firstStates.indexOf(PageStatus.Deactivating) >= 0)
            window.pageStack.pop()
            tryCompare(first, "status", PageStatus.Active)
        }
    }
}
