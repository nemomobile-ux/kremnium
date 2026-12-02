import QtQuick
import QtTest
import Sailfish.Silica

Item {
    id: root
    width: 480
    height: 800

    PageHeader {
        id: header
        title: "Title"
    }

    MenuItem {
        id: menuItem
        text: "Item"
    }

    TestCase {
        name: "Theme"
        when: windowShown

        // Under lipstick QT_QUICK_CONTROLS_STYLE=Nemo makes "import QtQuick.Controls" import the Nemo module,
        // whose Theme hid the Silica Theme in the components (white page headers).
        function test_componentsUseSilicaTheme() {
            compare(header.color, Theme.overlayBackgroundColor)
            compare(header.height, Theme.itemSizeLarge)
            compare(menuItem.color, Theme.primaryColor)
        }
    }
}
