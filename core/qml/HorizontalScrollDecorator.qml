// SPDX-License-Identifier: LGPL-2.1-or-later
import QtQuick
import Nemo as NemoStyle

// The horizontal bar of Nemo's vertical ScrollDecorator, at the bottom edge of the flickable
Rectangle {
    id: root
    property Item flickable: parent

    visible: flickable ? flickable.contentWidth > flickable.width : false
    color: NemoStyle.Theme.accentColor
    border.width: 1
    border.color: Qt.alpha(NemoStyle.Theme.backgroundColor, 0.5)

    height: NemoStyle.Theme.itemSpacingExtraSmall
    width: flickable && flickable.contentWidth > 0 ? flickable.width * flickable.width / flickable.contentWidth : 0
    // A sibling of the flickable starts at its left edge
    x: (flickable && parent === flickable.parent ? flickable.x : 0)
       + (flickable && flickable.contentWidth > 0
          ? flickable.width / flickable.contentWidth * (flickable.contentX - flickable.originX) : 0)

    anchors {
        bottom: flickable ? flickable.bottom : undefined
        bottomMargin: NemoStyle.Theme.itemSpacingExtraSmall / 2
    }

    // As VerticalScrollDecorator: a decorator in the content of a SilicaFlickable decorates the flickable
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
