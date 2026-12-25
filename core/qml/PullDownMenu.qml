/*
 * Copyright (C) 2025 Chupligin Sergey <neochapay@gmail.com>
 *
 * This library is free software; you can redistribute it and/or
 * modify it under the terms of the GNU Library General Public
 * License as published by the Free Software Foundation; either
 * version 2 of the License, or (at your option) any later version.
 *
 * This library is distributed in the hope that it will be useful,
 * but WITHOUT ANY WARRANTY; without even the implied warranty of
 * MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the GNU
 * Library General Public License for more details.
 *
 * You should have received a copy of the GNU Library General Public License
 * along with this library; see the file COPYING.LIB.  If not, write to
 * the Free Software Foundation, Inc., 51 Franklin Street, Fifth Floor,
 * Boston, MA 02110-1301, USA.
 */

import QtQuick 2.0
import Sailfish.Silica 1.0

Item {
    id: root
    default property alias _content: menuColumn.data

    property bool active: false
    property bool quickSelect: false
    property bool busy: false
    property string hintText
    property bool _activationPermitted: true
    property bool _activeDimmer: active
    property Flickable flickable: null
    property real _displayHeight: menuColumn.implicitHeight + Theme.paddingLarge * 2
    property Item _highlightedItem: null
    // Pulled fully open and released: the menu stays open and its items are tapped
    property bool _open: false
    // Where the content rests at the top: above 0 by the header of a SilicaListView
    readonly property real _top: flickable && flickable._headerHeight ? -flickable._headerHeight : 0

    z: 200
    width: flickable ? flickable.width : (parent ? parent.width : implicitWidth)
    implicitHeight: _displayHeight
    height: implicitHeight
    visible: flickable ? (active || flickable.dragging || flickable.contentY < _top - 1) : true

    function _menuItems() {
        var items = []
        for (var i = 0; i < menuColumn.children.length; ++i) {
            var c = menuColumn.children[i]
            // Only items that can be clicked: not a MenuLabel
            if (c && c.visible && c.enabled !== false && c.height > 0 && typeof c.clicked === "function")
                items.push(c)
        }
        return items
    }

    function _updateHighlight() {
        if (!flickable) return
        var pull = _top - flickable.contentY
        var items = _menuItems()
        if (!active || _open || items.length === 0 || pull < Theme.itemSizeSmall * 0.5) {
            _highlightedItem = null
            for (var j = 0; j < items.length; ++j)
                if (items[j].hasOwnProperty("activeHighlight")) items[j].activeHighlight = false
            return
        }
        // As in Silica, the item at the top edge of the shown part, once half of it is shown
        var edge = height - pull + Theme.itemSizeSmall / 2 - menuColumn.y
        _highlightedItem = items[items.length - 1]
        for (var i = 0; i < items.length; ++i) {
            if (items[i].y + items[i].height > edge) {
                _highlightedItem = items[i]
                break
            }
        }
        for (var k = 0; k < items.length; ++k)
            if (items[k].hasOwnProperty("activeHighlight")) items[k].activeHighlight = (items[k] === _highlightedItem)
    }

    function _release() {
        if (active && _top - flickable.contentY >= height - Theme.paddingLarge) {
            _open = true
            _updateHighlight()
        } else if (active && _top - flickable.contentY > Theme.itemSizeSmall * 0.6) {
            _activate()
        } else {
            active = false
            _highlightedItem = null
            _updateHighlight()
        }
        // After the flick that the release starts
        Qt.callLater(_settle)
    }

    function _settle() {
        if (!flickable || flickable.dragging)
            return
        flickable.cancelFlick()
        if (_open)
            flickable.contentY = _top - height
        else if (!active)
            flickable.returnToBounds()
    }

    // As in Silica, the active menu is part of the content: it follows the finger 1:1 and a long menu can be
    // pulled out completely (Flickable halves a drag beyond its bounds)
    Binding {
        target: root.flickable
        property: "topMargin"
        value: root.height - root._top
        when: root.active && root.flickable !== null
    }

    onActiveChanged: {
        if (!active)
            Qt.callLater(_settle)
    }

    function _itemClicked() {
        if (_open)
            hide()
    }

    function _activate() {
        // Apps handle onClicked; MenuItem's own onClicked handler emits delayedClick
        if (_highlightedItem)
            _highlightedItem.clicked(null)
        active = false
        _highlightedItem = null
        _updateHighlight()
    }

    Connections {
        target: flickable
        function onContentYChanged() {
            // A drag starts on the content: the menu becomes active once the pull passes the threshold
            if (flickable.dragging && !root.active && flickable.contentY < root._top - Theme.itemSizeSmall * 0.5)
                root.active = true
            root._updateHighlight()
        }
        function onDraggingChanged() {
            if (!flickable) return
            if (flickable.dragging) {
                // A drag on the open menu moves it like a pull: release over an item or push it back
                root._open = false
                if (flickable.contentY < root._top - Theme.itemSizeSmall * 0.5)
                    root.active = true
            } else {
                root._release()
            }
        }
    }

    Rectangle {
        anchors.fill: parent
        color: Theme.highlightDimmerColor
        opacity: 0.95
    }

    Column {
        id: menuColumn
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.top: parent.top
        anchors.topMargin: Theme.paddingLarge
        spacing: Theme.paddingSmall
    }

    // Peek label when pulling
    Label {
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.bottom: parent.bottom
        anchors.bottomMargin: Theme.paddingSmall
        visible: flickable && flickable.contentY < root._top - 2 && !active
        text: "↓"
        color: Theme.secondaryHighlightColor
        font.pixelSize: Theme.fontSizeSmall
    }

    Component.onCompleted: {
        var p = parent
        while (p) {
            if (p.hasOwnProperty("pullDownMenu") && p.hasOwnProperty("contentY")) {
                p.pullDownMenu = root
                flickable = p
                if (p._attachPullDownMenu) p._attachPullDownMenu(root)
                break
            }
            p = p.parent
        }
    }

    // Allow direct interaction fallback: clicking/tapping an item should work when menu is on screen
    function show() {
        if (flickable) {
            active = true
            _open = true
            flickable.contentY = _top - height
        }
    }
    function hide() {
        active = false
        _open = false
        _highlightedItem = null
        _updateHighlight()
        if (flickable) flickable.contentY = _top
    }
}
