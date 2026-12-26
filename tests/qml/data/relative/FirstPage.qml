// SPDX-License-Identifier: LGPL-2.1-or-later
import QtQuick
import Sailfish.Silica

Page {
    objectName: "first"

    function openSecond() {
        pageStack.push("SecondPage.qml")
    }
}
