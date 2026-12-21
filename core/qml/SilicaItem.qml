import QtQuick
import Sailfish.Silica 1.0

// Silica's base item: highlighted and the Silica palette for the items inside it.
Item {
    id: root

    // As in Silica: highlighted follows the nearest ancestor that has one, e.g. the pressed BackgroundItem around it
    property bool highlighted: {
        for (let item = parent; item; item = item.parent) {
            if (item.highlighted !== undefined) {
                return item.highlighted
            }
        }
        return false
    }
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
}
