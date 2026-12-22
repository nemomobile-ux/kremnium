import QtQuick
import QtTest
import Sailfish.Silica

Item {
    id: root
    width: 480
    height: 800

    Component {
        id: firstPage
        Page { }
    }
    Component {
        id: dialogComponent
        TimePickerDialog { }
    }

    ApplicationWindow {
        id: window
        anchors.fill: parent
        initialPage: firstPage
    }

    TestCase {
        name: "TimePicker"
        when: windowShown

        function test_pickAndAccept() {
            // harbour-fahrplan2 passes the hour and the minute as text and the hour mode of DateTime
            var dialog = window.pageStack.push(dialogComponent, {
                "hour": "09", "minute": "30", "hourMode": DateTime.TwentyFourHours
            })
            verify(dialog)
            tryCompare(window.pageStack, "busy", false)
            compare(dialog.hour, 9)
            compare(dialog.minute, 30)
            compare(dialog.timeText, "09:30")
            compare(dialog.time.getHours(), 9)

            // A tap on the top of the minute ring picks minute 0
            var clock = findChild(dialog, "clock")
            verify(clock)
            var size = Math.min(clock.width, clock.height)
            mouseClick(clock, clock.width / 2, (clock.height - size) / 2 + 5)
            compare(dialog.minute, 0)
            compare(dialog.hour, 9)

            var acceptedText = ""
            dialog.accepted.connect(function() { acceptedText = dialog.timeText })
            dialog.accept()
            compare(acceptedText, "09:00")
            tryCompare(window.pageStack, "depth", 1)
        }

        function test_twelveHours() {
            var dialog = window.pageStack.push(dialogComponent, {
                "hour": 15, "minute": 5, "hourMode": DateTime.TwelveHours
            })
            tryCompare(window.pageStack, "busy", false)
            compare(dialog.timeText, Qt.formatTime(new Date(0, 0, 1, 15, 5), "h:mm AP"))
            window.pageStack.pop()
            tryCompare(window.pageStack, "depth", 1)
        }
    }
}
