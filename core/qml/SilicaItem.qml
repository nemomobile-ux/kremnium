import QtQuick
import Sailfish.Silica 1.0

// Silica's base item: highlighted and the Silica palette for the items inside it.
Item {
    // As in Silica: highlighted follows the nearest ancestor that has one, e.g. the pressed BackgroundItem around it
    property bool highlighted: {
        for (let item = parent; item; item = item.parent) {
            if (item.highlighted !== undefined) {
                return item.highlighted
            }
        }
        return false
    }
    // Silica's palette (Theme): the palette of a Qt 6 Item has no secondaryColor, secondaryHighlightColor, ...
    override property QtObject palette: Theme
}
