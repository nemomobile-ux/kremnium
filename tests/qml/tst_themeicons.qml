import QtQuick
import QtTest
import Sailfish.Silica

// The theme icons come from tests/qml/data/themes (M_THEME_DIR, set by ctest): white 16x16 bluetooth-b.png, plus.png,
// lock.png, hand-pointer.png, thumbs-up.png, wifi.png and signal.png
Item {
    id: root
    width: 480
    height: 800

    // A Silica component imports Nemo, whose plugin also adds a "theme" provider, as in an app
    Rectangle {
        anchors.fill: parent
        color: "black"
    }
    Button {
        y: 400
        text: "Button"
    }

    Image {
        id: direct
        source: "image://theme/icon-m-bluetooth?#ff0000"
    }
    Image {
        id: mapped
        x: 100
        source: "image://theme/icon-s-add?#00ff00"
    }
    // The two states of the gesture lock button of harbour-papocchio
    Image {
        id: screenlock
        y: 100
        source: "image://theme/icon-m-screenlock?#0000ff"
    }
    Image {
        id: gesture
        x: 100
        y: 100
        source: "image://theme/icon-m-gesture?#0000ff"
    }
    // Icons of packaged Sailfish apps: harbour-sailhn (score), harbour-stumblefish (Wi-Fi and cell buttons)
    Image {
        id: like
        y: 200
        source: "image://theme/icon-s-like?#0000ff"
    }
    Image {
        id: wlan
        x: 100
        y: 200
        source: "image://theme/icon-m-wlan?#0000ff"
    }
    Image {
        id: mobileNetwork
        x: 200
        y: 200
        source: "image://theme/icon-m-mobile-network?#0000ff"
    }
    Image {
        id: glacierName
        x: 200
        source: "image://theme/plus"
    }
    Image {
        id: unknown
        x: 300
        source: "image://theme/icon-l-no-such-icon"
    }

    TestCase {
        name: "ThemeIcons"
        when: windowShown

        // A Silica name loads its Glacier icon at the size of its prefix, in the asked color
        function test_bluetooth() {
            tryCompare(direct, "status", Image.Ready)
            compare(direct.implicitWidth, Theme.iconSizeMedium)
            var image = grabImage(direct)
            compare(image.pixel(direct.width / 2, direct.height / 2), Qt.color("#ff0000"))
        }

        // icon-s-add is the Font Awesome "plus" of the Glacier theme
        function test_mappedName() {
            tryCompare(mapped, "status", Image.Ready)
            compare(mapped.implicitWidth, Theme.iconSizeSmall)
            var image = grabImage(mapped)
            compare(image.pixel(mapped.width / 2, mapped.height / 2), Qt.color("#00ff00"))
        }

        function test_gestureLockIcons() {
            var images = [screenlock, gesture]
            for (var i = 0; i < images.length; i++) {
                tryCompare(images[i], "status", Image.Ready)
                compare(images[i].implicitWidth, Theme.iconSizeMedium)
                var image = grabImage(images[i])
                compare(image.pixel(images[i].width / 2, images[i].height / 2), Qt.color("#0000ff"))
            }
        }

        function test_appIcons() {
            var images = [like, wlan, mobileNetwork]
            for (var i = 0; i < images.length; i++) {
                tryCompare(images[i], "status", Image.Ready)
                var image = grabImage(images[i])
                compare(image.pixel(images[i].width / 2, images[i].height / 2), Qt.color("#0000ff"), images[i].source)
            }
        }

        // A Glacier name keeps its own size, as with the Nemo provider
        function test_glacierName() {
            tryCompare(glacierName, "status", Image.Ready)
            compare(glacierName.implicitWidth, 16)
        }

        // An unknown icon is empty at its size, not Nemo's big placeholder
        function test_unknown() {
            tryCompare(unknown, "status", Image.Ready)
            compare(unknown.implicitWidth, Theme.iconSizeLarge)
            var image = grabImage(unknown)
            compare(image.pixel(unknown.width / 2, unknown.height / 2), Qt.color("black"))
        }
    }
}
