// SPDX-License-Identifier: LGPL-2.1-or-later

pragma ComponentBehavior: Bound

import QtQuick
// Qualified: the StandardPaths of Sailfish.Silica has no writableLocation()
import QtCore as QtCore
import Sailfish.Silica
import Sailfish.Pickers

// One file from the file chooser of the xdg desktop portal. The page asks once when it is shown, takes the answer
// and goes back; without a working portal it lists the files itself.
Page {
    id: page

    property string title
    property url selectedContent
    // No initial value: apps react to every change
    property var selectedContentProperties
    property var nameFilters: []

    property string _filterName
    // Adds the filter "All files" after _filterName
    property bool _allFiles: false
    property var _mimeTypes: []
    property url _folder: QtCore.StandardPaths.writableLocation(QtCore.StandardPaths.HomeLocation)
    property bool _asked: false
    property bool _portal: true

    function _select(properties) {
        selectedContent = properties.url
        selectedContentProperties = properties
        // A handler above may have replaced this page already
        if (pageStack && pageStack.currentPage === page)
            pageStack.pop()
    }

    function _close() {
        if (pageStack && pageStack.currentPage === page)
            pageStack.pop()
    }

    onStatusChanged: {
        if (status === PageStatus.Active && !_asked) {
            _asked = true
            _portal = chooser.open(title, _folder, _filterName, _mimeTypes, nameFilters, false,
                                   _allFiles ? qsTr("All files") : "")
        }
    }

    PortalFileChooser {
        id: chooser
        onAccepted: (contents) => contents.length > 0 ? page._select(contents[0]) : page._close()
        onFailed: page._portal = false
        onCanceled: page._close()
    }

    BusyLabel {
        anchors.centerIn: parent
        running: page._portal && chooser.busy
        text: qsTr("Choose in the file dialog")
    }

    Loader {
        anchors.fill: parent
        active: !page._portal
        sourceComponent: FolderPicker {
            folder: page._folder
            nameFilters: page.nameFilters.length > 0 ? page.nameFilters : chooser.globPatterns(page._mimeTypes)
            titleHeader: PageHeader {
                title: page.title
            }
            onFileClicked: (filePath) => page._select(chooser.contentProperties(filePath))
        }
    }
}
