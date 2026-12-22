import QtQuick 2.0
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

    implicitWidth: Theme.iconSizeMedium
    implicitHeight: Theme.iconSizeSmall
    width: implicitWidth
    height: implicitHeight

    onClicked: if (automaticCheck) checked = !checked

    Rectangle {
        anchors.fill: parent
        radius: height/2
        color: root.checked ? root.palette.highlightColor : root.palette.secondaryColor
        opacity: root.checked ? 0.8 : 0.4
    }
    Rectangle {
        width: parent.height - 4
        height: width
        radius: width/2
        anchors.verticalCenter: parent.verticalCenter
        x: root.checked ? parent.width - width - 2 : 2
        color: "white"
        Behavior on x { NumberAnimation { duration: 120 } }
    }

    Image {
        id: iconImage
        visible: false
        width: 0; height: 0
        property bool highlight: false
    }
}
