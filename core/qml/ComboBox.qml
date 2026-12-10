import QtQuick 2.0
import Sailfish.Silica 1.0

BackgroundItem {
    id: root
    property string label
    property string value
    property string description
    property int currentIndex: -1
    property var currentItem: null
    property var menu: null
    property alias labelColor: labelLabel.color
    property alias valueColor: valueLabel.color

    signal activated(int index)

    implicitHeight: Math.max(Theme.itemSizeSmall, textColumn.height + Theme.paddingSmall * 2) + menuHolder.height
    width: parent ? parent.width : implicitWidth
    height: implicitHeight

    Column {
        id: textColumn
        y: (Math.max(Theme.itemSizeSmall, height + Theme.paddingSmall * 2) - height) / 2
        anchors.left: parent.left
        anchors.leftMargin: Theme.horizontalPageMargin
        anchors.right: parent.right
        anchors.rightMargin: Theme.horizontalPageMargin
        spacing: 2
        // As in Silica: "Label  value" on one row, the value goes to the next row when both don't fit
        Flow {
            width: parent.width
            spacing: Theme.paddingMedium
            Label {
                id: labelLabel
                text: root.label
                width: Math.min(implicitWidth, parent.width)
                wrapMode: Text.Wrap
                color: Theme.primaryColor
            }
            Label {
                id: valueLabel
                text: root.value
                width: Math.min(implicitWidth, parent.width)
                wrapMode: Text.Wrap
                color: Theme.highlightColor
            }
        }
        Label {
            text: root.description
            visible: text.length > 0
            width: parent.width
            wrapMode: Text.Wrap
            color: Theme.secondaryColor
            font.pixelSize: Theme.fontSizeExtraSmall
        }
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

    function _menuItems() {
        if (!_menuItem) return []
        if (_menuItem.menuItems !== undefined) return _menuItem.menuItems
        // our ContextMenu stores items in _content/menuColumn
        try { if (_menuItem._content && _menuItem._content.children) return _menuItem._content.children } catch(e) {}
        try { if (_menuItem.children && _menuItem.children.length > 0) return _menuItem.children } catch(e) {}
        return []
    }

    function _syncFromIndex() {
        var items = _menuItems()
        if (currentIndex >= 0 && currentIndex < items.length) {
            root.currentItem = items[currentIndex]
            if (items[currentIndex] && items[currentIndex].text !== undefined)
                root.value = items[currentIndex].text
        } else if (currentIndex < 0) {
            root.currentItem = null
        }
    }

    function _connectMenu(m) {
        if (!m) return
        _menuItem = m
        // keep declared parent for inline menu instances to preserve scope/placement expectations
        try {
            if (m.activated) m.activated.connect(function(idx) { root.currentIndex = idx; root.activated(idx); root._syncFromIndex() })
        } catch(e) {}
        // initialize
        if (root.currentIndex < 0) {
            root.currentIndex = 0
        }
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

    onClicked: {
        if (root._menuItem) {
            root._menuItem.parent = menuHolder
            try { if (root._menuItem.open) root._menuItem.open(root); else root._menuItem.visible = true } catch(e) { root._menuItem.visible = true }
        }
    }

    Component.onCompleted: {
        if (menu) _handleMenuChanged()
        _syncFromIndex()
    }
}
