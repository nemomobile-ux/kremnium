import QtQuick
import QtTest
import Sailfish.Silica

// harbour-fahrplan2 puts "from<br>to" in the title of the journey pages and lays out labels below the header
Item {
    width: 480
    height: 800

    Column {
        width: parent.width

        PageHeader {
            id: oneLine
            title: "Journey"
        }
        PageHeader {
            id: twoLines
            title: "<b>Berlin</b> to<br><b>S Potsdam Hauptbahnhof</b>"
        }
        PageHeader {
            id: threeLines
            title: "Berlin<br>Potsdam<br>Hauptbahnhof"
        }
    }

    TestCase {
        name: "PageHeaderHeight"

        function test_oneLine() {
            compare(oneLine.height, Theme.itemSizeLarge)
        }

        function test_titleFits() {
            // Two lines of fontSizeLarge may fit into itemSizeLarge; more lines make the header higher
            verify(twoLines.height >= oneLine.height)
            verify(threeLines.height > oneLine.height, "three lines make the header higher")
            for (var i = 0; i < twoLines.children.length; i++) {
                var child = twoLines.children[i]
                if (child.text === twoLines.title) {
                    verify(child.y >= 0, "the title starts inside the header")
                    verify(child.y + child.height <= twoLines.height, "the title ends inside the header")
                }
            }
        }
    }
}
