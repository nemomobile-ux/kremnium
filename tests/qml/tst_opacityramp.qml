import QtQuick
import QtTest
import Sailfish.Silica

Item {
    id: root
    width: 480
    height: 800

    // As in cooktimer DishPage
    Item {
        width: 400
        height: 100
        clip: true
        Rectangle {
            id: line
            x: -400
            width: 800
            height: parent.height
            color: "white"
        }
        OpacityRampEffect {
            id: ramp
            sourceItem: line
            slope: 0.25
            offset: 0.0
            clampFactor: -0.90
            direction: OpacityRamp.BottomToTop
        }
    }

    OpacityRampEffect {
        id: plainRamp
    }

    TestCase {
        name: "OpacityRamp"
        when: windowShown

        // A page that sets clampFactor did not load
        function test_clampFactor() {
            compare(ramp.clampFactor, -0.9)
            compare(plainRamp.clampFactor, 0)
        }
    }
}
