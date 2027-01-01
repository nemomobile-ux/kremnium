import QtQuick
import QtTest
import Sailfish.Silica

Item {
    id: root
    width: 480
    height: 800

    Column {
        width: parent.width
        MenuItem {
            id: plainItem
            text: "Options"
        }
        // As in harbour-unitconverter OptionsPage
        MenuItem {
            id: fontItem
            text: "Options"
            font.family: "Verdana"
            font.bold: true
            font.pixelSize: Theme.fontSizeLarge
        }
    }

    TestCase {
        name: "MenuItem"
        when: windowShown

        function textOf(item) {
            for (var i = 0; i < item.children.length; i++) {
                if (item.children[i].text === item.text)
                    return item.children[i]
            }
            return null
        }

        function test_defaultFont() {
            compare(plainItem.font.pixelSize, Theme.fontSizeMedium)
            compare(plainItem.font.weight, Font.Normal)
            compare(plainItem.font.capitalization, Font.MixedCase)
        }

        // The text is drawn with the font of the item
        function test_fontIsUsed() {
            var plainText = textOf(plainItem)
            var fontText = textOf(fontItem)
            verify(plainText !== null && fontText !== null)
            compare(fontText.font.family, "Verdana")
            verify(fontText.font.bold)
            compare(fontText.font.pixelSize, Theme.fontSizeLarge)
            verify(fontText.contentHeight > plainText.contentHeight)
        }
    }
}
