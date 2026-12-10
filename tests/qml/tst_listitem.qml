import QtQuick
import QtTest
import Sailfish.Silica

Item {
    id: root
    width: 480
    height: 800

    property int deleted: -1

    ListView {
        id: list
        anchors.fill: parent
        model: 5
        delegate: ListItem {
            id: listItem
            menu: Component {
                ContextMenu {
                    MenuItem {
                        text: "Delete"
                        onClicked: root.deleted = index
                    }
                    MenuItem {
                        text: "Second option"
                    }
                }
            }
            Label {
                objectName: "label"
                anchors.verticalCenter: parent.verticalCenter
                text: "Item " + index
            }
        }
    }

    TestCase {
        name: "ListItem"
        when: windowShown

        // A long press opens the menu below the item; the items after it move down so the menu can be tapped
        function test_contextMenuBelowItem() {
            var item = list.itemAtIndex(1)
            var next = list.itemAtIndex(2)
            var closedHeight = item.height
            mousePress(item)
            tryVerify(function() { return item.contextMenu !== null && item.contextMenu.visible })
            mouseRelease(item)
            var menu = item.contextMenu
            compare(menu.y, closedHeight)
            tryVerify(function() { return item.height >= closedHeight + menu.height && menu.height > 0 })
            tryVerify(function() { return next.y >= item.y + item.height })
            // The label stays centred in the item row, above the menu
            var label = findChild(item, "label")
            verify(label.mapToItem(item, 0, label.height).y <= closedHeight)

            var first = menu.menuItems[0]
            compare(first.children[1].font.pixelSize, Theme.fontSizeMedium)
            mouseClick(first)
            compare(root.deleted, 1)
            tryCompare(item, "height", closedHeight)
        }
    }
}
