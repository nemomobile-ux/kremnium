import QtQuick
import Sailfish.Silica 1.0

Page {
    id: root
    property bool canAccept: true
    property int acceptDestinationAction
    property var acceptDestination
    property var acceptDestinationProperties
    property int acceptDestinationInstance
    property bool acceptPending: false
    _backSwipeEnabled: false
    signal accepted()
    signal rejected()
    signal canceled()
    signal exited()
    signal done()
    signal acceptBlocked()
    signal opened()

    function open(accept) { if (accept) accept(); }
    function accept() {
        if (!canAccept) { acceptBlocked(); return }
        accepted(); done(); if (pageStack) pageStack.pop()
    }
    function reject() { rejected(); done(); if (pageStack) pageStack.pop() }
    function close() { reject() }

    // As in Silica, a horizontal swipe anywhere on the dialog accepts it (to the left, towards the accept text) or
    // rejects it (to the right), also when it starts inside the page. A handler of the content item: it takes over
    // only after a horizontal move, so taps and vertical flicks still reach the content.
    DragHandler {
        id: swipeHandler
        property real distance: 0
        target: null
        yAxis.enabled: false
        onActiveTranslationChanged: if (active) distance = activeTranslation.x
        onActiveChanged: {
            if (active)
                return
            if (distance < -Theme.itemSizeLarge)
                root.accept()
            else if (distance > Theme.itemSizeLarge)
                root.reject()
            distance = 0
        }
    }
}
