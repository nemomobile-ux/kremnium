import QtQuick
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
    property string label
    property string placeholderText
    property string description
    // As in Silica: true without a validator; errorHighlight shows the inverse by default.
    // Apps may set their own acceptableInput (the Sailfish component gallery, harbour-kaidan).
    property bool errorHighlight: !acceptableInput
    property bool acceptableInput: input.acceptableInput
    property int textLeftMargin: Theme.horizontalPageMargin
    property int textRightMargin: Theme.horizontalPageMargin
    property int textTopMargin: Theme.paddingMedium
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
    property int echoMode: TextInput.Normal
    property alias font: input.font
    property alias readOnly: input.readOnly
    property alias validator: proxyValidator.validator
    property alias strictValidation: proxyValidator.strictValidation
    property alias maximumLength: input.maximumLength
    property alias cursorPosition: input.cursorPosition
    property alias selectionStart: input.selectionStart
    property alias selectionEnd: input.selectionEnd
    property alias selectedText: input.selectedText
    property alias horizontalAlignment: input.horizontalAlignment
    property alias inputMethodComposing: input.inputMethodComposing
    property string _editorPlaceholderText: placeholderText
    property int wrapMode: TextInput.NoWrap
    property int textMargin: Theme.horizontalPageMargin

    property alias contentItem: editorArea
    property alias _editor: input
    // As in Silica: from the top of the field to the middle of the editor, e.g. for an icon next to the text
    readonly property real textVerticalCenterOffset: editorArea.y + editorArea.height / 2

    signal accepted()
    // As in Silica; mouse has x and y in the coordinates of the field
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
            // An empty field shows the label as its placeholder
            opacity: input.text.length > 0 || root.placeholderText.length > 0 ? 1 : 0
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
        implicitHeight: input.implicitHeight
        height: implicitHeight

        // Nemo's text field: placeholder, underline, edit menu and selection handles
        Nemo.TextField {
            id: input
            focus: true
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.verticalCenter: parent.verticalCenter
            color: root.errorHighlight ? root.palette.errorColor : root.color
            placeholderText: root.placeholderText.length > 0 ? root.placeholderText : root.label
            placeholderTextColor: root.placeholderColor
            font.pixelSize: Theme.fontSizeMedium
            echoMode: root.echoMode
            // Without strictValidation an invalid text can be typed; acceptableInput shows the error
            validator: Private.ProxyValidator { id: proxyValidator }
            inputMethodHints: root.inputMethodHints
            // Maliit reads the enter key of the focused editor here (MInputContext::updateInputMethodExtensions)
            property var __inputMethodExtensions: ({
                "enterKeyIconSource": root.EnterKey.iconSource,
                "enterKeyText": root.EnterKey.text,
                "enterKeyEnabled": root.EnterKey.enabled,
                "enterKeyHighlighted": root.EnterKey.highlighted
            })
            on__InputMethodExtensionsChanged: if (input.activeFocus) Qt.inputMethod.update(Qt.ImPlatformData)
            // Sees the tap without taking it from the text field
            TapHandler {
                onTapped: function(eventPoint, button) {
                    const point = input.mapToItem(root, eventPoint.position.x, eventPoint.position.y)
                    root.clicked({ "x": point.x, "y": point.y, "button": button, "accepted": true })
                }
            }
            onAccepted: {
                root.accepted()
                // As in Silica, the Return key of a hardware keyboard acts as the enter key of the virtual keyboard
                if (root.EnterKey.enabled)
                    root.EnterKey.clicked()
            }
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
