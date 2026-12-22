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

        // Sailfish apps size their own items with N * Theme.pixelRatio. With an output scale of 2 (ctest runs this
        // also with QT_SCALE_FACTOR=2) the item has the same size in physical pixels as without the scale.
        function test_pixelRatioFollowsOutputScale() {
            compare(Theme.pixelRatio * Screen.devicePixelRatio, 1)
        }

        // The matches keep their own text and case, in the highlight color (the gallery search showed "An\\0orra")
        function test_highlightText() {
            compare(Theme.highlightText("Andorra", "d", "#ff0000"), "An<font color='#ffff0000'>d</font>orra")
            compare(Theme.highlightText("Dominica", "d", "#ff0000"), "<font color='#ffff0000'>D</font>ominica")
            compare(Theme.highlightText("Andorra", "", "#ff0000"), "Andorra")
        }
    }
}
