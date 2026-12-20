import QtQuick
import QtTest
import Sailfish.Silica

// ListItem.openMenu(), closeMenu() and ContextMenu.hasContent, as Tooter uses them for its account menu
Item {
    id: root
    width: 480
    height: 800

    property bool accounts: false

    Column {
        width: parent.width

        ListItem {
            id: item
            contentHeight: 80
            menu: Component {
                ContextMenu {
                    hasContent: root.accounts
                    MenuItem {
                        text: "Other account"
                    }
                }
            }
        }
    }

    TestCase {
        name: "ListItemOpenMenu"
        when: windowShown

        function test_openAndCloseMenu() {
            root.accounts = true
            const menu = item.openMenu()
            verify(menu)
            compare(item._menuItem, menu)
            tryCompare(item, "menuOpen", true)
            compare(menu.hasContent, true)
            item.closeMenu()
            tryCompare(item, "menuOpen", false)
        }

        function test_noContent() {
            root.accounts = false
            item.openMenu()
            verify(item._menuItem)
            compare(item._menuItem.hasContent, false)
            compare(item.menuOpen, false)
            compare(item.height, 80)
            // Once there is content, the menu opens, also by press and hold
            root.accounts = true
            mousePress(item, 100, 40)
            tryCompare(item, "menuOpen", true, 3000)
            mouseRelease(item, 100, 40)
            item.closeMenu()
            tryCompare(item, "menuOpen", false)
        }
    }
}
