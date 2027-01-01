// SPDX-License-Identifier: LGPL-2.1-or-later
import QtQuick
import QtTest
import Sailfish.Silica

// Format and Formatter as Silica apps use them: harbour-sailhn shows the age of a story with
// Format.formatDate(time, Formatter.DurationElapsed)
TestCase {
    name: "Format"

    function test_silicaValues() {
        compare(Formatter.DurationElapsed, 7)
        compare(Format.DateFull, 14)
        compare(Formatter.DurationLong, 2)
    }

    function test_elapsed() {
        var twoHoursAgo = new Date(Date.now() - 2 * 3600 * 1000 - 60 * 1000)
        compare(Format.formatDate(twoHoursAgo, Formatter.DurationElapsed), "2 hours ago")
        var fiveMinutesAgo = new Date(Date.now() - 5 * 60 * 1000 - 10 * 1000)
        compare(Format.formatDate(fiveMinutesAgo, Formatter.DurationElapsedShort), "5 min")
    }

    function test_timeValue() {
        var date = new Date(2026, 11, 31, 14, 5)
        compare(Format.formatDate(date, Formatter.TimeValueTwentyFourHours), "14:05")
    }

    function test_duration() {
        compare(Format.formatDuration(65, Formatter.DurationShort), "1:05")
        compare(Format.formatDuration(3725, Formatter.DurationLong), "1:02:05")
        compare(Format.formatDuration(3725), "1:02:05")
    }
}
