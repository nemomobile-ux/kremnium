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

// As in Silica: covers an item while its action waits; a tap cancels the action, the timeout runs it
Item {
    id: remorse

    property string text
    property string cancelText: qsTr("Tap to cancel")
    readonly property bool pending: _pending
    property real leftMargin: Theme.horizontalPageMargin
    property real rightMargin: Theme.horizontalPageMargin
    property int wrapMode: Text.NoWrap
    property int horizontalAlignment: Text.AlignLeft
    property bool _pending: false
    property var _callback: null
    property real _remaining: 1

    signal canceled
    signal triggered

    anchors.fill: parent
    z: 1000
    visible: _pending

    function execute(item, text, callback, timeout) {
        if (item)
            parent = item
        remorse.text = text
        _callback = callback
        countdown.duration = timeout > 0 ? timeout : 5000
        _pending = true
        countdown.restart()
    }
    function cancel() {
        if (!_pending)
            return
        _pending = false
        countdown.stop()
        canceled()
    }
    // The callback may destroy this item (a removed delegate): it runs last
    function trigger() {
        if (!_pending)
            return
        _pending = false
        countdown.stop()
        let callback = _callback
        triggered()
        if (callback)
            callback()
    }

    NumberAnimation {
        id: countdown
        target: remorse
        property: "_remaining"
        from: 1
        to: 0
        onFinished: remorse.trigger()
    }

    Rectangle {
        anchors.fill: parent
        color: Theme.highlightDimmerColor
        opacity: 0.8
    }
    Rectangle {
        width: parent.width * remorse._remaining
        height: parent.height
        color: Theme.highlightBackgroundColor
        opacity: Theme.highlightBackgroundOpacity
    }
    MouseArea {
        anchors.fill: parent
        onClicked: remorse.cancel()
    }
    Column {
        anchors.left: parent.left
        anchors.leftMargin: remorse.leftMargin
        anchors.right: parent.right
        anchors.rightMargin: remorse.rightMargin
        anchors.verticalCenter: parent.verticalCenter
        Label {
            width: parent.width
            text: remorse.text
            wrapMode: remorse.wrapMode
            horizontalAlignment: remorse.horizontalAlignment
            truncationMode: TruncationMode.Fade
            color: Theme.highlightColor
        }
        Label {
            width: parent.width
            text: remorse.cancelText
            horizontalAlignment: remorse.horizontalAlignment
            font.pixelSize: Theme.fontSizeExtraSmall
            color: Theme.secondaryHighlightColor
        }
    }
}
