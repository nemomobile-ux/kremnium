// SPDX-License-Identifier: LGPL-2.1-or-later
import QtQuick
import QtTest
import Sailfish.Silica
import "data/relative"

// harbour-barcode declares its first page in the main file; the page's own file pushes a page of its folder
ApplicationWindow {
    id: window
    width: 480
    height: 800
    initialPage: Component {
        FirstPage { }
    }

    TestCase {
        name: "PageStackCallerUrl"
        when: windowShown

        function test_relativeToCallerFile() {
            tryCompare(window.pageStack.currentPage, "objectName", "first")
            window.pageStack.currentPage.openSecond()
            tryCompare(window.pageStack, "busy", false)
            compare(window.pageStack.currentPage.objectName, "second")
        }
    }
}
