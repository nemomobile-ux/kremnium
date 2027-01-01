import QtQuick
import Sailfish.Silica 1.0

// A focus scope, as in Silica: the field has activeFocus while its input is edited
FocusScope {
    id: root
    // Silica's palette: the palette of a Qt 6 Item has no secondaryColor, secondaryHighlightColor, ...
    // A color that is not set here comes from the nearest ancestor with a Silica palette, at the top from Theme.
    override property Palette palette: Palette {}

    property alias text: input.text
    property string label
    property string placeholderText
    property string description
    // As in TextField; a TextArea has no validator, so acceptableInput is true unless the app sets its own rule
    property bool errorHighlight: !acceptableInput
    property bool acceptableInput: true
    property int textLeftMargin: Theme.horizontalPageMargin
    property int textRightMargin: Theme.horizontalPageMargin
    property int textTopMargin: Theme.paddingMedium
    property int textMargin: Theme.horizontalPageMargin
    property var labelVisible: 1.0
    property color color: root.palette.primaryColor
    property color placeholderColor: root.palette.secondaryColor
    property bool enableSoftwareInputPanel: true
    property Component labelComponent
    // Silica scrolls the flickable around the field to the cursor; here the window shows the focused field
    property bool autoScrollEnabled: true
    property Item rightItem
    property Item leftItem
    property bool focusOutBehavior: false
    property bool focusOnClick: true
    property bool textRightAligned: false
    property int backgroundStyle: 0
    property var background
    property int inputMethodHints: Qt.ImhNone
    property alias font: input.font
    property alias readOnly: input.readOnly
    property alias cursorPosition: input.cursorPosition
    property alias selectionStart: input.selectionStart
    property alias selectionEnd: input.selectionEnd
    property alias selectedText: input.selectedText
    property alias horizontalAlignment: input.horizontalAlignment
    property alias inputMethodComposing: input.inputMethodComposing
    property alias wrapMode: input.wrapMode
    property string _editorPlaceholderText: placeholderText
    property bool hideLabelOnEmptyField: true

    property alias contentItem: editorArea
    property alias _editor: input
    // As in Silica: from the top of the text area to the middle of the first line, e.g. for an icon next to the text
    readonly property real textVerticalCenterOffset: editorArea.y + input.y + input.cursorRectangle.height / 2

    // As in Silica; mouse has x and y in the coordinates of the text area
    signal clicked(var mouse)

    width: parent ? parent.width : implicitWidth
    implicitHeight: labelArea.height + editorArea.implicitHeight + root.textTopMargin + Theme.paddingMedium
    height: implicitHeight

    onActiveFocusChanged: if (activeFocus) input.forceActiveFocus()

    onBackgroundChanged: {
        if (background) {
            try { if (background.parent !== root) background.parent = root; background.z = -1 } catch(e) {}
        }
    }

    Item {
        id: labelArea
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.top: parent.top
        height: labelLoader.status === Loader.Ready && labelLoader.item ? (labelLoader.item.implicitHeight || labelLoader.item.height || 0)
                                                                          : (labelText.visible ? labelText.implicitHeight : 0)

        Label {
            id: labelText
            anchors.left: parent.left
            anchors.leftMargin: root.textLeftMargin
            anchors.right: parent.right
            anchors.rightMargin: root.textRightMargin
            text: root.label
            visible: !labelLoader.item && !root.labelComponent && root.label.length > 0 && (root.labelVisible !== 0 && root.labelVisible !== false)
            color: root.palette.secondaryHighlightColor
            font.pixelSize: Theme.fontSizeExtraSmall
            elide: Text.ElideRight
        }

        Loader {
            id: labelLoader
            anchors.left: parent.left
            anchors.right: parent.right
            sourceComponent: root.labelComponent
            onLoaded: if (item) { try { item.parent = labelArea } catch(e) {} }
        }
    }

    Rectangle {
        id: defaultBg
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.top: labelArea.bottom
        anchors.bottom: parent.bottom
        z: -2
        visible: !root.background
        color: root.palette.highlightBackgroundColor
        opacity: 0.1
        radius: 4
    }

    Item { id: leftHolder; anchors.left: parent.left; anchors.leftMargin: Theme.paddingSmall; anchors.verticalCenter: editorArea.verticalCenter; width: root.leftItem ? root.leftItem.width : 0; height: root.leftItem ? root.leftItem.height : 0; data: root.leftItem ? [root.leftItem] : [] }
    Item { id: rightHolder; anchors.right: parent.right; anchors.rightMargin: Theme.paddingSmall; anchors.verticalCenter: editorArea.verticalCenter; width: root.rightItem ? root.rightItem.width : 0; height: root.rightItem ? root.rightItem.height : 0; data: root.rightItem ? [root.rightItem] : [] }

    Item {
        id: editorArea
        anchors.left: leftHolder.right
        anchors.right: rightHolder.left
        anchors.leftMargin: root.textLeftMargin
        anchors.rightMargin: root.textRightMargin
        anchors.top: labelArea.bottom
        anchors.topMargin: root.textTopMargin
        implicitHeight: Math.max(Theme.itemSizeSmall, input.implicitHeight)
        height: implicitHeight

        TextEdit {
            id: input
            focus: true
            anchors.left: parent.left
            anchors.right: parent.right
            width: parent.width
            // The whole editor area takes the tap, not only the lines of text
            height: Math.max(implicitHeight, parent.height)
            color: root.errorHighlight ? root.palette.errorColor : root.color
            font.pixelSize: Theme.fontSizeMedium
            wrapMode: TextEdit.Wrap
            selectByMouse: true
            // Maliit reads the enter key of the focused editor here (MInputContext::updateInputMethodExtensions)
            property var __inputMethodExtensions: ({
                "enterKeyIconSource": root.EnterKey.iconSource,
                "enterKeyText": root.EnterKey.text,
                "enterKeyEnabled": root.EnterKey.enabled,
                "enterKeyHighlighted": root.EnterKey.highlighted
            })
            on__InputMethodExtensionsChanged: if (input.activeFocus) Qt.inputMethod.update(Qt.ImPlatformData)
            // Sees the tap without taking it from the editor
            TapHandler {
                onTapped: function(eventPoint, button) {
                    const point = input.mapToItem(root, eventPoint.position.x, eventPoint.position.y)
                    root.clicked({ "x": point.x, "y": point.y, "button": button, "accepted": true })
                }
            }
        }

        Label {
            anchors.left: input.left
            anchors.top: input.top
            text: root.placeholderText
            color: root.placeholderColor
            visible: input.text.length === 0 && !input.activeFocus && root.placeholderText.length > 0
        }
    }

    Component.onCompleted: {
        if (background) { try { if (background.parent !== root) background.parent = root; background.z = -1 } catch(e) {} }
    }

    function forceActiveFocus() { input.forceActiveFocus() }
    function select(start, end) { input.select(start, end) }
    function selectAll() { input.selectAll() }
    function deselect() { input.deselect() }
    function copy() { input.copy() }
    function paste() { input.paste() }
    function cut() { input.cut() }
}
