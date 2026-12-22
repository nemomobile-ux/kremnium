import QtQuick
import QtTest
import Sailfish.Silica

Item {
    id: root
    width: 480
    height: 800

    Column {
        width: parent.width

        BackgroundItem {
            id: plain
            width: parent.width
        }
        // As in harbour-fahrplan2 ModePicker: the item shows its state another way, the background stays clear
        BackgroundItem {
            id: clear
            width: parent.width
            _backgroundColor: "transparent"
        }
        // As in harbour-fahrplan2 TileBase: a color of its own, the press color only while pressed
        BackgroundItem {
            id: tile
            width: parent.width
            _backgroundColor: _showPress ? highlightedColor : "blue"
        }
        // ListItem declares its own highlighted (down or menu open); the press color follows that one
        ListItem {
            id: listItem
            width: parent.width
        }
        // As in harbour-fahrplan2 MainPage: a ValueButton as high as its content item
        ValueButton {
            id: valueButton
            label: "Departure Station"
            value: "please select"
            height: contentItem.height
        }
    }

    function background(item) {
        for (let i = 0; i < item.children.length; i++) {
            if (item.children[i] instanceof Rectangle) {
                return item.children[i]
            }
        }
        return null
    }

    // The color the user sees: a hidden or transparent rectangle draws nothing
    function shownColor(item) {
        const rect = background(item)
        if (!rect.visible || rect.color.a === 0) {
            return "transparent"
        }
        return rect.color
    }

    TestCase {
        name: "BackgroundItem"
        when: windowShown

        function cleanup() {
            plain.highlighted = Qt.binding(function() { return plain.down })
            clear.highlighted = Qt.binding(function() { return clear.down })
            tile.highlighted = Qt.binding(function() { return tile.down })
            listItem.highlighted = Qt.binding(function() { return listItem.down || listItem.menuOpen })
        }

        function test_pressShownWhenHighlighted() {
            compare(shownColor(plain), "transparent", "nothing drawn while not highlighted")
            plain.highlighted = true
            verify(Qt.colorEqual(shownColor(plain), plain.highlightedColor), "press color while highlighted")
        }

        function test_backgroundColorTransparent() {
            clear.highlighted = true
            compare(shownColor(clear), "transparent", "_backgroundColor transparent keeps the background clear")
        }

        function test_backgroundColorOwn() {
            verify(Qt.colorEqual(shownColor(tile), "blue"), "own color while not highlighted")
            tile.highlighted = true
            verify(Qt.colorEqual(shownColor(tile), tile.highlightedColor), "press color while highlighted")
        }

        function test_contentItem() {
            verify(plain.contentItem, "BackgroundItem has a content item")
            compare(plain.contentItem.height, plain.contentHeight)
            compare(plain.contentItem.width, plain.width)
            compare(listItem.contentItem.height, listItem.contentHeight, "ListItem keeps its own content item")
            verify(valueButton.height >= Theme.itemSizeSmall, "ValueButton at least itemSizeSmall")
            verify(valueButton.height < root.height / 2, "ValueButton as high as its text, not the window: "
                   + valueButton.height)
        }

        function test_listItemHighlighted() {
            compare(shownColor(listItem), "transparent", "nothing drawn while not highlighted")
            listItem.highlighted = true
            verify(Qt.colorEqual(shownColor(listItem), listItem.highlightedColor), "press color while highlighted")
        }
    }
}
