import QtQuick 2.0
import Sailfish.Silica 1.0

Item {
    id: root
    // Silica's palette: the palette of a Qt 6 Item has no secondaryColor, secondaryHighlightColor, ...
    // A color that is not set here comes from the nearest ancestor with a Silica palette, at the top from Theme.
    override property Palette palette: Palette {}
    property alias text: label.text
    property bool running: true
    implicitHeight: Theme.itemSizeLarge
    width: parent ? parent.width : implicitWidth
    BusyIndicator {
        id: ind
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.verticalCenter: parent.verticalCenter
        running: root.running
        visible: root.running
    }
    Label {
        id: label
        anchors.top: ind.bottom
        anchors.topMargin: Theme.paddingMedium
        anchors.horizontalCenter: parent.horizontalCenter
        color: root.palette.secondaryHighlightColor
        visible: root.running
    }
}
