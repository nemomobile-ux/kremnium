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
    property alias highlightRangeMode: listView.highlightRangeMode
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
    readonly property real _headerHeight: headerItem ? headerItem.height : 0
    on_HeaderHeightChanged: {
        if (contentY <= 0 && !(pullDownMenu && pullDownMenu.active))
            contentY = -_headerHeight
    }
    topMargin: _headerHeight

    contentWidth: width
    contentHeight: listView.contentHeight - _headerHeight
    // As a ListView, flick only along the orientation, also when an app sets a contentWidth wider than the view
    // (a Dialog swipe or a horizontal move must not scroll the list sideways)
    flickableDirection: orientation === ListView.Horizontal ? Flickable.HorizontalFlick : Flickable.VerticalFlick

    Item {
        id: listViewContainer
        y: -root._headerHeight
        width: parent.width
        height: listView.contentHeight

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
        let top = contentY
        if (mode === ListView.Beginning)
            top = item.y
        else if (mode === ListView.Center)
            top = item.y + item.height / 2 - height / 2
        else if (mode === ListView.End)
            top = item.y + item.height - height
        else if (item.y < contentY)
            top = item.y
        else if (item.y + item.height > contentY + height)
            top = item.y + item.height - height
        contentY = Math.max(-_headerHeight, Math.min(top, contentHeight - height))
    }
    function positionViewAtBeginning() { contentY = -_headerHeight }
    function positionViewAtEnd() { contentY = Math.max(-_headerHeight, contentHeight - height) }
    function indexAt(x: real, y: real): int { return listView.indexAt(x, y) }
    function itemAt(x: real, y: real): Item { return listView.itemAt(x, y) }
    function scrollToTop() { contentY = -_headerHeight }
    function scrollToBottom() { contentY = Math.max(0, contentHeight - height) }
}
