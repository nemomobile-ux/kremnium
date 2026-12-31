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

import QtQuick
import Sailfish.Silica 1.0

// The four dots of Nemo's Spinner, in the highlight color of the palette. Silica's indicator turns while running.
Item {
    id: busyIndicator
    // Silica's palette: the palette of a Qt 6 Item has no secondaryColor, secondaryHighlightColor, ...
    // A color that is not set here comes from the nearest ancestor with a Silica palette, at the top from Theme.
    override property Palette palette: Palette {}
    property int size: BusyIndicatorSize.Medium
    property bool running: false
    // The dot drawn brightest
    property int _activeDot: 0

    implicitWidth: {
        switch (size) {
        case BusyIndicatorSize.ExtraSmall:
            return Theme.iconSizeExtraSmall
        case BusyIndicatorSize.Small:
            return Theme.iconSizeSmall
        case BusyIndicatorSize.Large:
            return Theme.iconSizeLarge
        case BusyIndicatorSize.ExtraLarge:
            return Theme.iconSizeExtraLarge
        default:
            return Theme.iconSizeMedium
        }
    }
    implicitHeight: implicitWidth
    opacity: running ? 1.0 : 0.0
    visible: opacity > 0

    Behavior on opacity {
        NumberAnimation { duration: 400 }
    }

    Timer {
        interval: 400
        repeat: true
        running: busyIndicator.running && Qt.application.state === Qt.ApplicationActive
        onTriggered: busyIndicator._activeDot = (busyIndicator._activeDot + 1) % 4
    }

    Grid {
        anchors.centerIn: parent
        columns: 2
        spacing: Math.min(busyIndicator.width, busyIndicator.height) / 5

        Repeater {
            // In the order of a turn: top left, top right, bottom right, bottom left
            model: [0, 1, 3, 2]
            Rectangle {
                width: Math.min(busyIndicator.width, busyIndicator.height) / 5 * 2
                height: width
                radius: width / 2
                color: busyIndicator.palette.highlightColor
                opacity: busyIndicator._activeDot === modelData ? 1.0 : Theme.opacityLow
            }
        }
    }
}
