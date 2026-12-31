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

    // As in the palette page of the component gallery: a page changes its palette, the items inside follow
    SilicaItem {
        id: outer
        Column {
            Label { id: innerLabel }
            SilicaItem {
                id: inner
                Label { id: innerMostLabel }
            }
        }
    }

    Page {
        id: page
        Label { id: pageLabel }
    }

    Component {
        id: labelComponent
        Label {}
    }

    // As on the palette page of the component gallery: the controls on a page draw with the page palette
    Page {
        id: controlsPage
        Column {
            PageHeader { id: pageHeader; title: "Header" }
            SectionHeader { id: sectionHeader; text: "Section" }
            Button { id: textButton; text: "Button" }
            ComboBox { id: comboBox; label: "Combo" }
            ValueButton { id: valueButton; label: "Value"; value: "Text" }
            TextSwitch { id: textSwitch; text: "Switch" }
            Switch { id: iconSwitch; checked: true }
            TextField { id: textField }
            Slider { id: slider; label: "Slider"; width: 300 }
            ProgressCircle { id: progressCircle }
            Icon { id: plainIcon }
            InfoLabel { id: infoLabel; text: "Info" }
            MenuItem { id: menuItem; text: "Menu" }
        }
    }

    // A slider and a busy indicator drawn on white with a red highlight color and a blue primary color
    Rectangle {
        y: 600
        z: 1
        width: 480
        height: 200
        color: "white"
        SilicaItem {
            id: drawnControls
            anchors.fill: parent
            palette.highlightColor: "#ff0000"
            palette.primaryColor: "#0000ff"
            Slider { id: drawnSlider; width: 300; value: 0.5 }
            BusyIndicator { id: drawnBusyIndicator; x: 350; running: true }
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

        function test_paletteInherited() {
            outer.palette.highlightColor = "#ff0000"
            verify(Qt.colorEqual(innerLabel.palette.highlightColor, "#ff0000"), "child")
            verify(Qt.colorEqual(innerMostLabel.palette.highlightColor, "#ff0000"), "grandchild")
            inner.palette.highlightColor = "#00ff00"
            verify(Qt.colorEqual(innerMostLabel.palette.highlightColor, "#00ff00"), "nearest palette wins")
            verify(Qt.colorEqual(innerLabel.palette.highlightColor, "#ff0000"), "sibling keeps the outer color")
            inner.palette.highlightColor = undefined
            verify(Qt.colorEqual(innerMostLabel.palette.highlightColor, "#ff0000"), "reset: from the outer again")
            outer.palette.highlightColor = undefined
            verify(Qt.colorEqual(innerMostLabel.palette.highlightColor, Theme.highlightColor), "reset: theme")
        }

        function test_pagePalette() {
            verify(page.palette._silicaPalette, "a page has a Silica palette")
            page.palette.primaryColor = "#123456"
            verify(Qt.colorEqual(pageLabel.color, "#123456"), "a label on the page uses the page palette")
            page.palette.primaryColor = undefined
            verify(Qt.colorEqual(pageLabel.color, Theme.primaryColor), "reset")
        }

        function test_colorScheme() {
            compare(outer.palette.colorScheme, Theme.colorScheme)
            outer.palette.colorScheme = Theme.DarkOnLight
            compare(innerMostLabel.palette.colorScheme, Theme.DarkOnLight)
            verify(Qt.colorEqual(innerMostLabel.palette.primaryColor, Theme.darkPrimaryColor), "dark text")
            verify(Qt.colorEqual(innerMostLabel.color, Theme.darkPrimaryColor), "the label draws dark text")
            outer.palette.colorScheme = undefined
            verify(Qt.colorEqual(innerMostLabel.palette.primaryColor, Theme.primaryColor), "reset")
        }

        // As in Silica: the theme colors are the colors derived from Theme.highlightColor for the theme's scheme
        function test_themeColorsFromColor() {
            const scheme = Theme.colorScheme
            verify(Qt.colorEqual(Theme.highlightFromColor(Theme.highlightColor, scheme), Theme.highlightColor))
            verify(Qt.colorEqual(Theme.secondaryHighlightFromColor(Theme.highlightColor, scheme),
                                 Theme.secondaryHighlightColor))
            verify(Qt.colorEqual(Theme.highlightBackgroundFromColor(Theme.highlightColor, scheme),
                                 Theme.highlightBackgroundColor))
            const dark = Theme.highlightFromColor(Theme.highlightColor, Theme.DarkOnLight)
            verify(dark.hslLightness < Theme.highlightColor.hslLightness, "darker on a light background")
            verify(Qt.colorEqual(Theme.highlightFromColor(dark, Theme.DarkOnLight), dark), "a dark color stays")
            verify(Theme.highlightDimmerFromColor("#e60003", Theme.LightOnDark).hslLightness < 0.2, "dimmer: dark")
            verify(Theme.highlightDimmerFromColor("#e60003", Theme.DarkOnLight).hslLightness > 0.8, "dimmer: light")
        }

        // As in Silica: setting highlightColor changes the default of the other highlight colors
        function test_colorsDerivedFromHighlight() {
            const scheme = Theme.colorScheme
            outer.palette.highlightColor = "#e60003"
            const palette = innerMostLabel.palette
            verify(Qt.colorEqual(palette.secondaryHighlightColor, Theme.secondaryHighlightFromColor("#e60003", scheme)))
            verify(Qt.colorEqual(palette.highlightBackgroundColor,
                                 Theme.highlightBackgroundFromColor("#e60003", scheme)))
            verify(Qt.colorEqual(palette.highlightDimmerColor, Theme.highlightDimmerFromColor("#e60003", scheme)))
            inner.palette.secondaryHighlightColor = "#00ff00"
            verify(Qt.colorEqual(palette.secondaryHighlightColor, "#00ff00"), "a color set by the app wins")
            inner.palette.secondaryHighlightColor = undefined
            outer.palette.highlightColor = undefined
            verify(Qt.colorEqual(palette.secondaryHighlightColor, Theme.secondaryHighlightColor), "reset")
            verify(Qt.colorEqual(palette.highlightDimmerColor, Theme.highlightDimmerColor), "reset")
        }

        // As in Silica: setting colorScheme changes the default of every color
        function test_colorsDerivedFromColorScheme() {
            outer.palette.colorScheme = Theme.DarkOnLight
            const palette = innerMostLabel.palette
            verify(Qt.colorEqual(palette.highlightColor, Theme.highlightFromColor(Theme.highlightColor, Theme.DarkOnLight)))
            verify(Qt.colorEqual(palette.secondaryHighlightColor,
                                 Theme.secondaryHighlightFromColor(Theme.highlightColor, Theme.DarkOnLight)))
            verify(Qt.colorEqual(palette.highlightDimmerColor,
                                 Theme.highlightDimmerFromColor(Theme.highlightColor, Theme.DarkOnLight)))
            verify(Qt.colorEqual(palette.overlayBackgroundColor, Theme.lightPrimaryColor), "light overlay")
            outer.palette.colorScheme = undefined
            verify(Qt.colorEqual(palette.highlightColor, Theme.highlightColor), "reset")
            verify(Qt.colorEqual(palette.overlayBackgroundColor, Theme.overlayBackgroundColor), "reset")
        }

        // A Repeater or an app moves items: the palette follows the new parent
        function test_reparented() {
            const label = createTemporaryObject(labelComponent, root)
            outer.palette.primaryColor = "#123456"
            verify(Qt.colorEqual(label.color, Theme.primaryColor), "outside")
            label.parent = inner
            verify(Qt.colorEqual(label.color, "#123456"), "inside the outer item")
            label.parent = root
            verify(Qt.colorEqual(label.color, Theme.primaryColor), "outside again")
            outer.palette.primaryColor = undefined
        }

        function findText(item, text) {
            for (let i = 0; i < item.children.length; i++) {
                const child = item.children[i]
                if (child.text === text) {
                    return child
                }
                const found = findText(child, text)
                if (found) {
                    return found
                }
            }
            return null
        }

        function test_controlsFollowPagePalette() {
            controlsPage.palette.primaryColor = "#123456"
            controlsPage.palette.highlightColor = "#e60003"
            const highlight = controlsPage.palette.highlightColor
            const secondaryHighlight = controlsPage.palette.secondaryHighlightColor
            verify(Qt.colorEqual(findText(pageHeader, "Header").color, highlight), "PageHeader")
            verify(Qt.colorEqual(sectionHeader.color, highlight), "SectionHeader")
            verify(Qt.colorEqual(findText(textButton, "Button").color, "#123456"), "Button")
            verify(Qt.colorEqual(findText(comboBox, "Combo").color, secondaryHighlight), "ComboBox label")
            verify(Qt.colorEqual(findText(valueButton, "Text").color, "#123456"), "ValueButton value")
            verify(Qt.colorEqual(findText(textSwitch, "Switch").color, "#123456"), "TextSwitch")
            verify(Qt.colorEqual(iconSwitch.children[0].color, highlight), "Switch")
            verify(Qt.colorEqual(textField.color, "#123456"), "TextField")
            verify(Qt.colorEqual(slider.labelColor, highlight), "Slider")
            verify(Qt.colorEqual(progressCircle.progressColor, highlight), "ProgressCircle")
            verify(Qt.colorEqual(plainIcon.color, "#123456"), "Icon")
            verify(Qt.colorEqual(infoLabel.color, highlight), "InfoLabel")
            verify(Qt.colorEqual(menuItem.color, "#123456"), "MenuItem")
            controlsPage.palette.primaryColor = undefined
            controlsPage.palette.highlightColor = undefined
            verify(Qt.colorEqual(textField.color, Theme.primaryColor), "reset")
        }

        // The bar of a slider and the dots of a busy indicator are drawn in the colors of the palette, as text is
        function test_sliderAndBusyIndicatorDrawWithPalette() {
            // A grab of the slider alone was white: grab the window
            waitForRendering(root)
            const bar = drawnSlider.children[0]
            const barY = drawnSlider.y + bar.height / 2
            const image = grabImage(root)
            const filled = image.pixel(bar.x + bar.width * 0.1, 600 + barY)
            verify(filled.r > 0.9 && filled.g < 0.1 && filled.b < 0.1, "slider bar left of the value: " + filled)
            const empty = image.pixel(bar.x + bar.width * 0.9, 600 + barY)
            verify(empty.b > empty.r + 0.05 && empty.b > empty.g + 0.05, "slider bar right of the value: " + empty)

            // The middle of the top left dot; the dot is drawn in full or with a lower opacity on white
            const side = drawnBusyIndicator.width
            tryVerify(function() {
                const dot = grabImage(root).pixel(drawnBusyIndicator.x + side / 5, 600 + side / 5)
                return dot.r > 0.9 && dot.g < 0.9 && Math.abs(dot.g - dot.b) < 0.05
            }, 2000, "busy indicator dot")
        }

        // As in Silica: the header of a page with a light color scheme is light
        function test_pageHeaderColorScheme() {
            controlsPage.palette.colorScheme = Theme.DarkOnLight
            verify(Qt.colorEqual(pageHeader.color, Theme.lightPrimaryColor), "light header")
            verify(Qt.colorEqual(findText(textButton, "Button").color, Theme.darkPrimaryColor), "dark button text")
            controlsPage.palette.colorScheme = undefined
            verify(Qt.colorEqual(pageHeader.color, Theme.overlayBackgroundColor), "reset")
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
