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
    }
}
