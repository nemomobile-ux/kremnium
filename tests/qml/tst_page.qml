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
    }
}
