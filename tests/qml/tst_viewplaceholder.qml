import QtQuick
import QtTest
import Sailfish.Silica

Item {
    id: root
    width: 480
    height: 800

    // An empty list with a header, as in harbour-ostos: the placeholder text must not sit on the header
    SilicaListView {
        id: list
        anchors.fill: parent
        model: 0
        header: Item { width: list.width; height: 100 }
        ViewPlaceholder {
            id: placeholder
            enabled: list.count === 0
            text: "-"
        }
    }

    // As in harbour-amazfish PageListPL: an alias to enabled
    Item {
        id: aliasPage
        property alias placeholderEnabled: aliasPlaceholder.enabled
        width: 480
        height: 400
        ViewPlaceholder {
            id: aliasPlaceholder
            text: "-"
            Item { id: placeholderChild }
        }
    }

    TestCase {
        name: "ViewPlaceholder"
        when: windowShown

        function test_centredInView() {
            verify(placeholder.visible)
            var y = placeholder.mapToItem(list, 0, 0).y
            fuzzyCompare(y + placeholder.height / 2, list.height / 2, 1)
        }

        // enabled is the enabled of Item: a disabled placeholder is hidden and disables the items in it
        function test_enabledIsItemEnabled() {
            verify(aliasPlaceholder.visible)
            verify(placeholderChild.enabled)
            aliasPage.placeholderEnabled = false
            verify(!aliasPlaceholder.visible)
            verify(!placeholderChild.enabled, "the item in a disabled placeholder")
            aliasPage.placeholderEnabled = true
            verify(aliasPlaceholder.visible)
            verify(placeholderChild.enabled)
        }
    }
}
