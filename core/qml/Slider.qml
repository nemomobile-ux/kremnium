import QtQuick 2.0
import QtQuick.Controls 2.0 as QQC2
import Nemo
import Nemo as NemoStyle
import Nemo.Controls as NemoControls
import Sailfish.Silica 1.0

Item {
    id: sliderItem
    // Silica's palette: the palette of a Qt 6 Item has no secondaryColor, secondaryHighlightColor, ...
    // A color that is not set here comes from the nearest ancestor with a Silica palette, at the top from Theme.
    override property Palette palette: Palette {}

    implicitHeight: slider.implicitHeight + (sliderlabel.visible ? sliderlabel.implicitHeight : 0) + (valueLabel.visible ? valueLabel.implicitHeight : 0)
    height: implicitHeight

    property real maximumValue: 1.0
    property real minimumValue: 0.0
    property real stepSize: 0.0
    property real value: 0.0
    property real sliderValue: value

    property alias label: sliderlabel.text
    property string valueText
    property bool handleVisible: true
    property bool down: slider.pressed
    property bool highlighted: down
    property bool animateValue: false
    // Space between the edges of the item and the ends of the slider bar, as in Silica
    property real leftMargin: 0
    property real rightMargin: 0
    property color valueTextColor: sliderItem.palette.secondaryHighlightColor
    property color labelColor: sliderItem.palette.highlightColor

    // As the MouseArea of Silica's Slider; a signal named pressed would clash with the property
    readonly property bool pressed: slider.pressed
    property real _pressValue: 0
    property bool _canceled: false

    signal clicked()
    signal released()
    signal pressAndHold()

    // As in Silica, ends the drag and restores the value from the press (harbour-barcode)
    function cancel() {
        if (!slider.pressed)
            return
        _canceled = true
        holdTimer.stop()
        value = _pressValue
    }

    Timer {
        id: holdTimer
        interval: Qt.styleHints.mousePressAndHoldInterval
        onTriggered: sliderItem.pressAndHold()
    }

    NemoControls.Slider {
        id: slider
        anchors.left: parent.left
        anchors.leftMargin: sliderItem.leftMargin
        anchors.right: parent.right
        anchors.rightMargin: sliderItem.rightMargin
        anchors.top: parent.top
        opacity: sliderItem.handleVisible ? 1.0 : 0.5
        from: sliderItem.minimumValue
        to: sliderItem.maximumValue
        stepSize: sliderItem.stepSize
        value: sliderItem.value
        onValueChanged: {
            if (sliderItem._canceled) {
                value = sliderItem._pressValue
                return
            }
            if (sliderItem.value !== value) sliderItem.value = value
        }
        onPressedChanged: {
            if (pressed) {
                sliderItem._pressValue = sliderItem.value
                sliderItem._canceled = false
                holdTimer.start()
                return
            }
            holdTimer.stop()
            if (!sliderItem._canceled)
                sliderItem.released()
            sliderItem._canceled = false
        }

        // The shapes of Nemo's slider, in the colors of the palette
        background: Item {
            x: slider.leftPadding
            y: slider.topPadding + (slider.availableHeight - height) / 2
            implicitWidth: NemoStyle.Theme.itemWidthLarge
            implicitHeight: NemoStyle.Theme.itemHeightExtraSmall / 2
            width: slider.availableWidth
            height: implicitHeight
            opacity: slider.enabled ? 1.0 : Theme.opacityLow

            Rectangle {
                anchors.fill: parent
                color: sliderItem.palette.primaryColor
                opacity: Theme.opacityFaint
            }
            Rectangle {
                width: slider.visualPosition * parent.width
                height: parent.height
                color: sliderItem.palette.highlightColor
            }
        }

        handle: Rectangle {
            x: slider.leftPadding + slider.visualPosition * (slider.availableWidth - width)
            y: slider.topPadding + (slider.availableHeight - height) / 2
            implicitWidth: NemoStyle.Theme.itemHeightExtraSmall
            implicitHeight: NemoStyle.Theme.itemHeightExtraSmall
            radius: height / 2
            color: sliderItem.palette.highlightColor
            border.color: sliderItem.palette.primaryColor
            border.width: NemoStyle.Theme.itemSpacingExtraSmall / 4
            scale: slider.pressed ? 1.2 : 1
        }
    }

    onMinimumValueChanged: if (slider.from !== minimumValue) slider.from = minimumValue
    onMaximumValueChanged: if (slider.to !== maximumValue) slider.to = maximumValue
    onStepSizeChanged: if (slider.stepSize !== stepSize) slider.stepSize = stepSize
    // No global functions such as isNaN() here: in the delegate of a Repeater with a JS array model they were
    // looked up in the model data. A NaN is the only value that is not equal to itself.
    onValueChanged: {
        if (value === undefined || value !== value) {
            sliderItem.value = 0
            return
        }
        if (slider.value !== value) slider.value = value
    }

    Component.onCompleted: {
        if (sliderItem.value === undefined || sliderItem.value !== sliderItem.value) sliderItem.value = 0
        slider.from = sliderItem.minimumValue
        slider.to = sliderItem.maximumValue
        slider.stepSize = sliderItem.stepSize
        slider.value = sliderItem.value
    }

    Label {
        id: sliderlabel
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.top: slider.bottom
        horizontalAlignment: Text.AlignHCenter
        visible: text.length > 0
        color: sliderItem.labelColor
    }

    Label {
        id: valueLabel
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.top: sliderlabel.visible ? sliderlabel.bottom : slider.bottom
        horizontalAlignment: Text.AlignHCenter
        visible: sliderItem.valueText.length > 0
        text: sliderItem.valueText
        color: sliderItem.valueTextColor
        font.pixelSize: Theme.fontSizeSmall
    }
}
