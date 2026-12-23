import QtQuick
import QtTest
import Sailfish.Silica

// In Silica the text fields are focus scopes: the field has activeFocus while its text is edited. Apps react to it,
// e.g. harbour-fahrplan2 shows the station search results only when its SearchField has activeFocus.
Item {
    id: root
    width: 480
    height: 800

    Column {
        width: parent.width

        TextField { id: textField; label: "Name" }
        SearchField { id: searchField }
        TextArea { id: textArea }
        Item { id: other; width: 10; height: 10 }
    }

    TestCase {
        name: "TextFieldFocus"
        when: windowShown

        // A focused Nemo field makes qmltestrunner crash at exit (NemoFocus): give the focus back to a plain item
        function cleanup() {
            other.forceActiveFocus()
        }

        function test_activeFocus_data() {
            return [
                { tag: "TextField", field: textField },
                { tag: "SearchField", field: searchField },
                { tag: "TextArea", field: textArea }
            ]
        }

        function test_activeFocus(data) {
            data.field.forceActiveFocus()
            verify(data.field.activeFocus, "forceActiveFocus")
            other.forceActiveFocus()
            verify(!data.field.activeFocus, "focus elsewhere")
            mouseClick(data.field, data.field.width / 2, data.field.height / 2)
            tryVerify(function() { return data.field.activeFocus }, 1000, "a tap in the field")
        }

        // The editor of an empty TextArea is higher than its line of text: a tap below the line focuses it too
        function test_tapBelowTextAreaLine() {
            other.forceActiveFocus()
            mouseClick(textArea, textArea.width / 2, textArea.height - Theme.paddingMedium - 2)
            tryVerify(function() { return textArea.activeFocus }, 1000, "a tap below the line")
        }
    }
}
