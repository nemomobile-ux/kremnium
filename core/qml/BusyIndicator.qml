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
import Nemo.Controls
import Sailfish.Silica 1.0

// Nemo's Spinner shows while it is enabled and has no size of its own
Spinner {
    id: busyIndicator
    property int size: BusyIndicatorSize.Medium
    property bool running: false

    enabled: running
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
}
