import QtQuick 2.0
import Sailfish.Silica 1.0

// As in Silica: a grid of colors; a tap emits colorClicked, the app pops the page
Page {
    id: root

    property color color: "white"
    property var colors: ["#e60003", "#e6007c", "#e700cc", "#9d00e7", "#7b00e6", "#5d00e5", "#0077e7", "#01a9e7",
                          "#00cce7", "#00e696", "#00e600", "#99e600", "#e3e601", "#e5bc00", "#e78601"]

    signal colorClicked(color color)

    SilicaFlickable {
        anchors.fill: parent
        contentHeight: grid.height + Theme.paddingLarge * 2

        Grid {
            id: grid

            property real cellSize: Math.floor((width - (columns - 1) * spacing) / columns)

            x: Theme.horizontalPageMargin
            y: Theme.paddingLarge
            width: parent.width - 2 * Theme.horizontalPageMargin
            columns: 4
            spacing: Theme.paddingMedium

            Repeater {
                model: root.colors

                BackgroundItem {
                    readonly property color color: modelData
                    readonly property bool selected: Qt.colorEqual(color, root.color)

                    objectName: "colorItem" + index
                    width: grid.cellSize
                    height: grid.cellSize
                    onClicked: root.colorClicked(color)

                    Rectangle {
                        anchors.fill: parent
                        anchors.margins: parent.selected ? Theme.paddingSmall : 0
                        color: parent.color
                        radius: Theme.paddingSmall
                    }
                    Rectangle {
                        anchors.fill: parent
                        visible: parent.selected
                        color: "transparent"
                        border.width: Theme.paddingSmall / 2
                        border.color: root.palette.primaryColor
                        radius: Theme.paddingSmall
                    }
                }
            }
        }
    }
}
