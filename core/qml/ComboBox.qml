import QtQuick 2.0
import Sailfish.Silica 1.0

BackgroundItem {
    id: root
    property string label
    // As in Silica, the text of the current item, unless the app binds its own value
    property string value: currentItem ? currentItem.text : ""
    property string description
    property int currentIndex: 0
    property var currentItem: null
    property var menu: null
    property real leftMargin: Theme.horizontalPageMargin
    property alias labelColor: labelLabel.color
    property alias valueColor: valueLabel.color

    signal activated(int index)

    implicitHeight: Math.max(Theme.itemSizeSmall, textColumn.height + Theme.paddingSmall * 2) + menuHolder.height
    width: parent ? parent.width : implicitWidth
    height: implicitHeight

    Rectangle { anchors.fill: parent; color: root.palette.highlightBackgroundColor; opacity: 0.1; radius: 4 }

    Column {
        id: textColumn
        y: (Math.max(Theme.itemSizeSmall, height + Theme.paddingSmall * 2) - height) / 2
        anchors.left: parent.left
        anchors.leftMargin: root.leftMargin
        // Long texts stay in the combo box, also at a large scale
        anchors.right: parent.right
        anchors.rightMargin: Theme.horizontalPageMargin
        spacing: 2
        Label { id: labelLabel; text: root.label; color: root.palette.secondaryHighlightColor; font.pixelSize: Theme.fontSizeExtraSmall; width: parent.width; truncationMode: TruncationMode.Elide }
        Label { id: valueLabel; text: root.value; color: root.palette.primaryColor; width: parent.width; truncationMode: TruncationMode.Elide }
        Label { text: root.description; visible: text.length>0; color: root.palette.secondaryColor; font.pixelSize: Theme.fontSizeExtraSmall; width: parent.width; wrapMode: Text.Wrap }
    }

    // The open menu is shown below the value and pushes the following items down
    Item {
        id: menuHolder
        anchors.bottom: parent.bottom
        width: parent.width
        height: root._menuItem && root._menuItem.visible ? root._menuItem.height : 0
    }

    property Item _menuItem: null
    property var _connectedMenu: null
    property bool _updating: false

    // The MenuItems of the menu, without other children such as a Repeater
    function _menuItems() {
        var items = []
        var children = _menuItem && _menuItem.menuItems !== undefined ? _menuItem.menuItems : []
        for (let i = 0; i < children.length; ++i) {
            if (children[i] && children[i].delayedClick !== undefined)
                items.push(children[i])
        }
        return items
    }

    // Assigns only what changed: an assignment would remove the app's binding of currentIndex
    function _setCurrent(index, item) {
        _updating = true
        if (currentIndex !== index)
            currentIndex = index
        if (currentItem !== item)
            currentItem = item
        _updating = false
    }

    // As in Silica, currentIndex and currentItem follow each other. An index outside the menu, or a null or
    // disabled item, clears the selection: currentIndex -1 and currentItem null.
    function _syncFromIndex() {
        if (_updating || !_menuItem)
            return
        var items = _menuItems()
        if (currentIndex >= 0 && currentIndex < items.length)
            _setCurrent(currentIndex, items[currentIndex])
        else
            _setCurrent(-1, null)
    }

    function _syncFromItem() {
        if (_updating || !_menuItem)
            return
        var index = _menuItems().indexOf(currentItem)
        if (index >= 0 && currentItem.enabled)
            _setCurrent(index, currentItem)
        else
            _setCurrent(-1, null)
    }

    function _connectMenu(m) {
        if (!m) return
        _menuItem = m
        try {
            if (m.activated) m.activated.connect(function(idx) { root.currentItem = m.menuItems[idx]; root.activated(root.currentIndex) })
        } catch(e) {}
        // Apps set currentIndex or currentItem before the menu is connected; currentItem takes precedence
        if (currentItem)
            _syncFromItem()
        else
            _syncFromIndex()
    }

    function _handleMenuChanged() {
        if (!menu || menu === _connectedMenu) return
        _connectedMenu = menu
        if (menu.createObject) {
            var m = menu.createObject(root)
            _connectMenu(m)
        } else {
            _connectMenu(menu)
        }
    }

    onMenuChanged: _handleMenuChanged()

    onCurrentIndexChanged: _syncFromIndex()
    onCurrentItemChanged: _syncFromItem()

    onClicked: {
        if (root._menuItem) {
            root._menuItem.parent = menuHolder
            try { if (root._menuItem.open) root._menuItem.open(root); else root._menuItem.visible = true } catch(e) { root._menuItem.visible = true }
        }
    }

    Component.onCompleted: {
        if (menu) _handleMenuChanged()
    }
}
