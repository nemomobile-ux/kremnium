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

MouseArea {
    id: root
    property alias icon: iconImage
    property bool down: pressed && containsMouse
    property bool highlighted: down
    // Silica's palette: the palette of a Qt 6 Item has no secondaryColor, secondaryHighlightColor, ...
    // A color that is not set here comes from the nearest ancestor with a Silica palette, at the top from Theme.
    override property Palette palette: Palette {
        parentPalette: {
            for (let item = root.parent; item; item = item.parent) {
                if (item.palette && item.palette._silicaPalette) {
                    return item.palette
                }
            }
            return null
        }
    }

    implicitWidth: Math.max(Theme.itemSizeSmall, iconImage.width)
    implicitHeight: Math.max(Theme.itemSizeSmall, iconImage.height)

    Icon {
        id: iconImage
        anchors.centerIn: parent
        highlighted: root.highlighted
        opacity: root.enabled ? 1.0 : Theme.opacityLow
    }
}
