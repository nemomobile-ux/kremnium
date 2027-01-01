// SPDX-License-Identifier: LGPL-2.1-or-later
import QtQuick
import QtTest
import Sailfish.Silica

// A Slider as the delegate of a Repeater with a JS array model. Number in Slider.qml was looked up in the model
// data of the delegate: "TypeError: Property 'Number' of object QQmlDMListAccessorData is not a function".
Item {
    id: root
    width: 480
    height: 800

    Component {
        id: sliderColumn
        Column {
            property alias repeater: repeater
            width: 480
            Repeater {
                id: repeater
                model: [ "first", "second" ]
                Slider {
                    width: 400
                    value: 0.3
                }
            }
        }
    }

    TestCase {
        name: "SliderRepeater"

        function test_arrayModel() {
            failOnWarning(/TypeError/)
            const column = createTemporaryObject(sliderColumn, root)
            compare(column.repeater.count, 2)
            compare(column.repeater.itemAt(0).value, 0.3)
            column.repeater.itemAt(1).value = 0.6
            compare(column.repeater.itemAt(1).value, 0.6)
        }
    }
}
