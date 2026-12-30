import QtQuick
import QtTest
import Sailfish.Silica

// harbour-ortolano shows "No activities" as an InfoLabel in the Column header of its list
Item {
    width: 480
    height: 800

    Column {
        id: column
        width: parent.width

        InfoLabel {
            id: label
            text: "No activities"
        }
    }

    TestCase {
        name: "InfoLabel"
        when: windowShown

        function test_pageMargins() {
            compare(label.x, Theme.horizontalPageMargin)
            compare(label.width, column.width - 2 * Theme.horizontalPageMargin)
            compare(label.horizontalAlignment, Text.AlignHCenter)
        }
    }
}
