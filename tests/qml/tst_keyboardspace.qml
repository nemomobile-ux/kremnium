// SPDX-License-Identifier: LGPL-2.1-or-later
import QtQuick
import QtTest
import Sailfish.Silica

// harbour-nfcinteractor, harbour-ownkeepass: the last text field of a page must not stay under the keyboard
Item {
    id: root
    width: 480
    height: 800

    Component {
        id: formPage
        Page {
            property alias flickable: flickable
            property alias fields: fields
            SilicaFlickable {
                id: flickable
                anchors.fill: parent
                contentHeight: column.height
                Column {
                    id: column
                    width: parent.width
                    Repeater {
                        id: fields
                        model: 12
                        TextField {
                            width: parent.width
                            label: "Field " + index
                        }
                    }
                }
            }
        }
    }

    ApplicationWindow {
        id: window
        anchors.fill: parent
        initialPage: formPage
    }

    TestCase {
        name: "KeyboardSpace"
        when: windowShown

        function bottomOf(item) {
            return item.mapToItem(root, 0, item.height).y
        }

        function cleanup() {
            window._keyboardHeight = 0
        }

        function test_pagesLeaveKeyboardSpace() {
            window._keyboardHeight = 300
            compare(window.pageStack.height, root.height - 300)
            window._keyboardHeight = 0
            compare(window.pageStack.height, root.height)
        }

        function test_bottomMargin() {
            window.bottomMargin = 100
            compare(window.pageStack.height, root.height - 100)
            window.bottomMargin = 0
        }

        function test_focusedFieldScrollsIntoView() {
            tryVerify(function() { return window.pageStack.currentPage !== null })
            var page = window.pageStack.currentPage
            var last = page.fields.itemAt(page.fields.count - 1)
            verify(page.flickable.contentHeight > root.height)
            last.forceActiveFocus()
            window._keyboardHeight = 300
            tryVerify(function() { return bottomOf(last) <= root.height - 300 })
            verify(bottomOf(last) > 0)
        }

        function test_focusChangeWithKeyboard() {
            var page = window.pageStack.currentPage
            page.flickable.contentY = 0
            page.fields.itemAt(0).forceActiveFocus()
            window._keyboardHeight = 300
            var last = page.fields.itemAt(page.fields.count - 2)
            last.forceActiveFocus()
            tryVerify(function() { return bottomOf(last) <= root.height - 300 })
        }
    }
}
