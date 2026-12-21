import QtQuick
import Sailfish.Silica 1.0

// A monochrome image drawn in color, or in highlightColor while highlighted. Like Silica's HighlightImage, the image
// is used as a mask: a black or a white symbol takes the same color. Without a color it is shown unchanged.
// The theme image provider colors the file, so this works with the software renderer too.
Item {
    id: root

    property url source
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
    property color color: "transparent"
    property color highlightColor: Theme.highlightColor

    property alias status: image.status
    property alias progress: image.progress
    property alias fillMode: image.fillMode
    property alias sourceSize: image.sourceSize
    property alias asynchronous: image.asynchronous
    property alias cache: image.cache
    property alias smooth: image.smooth
    property alias mipmap: image.mipmap
    property alias mirror: image.mirror
    property alias horizontalAlignment: image.horizontalAlignment
    property alias verticalAlignment: image.verticalAlignment
    property alias paintedWidth: image.paintedWidth
    property alias paintedHeight: image.paintedHeight

    readonly property color _tint: highlighted ? highlightColor : color

    implicitWidth: image.implicitWidth
    implicitHeight: image.implicitHeight

    // The path the theme image provider can open, or "" when the source cannot be colored (e.g. http)
    function _themePath(url) {
        var text = String(url)
        if (text.indexOf("image://theme/") === 0)
            return text.substring(14).split("?")[0]
        // A query is not part of the file name (Tooter: "icon-m-bookmark.svg?")
        if (text.indexOf("file://") === 0)
            return decodeURIComponent(text.substring(7).split("?")[0])
        if (text.indexOf("qrc:") === 0)
            return ":" + text.substring(4).split("?")[0]
        return ""
    }

    Image {
        id: image
        anchors.fill: parent
        fillMode: Image.PreserveAspectFit
        source: {
            // A relative source is relative to the file that uses the HighlightImage, as with an Image
            var url = Qt.resolvedUrl(root.source, root)
            var path = root._themePath(url)
            if (root._tint.a > 0 && path !== "")
                return "image://theme/" + path + "?" + root._tint
            return url
        }
    }
}
