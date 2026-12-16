import QtQuick
import QtTest
import Sailfish.Silica

Item {
    id: root
    width: 480
    height: 800

    TestCase {
        name: "CoverPage"

        // Silica has no CoverPage, but many apps have one; a type in Sailfish.Silica hides theirs.
        function test_appCoverPageIsUsed() {
            var component = Qt.createComponent("data/app/AppCover.qml")
            compare(component.status, Component.Ready, component.errorString())
            var cover = createTemporaryObject(component, root)
            compare(cover.title, "app")
        }
    }
}
