// SPDX-License-Identifier: LGPL-2.1-or-later
import QtQuick
import QtTest
import Sailfish.Silica

// harbour-sailhub: without an access token the first page clears the stack and pushes its setup wizard when it
// becomes active. StackView is still completing the first push then.
Item {
    id: root
    width: 480
    height: 800

    property bool wizardStarted

    Component {
        id: wizardPage
        Page {
            objectName: "wizard"
        }
    }
    Component {
        id: overviewPage
        Page {
            objectName: "overview"
            onStatusChanged: {
                if (status !== PageStatus.Active || root.wizardStarted)
                    return
                root.wizardStarted = true
                pageStack.clear()
                pageStack.push(wizardPage)
            }
        }
    }

    ApplicationWindow {
        id: window
        anchors.fill: parent
        initialPage: overviewPage
    }

    TestCase {
        name: "PageStackStatus"
        when: windowShown

        function test_pushFromStatusChanged() {
            verify(root.wizardStarted)
            tryVerify(function() {
                return window.pageStack.currentPage && window.pageStack.currentPage.objectName === "wizard"
            })
            compare(window.pageStack.depth, 1)
        }
    }
}
