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

        function test_iconButtonClick() {
            tryVerify(function() { return button.width > 0 })
            mouseClick(button)
            compare(clickedSpy.count, 1)
            compare(button.icon.source.toString(), "image://theme/icon-l-play")
        }
    }
}
