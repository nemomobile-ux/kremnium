import QtQuick

// Silica's TimePickerDialog: a dialog with a TimePicker; after accept, hour, minute, time and timeText hold the
// chosen time
Dialog {
    id: root

    property alias hour: picker.hour
    property alias minute: picker.minute
    property alias hourMode: picker.hourMode
    readonly property alias time: picker.time
    readonly property alias timeText: picker.timeText

    Column {
        width: parent.width
        spacing: Theme.paddingLarge

        DialogHeader {
            dialog: root
        }

        TimePicker {
            id: picker
            x: Theme.horizontalPageMargin
            width: parent.width - 2 * x
            height: Math.min(width, root.height - y - Theme.paddingLarge)
        }
    }
}
