import QtQuick 2.0
import Sailfish.Silica 1.0
import Nemo.Controls 2.0 as Nemo
import Sailfish.Silica.private 1.0 as Private

// A focus scope, as in Silica: the field has activeFocus while its input is edited
FocusScope {
    id: root
    // Silica's palette: the palette of a Qt 6 Item has no secondaryColor, secondaryHighlightColor, ...
    // A color that is not set here comes from the nearest ancestor with a Silica palette, at the top from Theme.
    override property Palette palette: Palette {}
    property alias text: input.text
    property string placeholderText: qsTr("Search")
    property alias label: labelText.text
    property bool canHide: true
    property bool focusOutBehavior: true
    property alias inputMethodHints: input.inputMethodHints
    // As in TextField
    property alias validator: proxyValidator.validator
    property alias strictValidation: proxyValidator.strictValidation
    property bool errorHighlight: !acceptableInput
    property bool acceptableInput: input.acceptableInput
    property alias _editor: input
    property bool autoScrollEnabled: true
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
        // As in TextField: the Return key acts as the enter key of the virtual keyboard
        onAccepted: {
            if (root.EnterKey.enabled)
                root.EnterKey.clicked()
        }
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.leftMargin: root.textLeftMargin
        anchors.rightMargin: root.textRightMargin
        anchors.verticalCenter: parent.verticalCenter
        color: root.errorHighlight ? root.palette.errorColor : root.palette.primaryColor
        placeholderText: root.placeholderText
        placeholderTextColor: root.palette.secondaryColor
        validator: Private.ProxyValidator { id: proxyValidator }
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
