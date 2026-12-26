// SPDX-License-Identifier: LGPL-2.1-or-later
import QtQuick
import Sailfish.Silica

Item {
    width: 480
    height: 400

    SilicaListView {
        objectName: "list"
        anchors.fill: parent
        model: 30
        delegate: Item {
            width: 480
            height: 100
        }
    }
}
