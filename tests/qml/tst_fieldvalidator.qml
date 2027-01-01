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
            id: plainField
        }
        TextField {
            id: numberField
            validator: RegExpValidator { regExp: /^[0-9]+$/ }
        }
        SearchField {
            id: plainSearch
        }
        // As in harbour-unitconverter QuickSearchPage
        SearchField {
            id: letterSearch
            validator: RegExpValidator { regExp: /^[A-Za-z\s]+$/ }
        }
        SearchField {
            id: appSearch
            validator: RegExpValidator { regExp: /^[A-Za-z\s]+$/ }
            errorHighlight: text ? !acceptableInput : false
        }
        // As in the Sailfish component gallery SignInDialog: the app sets the rule
        TextField {
            id: ruleField
            acceptableInput: text.length > 3
        }
    }

    TestCase {
        name: "FieldValidator"
        when: windowShown

        function cleanup() {
            numberField.text = ""
            letterSearch.text = ""
            appSearch.text = ""
            ruleField.text = ""
        }

        function test_noValidator_data() {
            return [ { tag: "TextField", field: plainField }, { tag: "SearchField", field: plainSearch } ]
        }

        // The docs: acceptableInput is true if no validator has been set; errorHighlight is its inverse
        function test_noValidator(data) {
            compare(data.field.validator, null)
            verify(data.field.acceptableInput)
            verify(!data.field.errorHighlight)
            data.field.text = "any text 1"
            verify(data.field.acceptableInput)
            compare(data.field._editor.color, data.field.palette.primaryColor)
            data.field.text = ""
        }

        function test_validator_data() {
            return [ { tag: "TextField", field: numberField, good: "123", bad: "12a" },
                     { tag: "SearchField", field: letterSearch, good: "mass", bad: "m4ss" } ]
        }

        function test_validator(data) {
            var field = data.field
            field.text = data.good
            verify(field.acceptableInput)
            verify(!field.errorHighlight)
            compare(field._editor.color, field.palette.primaryColor)
            field.text = data.bad
            verify(!field.acceptableInput)
            verify(field.errorHighlight)
            // An invalid text is drawn in the error color
            compare(field._editor.color, field.palette.errorColor)
        }

        function test_appRule() {
            verify(!ruleField.acceptableInput)
            verify(ruleField.errorHighlight)
            ruleField.text = "user"
            verify(ruleField.acceptableInput)
            verify(!ruleField.errorHighlight)
        }

        function test_appBinding() {
            verify(!appSearch.errorHighlight)
            appSearch.text = "1"
            verify(!appSearch.acceptableInput)
            verify(appSearch.errorHighlight)
            appSearch.text = ""
            verify(!appSearch.errorHighlight)
        }
    }
}
