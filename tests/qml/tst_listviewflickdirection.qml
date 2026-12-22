import QtQuick
import QtTest
import Sailfish.Silica

// A SilicaListView flicks only vertically, as a ListView does, also when the app sets a contentWidth wider than the
// view (harbour-ostos FirstPage). A horizontal swipe then reaches the Dialog and accepts it.
Item {
    id: root
    width: 480
    height: 800

    Dialog {
        id: dialog
        anchors.fill: parent

        SilicaListView {
            id: view
            anchors.fill: parent
            anchors.margins: 2
            contentWidth: parent.width
            header: Item { width: view.width; height: 50 }
            model: 0
            ViewPlaceholder { enabled: true; text: "-" }
            PullDownMenu { MenuItem { text: "Item" } }
        }
    }

    SignalSpy { id: acceptedSpy; target: dialog; signalName: "accepted" }

    TestCase {
        name: "ListViewFlickDirection"
        when: windowShown

        function test_direction() {
            compare(view.flickableDirection, Flickable.VerticalFlick)
        }

        function test_swipeAcceptsDialog() {
            mouseDrag(dialog, 360, 400, -250, 0)
            compare(view.contentX, 0)
            compare(acceptedSpy.count, 1)
        }
    }
}
