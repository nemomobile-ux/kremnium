import QtQuick 2.0
import Nemo.Controls
import Sailfish.Silica 1.0 as Silica

ProgressBar {
    id: progressBar
    property alias maximumValue: progressBar.to
    property alias minimumValue: progressBar.from
    property string label
    property string valueText

    // Room for the value above the bar and the label below it; the bar keeps its own height
    topPadding: valueText.length > 0 ? valueLabel.height : 0
    bottomPadding: label.length > 0 ? labelLabel.height : 0
    topInset: topPadding
    bottomInset: bottomPadding

    Silica.Label {
        id: valueLabel
        anchors.horizontalCenter: parent.horizontalCenter
        text: progressBar.valueText
        visible: text.length > 0
    }
    Silica.Label {
        id: labelLabel
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.bottom: parent.bottom
        text: progressBar.label
        visible: text.length > 0
        color: Theme.secondaryColor
        font.pixelSize: Theme.fontSizeSmall
    }
}
