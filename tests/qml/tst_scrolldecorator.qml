import QtQuick
import QtTest
import Sailfish.Silica

Item {
    id: root
    width: 480
    height: 800

    // As in cooktimer SettingPage: the decorator in the content, no flickable given; inside another flickable
    Flickable {
        id: outerFlick
        width: 400
        height: 300
        contentHeight: height * 2
        SilicaFlickable {
            id: flick
            width: 400
            height: 300
            contentWidth: width * 2
            contentHeight: height * 2
            Column {
                ScrollDecorator { id: deco }
            }
        }
    }

    // As in the Silica docs example: the flickable given
    SilicaFlickable {
        id: givenFlick
        y: 320
        width: 400
        height: 200
        contentWidth: width * 4
        contentHeight: height
        ScrollDecorator { id: givenDeco; flickable: givenFlick }
    }

    SilicaListView {
        id: hlist
        y: 540
        width: 400
        height: 100
        orientation: ListView.Horizontal
        model: 10
        delegate: Item { width: 100; height: 100 }
        HorizontalScrollDecorator { id: hdeco }
    }

    TestCase {
        name: "ScrollDecorator"
        when: windowShown

        function cleanup() {
            flick.contentX = 0
            flick.contentY = 0
            givenFlick.contentX = 0
        }

        // The rectangle of a bar in the coordinates of the flickable
        function barRect(bar, view) {
            var pos = bar.mapToItem(view, 0, 0)
            return { "x": pos.x, "y": pos.y, "width": bar.width, "height": bar.height }
        }

        function test_findsAncestorFlickable() {
            compare(deco.flickable, flick)
            compare(givenDeco.flickable, givenFlick)
            compare(hdeco.flickable, hlist)
            compare(deco._verticalDecorator.parent, flick)
            compare(deco._horizontalDecorator.parent, flick)
        }

        function test_bothBars() {
            verify(deco._verticalDecorator.visible)
            verify(deco._horizontalDecorator.visible)
            var v = barRect(deco._verticalDecorator, flick)
            compare(v.height, 150)
            compare(v.y, 0)
            verify(v.x > flick.width - 20 && v.x < flick.width)
            var h = barRect(deco._horizontalDecorator, flick)
            compare(h.width, 200)
            compare(h.x, 0)
            verify(h.y > flick.height - 20 && h.y < flick.height)
        }

        // The bars show the position and stay at the edges of the view
        function test_barsFollowContent() {
            flick.contentX = flick.contentWidth - flick.width
            flick.contentY = flick.contentHeight - flick.height
            var v = barRect(deco._verticalDecorator, flick)
            compare(v.y + v.height, flick.height)
            verify(v.x > flick.width - 20 && v.x < flick.width)
            var h = barRect(deco._horizontalDecorator, flick)
            compare(h.x + h.width, flick.width)
            verify(h.y > flick.height - 20 && h.y < flick.height)
        }

        // No vertical bar when the content is not higher than the view
        function test_onlyNeededBars() {
            verify(!givenDeco._verticalDecorator.visible)
            verify(givenDeco._horizontalDecorator.visible)
            compare(givenDeco._horizontalDecorator.width, 100)
            givenFlick.contentX = 800
            compare(barRect(givenDeco._horizontalDecorator, givenFlick).x, 200)
        }

        function test_horizontalScrollDecorator() {
            verify(hdeco.visible)
            compare(hdeco.width, 400 * 400 / 1000)
            hlist.positionViewAtEnd()
            var h = barRect(hdeco, hlist)
            compare(h.x + h.width, hlist.width)
            verify(h.y > hlist.height - 20 && h.y < hlist.height)
        }
    }
}
