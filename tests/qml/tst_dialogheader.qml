import QtQuick
import QtTest
import Sailfish.Silica

Item {
    id: root
    width: 480
    height: 800

    Dialog {
        id: dialog
        anchors.fill: parent
        property bool valid: true
        canAccept: valid

        SilicaFlickable {
            anchors.fill: parent
            contentHeight: column.height
            Column {
                id: column
                width: parent.width
                DialogHeader {
                    id: header
                    title: "Title"
                }
            }
        }
    }

    SignalSpy { id: acceptedSpy; target: dialog; signalName: "accepted" }
    SignalSpy { id: rejectedSpy; target: dialog; signalName: "rejected" }
    SignalSpy { id: blockedSpy; target: dialog; signalName: "acceptBlocked" }

    TestCase {
        name: "DialogHeader"
        when: windowShown

        function init() {
            acceptedSpy.clear()
            rejectedSpy.clear()
            blockedSpy.clear()
            dialog.valid = true
        }

        function test_findsDialog() {
            compare(header.dialog, dialog)
        }

        // A tap on the accept text accepts the dialog, as in Silica
        function test_acceptTap() {
            mouseClick(header, header.width - 20, header.height / 2)
            compare(acceptedSpy.count, 1)
            compare(rejectedSpy.count, 0)
        }

        // A tap on the cancel text rejects it
        function test_cancelTap() {
            mouseClick(header, 20, header.height / 2)
            compare(rejectedSpy.count, 1)
            compare(acceptedSpy.count, 0)
        }

        // A swipe inside the page (not from the screen edge, which lipstick takes) accepts to the left, rejects to
        // the right; a vertical move does neither
        function test_swipe() {
            mouseDrag(dialog, 360, 400, -250, 0)
            compare(acceptedSpy.count, 1)
            mouseDrag(dialog, 120, 400, 250, 0)
            compare(rejectedSpy.count, 1)
            mouseDrag(dialog, 240, 600, 0, -250)
            compare(acceptedSpy.count, 1)
            compare(rejectedSpy.count, 1)
        }

        // While the dialog cannot be accepted the accept text is disabled
        function test_cannotAccept() {
            dialog.valid = false
            compare(header.acceptTextEnabled, false)
            mouseClick(header, header.width - 20, header.height / 2)
            compare(acceptedSpy.count, 0)
        }
    }
}
