// SPDX-License-Identifier: LGPL-2.1-or-later
import QtQuick
import QtTest
import org.nemomobile.notifications 1.0
import org.nemomobile.configuration 1.0

// harbour-foilnotes and harbour-books import the old URIs
TestCase {
    name: "LegacyUris"

    Notification {
        id: notification
    }

    ConfigurationValue {
        id: value
    }

    function test_typesResolve() {
        compare(notification.stubName, "Notification")
        compare(value.stubName, "ConfigurationValue")
    }
}
