import QtQuick
import QtTest
import Sailfish.Silica

Item {
    id: root
    width: 480
    height: 800

    // An empty list with a header, as in harbour-ostos: the placeholder text must not sit on the header
    SilicaListView {
        id: list
        anchors.fill: parent
        model: 0
        header: Item { width: list.width; height: 100 }
        ViewPlaceholder {
            id: placeholder
            enabled: list.count === 0
            text: "-"
        }
    }

    TestCase {
        name: "ViewPlaceholder"
        when: windowShown

        function test_centredInView() {
            verify(placeholder.visible)
            var y = placeholder.mapToItem(list, 0, 0).y
            fuzzyCompare(y + placeholder.height / 2, list.height / 2, 1)
        }
    }
}
