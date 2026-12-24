import QtQuick 2.0
import QtTest 1.0
import Sailfish.Silica 1.0

// Silica apps import QtQuick 2.0 and read containsPress of a ListItem (harbour-fahrplan2 StationTileDelegate). The
// properties of MouseArea newer than 2.0 must be there all the same, as with Silica's own items.
Item {
    id: root
    width: 480
    height: 800

    BackgroundItem { id: backgroundItem; property var seen: containsPress }
    ListItem { id: listItem; property var seen: containsPress }
    GridItem { id: gridItem; property var seen: containsPress }
    Button { id: button; property var seen: containsPress }
    IconButton { id: iconButton; property var seen: containsPress }
    Switch { id: iconSwitch; property var seen: containsPress }
    TextSwitch { id: textSwitch; property var seen: containsPress }

    TestCase {
        name: "MouseAreaProperties"

        function test_containsPress() {
            compare(backgroundItem.seen, false, "BackgroundItem")
            compare(listItem.seen, false, "ListItem")
            compare(gridItem.seen, false, "GridItem")
            compare(button.seen, false, "Button")
            compare(iconButton.seen, false, "IconButton")
            compare(iconSwitch.seen, false, "Switch")
            compare(textSwitch.seen, false, "TextSwitch")
        }
    }
}
