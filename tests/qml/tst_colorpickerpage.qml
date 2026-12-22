import QtQuick
import QtTest
import Sailfish.Silica

// The Palette page of the component gallery pushes a ColorPickerPage and waits for colorClicked
Item {
    id: root
    width: 480
    height: 800

    Component {
        id: firstPage
        Page { }
    }

    ApplicationWindow {
        id: window
        anchors.fill: parent
        initialPage: firstPage
    }

    SignalSpy {
        id: clickedSpy
        signalName: "colorClicked"
    }

    TestCase {
        name: "ColorPickerPage"
        when: windowShown

        function test_colorClicked() {
            var page = window.pageStack.push("Sailfish.Silica.ColorPickerPage",
                                             { "color": "#00ff00", "colors": ["#ff0000", "#00ff00", "#0000ff"] })
            verify(page !== null, "pushed")
            tryCompare(window.pageStack, "busy", false)
            clickedSpy.target = page
            var item = findChild(page, "colorItem2")
            verify(item, "an item per color")
            verify(Qt.colorEqual(item.color, "#0000ff"))
            verify(findChild(page, "colorItem1").selected, "the current color is marked")
            mouseClick(item)
            compare(clickedSpy.count, 1)
            verify(Qt.colorEqual(clickedSpy.signalArguments[0][0], "#0000ff"))
            window.pageStack.pop()
            tryCompare(window.pageStack, "depth", 1)
        }

        function test_defaultColors() {
            var page = window.pageStack.push("Sailfish.Silica.ColorPickerPage")
            tryCompare(window.pageStack, "busy", false)
            verify(page.colors.length > 0, "Silica's colors when the app gives none")
            verify(findChild(page, "colorItem0"))
            window.pageStack.pop()
            tryCompare(window.pageStack, "depth", 1)
        }
    }
}
