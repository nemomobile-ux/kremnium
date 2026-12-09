import QtQuick
import QtTest
import Sailfish.Silica

Column {
    width: 600

    DetailItem {
        id: detail
        label: "Speed"
        value: "42 km/h"
    }

    // As in Sailfish.Gallery's ImageDetailsItem: a coordinate shown as a link.
    DetailItem {
        id: linkDetail
        label: "Coordinate"
        value: "<a href=\"geo:49.2,16.6\">49.2, 16.6</a>"
        valueTextFormat: Text.StyledText
    }

    SignalSpy {
        id: linkSpy
        target: linkDetail
        signalName: "valueLinkActivated"
    }

    TestCase {
        name: "DetailItem"

        function test_labelAndValue() {
            compare(detail.label, "Speed")
            compare(detail.value, "42 km/h")
            compare(detail.width, 600)
            verify(detail.height > 0)
        }

        function test_centeredColumns() {
            // centered: the label ends left of the middle, the value starts right of it
            verify(detail._valueItem.x >= detail.width / 2)
        }

        function test_valueLink() {
            compare(detail.valueTextFormat, Text.PlainText)
            compare(linkDetail._valueItem.textFormat, Text.StyledText)
            linkDetail._valueItem.linkActivated("geo:49.2,16.6")
            compare(linkSpy.count, 1)
            compare(linkSpy.signalArguments[0][0], "geo:49.2,16.6")
        }
    }
}
