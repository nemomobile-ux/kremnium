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

    // A row of pages, as the book pages and the shelves of harbour-books
    SilicaListView {
        objectName: "row"
        anchors.fill: parent
        orientation: ListView.Horizontal
        spacing: 10
        model: 10
        delegate: Item {
            width: 480
            height: 400
        }
    }
}
