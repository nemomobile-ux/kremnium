import QtQuick
import QtTest
import Sailfish.Silica

Item {
    id: root
    width: 480
    height: 800

    Component {
        id: pageComponent
        Page { }
    }

    TestCase {
        name: "Page"
        when: windowShown

        // A Silica page has no Glacier header; Nemo's HeaderToolsLayout warned in every app.
        function test_noHeaderTools() {
            failOnWarning(/HeaderToolsLayout/)
            var page = createTemporaryObject(pageComponent, root)
            verify(page)
            wait(0)
        }

        // The width arrives before the height. An app that anchors an item only in landscape kept that position.
        function test_notLandscapeWithoutHeight() {
            var page = createTemporaryObject(pageComponent, root, { width: 0, height: 0 })
            verify(page)
            page.width = 480
            verify(page.isPortrait)
            page.height = 800
            verify(page.isPortrait)
            page.width = 800
            page.height = 480
            verify(page.isLandscape)
        }
    }
}
