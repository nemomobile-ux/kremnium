// SPDX-License-Identifier: LGPL-2.1-or-later
import QtQuick
import QtTest
import Sailfish.Silica

Item {
    id: root
    width: 480
    height: 800

    Slider {
        id: slider
        y: 100
        width: 400
        minimumValue: 0
        maximumValue: 100
        value: 10
    }

    SignalSpy {
        id: releasedSpy
        target: slider
        signalName: "released"
    }
    SignalSpy {
        id: holdSpy
        target: slider
        signalName: "pressAndHold"
    }

    TestCase {
        name: "SliderPress"
        when: windowShown

        function init() {
            slider.value = 10
            releasedSpy.clear()
            holdSpy.clear()
        }

        // harbour-plotter redraws its plot in onReleased
        function test_released() {
            mousePress(slider, 300, slider.height / 4)
            verify(slider.pressed)
            mouseRelease(slider, 300, slider.height / 4)
            compare(releasedSpy.count, 1)
            compare(holdSpy.count, 0)
        }

        function test_pressAndHold() {
            mousePress(slider, 300, slider.height / 4)
            holdSpy.wait(3000)
            mouseRelease(slider, 300, slider.height / 4)
            compare(releasedSpy.count, 1)
        }

        // harbour-barcode cancels the zoom slider when it gets disabled
        function test_cancel() {
            mousePress(slider, 300, slider.height / 4)
            mouseMove(slider, 350, slider.height / 4)
            verify(slider.value > 10, "the drag moved the value")
            slider.cancel()
            compare(slider.value, 10)
            mouseRelease(slider, 350, slider.height / 4)
            compare(slider.value, 10)
            compare(releasedSpy.count, 0)
        }
    }
}
