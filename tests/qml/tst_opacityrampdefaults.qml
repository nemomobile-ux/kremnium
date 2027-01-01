import QtQuick
import QtTest
import Sailfish.Silica

Item {
    width: 480
    height: 800

    Rectangle {
        id: source
        width: 400
        height: 100
    }

    OpacityRampEffect {
        id: ramp
        sourceItem: source
    }

    TestCase {
        name: "OpacityRampDefaults"
        when: windowShown

        // The defaults of the Silica docs: an app that sets only offset gets the documented ramp
        function test_defaults() {
            compare(ramp.direction, OpacityRamp.LeftToRight)
            compare(ramp.offset, 0.5)
            compare(ramp.slope, 2.0)
        }
    }
}
