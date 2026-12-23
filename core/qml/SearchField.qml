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
        color: Theme.primaryColor
        placeholderText: root.placeholderText
        placeholderTextColor: Theme.secondaryColor
        font.pixelSize: Theme.fontSizeMedium
    }
    Label { id: labelText; visible: false }
}
