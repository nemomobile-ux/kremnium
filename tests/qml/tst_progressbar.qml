import QtQuick
import QtTest
import Sailfish.Silica

Item {
    id: root
    width: 480
    height: 800

    Column {
        width: parent.width

        ProgressBar {
            id: labelled
            width: parent.width
            maximumValue: 100
            value: 69
            valueText: value
            label: "Progress"
        }
        ProgressBar {
            id: plain
            width: parent.width
            indeterminate: true
        }
    }

    TestCase {
        name: "ProgressBar"
        when: windowShown

        function findText(item, text) {
            for (var i = 0; i < item.children.length; ++i) {
                var child = item.children[i]
                if (child.text === text)
                    return child
            }
            return null
        }

        // Silica shows the value above the bar and the label below it
        function test_labelAndValueShown() {
            var label = findText(labelled, "Progress")
            var value = findText(labelled, "69")
            verify(label !== null)
            verify(value !== null)
            verify(label.visible && value.visible)
            verify(value.y + value.height <= labelled.background.y + 1)
            verify(label.y >= labelled.background.y + labelled.background.height - 1)
            verify(labelled.height > plain.height)
        }

        // Without texts the bar is as before
        function test_plainBar() {
            compare(plain.topPadding, 0)
            compare(plain.bottomPadding, 0)
        }
    }
}
