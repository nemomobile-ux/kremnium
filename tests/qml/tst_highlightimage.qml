import QtQuick
import QtTest
import Sailfish.Silica

// HighlightImage draws a monochrome image in its color, and in highlightColor while highlighted, whatever the
// color of the image file is (apps ship black or white symbols). Without a color it shows the image unchanged.
Item {
    id: root
    width: 200
    height: 100

    Row {
        HighlightImage {
            id: plainImage
            source: "data/highlightimage/black.png"
            width: 32
            height: 32
        }
        HighlightImage {
            id: blackImage
            source: "data/highlightimage/black.png"
            width: 32
            height: 32
            color: "#ff0000"
            highlightColor: "#00ff00"
        }
        HighlightImage {
            id: whiteImage
            source: "data/highlightimage/white.png"
            width: 32
            height: 32
            color: "#ff0000"
        }
        HighlightImage {
            id: queryImage
            // Tooter writes its icons as "../../images/icon-m-bookmark.svg?"
            source: "data/highlightimage/black.png?"
            width: 32
            height: 32
            color: "#ff0000"
        }
    }

    TestCase {
        name: "HighlightImage"
        when: windowShown

        function pixel(item, x, y) {
            var image = grabImage(item)
            return image.pixel(x, y)
        }

        function compareColor(actual, expected, message) {
            verify(Math.abs(actual.r - expected.r) < 0.1 && Math.abs(actual.g - expected.g) < 0.1
                   && Math.abs(actual.b - expected.b) < 0.1, message + ": " + actual + " is not " + expected)
        }

        function test_noColor() {
            tryCompare(plainImage, "status", Image.Ready)
            compareColor(pixel(plainImage, 16, 16), Qt.rgba(0, 0, 0, 1), "an image without a color is unchanged")
        }

        function test_color() {
            tryCompare(blackImage, "status", Image.Ready)
            tryCompare(whiteImage, "status", Image.Ready)
            waitForRendering(root)
            compareColor(pixel(blackImage, 16, 16), Qt.rgba(1, 0, 0, 1), "a black image takes the color")
            compareColor(pixel(whiteImage, 16, 16), Qt.rgba(1, 0, 0, 1), "a white image takes the color")
            // grabImage shows the window behind transparent pixels: the corner looks as the corner of the plain image
            compareColor(pixel(blackImage, 1, 1), pixel(plainImage, 1, 1), "the transparent part is not colored")
        }

        // A query in a file URL is not part of the file name
        function test_fileUrlWithQuery() {
            tryCompare(queryImage, "status", Image.Ready)
            waitForRendering(root)
            compareColor(pixel(queryImage, 16, 16), Qt.rgba(1, 0, 0, 1), "an image with a query takes the color")
        }

        function test_highlighted() {
            tryCompare(blackImage, "status", Image.Ready)
            blackImage.highlighted = true
            waitForRendering(root)
            compareColor(pixel(blackImage, 16, 16), Qt.rgba(0, 1, 0, 1), "a highlighted image takes highlightColor")
            blackImage.highlighted = false
        }
    }
}
