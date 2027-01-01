import QtQuick
import Sailfish.Silica 1.0

MouseArea {
    id: root
    // Silica's palette: the palette of a Qt 6 Item has no secondaryColor, secondaryHighlightColor, ...
    // A color that is not set here comes from the nearest ancestor with a Silica palette, at the top from Theme.
    override property Palette palette: Palette {}
    property alias text: label.text
    property alias description: desc.text
    property bool checked: false
    property bool automaticCheck: true
    property bool down: pressed && containsMouse
    property bool highlighted: down
    property bool busy: false
    property alias icon: iconItem

    implicitWidth: parent ? parent.width : Theme.itemSizeLarge
    implicitHeight: Math.max(Theme.itemSizeSmall, contentColumn.implicitHeight + Theme.paddingMedium * 2)
    height: implicitHeight

    onClicked: if (automaticCheck) checked = !checked

    Rectangle {
        id: indicator
        anchors.left: parent.left
        anchors.leftMargin: Theme.horizontalPageMargin
        anchors.verticalCenter: parent.verticalCenter
        width: Theme.iconSizeSmall
        height: width
        radius: 4
        color: root.checked ? root.palette.highlightColor : root.palette.secondaryColor
        opacity: 0.6
    }

    // Silica's IconTextSwitch sets the icon; TextSwitch shows none unless its source is set
    Icon {
        id: iconItem
        anchors.left: indicator.right
        anchors.leftMargin: visible ? Theme.paddingMedium : 0
        anchors.verticalCenter: parent.verticalCenter
        width: visible ? implicitWidth : 0
        visible: source.toString().length > 0
        highlighted: root.highlighted
    }

    Column {
        id: contentColumn
        anchors.left: iconItem.right
        anchors.leftMargin: Theme.paddingMedium
        anchors.right: parent.right
        anchors.rightMargin: Theme.horizontalPageMargin
        anchors.verticalCenter: parent.verticalCenter
        spacing: Theme.paddingSmall
        Label {
            id: label
            width: parent.width
            wrapMode: Text.Wrap
            color: root.enabled ? root.palette.primaryColor : root.palette.secondaryColor
        }
        Label {
            id: desc
            width: parent.width
            visible: text.length > 0
            wrapMode: Text.Wrap
            font.pixelSize: Theme.fontSizeExtraSmall
            color: root.palette.secondaryColor
        }
    }
}
