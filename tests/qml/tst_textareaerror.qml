import QtQuick
import QtTest
import Sailfish.Silica

Item {
    width: 480
    height: 800

    Column {
        width: parent.width
        TextArea {
            id: plainArea
        }
        // An app's own error rule
        TextArea {
            id: errorArea
            errorHighlight: text.length > 10
        }
        // An app's own acceptableInput rule, as on a TextField
        TextArea {
            id: ruleArea
            acceptableInput: text.length <= 10
        }
    }

    TestCase {
        name: "TextAreaError"
        when: windowShown

        function cleanup() {
            plainArea.text = ""
            errorArea.text = ""
            ruleArea.text = ""
        }

        function test_default() {
            plainArea.text = "any text 1"
            verify(plainArea.acceptableInput)
            verify(!plainArea.errorHighlight)
            compare(plainArea._editor.color, plainArea.palette.primaryColor)
        }

        // An error highlight draws the text in the error color, as on a TextField
        function test_errorHighlight() {
            errorArea.text = "short"
            compare(errorArea._editor.color, errorArea.palette.primaryColor)
            errorArea.text = "a text that is too long"
            verify(errorArea.errorHighlight)
            compare(errorArea._editor.color, errorArea.palette.errorColor)
        }

        function test_acceptableInput() {
            ruleArea.text = "short"
            verify(!ruleArea.errorHighlight)
            ruleArea.text = "a text that is too long"
            verify(!ruleArea.acceptableInput)
            verify(ruleArea.errorHighlight)
            compare(ruleArea._editor.color, ruleArea.palette.errorColor)
        }
    }
}
