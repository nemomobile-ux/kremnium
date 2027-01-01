import QtQuick
import Sailfish.Silica 1.0

MouseArea {
    id: root
    // Silica's palette: the palette of a Qt 6 Item has no secondaryColor, secondaryHighlightColor, ...
    // A color that is not set here comes from the nearest ancestor with a Silica palette, at the top from Theme.
    override property Palette palette: Palette {}
    property bool checked: false
    property bool automaticCheck: true
    property bool down: pressed && containsMouse
    property bool highlighted: down
    property bool busy: false
    property alias icon: iconImage

    // As in Silica, the icon is shown in the switch: above the track here
    implicitWidth: Math.max(track.width, iconImage.visible ? iconImage.width : 0)
    implicitHeight: (iconImage.visible ? iconImage.height + Theme.paddingSmall : 0) + track.height
    width: implicitWidth
    height: implicitHeight

    onClicked: if (automaticCheck) checked = !checked

    Rectangle {
        anchors.fill: track
        radius: height/2
        color: root.checked ? root.palette.highlightColor : root.palette.secondaryColor
        opacity: root.checked ? 0.8 : 0.4
    }
    // The knob in primaryColor: white on a dark background, black on a light one
    Rectangle {
        width: track.height - 4
        height: width
        radius: width/2
        anchors.verticalCenter: track.verticalCenter
        x: track.x + (root.checked ? track.width - width - 2 : 2)
        color: root.palette.primaryColor
        Behavior on x { NumberAnimation { duration: 120 } }
    }

    Item {
        id: track
        width: Theme.iconSizeMedium
        height: Theme.iconSizeSmall
        anchors.bottom: parent.bottom
        anchors.horizontalCenter: parent.horizontalCenter
    }

    Icon {
        id: iconImage
        anchors.top: parent.top
        anchors.horizontalCenter: parent.horizontalCenter
        visible: source.toString().length > 0
        highlighted: root.highlighted
    }
}
