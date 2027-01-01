import QtQuick
import QtTest
import Sailfish.Silica

Item {
    width: 480
    height: 800

    Column {
        width: parent.width
        MenuItem {
            id: plainItem
            text: "Options"
        }
        MenuItem {
            id: leftItem
            text: "Options"
            horizontalAlignment: Text.AlignLeft
        }
    }

    TestCase {
        name: "MenuItemAlignment"
        when: windowShown

        function textOf(item) {
            for (var i = 0; i < item.children.length; i++) {
                if (item.children[i].text === item.text)
                    return item.children[i]
            }
            return null
        }

        // The Silica docs: the default is Text.AlignHCenter
        function test_default() {
            compare(plainItem.horizontalAlignment, Text.AlignHCenter)
            compare(textOf(plainItem).horizontalAlignment, Text.AlignHCenter)
        }

        // A page that set it did not load; the text follows it
        function test_alignLeft() {
            compare(textOf(leftItem).horizontalAlignment, Text.AlignLeft)
            leftItem.horizontalAlignment = Text.AlignRight
            compare(textOf(leftItem).horizontalAlignment, Text.AlignRight)
        }
    }
}
