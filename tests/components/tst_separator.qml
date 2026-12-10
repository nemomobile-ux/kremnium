import QtQuick
import QtTest
import Sailfish.Silica

Item {
    width: 400
    height: 100

    Separator {
        id: separator
        width: parent.width
        color: "red"
        horizontalAlignment: Qt.AlignHCenter
    }

    TestCase {
        name: "Separator"
        when: windowShown

        function test_size() {
            compare(separator.height, 2)
            compare(separator.width, 400)
        }

        function test_centerIsStrongest() {
            compare(separator._strongColor.r, 1)
            compare(separator._strongColor.a, Theme.opacityHigh)
            compare(separator._fadedColor.a, 0)
        }
    }
}
