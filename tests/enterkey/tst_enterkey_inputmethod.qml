import QtQuick
import QtTest
import Sailfish.Silica

Item {
    id: root
    width: 480
    height: 800

    property bool canSave: false

    Column {
        width: parent.width

        TextField {
            id: plainField
            label: "Name"
        }
        TextField {
            id: field
            label: "Price"
            EnterKey.iconSource: "image://theme/icon-m-add"
            EnterKey.enabled: root.canSave
        }
        TextArea {
            id: area
            label: "Note"
            EnterKey.iconSource: "image://theme/icon-m-enter-next"
            EnterKey.highlighted: true
        }
        SearchField {
            id: searchField
            EnterKey.iconSource: "image://theme/icon-m-search"
            EnterKey.enabled: text.length > 2
        }
    }

    TestCase {
        name: "EnterKeyInputMethod"
        when: windowShown

        function init() {
            root.canSave = false
        }

        // A field without EnterKey settings keeps the default key of the keyboard
        function test_defaultEnterKey() {
            plainField.forceActiveFocus()
            var extensions = maliit.extensions()
            compare(extensions.enterKeyEnabled, true)
            compare(extensions.enterKeyHighlighted, false)
            compare(String(extensions.enterKeyIconSource), "")
            compare(extensions.enterKeyText, "")
        }

        // harbour-budgetbook: the add icon, and the key is enabled only when the item can be added
        function test_iconAndEnabled() {
            field.forceActiveFocus()
            var extensions = maliit.extensions()
            compare(String(extensions.enterKeyIconSource), "image://theme/icon-m-add")
            compare(extensions.enterKeyEnabled, false)

            root.canSave = true
            compare(maliit.extensions().enterKeyEnabled, true)
        }

        function test_textArea() {
            area.forceActiveFocus()
            var extensions = maliit.extensions()
            compare(String(extensions.enterKeyIconSource), "image://theme/icon-m-enter-next")
            compare(extensions.enterKeyHighlighted, true)
            compare(extensions.enterKeyEnabled, true)
        }

        // harbour-sailhub: search only with three letters
        function test_searchField() {
            searchField.text = ""
            searchField.forceActiveFocus()
            var extensions = maliit.extensions()
            compare(String(extensions.enterKeyIconSource), "image://theme/icon-m-search")
            compare(extensions.enterKeyEnabled, false)

            searchField.text = "nemo"
            compare(maliit.extensions().enterKeyEnabled, true)
        }
    }
}
