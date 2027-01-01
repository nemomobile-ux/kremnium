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

import Nemo
import Nemo.Controls

ScrollDecorator{
    flickable: parent
    // As in Silica, a decorator in the content of a SilicaFlickable decorates the flickable
    // (SilicaFlickable puts its children into an item in the contentItem)
    function _moveToFlickable() {
        if (parent instanceof Flickable)
            return
        var content = parent
        for (var i = 0; i < 2 && content && content.parent; i++) {
            if (content.parent instanceof Flickable && content.parent.contentItem === content) {
                parent = content.parent
                return
            }
            content = content.parent
        }
    }
    onParentChanged: _moveToFlickable()
    Component.onCompleted: _moveToFlickable()
}
