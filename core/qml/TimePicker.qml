import QtQuick
import Nemo.Controls as Nemo

// Silica's TimePicker on the clock of Nemo: hour, minute, hourMode, time and timeText
Item {
    id: root

    property int hour
    property int minute
    property int hourMode: DateTime.DefaultHours
    readonly property date time: new Date(0, 0, 1, hour, minute)
    readonly property string timeText: Qt.formatTime(time, hourMode === DateTime.TwelveHours ? "h:mm AP" : "hh:mm")

    implicitWidth: parent ? parent.width : Screen.width
    implicitHeight: implicitWidth

    onHourChanged: clock.currentTime = new Date(2000, 0, 1, hour, minute)
    onMinuteChanged: clock.currentTime = new Date(2000, 0, 1, hour, minute)

    Nemo.TimePicker {
        id: clock
        objectName: "clock"
        anchors.fill: parent
        readOnly: false
        currentTime: new Date(2000, 0, 1, root.hour, root.minute)
        onCurrentTimeChanged: {
            root.hour = currentTime.getHours()
            root.minute = currentTime.getMinutes()
        }
    }
}
