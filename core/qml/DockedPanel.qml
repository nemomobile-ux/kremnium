import QtQuick 2.0
import Sailfish.Silica 1.0

Item {
    id: root
    property bool open: false
    property bool opened: open
    property bool expanded: open
    property bool modal: false
    property bool docked: true
    property int dock: Dock.Bottom
    property real visibleSize: open ? (dock === Dock.Left || dock === Dock.Right ? width : height) : 0
    property real _visibleSize: visibleSize
    property alias background: bg.data
    property alias contentItem: flickable.contentItem
    // As in Silica, where DockedPanel is a SilicaFlickable
    property alias contentHeight: flickable.contentHeight
    property alias contentWidth: flickable.contentWidth

    default property alias _content: flickable.flickableData

    z: 10
    // A closed panel is hidden; an open one sits at the edge of its dock
    visible: open
    x: dock === Dock.Right && parent ? parent.width - width : 0
    y: dock === Dock.Bottom && parent ? parent.height - height : 0

    Rectangle {
        id: bg
        anchors.fill: parent
        color: Theme.highlightDimmerColor
        opacity: 0.9
        z: -1
    }
    Flickable {
        id: flickable
        anchors.fill: parent
        // Content that fits the panel does not move
        boundsBehavior: Flickable.StopAtBounds
        clip: contentHeight > height || contentWidth > width
    }

    function show(immediate) { open = true }
    function hide(immediate) { open = false }
}
