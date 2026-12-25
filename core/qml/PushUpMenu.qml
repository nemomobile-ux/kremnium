/*
 * Copyright (C) 2026 Jozef Mlich <jmlich83@gmail.com>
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

    // Where the content ends in contentItem coordinates; the menu starts there.
    readonly property real _contentEnd: flickable
                                        ? flickable.originY + Math.max(flickable.contentHeight,
                                                                       flickable.height - (flickable._headerHeight || 0))
                                        : 0
    // How far the content is pulled up beyond its end.
    readonly property real _pull: flickable ? flickable.contentY + flickable.height - _contentEnd : 0

    z: 200
    width: flickable ? flickable.width : (parent ? parent.width : implicitWidth)
    implicitHeight: _displayHeight
    height: implicitHeight
    visible: flickable ? (active || flickable.dragging || _pull > 1) : true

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
        var items = _menuItems()
        if (!active || items.length === 0 || _pull < Theme.itemSizeSmall * 0.5) {
            _highlightedItem = null
            for (var j = 0; j < items.length; ++j)
                if (items[j].hasOwnProperty("activeHighlight")) items[j].activeHighlight = false
            return
        }
        var yInMenu = _pull - Theme.paddingLarge
        var idx = Math.floor(yInMenu / Math.max(1, menuColumn.implicitHeight) * items.length)
        if (idx < 0) idx = 0
        if (idx >= items.length) idx = items.length - 1
        _highlightedItem = items[idx]
        for (var k = 0; k < items.length; ++k)
            if (items[k].hasOwnProperty("activeHighlight")) items[k].activeHighlight = (items[k] === _highlightedItem)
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
            // A drag starts on the content: the menu becomes active once the push passes the threshold
            if (flickable.dragging && !root.active && root._pull > Theme.itemSizeSmall * 0.5)
                root.active = true
            root._updateHighlight()
        }
        function onDraggingChanged() {
            if (!flickable) return
            if (flickable.dragging) {
                if (root._pull > Theme.itemSizeSmall * 0.5)
                    root.active = true
            } else {
                if (root.active && root._pull > Theme.itemSizeSmall * 0.6)
                    root._activate()
                else {
                    root.active = false
                    root._highlightedItem = null
                    root._updateHighlight()
                }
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
        anchors.top: parent.top
        anchors.topMargin: Theme.paddingSmall
        visible: flickable && root._pull > 2 && !active
        text: "↑"
        color: Theme.secondaryHighlightColor
        font.pixelSize: Theme.fontSizeSmall
    }

    Component.onCompleted: {
        var p = parent
        while (p) {
            if (p.hasOwnProperty("pushUpMenu") && p.hasOwnProperty("contentY")) {
                p.pushUpMenu = root
                flickable = p
                root.parent = p.contentItem
                root.y = Qt.binding(function() { return root._contentEnd })
                break
            }
            p = p.parent
        }
    }

    function show() {
        if (flickable) {
            active = true
            flickable.contentY = _contentEnd + height - flickable.height
        }
    }
    function hide() {
        active = false
        _highlightedItem = null
        _updateHighlight()
        if (flickable) flickable.contentY = _contentEnd - flickable.height
    }
}
