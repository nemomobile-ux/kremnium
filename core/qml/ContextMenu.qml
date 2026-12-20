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

// NOT IMPLEMENTED!!!

import QtQuick
import QtQuick.Controls.Basic

Item {
    id: root
    default property alias _content: menuColumn.data
    property alias menuItems: menuColumn.children
    property bool active: visible
    property Item _parentItem
    property bool _closeOnOutsideClick: true
    // As in Silica, a menu without content does not open; apps set it, for example when a Repeater has no items
    property bool hasContent: true
    signal closed()
    signal activated(int index)

    visible: false
    z: 1000
    width: parent ? parent.width : implicitWidth
    implicitHeight: menuColumn.implicitHeight + Theme.paddingSmall * 2
    // A closed menu takes no space, so an item that grows by the menu height shrinks back
    height: visible ? implicitHeight : 0

    Rectangle { anchors.fill: parent; color: Theme.highlightDimmerColor; opacity: 0.95 }

    Column {
        id: menuColumn
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.top: parent.top
        anchors.topMargin: Theme.paddingSmall
        spacing: 0
    }

    // As in Silica, open(item) moves the menu into the item, below its content (the item grows by the menu height),
    // unless the menu is already inside the item (ListItem, GridItem, ComboBox place their own menu)
    function open(item) {
        if (!hasContent)
            return
        _parentItem = item || parent
        if (item && !_isInside(item)) {
            var bottom = item.height
            parent = item
            y = bottom
        }
        visible = true
    }
    function _isInside(item) {
        for (var p = parent; p; p = p.parent) {
            if (p === item)
                return true
        }
        return false
    }
    function close() {
        visible = false
        closed()
    }
    function show(item) { open(item) }
    function hide() { close() }

    // detect clicks on menu items to emit activated
    Component.onCompleted: {
        for (var i = 0; i < menuColumn.children.length; ++i) {
            (function(idx, child) {
                if (child && child.clicked !== undefined) {
                    var orig = child.clicked
                    child.clicked.connect(function() { root.activated(idx); root.close() })
                } else if (child && child.delayedClick !== undefined) {
                    child.delayedClick.connect(function() { root.activated(idx); root.close() })
                }
            })(i, menuColumn.children[i])
        }
    }
}
