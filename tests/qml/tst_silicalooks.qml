// SPDX-License-Identifier: LGPL-2.1-or-later
import QtQuick
import QtTest
import Sailfish.Silica

// The theme icons come from tests/qml/data/themes (M_THEME_DIR, set by ctest)
Item {
    id: root
    width: 480
    height: 800

    Rectangle {
        anchors.fill: parent
        color: "black"
    }
    // harbour-sailmines colors the numbers of its cells, which are disabled when revealed
    Button {
        id: colored
        text: "1"
        color: "#ff0000"
    }
    Button {
        id: disabled
        y: 100
        text: "2"
        enabled: false
    }
    // harbour-sailmines zoom-out button
    Image {
        id: remove
        y: 200
        source: "image://theme/icon-m-remove?#00ff00"
    }

    function findLabel(item, text) {
        for (var i = 0; i < item.children.length; i++) {
            var child = item.children[i]
            if (child.text === text && child.color !== undefined)
                return child
            var found = findLabel(child, text)
            if (found)
                return found
        }
        return null
    }

    TestCase {
        name: "SilicaLooks"
        when: windowShown

        function test_buttonColor() {
            compare(root.findLabel(colored, "1").color, Qt.color("#ff0000"))
        }

        function test_disabledButton() {
            var label = root.findLabel(disabled, "2")
            compare(label.color, disabled.palette.primaryColor)
            compare(label.opacity, Theme.opacityLow)
        }

        // Silica: the small cover has the shape of the large one, only smaller; Silica's sizes times the pixel ratio
        function test_coverSizes() {
            verify(Theme.coverSizeSmall.width < Theme.coverSizeLarge.width)
            verify(Theme.coverSizeSmall.height < Theme.coverSizeLarge.height)
            fuzzyCompare(Theme.coverSizeLarge.width / Theme.coverSizeLarge.height, 0.625, 0.01)
            fuzzyCompare(Theme.coverSizeSmall.width / Theme.coverSizeSmall.height, 0.625, 0.01)
            fuzzyCompare(Theme.coverSizeLarge.width, 234 * Theme.pixelRatio, 1)
        }

        // silicacomponentgallery SearchPage: the text of a removed delegate is undefined during its remove animation
        function test_highlightUndefinedText() {
            compare(Theme.highlightText(undefined, "a", "red"), "")
            compare(Theme.highlightText("ab", "a", "#ff0000"), "<font color='#ffff0000'>a</font>b")
        }

        // A minus as in Silica, not the Font Awesome "remove" (a cross)
        function test_removeIcon() {
            tryCompare(remove, "status", Image.Ready)
            var image = grabImage(remove)
            compare(image.pixel(remove.width / 2, remove.height / 2), Qt.color("#00ff00"))
            compare(image.pixel(remove.width / 2, remove.height / 8), Qt.color("black"))
        }
    }
}
