import QtQuick
import QtTest
import Sailfish.Silica

Item {
    id: root
    width: 480
    height: 800

    Row {
        Icon {
            id: mediumIcon
            source: "image://theme/icon-m-add"
        }
        Icon {
            id: smallIcon
            source: "image://theme/icon-s-clear"
        }
        IconButton {
            id: button
            icon.source: "image://theme/icon-l-play"
        }
        IconButton {
            id: disabledButton
            enabled: false
            icon.source: "image://theme/icon-m-pause"
        }
        Icon {
            id: plainIcon
            source: "data/highlightimage/black.png"
            width: 32
            height: 32
        }
        Icon {
            id: coloredIcon
            source: "data/highlightimage/black.png"
            width: 32
            height: 32
            color: "#ff0000"
            highlightColor: "#00ff00"
        }
    }

    // Below the row, which is wider than the window
    IconButton {
        id: fileButton
        y: 200
        // IconButton.qml is in qrc: the path is resolved here
        icon.source: Qt.resolvedUrl("data/highlightimage/black.png")
        icon.width: 32
        icon.height: 32
    }

    SignalSpy {
        id: clickedSpy
        target: button
        signalName: "clicked"
    }

    TestCase {
        name: "Icon"
        when: windowShown

        // The size comes from the icon name, as with Silica's theme images
        function test_sizeFromName() {
            tryCompare(mediumIcon, "width", Theme.iconSizeMedium)
            compare(mediumIcon.height, Theme.iconSizeMedium)
            tryCompare(smallIcon, "width", Theme.iconSizeSmall)
        }

        // An IconButton is as large as its icon (it was 0x0 and could not be seen or tapped)
        function test_iconButtonSize() {
            tryCompare(button.icon, "width", Theme.iconSizeLarge)
            verify(button.width >= Theme.iconSizeLarge)
            verify(button.height >= Theme.iconSizeLarge)
            verify(disabledButton.width >= Theme.itemSizeSmall)
            verify(disabledButton.icon.opacity < 1)
        }

        function isColor(actual, expected) {
            return Math.abs(actual.r - expected.r) < 0.1 && Math.abs(actual.g - expected.g) < 0.1
                   && Math.abs(actual.b - expected.b) < 0.1
        }

        function compareColor(actual, expected, message) {
            verify(isColor(actual, expected), message + ": " + actual + " is not " + expected)
        }

        // As in Silica, an icon is drawn in its color, by default primaryColor, and in highlightColor while
        // highlighted, whatever the color of the file is
        function test_color() {
            tryCompare(plainIcon, "status", Image.Ready)
            tryCompare(coloredIcon, "status", Image.Ready)
            waitForRendering(root)
            compareColor(grabImage(plainIcon).pixel(16, 16), Theme.primaryColor, "an icon without a color")
            compareColor(grabImage(coloredIcon).pixel(16, 16), Qt.rgba(1, 0, 0, 1), "an icon with a color")
            plainIcon.highlighted = true
            coloredIcon.highlighted = true
            // The tinted image loads asynchronously
            tryVerify(function() { return isColor(grabImage(plainIcon).pixel(16, 16), Theme.highlightColor) }, 5000,
                      "a highlighted icon without a color")
            tryVerify(function() { return isColor(grabImage(coloredIcon).pixel(16, 16), Qt.rgba(0, 1, 0, 1)) }, 5000,
                      "a highlighted icon")
            plainIcon.highlighted = false
            coloredIcon.highlighted = false
        }

        // The icon of a pressed IconButton is drawn in highlightColor
        function test_iconButtonPressed() {
            // The middle of the button; a grab of the icon item alone kept showing the old image
            function middle() {
                return grabImage(fileButton).pixel(fileButton.width / 2, fileButton.height / 2)
            }

            tryCompare(fileButton.icon, "status", Image.Ready)
            waitForRendering(root)
            compareColor(middle(), Theme.primaryColor, "not pressed")
            mousePress(fileButton)
            // The tinted image loads asynchronously
            tryVerify(function() { return isColor(middle(), Theme.highlightColor) }, 5000, "pressed")
            mouseRelease(fileButton)
        }

        function test_iconButtonClick() {
            tryVerify(function() { return button.width > 0 })
            mouseClick(button)
            compare(clickedSpy.count, 1)
            compare(button.icon.source.toString(), "image://theme/icon-l-play")
        }
    }
}
