import QtQuick 2.0
import Sailfish.Silica 1.0
import Nemo.Controls 2.0 as Nemo

// A focus scope, as in Silica: the field has activeFocus while its input is edited
FocusScope {
    id: root
    property alias text: input.text
    property string placeholderText: qsTr("Search")
    property alias label: labelText.text
    property bool canHide: true
    property bool focusOutBehavior: true
    property int textLeftMargin: Theme.horizontalPageMargin
    property int textRightMargin: Theme.horizontalPageMargin
    property int textMargin: Theme.horizontalPageMargin

    function forceActiveFocus() { input.forceActiveFocus() }
    onActiveFocusChanged: if (activeFocus) input.forceActiveFocus()
    implicitHeight: Math.max(Theme.itemSizeSmall, input.implicitHeight)
    width: parent ? parent.width : implicitWidth
    height: implicitHeight

    Nemo.TextField {
        id: input
        focus: true
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.leftMargin: root.textLeftMargin
        anchors.rightMargin: root.textRightMargin
        anchors.verticalCenter: parent.verticalCenter
        color: Theme.primaryColor
        placeholderText: root.placeholderText
        placeholderTextColor: Theme.secondaryColor
        font.pixelSize: Theme.fontSizeMedium
        // Maliit reads the enter key of the focused editor here (MInputContext::updateInputMethodExtensions)
        property var __inputMethodExtensions: ({
            "enterKeyIconSource": root.EnterKey.iconSource,
            "enterKeyText": root.EnterKey.text,
            "enterKeyEnabled": root.EnterKey.enabled,
            "enterKeyHighlighted": root.EnterKey.highlighted
        })
        on__InputMethodExtensionsChanged: if (input.activeFocus) Qt.inputMethod.update(Qt.ImPlatformData)
    }
    Label { id: labelText; visible: false }
}
