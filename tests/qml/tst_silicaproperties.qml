import QtQuick
import QtTest
import Sailfish.Silica

// Silica properties that Sailfish OS apps set (Wordle, Counter, FoilAuth, Tooter)
Item {
    id: root
    width: 480
    height: 800

    Column {
        width: parent.width

        BackgroundItem {
            id: defaultItem
        }
        BackgroundItem {
            id: tallItem
            contentHeight: 150
        }
        ComboBox {
            id: combo
            label: "Search engine"
        }
        ComboBox {
            id: comboNoMargin
            label: "No margin"
            leftMargin: 0
        }
        ListItem {
            id: menuItem
            menu: itemMenu
        }
        ListItem {
            id: noMenuItem
            showMenuOnPressAndHold: false
            menu: itemMenu
        }
    }

    Component {
        id: itemMenu
        ContextMenu {
            MenuItem {
                text: "Delete"
            }
        }
    }

    InteractionHintLabel {
        id: hint
        radius: 12
    }
    HoldInteractionHint {
        id: holdHint
        running: false
    }

    SilicaFlickable {
        id: flickable
        quickScrollEnabled: false
    }
    SilicaListView {
        id: listView
        quickScrollEnabled: false
    }
    SilicaGridView {
        id: gridView
        quickScrollEnabled: false
    }

    SignalSpy {
        id: pressAndHoldSpy
        target: noMenuItem
        signalName: "pressAndHold"
    }

    function findLabel(item, text) {
        for (var i = 0; i < item.children.length; i++) {
            var child = item.children[i]
            if (child.text === text)
                return child
            var found = findLabel(child, text)
            if (found)
                return found
        }
        return null
    }

    TestCase {
        name: "SilicaProperties"
        when: windowShown

        // The item is as high as its content, Theme.itemSizeSmall unless the app sets contentHeight
        function test_backgroundItemContentSize() {
            compare(defaultItem.contentHeight, Theme.itemSizeSmall)
            compare(defaultItem.height, Theme.itemSizeSmall)
            compare(defaultItem.contentWidth, defaultItem.width)
            compare(tallItem.height, 150)
            tallItem.contentHeight = 200
            compare(tallItem.height, 200)
        }

        function test_listItemContentHeight() {
            compare(menuItem.contentHeight, Theme.itemSizeSmall)
            compare(menuItem.height, Theme.itemSizeSmall)
        }

        function test_comboBoxLeftMargin() {
            compare(combo.leftMargin, Theme.horizontalPageMargin)
            var label = findLabel(combo, "Search engine")
            compare(label.mapToItem(combo, 0, 0).x, Theme.horizontalPageMargin)
            var labelNoMargin = findLabel(comboNoMargin, "No margin")
            compare(labelNoMargin.mapToItem(comboNoMargin, 0, 0).x, 0)
        }

        function test_interactionHintLabelRadius() {
            compare(hint.radius, 12)
        }

        // Tooter starts a HoldInteractionHint on its navigation panel; kremnium shows no hint animation yet
        function test_holdInteractionHint() {
            holdHint.start()
            compare(holdHint.running, true)
            holdHint.stop()
            compare(holdHint.running, false)
        }

        // quickScrollEnabled is the old name of quickScroll; both are bool
        function test_quickScrollEnabled() {
            var views = [flickable, listView, gridView]
            for (var i = 0; i < views.length; i++) {
                compare(views[i].quickScroll, false)
                views[i].quickScroll = true
                compare(views[i].quickScrollEnabled, true)
                views[i].quickScrollEnabled = false
                compare(views[i].quickScroll, false)
            }
        }

        function test_pressAndHoldOpensMenu() {
            mousePress(menuItem)
            tryVerify(function() { return menuItem.contextMenu !== null && menuItem.contextMenu.visible })
            mouseRelease(menuItem)
            menuItem.contextMenu.close()
            tryVerify(function() { return menuItem.contextMenu === null || !menuItem.contextMenu.visible })
        }

        // With showMenuOnPressAndHold false the app handles press and hold itself; no menu opens
        function test_noMenuOnPressAndHold() {
            mousePress(noMenuItem)
            pressAndHoldSpy.wait()
            mouseRelease(noMenuItem)
            compare(noMenuItem.contextMenu, null)
        }
    }
}
