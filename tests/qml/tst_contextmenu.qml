import QtQuick
import QtTest
import Sailfish.Silica

// The older Silica pattern (BudgetBook's bill list): one menu created in the list view, shown with show(listItem); the
// delegate grows by the menu height while the menu's parent is the delegate.
Item {
    id: root
    width: 480
    height: 800

    SilicaListView {
        id: listView
        property Item contextMenu
        anchors.fill: parent
        model: 3

        Component {
            id: contextMenuComponent
            ContextMenu {
                MenuItem { text: "Delete" }
            }
        }

        delegate: Item {
            id: listItem
            property bool menuOpen: listView.contextMenu !== null && listView.contextMenu.parent === listItem
            objectName: "item" + index
            width: listView.width
            height: menuOpen ? listView.contextMenu.height + background.height : background.height

            BackgroundItem {
                id: background
                width: listView.width
                height: 80
            }
        }
    }

    TestCase {
        name: "ContextMenu"
        when: windowShown

        function test_showBelowItem() {
            var item = findChild(listView, "item1")
            verify(item)
            listView.contextMenu = contextMenuComponent.createObject(listView)
            listView.contextMenu.show(item)
            compare(listView.contextMenu.parent, item)
            compare(listView.contextMenu.y, 80)
            verify(listView.contextMenu.height > 0)
            compare(item.height, 80 + listView.contextMenu.height)

            listView.contextMenu.hide()
            compare(listView.contextMenu.height, 0)
            compare(item.height, 80)
        }
    }
}
