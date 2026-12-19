import QtQuick
import QtTest
import Sailfish.Silica

Item {
    id: root
    width: 480
    height: 800

    property int clicks: 0

    Column {
        width: parent.width

        TextField {
            id: field
            label: "Address"
            EnterKey.onClicked: root.clicks++
        }
        TextField {
            id: disabledField
            label: "Disabled"
            EnterKey.enabled: false
            EnterKey.onClicked: root.clicks++
        }
    }

    TestCase {
        name: "EnterKey"
        when: windowShown

        function init() {
            root.clicks = 0
        }

        // Apps run their action from EnterKey.onClicked: the Return key must reach it
        function test_returnClicksEnterKey() {
            field.forceActiveFocus()
            keyClick(Qt.Key_Return)
            compare(root.clicks, 1)
            keyClick(Qt.Key_Enter)
            compare(root.clicks, 2)
        }

        function test_disabledEnterKey() {
            disabledField.forceActiveFocus()
            keyClick(Qt.Key_Return)
            compare(root.clicks, 0)
        }
    }
}
