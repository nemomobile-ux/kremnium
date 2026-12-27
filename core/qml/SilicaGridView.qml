import QtQuick 2.0
import Sailfish.Silica 1.0

Flickable {
    id: root
    property alias model: gridView.model
    property alias delegate: gridView.delegate
    property alias cellWidth: gridView.cellWidth
    property alias cellHeight: gridView.cellHeight
    property alias header: gridView.header
    property alias footer: gridView.footer
    property alias count: gridView.count
    property alias currentIndex: gridView.currentIndex
    property alias currentItem: gridView.currentItem
    property alias headerItem: gridView.headerItem
    property alias footerItem: gridView.footerItem
    property alias add: gridView.add
    property alias addDisplaced: gridView.addDisplaced
    property alias displaced: gridView.displaced
    property alias move: gridView.move
    property alias moveDisplaced: gridView.moveDisplaced
    property alias populate: gridView.populate
    property alias remove: gridView.remove
    property alias removeDisplaced: gridView.removeDisplaced
    property bool quickScroll: false
    property alias quickScrollEnabled: root.quickScroll
    property Item pullDownMenu
    property Item pushUpMenu

    default property alias _data: root.data

    contentWidth: width
    contentHeight: gridView.contentHeight

    GridView {
        id: gridView
        anchors.fill: parent
        interactive: false
        clip: true
    }

    function _attachPullDownMenu(menu) {
        if (!menu) return
        if (menu.parent !== root.contentItem)
            menu.parent = root.contentItem
        menu.width = Qt.binding(function() { return root.width })
        menu.y = Qt.binding(function() { return -menu.height })
        menu.z = 200
        if (menu.hasOwnProperty("flickable"))
            menu.flickable = root
    }
    onPullDownMenuChanged: _attachPullDownMenu(pullDownMenu)

    // The grid shows all its rows and this flickable scrolls it: x and y are in the content of this flickable
    function indexAt(x: real, y: real): int {
        return gridView.indexAt(x + gridView.contentX, y + gridView.contentY)
    }
    function itemAt(x: real, y: real): Item {
        return gridView.itemAt(x + gridView.contentX, y + gridView.contentY)
    }
    function positionViewAtIndex(index: int, mode: int) {
        let item = gridView.itemAtIndex(index)
        if (!item)
            return
        let y = item.y - gridView.contentY
        let top = contentY
        if (mode === GridView.Beginning)
            top = y
        else if (mode === GridView.Center)
            top = y + item.height / 2 - height / 2
        else if (mode === GridView.End)
            top = y + item.height - height
        else if (y < contentY)
            top = y
        else if (y + item.height > contentY + height)
            top = y + item.height - height
        contentY = Math.max(0, Math.min(top, contentHeight - height))
    }
    function positionViewAtBeginning() { contentY = 0 }
    function positionViewAtEnd() { contentY = Math.max(0, contentHeight - height) }

    Component.onCompleted: if (pullDownMenu) _attachPullDownMenu(pullDownMenu)
}
