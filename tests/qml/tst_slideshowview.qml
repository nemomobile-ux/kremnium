import QtQuick
import QtTest
import Sailfish.Silica

Item {
    id: root
    width: 480
    height: 800

    SlideshowView {
        id: slideshow
        anchors.fill: parent
        model: 4
        delegate: Rectangle {
            width: slideshow.itemWidth
            height: slideshow.itemHeight
            objectName: "slide" + index
        }
    }

    SlideshowView {
        id: single
        width: 200
        height: 100
        model: 1
        delegate: Item {
            width: single.itemWidth
            height: single.itemHeight
            objectName: "slide" + index
        }
    }

    TestCase {
        name: "SlideshowView"
        when: windowShown

        function slide(view, index) {
            for (let i = 0; i < view.children.length; i++) {
                if (view.children[i].objectName === "slide" + index)
                    return view.children[i]
            }
            return null
        }

        function test_currentItemFillsView() {
            compare(slideshow.itemWidth, 480)
            compare(slideshow.itemHeight, 800)
            const current = slide(slideshow, 0)
            verify(current)
            compare(current.x, 0)
            compare(current.y, 0)
            // The next item waits right of the view, the last one left of it: the view loops
            compare(slide(slideshow, 1).x, 480)
            compare(slide(slideshow, 3).x, -480)
        }

        function test_flickMovesOneItem() {
            slideshow.currentIndex = 0
            mouseDrag(slideshow, 400, 400, -300, 0)
            tryCompare(slideshow, "currentIndex", 1)
            tryCompare(slideshow, "moving", false)
            compare(slide(slideshow, 1).x, 0)
        }

        function test_singleItem() {
            compare(single.interactive, false)
            compare(slide(single, 0).x, 0)
            compare(slide(single, 0).y, 0)
        }
    }
}
