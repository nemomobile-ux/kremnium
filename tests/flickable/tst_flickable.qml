import QtQuick
import QtTest
import Sailfish.Silica

Item {
    width: 400
    height: 800

    SilicaFlickable {
        id: fillFlickable
        width: 400
        height: 800

        Rectangle {
            id: filler
            anchors.fill: parent
        }
    }

    SilicaFlickable {
        id: columnFlickable
        width: 400
        height: 800

        Column {
            width: parent.width

            Rectangle {
                width: 10
                height: 1000
            }
        }
    }

    TestCase {
        name: "SilicaFlickable"

        function test_childFillsFlickable() {
            compare(filler.height, 800)
            fillFlickable.height = 500
            compare(filler.height, 500)
            fillFlickable.height = 900
            compare(filler.height, 900)
        }

        function test_contentHeightFollowsContent() {
            compare(columnFlickable.contentHeight, 1000)
        }
    }
}
