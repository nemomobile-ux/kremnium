// SPDX-License-Identifier: LGPL-2.1-or-later
import QtQuick
import Sailfish.Silica 1.0

// A bar behind the highlighted item, as wide as its view (harbour-books link menu)
Rectangle {
    id: bar

    property Item highlightedItem

    color: Theme.highlightBackgroundColor
    opacity: Theme.highlightBackgroundOpacity
    visible: highlightedItem !== null

    function highlight(item, view) {
        clearHighlight()
        highlightedItem = item
        if (item.highlighted !== undefined)
            item.highlighted = true
        let area = view ? view : item
        let position = area.mapToItem(parent, 0, 0)
        x = position.x
        y = item.mapToItem(parent, 0, 0).y
        width = area.width
        height = item.height
    }

    function clearHighlight() {
        if (highlightedItem && highlightedItem.highlighted !== undefined)
            highlightedItem.highlighted = false
        highlightedItem = null
    }
}
