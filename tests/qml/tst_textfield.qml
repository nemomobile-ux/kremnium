import QtQuick
import QtTest
import Sailfish.Silica

Item {
    id: root
    width: 480
    height: 800

    Column {
        width: parent.width

        TextField {
            id: labelOnly
            label: "Name"
        }
        TextField {
            id: withPlaceholder
            label: "Email"
            placeholderText: "name@example.com"
        }
        PasswordField {
            id: password
        }
        SearchField {
            id: search
        }
        // harbour-ownkeepass LockPage: one digit per field
        PasswordField {
            id: oneDigit
            maximumLength: 1
        }
    }

    TestCase {
        name: "TextField"
        when: windowShown

        // As in Silica, an empty field shows its label as the placeholder; the label above shows once there is text
        function test_labelAsPlaceholder() {
            compare(labelOnly._editor.placeholderText, "Name")
            var label = labelOnly.children[0].children[0]
            compare(label.text, "Name")
            compare(label.opacity, 0)
            labelOnly.text = "Joe"
            compare(label.opacity, 1)
            labelOnly.text = ""
        }

        function test_placeholderText() {
            compare(withPlaceholder._editor.placeholderText, "name@example.com")
            compare(withPlaceholder.children[0].children[0].opacity, 1)
        }

        // Silica's PasswordField and SearchField say what they are for
        function test_defaults() {
            compare(password.label, "Password")
            compare(password._editor.placeholderText, "Password")
            compare(password.echoMode, TextInput.Password)
            compare(search.placeholderText, "Search")
            verify(search.height >= Theme.itemSizeSmall)
        }

        // The text goes through to Nemo's field (focus is not tested: a focused Nemo TextField crashes
        // qmltestrunner at exit in NemoFocus)
        function test_text() {
            search.text = "c"
            compare(search.text, "c")
            withPlaceholder.text = "a@b"
            compare(withPlaceholder._editor.text, "a@b")
        }

        function test_maximumLength() {
            oneDigit.text = "12"
            compare(oneDigit.text, "1")
        }
    }
}
