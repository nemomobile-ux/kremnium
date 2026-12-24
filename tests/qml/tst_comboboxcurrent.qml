import QtQuick
import QtTest
import Sailfish.Silica

// How Sailfish apps choose the current item of a ComboBox (harbour-wordle, harbour-kaidan, harbour-tidalplayer):
// currentIndex or currentItem set after the menu is built, value bound or left to the default.
Item {
    id: root
    width: 480
    height: 1200

    property string language: "en"
    property int savedLevel: 2

    Column {
        width: parent.width

        // harbour-wordle: currentItem is found in menu.children by a property of the MenuItem
        ComboBox {
            id: itemBox
            label: "Dictionary"
            menu: ContextMenu {
                id: languageMenu
                Repeater {
                    model: ListModel {
                        ListElement { code: "cs"; name: "Cestina" }
                        ListElement { code: "en"; name: "English" }
                        ListElement { code: "fi"; name: "Suomi" }
                    }
                    MenuItem {
                        readonly property string languageCode: model.code
                        text: model.name
                    }
                }
            }
            Component.onCompleted: {
                var items = languageMenu.children
                for (var i = 0; i < items.length; i++) {
                    if (items[i].languageCode === root.language) {
                        currentItem = items[i]
                        break
                    }
                }
            }
        }

        // harbour-tidalplayer: currentIndex set in Component.onCompleted
        ComboBox {
            id: indexBox
            label: "Quality"
            menu: ContextMenu {
                id: levelMenu
                MenuItem { text: "low"; property int value: 0 }
                MenuItem { text: "normal"; property int value: 1 }
                MenuItem { text: "high"; property int value: 2 }
            }
            Component.onCompleted: {
                for (var i = 0; i < levelMenu.children.length; i++) {
                    if (levelMenu.children[i].value === root.savedLevel)
                        currentIndex = i
                }
            }
        }

        // A binding of currentIndex follows the setting
        ComboBox {
            id: boundBox
            label: "Bound"
            currentIndex: root.savedLevel - 1
            menu: ContextMenu {
                MenuItem { text: "zero" }
                MenuItem { text: "one" }
                MenuItem { text: "two" }
            }
        }

        // fahrplan: the app binds value itself; the binding stays
        ComboBox {
            id: valueBox
            label: "Backend"
            value: "Own value"
            menu: ContextMenu {
                MenuItem { text: "first" }
                MenuItem { text: "second" }
            }
        }

        // Silica's default: no index and no item set, the first item is current
        ComboBox {
            id: defaultBox
            label: "Default"
            menu: ContextMenu {
                MenuItem { text: "first" }
                MenuItem { text: "second" }
            }
        }
    }

    TestCase {
        name: "ComboBoxCurrent"
        when: windowShown

        // The tests run in alphabetical order: a test that changes a combo box sets it back at its end

        function test_defaultIsFirstItem() {
            compare(defaultBox.currentIndex, 0)
            compare(defaultBox.currentItem.text, "first")
            compare(defaultBox.value, "first")
        }

        // As in Silica, ContextMenu.children are its menu items
        function test_menuChildren() {
            var codes = []
            for (var i = 0; i < languageMenu.children.length; i++) {
                if (languageMenu.children[i].languageCode !== undefined)
                    codes.push(languageMenu.children[i].languageCode)
            }
            compare(codes, ["cs", "en", "fi"])
        }

        // The bug of to-do 163: wordle showed "Cestina" while the game was English
        function test_currentItemSetByApp() {
            compare(itemBox.currentItem.languageCode, "en")
            compare(itemBox.currentIndex, 1)
            compare(itemBox.value, "English")
        }

        function test_currentIndexSetInOnCompleted() {
            compare(indexBox.currentIndex, 2)
            compare(indexBox.currentItem.text, "high")
            compare(indexBox.value, "high")
        }

        function test_currentIndexBinding() {
            compare(boundBox.value, "one")
            root.savedLevel = 3
            compare(boundBox.currentIndex, 2)
            compare(boundBox.value, "two")
            root.savedLevel = 2
            compare(boundBox.value, "one")
        }

        function test_valueBinding() {
            compare(valueBox.value, "Own value")
            compare(valueBox.currentIndex, 0)
        }

        // Changing currentItem moves currentIndex, and the other way round
        function test_itemAndIndexFollowEachOther() {
            indexBox.currentIndex = 0
            compare(indexBox.currentItem.text, "low")
            compare(indexBox.value, "low")
            indexBox.currentItem = levelMenu.children[1]
            compare(indexBox.currentIndex, 1)
            compare(indexBox.value, "normal")
            indexBox.currentIndex = 2
        }

        // An index outside the menu, or a null item, clears the selection
        function test_clearSelection() {
            defaultBox.currentIndex = 5
            compare(defaultBox.currentIndex, -1)
            compare(defaultBox.currentItem, null)
            compare(defaultBox.value, "")
            defaultBox.currentIndex = 1
            compare(defaultBox.value, "second")
            defaultBox.currentItem = null
            compare(defaultBox.currentIndex, -1)
            compare(defaultBox.value, "")
            defaultBox.currentIndex = 0
        }

        // A tap on a menu item makes it current, also for items made by a Repeater
        function test_chooseFromRepeaterMenu() {
            mouseClick(itemBox, 10, 10)
            tryCompare(languageMenu, "visible", true)
            var finnish = languageMenu.children[2]
            compare(finnish.languageCode, "fi")
            // The menu is laid out in the next frame
            tryVerify(function() { return languageMenu.height >= 3 * finnish.height })
            mouseClick(finnish)
            compare(itemBox.currentIndex, 2)
            compare(itemBox.value, "Suomi")
            tryCompare(languageMenu, "visible", false)
            itemBox.currentIndex = 1
        }
    }
}
