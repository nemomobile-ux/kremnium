import QtQuick 2.0
import Sailfish.Silica 1.0

MouseArea {
    id: root

    property bool highlighted: pressed && containsMouse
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
    property bool down: pressed && containsMouse
    property color highlightedColor: Theme.rgba(Theme.highlightBackgroundColor, Theme.highlightBackgroundOpacity)
    // As in Silica: _showPress is true while the press is shown, _backgroundColor is the color drawn behind the
    // content. An item can set either one, e.g. _backgroundColor: "transparent" or a color of its own.
    property bool _showPress: highlighted
    property color _backgroundColor: _showPress ? highlightedColor : "transparent"
    property bool _pressEffectDelay: false
    property var _feedbackEffect

    property real contentWidth: width
    property real contentHeight: Theme.itemSizeSmall
    // As in Silica: apps size the item by contentItem.height. ListItem sets its own content item.
    property Item contentItem: _contentItem

    implicitWidth: Theme.itemSizeExtraLarge
    implicitHeight: contentHeight

    Rectangle {
        anchors.fill: parent
        color: root._backgroundColor
    }

    Item {
        id: _contentItem
        width: root.contentWidth
        height: root.contentHeight
    }
}
