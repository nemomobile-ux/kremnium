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

    // As in ownKeepass: a medium icon in a row of itemSizeMedium
    ListItem {
        id: row
        y: 200
        contentHeight: Theme.itemSizeMedium
        Icon {
            id: rowIcon
            anchors.centerIn: parent
            source: "image://theme/icon-m-delete"
            width: Theme.iconSizeMedium
            height: Theme.iconSizeMedium
        }
    }

    IconButton {
        id: iconButton
        y: 300
        icon.source: "image://theme/icon-m-delete"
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

        // Sailfish apps size their own items with N * Theme.pixelRatio. It is the Nemo fontSizeMedium divided by
        // Silica's 32, so it follows the fonts also with an output scale (ctest runs this with QT_SCALE_FACTOR=2).
        function test_pixelRatioFollowsFonts() {
            fuzzyCompare(Theme.pixelRatio, Theme.fontSizeMedium / 32, 0.02)
        }

        // Silica's proportions of rows and paddings to the font (80 and 24 for 32). With the Nemo item sizes the
        // rows were low and the paddings wide: Silica apps looked smaller than Glacier apps.
        function test_itemSizesFollowFonts() {
            fuzzyCompare(Theme.itemSizeSmall / Theme.fontSizeMedium, 2.5, 0.05)
            fuzzyCompare(Theme.itemSizeMedium / Theme.fontSizeMedium, 3.125, 0.05)
        }

        function test_paddingsFollowFonts() {
            fuzzyCompare(Theme.paddingLarge / Theme.fontSizeMedium, 0.75, 0.02)
            compare(Theme.horizontalPageMargin, Theme.paddingLarge)
        }

        // Silica's proportion of icons to items (64 : 100), at every output scale. The icon sizes were fixed:
        // 64 logical pixels in rows of 32 at an output scale of 2.
        function test_iconsFitItems() {
            fuzzyCompare(Theme.iconSizeMedium / Theme.itemSizeMedium, 0.64, 0.001)
            verify(rowIcon.height < row.height)
            tryCompare(iconButton.icon, "width", Theme.iconSizeMedium)
            verify(iconButton.icon.height < Theme.itemSizeMedium)
        }

        // As in Silica: secondary colors are the text and the highlight color, dimmed (fillDarkColor was too dark)
        function test_secondaryColors() {
            compare(Theme.secondaryColor.r, Theme.primaryColor.r)
            compare(Theme.secondaryColor.g, Theme.primaryColor.g)
            compare(Theme.secondaryColor.b, Theme.primaryColor.b)
            verify(Theme.secondaryColor.a > 0.5 && Theme.secondaryColor.a < 1, "dimmed")
            compare(Theme.secondaryHighlightColor.r, Theme.highlightColor.r)
            compare(Theme.secondaryHighlightColor.g, Theme.highlightColor.g)
            compare(Theme.secondaryHighlightColor.b, Theme.highlightColor.b)
            verify(Theme.secondaryHighlightColor.a > 0.5 && Theme.secondaryHighlightColor.a < 1, "dimmed")
        }

        // The matches keep their own text and case, in the highlight color (the gallery search showed "An\\0orra")
        function test_highlightText() {
            compare(Theme.highlightText("Andorra", "d", "#ff0000"), "An<font color='#ffff0000'>d</font>orra")
            compare(Theme.highlightText("Dominica", "d", "#ff0000"), "<font color='#ffff0000'>D</font>ominica")
            compare(Theme.highlightText("Andorra", "", "#ff0000"), "Andorra")
        }
    }
}
