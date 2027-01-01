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

Item {
    id: root
    // Silica's palette: the palette of a Qt 6 Item has no secondaryColor, secondaryHighlightColor, ...
    // A color that is not set here comes from the nearest ancestor with a Silica palette, at the top from Theme.
    override property Silica.Palette palette: Silica.Palette {}
    property string text
    property string hintText
    property real verticalOffset
    property real horizontalOffset
    // As in Silica: the space between the edges of the placeholder and its texts, and the format of both texts
    property real leftMargin: Theme.horizontalPageMargin
    property real rightMargin: Theme.horizontalPageMargin
    property int textFormat: Text.PlainText
    property alias flickable: root._flickable
    property var _flickable
    // As in Silica, enabled shows the placeholder. It is Item.enabled: an own property would shadow it.
    visible: enabled
    anchors.horizontalCenter: parent ? parent.horizontalCenter : undefined
    width: parent ? parent.width : implicitWidth
    // As in Silica, in the vertical centre of the view. Items declared in a ListView or a Flickable go into its
    // contentItem, so the view is the parent of the parent.
    readonly property Item _view: _flickable ? _flickable
                                             : (parent && parent.parent && parent.parent.contentItem === parent
                                                ? parent.parent : null)
    y: {
        if (_view && parent === _view.contentItem)
            return _view.originY + (_view.height - height) / 2 + verticalOffset
        return parent ? (parent.height - height) / 2 + verticalOffset : 0
    }
    implicitHeight: column.implicitHeight
    height: implicitHeight

    Column {
        id: column
        x: root.leftMargin
        width: parent.width - root.leftMargin - root.rightMargin
        spacing: Theme.paddingMedium
        Label {
            width: parent.width
            horizontalAlignment: Text.AlignHCenter
            wrapMode: Text.Wrap
            color: root.palette.highlightColor
            font.pixelSize: Theme.fontSizeExtraLarge
            textFormat: root.textFormat
            text: root.text
            visible: text.length > 0
        }
        Label {
            width: parent.width
            horizontalAlignment: Text.AlignHCenter
            wrapMode: Text.Wrap
            color: root.palette.secondaryHighlightColor
            font.pixelSize: Theme.fontSizeSmall
            textFormat: root.textFormat
            text: root.hintText
            visible: text.length > 0
        }
    }
}
