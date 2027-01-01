import QtQuick
import QtTest
import Sailfish.Silica

Item {
    width: 480
    height: 800

    Column {
        width: parent.width
        TextField {
            id: looseField
            validator: IntValidator { bottom: 0; top: 999 }
        }
        TextField {
            id: strictField
            validator: IntValidator { bottom: 0; top: 999 }
            strictValidation: true
        }
        SearchField {
            id: looseSearch
            validator: RegExpValidator { regExp: /^[A-Za-z]+$/ }
        }
        SearchField {
            id: strictSearch
            validator: RegExpValidator { regExp: /^[A-Za-z]+$/ }
            strictValidation: true
        }
        TextField {
            id: plainField
        }
    }

    TestCase {
        name: "StrictValidation"
        when: windowShown

        function type(field, keys) {
            field.text = ""
            field.forceActiveFocus()
            for (var i = 0; i < keys.length; i++)
                keyClick(keys[i])
        }

        function test_default() {
            verify(!looseField.strictValidation)
            verify(!looseSearch.strictValidation)
            verify(!plainField.strictValidation)
        }

        // The Silica docs: without strict validation the user may type invalid characters and sees the error
        function test_loose_data() {
            return [ { tag: "TextField", field: looseField, keys: [Qt.Key_1, Qt.Key_A], bad: "1a", good: "1" },
                     { tag: "SearchField", field: looseSearch, keys: [Qt.Key_A, Qt.Key_1], bad: "a1", good: "a" } ]
        }

        function test_loose(data) {
            type(data.field, data.keys)
            compare(data.field.text, data.bad)
            verify(!data.field.acceptableInput)
            verify(data.field.errorHighlight)
            keyClick(Qt.Key_Backspace)
            compare(data.field.text, data.good)
            verify(data.field.acceptableInput)
            verify(!data.field.errorHighlight)
        }

        // With strict validation the invalid key press is blocked, as in plain Qt
        function test_strict_data() {
            return [ { tag: "TextField", field: strictField, keys: [Qt.Key_1, Qt.Key_A], good: "1" },
                     { tag: "SearchField", field: strictSearch, keys: [Qt.Key_A, Qt.Key_1], good: "a" } ]
        }

        function test_strict(data) {
            type(data.field, data.keys)
            compare(data.field.text, data.good)
            verify(data.field.acceptableInput)
        }

        // Switched at run time, the next key press follows the new mode
        function test_switch() {
            strictField.strictValidation = false
            type(strictField, [Qt.Key_1, Qt.Key_A])
            compare(strictField.text, "1a")
            strictField.strictValidation = true
            strictField.text = ""
            type(strictField, [Qt.Key_1, Qt.Key_A])
            compare(strictField.text, "1")
        }

        // Without a validator any text is accepted
        function test_noValidator() {
            type(plainField, [Qt.Key_1, Qt.Key_A])
            compare(plainField.text, "1a")
            verify(plainField.acceptableInput)
        }
    }
}
