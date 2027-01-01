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

    // Half the width, as in a Row of two: at a large scale (Display > Scaling 2) the texts are this long
    ComboBox {
        id: narrowComboBox
        y: 600
        width: 200
        label: "A long label of a narrow combo box"
        description: "A description that is wider than the combo box"
        menu: ContextMenu {
            MenuItem { text: "A long value of a narrow combo box" }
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

        // Long texts stay inside the combo box: the label and the value end with an ellipsis, the description wraps
        function test_longTextFits() {
            var column = null
            for (var c = 0; c < narrowComboBox.children.length; c++) {
                if (narrowComboBox.children[c] instanceof Column) {
                    column = narrowComboBox.children[c]
                }
            }
            var right = narrowComboBox.width - Theme.horizontalPageMargin
            for (var i = 0; i < 3; i++) {
                var label = column.children[i]
                verify(label.implicitWidth > right - column.x, "text " + i + " is long")
                verify(label.mapToItem(narrowComboBox, label.width, 0).x <= right, "text " + i + " fits")
            }
            verify(column.children[0].truncated)
            verify(column.children[1].truncated)
            verify(column.children[2].lineCount > 1)
            verify(narrowComboBox.height >= column.y + column.height)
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
