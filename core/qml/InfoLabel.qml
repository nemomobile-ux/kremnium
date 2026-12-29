import QtQuick 2.0
import Sailfish.Silica 1.0

Label {
    // As in Silica, the label keeps the page margins on both sides (harbour-ortolano puts it in a Column)
    x: Theme.horizontalPageMargin
    width: parent ? parent.width - 2 * x : implicitWidth
    horizontalAlignment: Text.AlignHCenter
    wrapMode: Text.Wrap
    color: palette.highlightColor
    font.pixelSize: Theme.fontSizeLarge
}
