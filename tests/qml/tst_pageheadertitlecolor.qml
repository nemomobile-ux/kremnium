import QtQuick
import QtTest
import Sailfish.Silica

// harbour-babbage sets titleColor on the PageHeader of its main page; without it the page did not load
Item {
    id: root
    width: 480
    height: 800

    TestCase {
        name: "PageHeaderTitleColor"

        function titleLabel(header) {
            for (var i = 0; i < header.children.length; i++) {
                if (header.children[i].text === header.title)
                    return header.children[i]
            }
            return null
        }

        function test_titleColor() {
            var header = Qt.createQmlObject("import Sailfish.Silica; PageHeader { title: \"Babbage\"; "
                                            + "titleColor: \"#ff0000\" }", root)
            verify(header, "a PageHeader with titleColor loads")
            compare(header.titleColor, Qt.color("#ff0000"))
            compare(titleLabel(header).color, Qt.color("#ff0000"))
            header.destroy()
        }

        function test_defaultTitleColor() {
            var header = Qt.createQmlObject("import Sailfish.Silica; PageHeader { title: \"Babbage\" }", root)
            compare(header.titleColor, Theme.highlightColor)
            header.destroy()
        }
    }
}
