import QtQuick 2.0
import Sailfish.Silica 1.0

Flickable {
    id: root

    property alias model: listView.model
    property alias delegate: listView.delegate
    property alias count: listView.count
    property alias currentIndex: listView.currentIndex
    property alias currentItem: listView.currentItem
    property alias section: listView.section
    property alias header: listView.header
    readonly property Item headerItem: listView.headerItem
    property alias footer: listView.footer
    readonly property Item footerItem: listView.footerItem
    property alias spacing: listView.spacing
    property alias orientation: listView.orientation
    property alias snapMode: listView.snapMode
    property alias highlight: listView.highlight
    property alias highlightFollowsCurrentItem: listView.highlightFollowsCurrentItem
    property alias verticalLayoutDirection: listView.verticalLayoutDirection
    property alias cacheBuffer: listView.cacheBuffer
    property alias displayMarginBeginning: listView.displayMarginBeginning
    property alias displayMarginEnd: listView.displayMarginEnd
    property alias add: listView.add
    property alias addDisplaced: listView.addDisplaced
    property alias displaced: listView.displaced
    property alias move: listView.move
    property alias moveDisplaced: listView.moveDisplaced
    property alias populate: listView.populate
    property alias remove: listView.remove
    property alias removeDisplaced: listView.removeDisplaced
    // The inner list never scrolls: StrictlyEnforceRange is done here, see _followPosition()
    property int highlightRangeMode: ListView.NoHighlightRange
    property alias preferredHighlightBegin: listView.preferredHighlightBegin
    property alias preferredHighlightEnd: listView.preferredHighlightEnd

    property bool quickScroll: false
    property bool quickScrollAnimating: false
    property alias quickScrollEnabled: root.quickScroll
    property Item pullDownMenu
    property Item pushUpMenu
    property QtObject _scrollAnimation
    property bool _pulleyDimmerActive: pullDownMenu && pullDownMenu._activeDimmer || pushUpMenu && pushUpMenu._activeDimmer

    default property alias _data: root.data

    // As in Silica, the header is above the content origin: at the top contentY is minus the header height (apps
    // move items with -contentY, e.g. harbour-ownkeepass headerBox)
    readonly property bool _horizontal: orientation === ListView.Horizontal
    readonly property real _headerHeight: headerItem && !_horizontal ? headerItem.height : 0
    on_HeaderHeightChanged: {
        if (contentY <= 0 && !(pullDownMenu && pullDownMenu.active))
            contentY = -_headerHeight
    }
    topMargin: _headerHeight

    contentWidth: _horizontal ? listView.contentWidth : width
    contentHeight: _horizontal ? height : listView.contentHeight - _headerHeight
    // As a ListView, flick only along the orientation, also when an app sets a contentWidth wider than the view
    // (a Dialog swipe or a horizontal move must not scroll the list sideways)
    flickableDirection: orientation === ListView.Horizontal ? Flickable.HorizontalFlick : Flickable.VerticalFlick

    Item {
        id: listViewContainer
        y: -root._headerHeight
        width: root._horizontal ? listView.contentWidth : parent.width
        height: root._horizontal ? root.height : listView.contentHeight

        ListView {
            id: listView
            anchors.fill: parent
            interactive: false
            boundsBehavior: Flickable.StopAtBounds
        }
    }

    function _attachPullDownMenu(menu) {
        if (!menu) return
        if (menu.parent !== root.contentItem)
            menu.parent = root.contentItem
        menu.width = Qt.binding(function() { return root.width })
        menu.y = Qt.binding(function() { return -root._headerHeight - menu.height })
        menu.z = 200
        if (menu.hasOwnProperty("flickable"))
            menu.flickable = root
    }

    onPullDownMenuChanged: _attachPullDownMenu(pullDownMenu)
    Component.onCompleted: if (pullDownMenu) _attachPullDownMenu(pullDownMenu)

    // The list shows all its items and this flickable scrolls it: x and y are in the content of this flickable, as
    // in Silica. Typed, so that C++ can call them (harbour-books: positionViewAtIndex(int,int)).
    function positionViewAtIndex(index: int, mode: int) {
        let item = listView.itemAtIndex(index)
        if (!item)
            return
        // Along the orientation: x and width of a horizontal list
        let itemStart = _horizontal ? item.x : item.y
        let itemSize = _horizontal ? item.width : item.height
        let viewSize = _horizontal ? width : height
        let position = _horizontal ? contentX : contentY
        let top = position
        if (mode === ListView.Beginning)
            top = itemStart
        else if (mode === ListView.Center)
            top = itemStart + itemSize / 2 - viewSize / 2
        else if (mode === ListView.End)
            top = itemStart + itemSize - viewSize
        else if (itemStart < position)
            top = itemStart
        else if (itemStart + itemSize > position + viewSize)
            top = itemStart + itemSize - viewSize
        if (_horizontal)
            contentX = Math.max(0, Math.min(top, contentWidth - width))
        else
            contentY = Math.max(-_headerHeight, Math.min(top, contentHeight - height))
    }
    function positionViewAtBeginning() {
        if (_horizontal)
            contentX = 0
        else
            contentY = -_headerHeight
    }
    function positionViewAtEnd() {
        if (_horizontal)
            contentX = Math.max(0, contentWidth - width)
        else
            contentY = Math.max(-_headerHeight, contentHeight - height)
    }

    // StrictlyEnforceRange: as in a ListView, the item in the middle of the highlight range is the current item while the
    // view scrolls (harbour-books shows only the current page)
    function _followPosition() {
        if (highlightRangeMode !== ListView.StrictlyEnforceRange)
            return
        let middle = (preferredHighlightBegin + preferredHighlightEnd) / 2
        let index = _horizontal ? indexAt(contentX + middle, contentY + height / 2)
                                : indexAt(contentX + width / 2, contentY + middle)
        if (index >= 0 && index !== currentIndex)
            currentIndex = index
    }
    onContentXChanged: _followPosition()
    onContentYChanged: _followPosition()

    // SnapOneItem: a swipe moves to the next or the previous item and stops at its start, as a page of a book
    property int _snapStartIndex: -1
    onDraggingChanged: {
        if (snapMode !== ListView.SnapOneItem)
            return
        if (dragging) {
            _snapStartIndex = indexAt(contentX + width / 2, contentY + height / 2)
            return
        }
        let start = listView.itemAtIndex(_snapStartIndex)
        if (!start)
            return
        let moved = _horizontal ? contentX - start.x : contentY - start.y
        let size = _horizontal ? width : height
        let index = _snapStartIndex
        if (moved > size / 6)
            index = Math.min(index + 1, count - 1)
        else if (moved < -size / 6)
            index = Math.max(index - 1, 0)
        let item = listView.itemAtIndex(index)
        if (!item)
            return
        cancelFlick()
        snapAnimation.property = _horizontal ? "contentX" : "contentY"
        snapAnimation.to = _horizontal ? Math.min(item.x, contentWidth - width) : Math.min(item.y, contentHeight - height)
        snapAnimation.restart()
    }
    NumberAnimation {
        id: snapAnimation
        target: root
        duration: 200
        easing.type: Easing.OutQuad
    }
    function indexAt(x: real, y: real): int { return listView.indexAt(x, y) }
    function itemAt(x: real, y: real): Item { return listView.itemAt(x, y) }
    function scrollToTop() { contentY = -_headerHeight }
    function scrollToBottom() { contentY = Math.max(0, contentHeight - height) }
}
