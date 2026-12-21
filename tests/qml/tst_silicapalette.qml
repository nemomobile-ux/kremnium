import QtQuick
import QtTest
import Sailfish.Silica

// Silica apps read palette.secondaryColor and friends inside Silica items. Qt 6 gives every Item a palette of its
// own without these colors, so the Silica items bring the Silica palette (as in harbour-fahrplan2).
Item {
    id: root
    width: 480
    height: 800

    Label { id: label; property color seen: palette.secondaryColor }
    HighlightImage { id: highlightImage; property color seen: palette.secondaryHighlightColor }
    Icon { id: icon; property color seen: palette.highlightColor }
    BackgroundItem { id: backgroundItem; property color seen: palette.primaryColor }
    ListItem { id: listItem; property color seen: palette.secondaryColor }
    IconButton { id: iconButton; property color seen: palette.secondaryColor }
    GridItem { id: gridItem; property color seen: palette.secondaryColor }

    // As in harbour-fahrplan2 ModePicker: the icon and the text of a button follow its highlighted state
    BackgroundItem {
        id: button
        Column {
            HighlightImage { id: buttonImage; color: highlighted ? palette.secondaryHighlightColor : palette.secondaryColor }
            Label { id: buttonLabel }
            Icon { id: buttonIcon }
            Label { id: fixedLabel; highlighted: false }
        }
    }

    // As in harbour-fahrplan2 GradientBackground: a GradientStop has no palette, the root SilicaItem gives it
    Component {
        id: gradientComponent
        SilicaItem {
            id: gradientRoot
            property alias stop: stop
            Rectangle {
                gradient: Gradient {
                    GradientStop { id: stop; color: gradientRoot.highlighted ? palette.secondaryHighlightColor : palette.secondaryColor }
                }
            }
        }
    }

    TestCase {
        name: "SilicaPalette"
        when: windowShown

        function test_itemsHaveSilicaColors() {
            verify(Qt.colorEqual(label.seen, Theme.secondaryColor), "Label")
            verify(Qt.colorEqual(highlightImage.seen, Theme.secondaryHighlightColor), "HighlightImage")
            verify(Qt.colorEqual(icon.seen, Theme.highlightColor), "Icon")
            verify(Qt.colorEqual(backgroundItem.seen, Theme.primaryColor), "BackgroundItem")
            verify(Qt.colorEqual(listItem.seen, Theme.secondaryColor), "ListItem")
            verify(Qt.colorEqual(iconButton.seen, Theme.secondaryColor), "IconButton")
            verify(Qt.colorEqual(gridItem.seen, Theme.secondaryColor), "GridItem")
        }

        function test_highlightedFollowsParent() {
            verify(!buttonImage.highlighted && !buttonLabel.highlighted && !buttonIcon.highlighted, "not pressed")
            verify(Qt.colorEqual(buttonImage.color, Theme.secondaryColor), "image in the secondary color")
            button.highlighted = true
            verify(buttonImage.highlighted && buttonLabel.highlighted && buttonIcon.highlighted, "highlighted button")
            verify(Qt.colorEqual(buttonImage.color, Theme.secondaryHighlightColor), "image in the highlight color")
            verify(Qt.colorEqual(buttonLabel.color, Theme.highlightColor), "label in the highlight color")
            verify(!fixedLabel.highlighted, "a highlighted set by the app stays")
            button.highlighted = Qt.binding(function() { return button.down })
        }

        function test_silicaItem() {
            const item = createTemporaryObject(gradientComponent, root)
            verify(item, "SilicaItem is a type")
            verify(Qt.colorEqual(item.stop.color, Theme.secondaryColor), "not highlighted")
            item.highlighted = true
            verify(Qt.colorEqual(item.stop.color, Theme.secondaryHighlightColor), "highlighted")
        }
    }
}
