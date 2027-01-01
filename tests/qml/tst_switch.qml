// SPDX-License-Identifier: LGPL-2.1-or-later
import QtQuick
import QtTest
import Sailfish.Silica

// Switch shows its icon (as in the component gallery's ButtonPage), IconTextSwitch too; the knob of a Switch
// follows the palette, so it can be seen with Dark on light
Item {
    id: root
    width: 480
    height: 800

    Column {
        Switch {
            id: iconSwitch
            icon.source: "image://theme/icon-m-add"
        }
        Switch {
            id: plainSwitch
        }
        IconTextSwitch {
            id: iconTextSwitch
            text: "Icon text switch"
            icon.source: "image://theme/icon-m-add"
        }
        TextSwitch {
            id: textSwitch
            text: "Text switch"
        }
        SilicaItem {
            width: 200
            height: darkSwitch.height
            palette.colorScheme: Theme.DarkOnLight
            Switch {
                id: darkSwitch
            }
        }
    }

    TestCase {
        name: "Switch"
        when: windowShown

        function test_switchIcon() {
            tryCompare(iconSwitch.icon, "status", Image.Ready)
            verify(iconSwitch.icon.visible, "visible")
            verify(iconSwitch.icon.width > 0 && iconSwitch.icon.height > 0, "size")
            verify(iconSwitch.height >= iconSwitch.icon.height + plainSwitch.height, "room for the icon")
            compare(plainSwitch.icon.visible, false)
            compare(plainSwitch.height, Theme.iconSizeSmall)
        }

        function test_textSwitchIcon() {
            tryCompare(iconTextSwitch.icon, "status", Image.Ready)
            verify(iconTextSwitch.icon.visible, "visible")
            verify(iconTextSwitch.icon.width > 0, "size")
            compare(textSwitch.icon.visible, false)
        }

        function test_knobColor() {
            waitForRendering(root)
            // The middle of the knob of an unchecked switch; a grab of the switch alone was white: grab the window
            const middle = darkSwitch.mapToItem(root, darkSwitch.height / 2, darkSwitch.height / 2)
            const knob = grabImage(root).pixel(middle.x, middle.y)
            const primary = darkSwitch.palette.primaryColor
            verify(Math.abs(knob.r - primary.r) < 0.1 && Math.abs(knob.g - primary.g) < 0.1
                   && Math.abs(knob.b - primary.b) < 0.1, "knob " + knob + " is not " + primary)
        }
    }
}
