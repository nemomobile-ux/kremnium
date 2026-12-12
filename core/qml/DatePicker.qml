import QtQuick
import QtQuick.Controls

// Month calendar with Silica's DatePicker properties: date, year, month (1-12), day and dateText
Item {
    id: root

    property date date: new Date()
    readonly property int year: date.getFullYear()
    readonly property int month: date.getMonth() + 1
    readonly property int day: date.getDate()
    readonly property string dateText: date.toLocaleDateString(Qt.locale(), Locale.ShortFormat)
    property bool daysVisible: true
    property bool weeksVisible: false
    property bool monthYearVisible: true

    // Theme is not reachable from the DayOfWeekRow delegate's context
    readonly property int _dayNameSize: Theme.fontSizeExtraSmall
    readonly property color _dayNameColor: Theme.secondaryColor
    property int _shownYear: date.getFullYear()
    property int _shownMonth: date.getMonth()

    implicitWidth: parent ? parent.width : Screen.width
    implicitHeight: column.height

    onDateChanged: {
        _shownYear = date.getFullYear()
        _shownMonth = date.getMonth()
    }

    function _showMonth(offset) {
        var shown = new Date(_shownYear, _shownMonth + offset, 1)
        _shownYear = shown.getFullYear()
        _shownMonth = shown.getMonth()
    }

    Column {
        id: column
        width: parent.width

        Item {
            visible: root.monthYearVisible
            width: parent.width
            height: Theme.itemSizeMedium

            BackgroundItem {
                id: previousMonth
                width: Theme.itemSizeMedium
                height: parent.height
                onClicked: root._showMonth(-1)
                Label {
                    anchors.centerIn: parent
                    text: "‹"
                    font.pixelSize: Theme.fontSizeExtraLarge
                    color: previousMonth.highlighted ? Theme.highlightColor : Theme.primaryColor
                }
            }
            Label {
                anchors.centerIn: parent
                text: new Date(root._shownYear, root._shownMonth, 1).toLocaleDateString(Qt.locale(), "MMMM yyyy")
                font.pixelSize: Theme.fontSizeLarge
                color: Theme.highlightColor
            }
            BackgroundItem {
                id: nextMonth
                anchors.right: parent.right
                width: Theme.itemSizeMedium
                height: parent.height
                onClicked: root._showMonth(1)
                Label {
                    anchors.centerIn: parent
                    text: "›"
                    font.pixelSize: Theme.fontSizeExtraLarge
                    color: nextMonth.highlighted ? Theme.highlightColor : Theme.primaryColor
                }
            }
        }

        DayOfWeekRow {
            visible: root.daysVisible
            width: parent.width
            locale: grid.locale
            delegate: Label {
                text: shortName
                horizontalAlignment: Text.AlignHCenter
                font.pixelSize: root._dayNameSize
                color: root._dayNameColor
            }
        }

        MonthGrid {
            id: grid
            objectName: "monthGrid"
            width: parent.width
            height: width * 6 / 7
            year: root._shownYear
            month: root._shownMonth
            locale: Qt.locale()

            delegate: Label {
                readonly property bool selected: model.year === root.year && model.month === root.month - 1
                                                 && model.day === root.day
                text: model.day
                horizontalAlignment: Text.AlignHCenter
                verticalAlignment: Text.AlignVCenter
                font.pixelSize: Theme.fontSizeMedium
                font.bold: model.today
                opacity: model.month === grid.month ? 1.0 : 0.4
                color: selected ? Theme.highlightColor : Theme.primaryColor

                Rectangle {
                    anchors.centerIn: parent
                    width: Math.min(parent.width, parent.height)
                    height: width
                    radius: width / 2
                    visible: parent.selected
                    color: Theme.highlightBackgroundColor
                    opacity: Theme.highlightBackgroundOpacity
                }
            }

            onClicked: function(clickedDate) {
                // Keep the time of day, as Silica does
                var picked = new Date(root.date)
                picked.setFullYear(clickedDate.getFullYear(), clickedDate.getMonth(), clickedDate.getDate())
                root.date = picked
            }
        }
    }
}
