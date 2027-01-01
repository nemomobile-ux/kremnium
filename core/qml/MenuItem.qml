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
import Sailfish.Silica 1.0 as Silica

MouseArea {
    id: root
    // Silica's palette: the palette of a Qt 6 Item has no secondaryColor, secondaryHighlightColor, ...
    // A color that is not set here comes from the nearest ancestor with a Silica palette, at the top from Theme.
    override property Silica.Palette palette: Silica.Palette {}
    width: parent ? parent.width : implicitWidth
    implicitHeight: Theme.itemSizeSmall
    height: implicitHeight

    property alias text: menuItemText.text
    property alias font: menuItemText.font
    property string description
    property bool down: pressed && containsMouse
    property bool highlighted: down || activeHighlight
    property bool activeHighlight: false
    property color color: root.enabled ? (highlighted ? root.palette.highlightColor : root.palette.primaryColor) : root.palette.secondaryColor
    property alias horizontalAlignment: menuItemText.horizontalAlignment

    signal delayedClick()

    onClicked: {
        delayedClick()
        // A pulley menu held open closes after a tap on one of its items
        if (parent && parent.parent && typeof parent.parent._itemClicked === "function")
            parent.parent._itemClicked()
    }

    Rectangle {
        anchors.fill: parent
        color: root.palette.highlightBackgroundColor
        opacity: root.highlighted ? 0.3 : 0.0
    }

    Label {
        id: menuItemText
        anchors.centerIn: parent
        width: parent.width - Theme.horizontalPageMargin * 2
        horizontalAlignment: Text.AlignHCenter
        color: root.color
        font.pixelSize: Theme.fontSizeMedium
        elide: Text.ElideRight
    }
}
