import QtQuick
import QtTest
import Sailfish.Silica

Item {
    id: root
    width: 480
    height: 800

    Row {
        BusyIndicator {
            id: small
            running: true
            size: BusyIndicatorSize.Small
        }
        BusyIndicator {
            id: medium
            running: true
        }
        BusyIndicator {
            id: stopped
        }
    }

    BusyLabel {
        id: busyLabel
        y: 200
        text: "Loading"
        running: true
    }

    TestCase {
        name: "BusyIndicator"
        when: windowShown

        // Nemo's Spinner has no size of its own: in a Row it was 0x0 and never seen
        function test_sizeFromSizeProperty() {
            compare(small.width, Theme.iconSizeSmall)
            compare(small.height, Theme.iconSizeSmall)
            compare(medium.width, Theme.iconSizeMedium)
        }

        // As in Silica, an indicator is idle until running is set
        function test_running() {
            compare(stopped.running, false)
            compare(stopped.enabled, false)
            compare(medium.enabled, true)
        }

        // The label of a BusyLabel goes away with the indicator
        function test_busyLabelHidesText() {
            var label = busyLabel.children[1]
            compare(label.text, "Loading")
            verify(label.visible)
            busyLabel.running = false
            verify(!label.visible)
        }
    }
}
