// SPDX-License-Identifier: LGPL-2.1-or-later
import QtQuick
import QtTest
import Sailfish.Silica

Item {
    id: root
    width: 480
    height: 800

    // silicacomponentgallery PalettePage: a MiniComboBox as the label of a field
    TextField {
        id: field
        width: parent.width
        placeholderText: "Field with inline combo box"
        labelComponent: Rectangle {
            objectName: "label"
            width: 100
            height: 30
        }
    }

    // harbour-tooterb ConversationPage, harbour-barcode SearchHeader
    TextArea {
        id: area
        y: 200
        width: parent.width
        autoScrollEnabled: false
    }
    SearchField {
        id: search
        y: 400
        width: parent.width
        autoScrollEnabled: false
        inputMethodHints: Qt.ImhNoPredictiveText
    }

    function find(item, name) {
        for (var i = 0; i < item.children.length; i++) {
            var child = item.children[i]
            if (child.objectName === name || (name === "input" && child.cursorPosition !== undefined))
                return child
            var found = find(child, name)
            if (found)
                return found
        }
        return null
    }

    TestCase {
        name: "TextInputs"
        when: windowShown

        // The label component is created above the text, not over it
        function test_labelComponent() {
            var label = root.find(field, "label")
            verify(label)
            var input = root.find(field, "input")
            verify(input.mapToItem(field, 0, 0).y >= label.mapToItem(field, 0, label.height).y)
        }

        function test_autoScrollEnabled() {
            verify(!area.autoScrollEnabled)
            verify(!search.autoScrollEnabled)
            compare(search.inputMethodHints, Qt.ImhNoPredictiveText)
        }
    }
}
