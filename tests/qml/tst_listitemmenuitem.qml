import QtQuick
import QtTest
import Sailfish.Silica

Item {
    id: root
    width: 480
    height: 800

    property int clicked: -1

    Component {
        id: menuComponent
        ContextMenu {
            property int modelIndex
            MenuItem {
                text: "Hide"
                onClicked: root.clicked = modelIndex
            }
        }
    }

    // As in harbour-ostos: the app creates the ContextMenu itself on press and assigns the item to menu
    ListView {
        id: list
        anchors.fill: parent
        model: 3
        delegate: ListItem {
            id: listItem
            onPressed: menu = menuComponent.createObject(list, { "modelIndex": index })
            Label {
                anchors.verticalCenter: parent.verticalCenter
                text: "Item " + index
            }
        }
    }

    TestCase {
        name: "ListItemMenuItem"
        when: windowShown

        function test_menuItemOpensBelowItem() {
            var item = list.itemAtIndex(1)
            var closedHeight = item.height
            mousePress(item)
            tryVerify(function() { return item.contextMenu !== null && item.contextMenu.visible })
            mouseRelease(item)
            var menu = item.contextMenu
            compare(menu, item.menu)
            compare(menu.parent, item)
            compare(menu.y, closedHeight)
            // The view moves the next item below the grown one at the next polish; until then that item covers the menu
            tryCompare(list.itemAtIndex(2), "y", item.y + item.height)
            mouseClick(menu.menuItems[0])
            compare(root.clicked, 1)
            tryCompare(item, "height", closedHeight)
            compare(item.contextMenu, null)
        }
    }
}
