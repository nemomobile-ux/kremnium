import QtQuick

// Silica's DatePickerDialog: a dialog with a DatePicker; after accept, date, year, month, day and dateText hold the
// chosen date
Dialog {
    id: root

    property alias date: picker.date
    readonly property alias year: picker.year
    readonly property alias month: picker.month
    readonly property alias day: picker.day
    readonly property alias dateText: picker.dateText
    property alias daysVisible: picker.daysVisible
    property alias weeksVisible: picker.weeksVisible
    property alias monthYearVisible: picker.monthYearVisible

    Column {
        width: parent.width

        DialogHeader {
            dialog: root
        }

        DatePicker {
            id: picker
            width: parent.width
        }
    }
}
