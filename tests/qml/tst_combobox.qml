import QtQuick
import QtTest
import Sailfish.Silica

Item {
    id: root
    width: 480
    height: 800

    ComboBox {
        id: comboBox
        label: "Shop"
        menu: ContextMenu {
            MenuItem { text: "First" }
            MenuItem { text: "Second" }
        }
    }

    SignalSpy {
        id: clickedSpy
        target: comboBox
        signalName: "clicked"
    }

    TestCase {
        name: "ComboBox"
        when: windowShown

        // Silica's ComboBox is a BackgroundItem (MouseArea): apps use its signals and properties.
        function test_mouseAreaApi() {
            verify(comboBox.entered !== undefined)
            verify(comboBox.pressed !== undefined)
            verify(comboBox.highlighted !== undefined)
            compare(comboBox.enabled, true)
        }

        function test_click() {
            mouseClick(comboBox)
            compare(clickedSpy.count, 1)
        }
    }
}
