// SPDX-License-Identifier: LGPL-2.1-or-later
import QtQuick
import QtTest
import Sailfish.Silica

Item {
    id: root
    width: 480
    height: 800

    Component {
        id: pageComponent
        Page {
            id: page
            width: 480
            height: 800
            property alias button: button
            // harbour-solver Integral.qml anchors an IconButton to the page
            Rectangle {
                id: button
                width: 10
                height: 10
                anchors.right: page.right
            }
        }
    }

    Component {
        id: coverComponent
        CoverBackground {
            id: cover
            property alias loader: loader
            // harbour-counter CoverPage.qml
            Item {
                id: loader
                anchors.fill: cover
            }
        }
    }

    Component {
        id: flickableComponent
        SilicaFlickable {
            anchors.fill: parent
            contentHeight: 2000
            property alias decorator: decorator
            // harbour-solver Integral.qml
            VerticalScrollDecorator {
                id: decorator
            }
        }
    }

    TestCase {
        name: "ChildAnchors"
        when: windowShown

        function test_anchorToPage() {
            var page = createTemporaryObject(pageComponent, root)
            compare(page.button.parent, page)
            compare(page.button.x, 470)
        }

        function test_anchorToCover() {
            var cover = createTemporaryObject(coverComponent, root)
            compare(cover.loader.parent, cover)
            compare(cover.loader.width, root.width)
            compare(cover.loader.height, root.height)
        }

        function test_transparentCover() {
            var cover = createTemporaryObject(coverComponent, root, { transparent: true })
            compare(cover.color.a, 0)
        }

        function test_scrollDecoratorInFlickable() {
            var flickable = createTemporaryObject(flickableComponent, root)
            compare(flickable.decorator.parent, flickable)
            verify(flickable.decorator.visible)
            verify(flickable.decorator.x > root.width / 2, "at the right edge")
        }

        function test_screenHeight() {
            var page = createTemporaryObject(pageComponent, root)
            compare(page._screenHeight, Screen.height)
        }
    }
}
