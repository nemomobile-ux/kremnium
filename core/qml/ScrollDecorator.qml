// SPDX-License-Identifier: LGPL-2.1-or-later
import QtQuick
import Sailfish.Silica 1.0

// Both scroll bars of a flickable; without flickable, the closest ancestor Flickable
Item {
    id: root
    property Item flickable: _ancestorFlickable

    property Item _ancestorFlickable
    property alias _verticalDecorator: vertical
    property alias _horizontalDecorator: horizontal

    function _findFlickable() {
        var item = parent
        while (item && !(item instanceof Flickable))
            item = item.parent
        _ancestorFlickable = item
    }
    onParentChanged: _findFlickable()
    Component.onCompleted: _findFlickable()

    // The bars are children of the flickable itself, so they do not move with the content
    VerticalScrollDecorator {
        id: vertical
        flickable: root.flickable
        parent: root.flickable
    }
    HorizontalScrollDecorator {
        id: horizontal
        flickable: root.flickable
        parent: root.flickable
    }
}
