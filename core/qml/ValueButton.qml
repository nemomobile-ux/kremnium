import QtQuick 2.0
import Sailfish.Silica 1.0

BackgroundItem {
    id: root
    property string label
    property string value
    property string description
    property alias valueColor: valueLabel.color
    implicitHeight: Math.max(Theme.itemSizeSmall, textColumn.height + Theme.paddingSmall * 2)
    width: parent ? parent.width : implicitWidth
    Column {
        id: textColumn
        anchors.left: parent.left
        anchors.leftMargin: Theme.horizontalPageMargin
        anchors.right: parent.right
        anchors.rightMargin: Theme.horizontalPageMargin
        anchors.verticalCenter: parent.verticalCenter
        // As in Silica: "Label  value" on one row, the value goes to the next row when both don't fit
        Flow {
            width: parent.width
            spacing: Theme.paddingMedium
            Label {
                text: root.label
                width: Math.min(implicitWidth, parent.width)
                wrapMode: Text.Wrap
                color: Theme.primaryColor
            }
            Label {
                id: valueLabel
                text: root.value
                width: Math.min(implicitWidth, parent.width)
                wrapMode: Text.Wrap
                color: Theme.highlightColor
            }
        }
        Label { text: root.description; visible: text.length>0; color: Theme.secondaryColor; font.pixelSize: Theme.fontSizeExtraSmall; width: parent.width; wrapMode: Text.Wrap }
    }
}
