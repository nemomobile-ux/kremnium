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

BackgroundItem {
    id: listItem

    // A Component, or a ContextMenu item, as in Silica
    property var menu
    property bool showMenuOnPressAndHold: true
    property bool menuOpen: contextMenu !== null && (contextMenu.active || contextMenu.visible)
    property bool highlighted: down || menuOpen
    property var contextMenu: null
    property Item _menuItem: contextMenu
    property alias contentItem: contentItem
    default property alias _content: contentItem.data

    implicitWidth: parent ? parent.width : Screen.width
    implicitHeight: contentHeight
    width: parent ? parent.width : implicitWidth
    // An open context menu is shown below the item and pushes the following items down, as in Silica
    height: contentHeight + (contextMenu && contextMenu.visible ? contextMenu.height : 0)

    property bool _remorseActive: false

    // The children of the item stay in the contentHeight row above an open context menu
    Item {
        id: contentItem
        width: listItem.width
        height: listItem.contentHeight
    }

    function animateRemoval(callback) {
        _remorseActive = true
        removalAnim._cb = callback
        removalAnim.start()
    }

    SequentialAnimation {
        id: removalAnim
        property var _cb
        NumberAnimation { target: listItem; property: "height"; to: 0; duration: 200; easing.type: Easing.InOutQuad }
        ScriptAction { script: { if (removalAnim._cb) removalAnim._cb(); listItem._remorseActive = false } }
        PropertyAction { target: listItem; property: "height"; value: listItem.contentHeight }
    }

    function remorseAction(text, callback, timeout) {
        var t = "Deleted", cb = null, to = undefined
        if (typeof text === "function" || (text && text.trigger)) { cb = text; to = callback }
        else { t = text; cb = callback; to = timeout }
        return Remorse.itemAction(listItem, t, function() { listItem.animateRemoval(cb) }, to)
    }

    function remorseDelete(text, callback, timeout) {
        return remorseAction(text, callback, timeout)
    }

    function _openMenu() {
        if (!menu || contextMenu) return
        if (menu.createObject !== undefined) {
            contextMenu = menu.createObject(listItem, {
                "item": listItem,
                "y": Qt.binding(function() { return listItem.contentHeight })
            })
        } else {
            // An item made by the app: shown below the content row like a created one, and kept after it closes
            contextMenu = menu
            contextMenu.parent = listItem
            contextMenu.y = Qt.binding(function() { return listItem.contentHeight })
        }
        if (contextMenu) {
            try { if (contextMenu.closed) contextMenu.closed.connect(function() { contextMenu = null }) } catch(e) {}
            try { if (contextMenu.open) contextMenu.open(listItem); else contextMenu.visible = true } catch(e) { contextMenu.visible = true }
        }
    }

    // Silica API: opens the context menu, sets the given properties on it and returns it
    function openMenu(properties) {
        // A menu that did not open, because it had no content, is kept: open it again
        if (contextMenu && !contextMenu.visible)
            contextMenu.open(listItem)
        else
            _openMenu()
        if (contextMenu && properties) {
            for (var name in properties)
                contextMenu[name] = properties[name]
        }
        return contextMenu
    }

    function closeMenu() {
        if (contextMenu)
            contextMenu.close()
    }

    onPressAndHold: {
        if (showMenuOnPressAndHold)
            openMenu()
    }
}
