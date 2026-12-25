import QtQuick
import Sailfish.Silica 1.0

Page {
    id: root
    property bool canAccept: true
    property int acceptDestinationAction: PageStackAction.Push
    property var acceptDestination
    property var acceptDestinationProperties
    property var acceptDestinationInstance: null
    property bool acceptPending: false
    property bool _openedEmitted: false
    _backSwipeEnabled: false
    forwardNavigation: true
    signal accepted()
    signal rejected()
    signal canceled()
    signal exited()
    signal done()
    signal acceptBlocked()
    signal opened()

    // As in Silica, opened() comes once when the dialog is shown, before the user sees it; apps fill their fields in
    // onOpened (harbour-ostos ItemEditPage). A page without a transition goes to Active directly.
    onStatusChanged: {
        if ((status === PageStatus.Activating || status === PageStatus.Active) && !_openedEmitted) {
            _openedEmitted = true
            opened()
        }
    }

    function open(accept) { if (accept) accept(); }
    function accept() {
        if (!canAccept) { acceptBlocked(); return }
        accepted(); done()
        if (!pageStack)
            return
        // As in Silica, an accepted dialog with an acceptDestination goes there instead of back to the previous page
        if (!acceptDestination) {
            pageStack.pop()
        } else if (acceptDestinationAction === PageStackAction.Pop) {
            pageStack.pop(acceptDestination)
        } else {
            let properties = acceptDestinationProperties ? acceptDestinationProperties : {}
            if (acceptDestinationAction === PageStackAction.Replace)
                acceptDestinationInstance = pageStack.replace(acceptDestination, properties)
            else
                acceptDestinationInstance = pageStack.push(acceptDestination, properties)
        }
    }
    function reject() { rejected(); done(); if (pageStack) pageStack.pop() }
    function close() { reject() }

    // As in Silica, a horizontal swipe anywhere on the dialog accepts it (to the left, towards the accept text) or
    // rejects it (to the right), also when it starts inside the page. A handler of the content item: it takes over
    // only after a horizontal move, so taps and vertical flicks still reach the content. forwardNavigation and
    // backNavigation turn each direction off, as in Silica.
    DragHandler {
        id: swipeHandler
        property real distance: 0
        target: null
        yAxis.enabled: false
        onActiveTranslationChanged: if (active) distance = activeTranslation.x
        onActiveChanged: {
            if (active)
                return
            if (distance < -Theme.itemSizeLarge && root.forwardNavigation)
                root.accept()
            else if (distance > Theme.itemSizeLarge && root.backNavigation)
                root.reject()
            distance = 0
        }
    }
}
