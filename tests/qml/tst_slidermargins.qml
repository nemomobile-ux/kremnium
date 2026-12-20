import QtQuick
import QtTest
import Sailfish.Silica

// Slider.leftMargin and rightMargin, as Tooter sets them on its audio slider
Item {
    width: 480
    height: 800

    Slider {
        id: plain
        width: 400
    }
    Slider {
        id: withMargins
        y: 200
        width: 400
        leftMargin: 20
        rightMargin: 30
    }

    TestCase {
        name: "SliderMargins"
        when: windowShown

        function test_margins() {
            compare(plain.leftMargin, 0)
            compare(plain.rightMargin, 0)
            const bar = withMargins.children[0]
            compare(bar.x, 20)
            compare(bar.width, 350)
        }
    }
}
