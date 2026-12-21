import QtQuick
import Sailfish.Silica 1.0

// Silica's base item: highlighted and the Silica palette for the items inside it.
Item {
    property bool highlighted: false
    // Silica's palette (Theme): the palette of a Qt 6 Item has no secondaryColor, secondaryHighlightColor, ...
    override property QtObject palette: Theme
}
