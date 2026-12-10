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

    ComboBox {
        id: selectedComboBox
        y: 200
        label: "Brightness"
        description: "A description below the value"
        currentIndex: 1
        menu: ContextMenu {
            MenuItem { text: "automatic" }
            MenuItem { text: "manual" }
        }
    }

    ComboBox {
        id: indexComboBox
        y: 400
        label: "Index"
        currentIndex: 2
        menu: ContextMenu {
            MenuItem { text: "zero" }
            MenuItem { text: "one" }
            MenuItem { text: "two" }
        }
    }

    SignalSpy {
        id: activatedSpy
        target: selectedComboBox
        signalName: "activated"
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

        // The current value is shown: the first item by default, else the item at currentIndex
        function test_value() {
            compare(comboBox.value, "First")
            compare(indexComboBox.value, "two")
            compare(indexComboBox.currentItem.text, "two")
        }

        // The label, the value and the description fit in the item
        function test_heightFitsText() {
            var column = selectedComboBox.children[2]
            verify(column.height > 0)
            verify(selectedComboBox.height >= column.y + column.height)
        }

        // A click opens the menu inside the combo box below the value; choosing an item closes it
        function test_chooseFromMenu() {
            var closedHeight = selectedComboBox.height
            mouseClick(selectedComboBox, 10, 10)
            var menu = selectedComboBox._menuItem
            tryCompare(menu, "visible", true)
            var first = menu.menuItems[0]
            tryVerify(function() { return selectedComboBox.height >= closedHeight + 2 * first.height })
            var pos = first.mapToItem(selectedComboBox, 0, 0)
            verify(pos.y >= closedHeight - 1)
            mouseClick(first)
            compare(selectedComboBox.value, "automatic")
            compare(selectedComboBox.currentIndex, 0)
            compare(activatedSpy.count, 1)
            tryCompare(menu, "visible", false)
            compare(selectedComboBox.height, closedHeight)
        }
    }
}
