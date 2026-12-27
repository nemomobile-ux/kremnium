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
import Sailfish.Silica 1.0

// As in Silica: a RemorseItem at the top of its parent, usually a page
Item {
    id: popup

    property alias text: item.text
    property alias cancelText: item.cancelText
    readonly property bool pending: item.pending

    signal canceled
    signal triggered

    anchors.left: parent ? parent.left : undefined
    anchors.right: parent ? parent.right : undefined
    height: Theme.itemSizeLarge
    z: 1000
    visible: item.pending

    function execute(text, callback, timeout) {
        item.execute(null, text, callback, timeout)
    }
    function cancel() {
        item.cancel()
    }
    function trigger() {
        item.trigger()
    }

    RemorseItem {
        id: item
        onCanceled: popup.canceled()
        onTriggered: popup.triggered()
    }
}
