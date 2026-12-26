// SPDX-License-Identifier: LGPL-2.1-or-later
import QtQuick
import QtTest
import Sailfish.Silica

// The window is the root, as in an app: Page.pageStack looks for it among the roots of the window
ApplicationWindow {
    id: window
    width: 480
    height: 800
    initialPage: Qt.resolvedUrl("data/relative/FirstPage.qml")

    TestCase {
        name: "PageStackRelativeUrl"
        when: windowShown

        // harbour-counter pushes "SettingsPage.qml" from a page in the same folder
        function test_relativeToPage() {
            tryCompare(window.pageStack.currentPage, "objectName", "first")
            window.pageStack.currentPage.openSecond()
            tryCompare(window.pageStack, "busy", false)
            compare(window.pageStack.currentPage.objectName, "second")
            window.pageStack.pop()
            tryCompare(window.pageStack, "depth", 1)
        }

        // A push from the file with the ApplicationWindow
        function test_relativeToMainFile() {
            tryCompare(window.pageStack.currentPage, "objectName", "first")
            window.pageStack.push("data/relative/SecondPage.qml")
            tryCompare(window.pageStack, "busy", false)
            compare(window.pageStack.currentPage.objectName, "second")
            window.pageStack.pop()
            tryCompare(window.pageStack, "depth", 1)
        }
    }
}
