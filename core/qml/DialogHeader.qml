import QtQuick 2.0
import Sailfish.Silica 1.0

Item {
    id: root
    // Silica's palette: the palette of a Qt 6 Item has no secondaryColor, secondaryHighlightColor, ...
    // A color that is not set here comes from the nearest ancestor with a Silica palette, at the top from Theme.
    override property Palette palette: Palette {}
    property alias title: titleLabel.text
    property alias acceptText: acceptLabel.text
    property alias cancelText: cancelLabel.text
    // The Dialog this header belongs to: as in Silica, a tap on the texts accepts or rejects it
    property Item dialog: null
    property bool acceptTextEnabled: dialog ? dialog.canAccept : true
    property string defaultAcceptText
    property string defaultCancelText
    signal accept()
    signal cancel()

    function _findDialog() {
        for (var item = parent; item; item = item.parent) {
            if (item.canAccept !== undefined && typeof item.accept === "function" && typeof item.reject === "function")
                return item
        }
        return null
    }
    Component.onCompleted: if (!dialog) dialog = _findDialog()
    onParentChanged: if (!dialog) dialog = _findDialog()

    // As in Silica, the space below the texts (harbour-books sets 0)
    property real spacing: Theme.paddingLarge
    implicitHeight: Theme.itemSizeLarge - Theme.paddingLarge + spacing
    width: parent ? parent.width : implicitWidth
    height: implicitHeight

    MouseArea {
        anchors.left: parent.left
        anchors.verticalCenter: parent.verticalCenter
        width: cancelLabel.implicitWidth + Theme.horizontalPageMargin*2
        height: parent.height
        onClicked: {
            root.cancel()
            if (root.dialog)
                root.dialog.reject()
        }
        Label {
            id: cancelLabel
            anchors.centerIn: parent
            text: qsTr("Cancel")
            color: root.palette.secondaryHighlightColor
        }
    }
    Label {
        id: titleLabel
        anchors.centerIn: parent
        color: root.palette.highlightColor
        font.pixelSize: Theme.fontSizeLarge
    }
    MouseArea {
        anchors.right: parent.right
        anchors.verticalCenter: parent.verticalCenter
        width: acceptLabel.implicitWidth + Theme.horizontalPageMargin*2
        height: parent.height
        enabled: root.acceptTextEnabled
        onClicked: {
            root.accept()
            if (root.dialog)
                root.dialog.accept()
        }
        Label {
            id: acceptLabel
            anchors.centerIn: parent
            text: qsTr("Accept")
            color: root.acceptTextEnabled ? root.palette.highlightColor : root.palette.secondaryColor
        }
    }
}
