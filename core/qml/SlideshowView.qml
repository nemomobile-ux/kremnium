import QtQuick 2.0

// Silica's SlideshowView: a looping PathView that shows one item of itemWidth x itemHeight in its centre and moves
// one item per flick, horizontally or vertically
PathView {
    id: view

    property real itemWidth: width
    property real itemHeight: height
    property int orientation: Qt.Horizontal

    // The current item and one neighbour on each side; fewer when the model is smaller
    readonly property int _itemsOnPath: Math.max(1, Math.min(count, 3))
    readonly property real _pathLength: _itemsOnPath * (orientation === Qt.Horizontal ? itemWidth : itemHeight)

    pathItemCount: _itemsOnPath
    snapMode: PathView.SnapOneItem
    highlightRangeMode: PathView.StrictlyEnforceRange
    preferredHighlightBegin: 0.5
    preferredHighlightEnd: 0.5
    interactive: count > 1

    path: Path {
        startX: view.orientation === Qt.Horizontal ? (view.width - view._pathLength) / 2 : view.width / 2
        startY: view.orientation === Qt.Horizontal ? view.height / 2 : (view.height - view._pathLength) / 2
        PathLine {
            x: view.orientation === Qt.Horizontal ? (view.width + view._pathLength) / 2 : view.width / 2
            y: view.orientation === Qt.Horizontal ? view.height / 2 : (view.height + view._pathLength) / 2
        }
    }
}
