import QtQuick 2.0
import Sailfish.Silica 1.0

ListView {
    id: root

    property bool quickScroll: false
    property bool quickScrollAnimating: false
    property real quickScrollEnabled: quickScroll
    property Item pullDownMenu
    property Item pushUpMenu
    property QtObject _scrollAnimation
    property bool _pulleyDimmerActive: pullDownMenu && pullDownMenu._activeDimmer || pushUpMenu && pushUpMenu._activeDimmer

    boundsBehavior: Flickable.DragOverBounds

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
    Component.onCompleted: if (pullDownMenu) _attachPullDownMenu(pullDownMenu)

    function scrollToTop() { positionViewAtBeginning() }
    function scrollToBottom() { positionViewAtEnd() }
}
