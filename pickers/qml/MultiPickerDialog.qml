// SPDX-License-Identifier: LGPL-2.1-or-later

pragma ComponentBehavior: Bound

import QtQuick
// Qualified: the StandardPaths of Sailfish.Silica has no writableLocation()
import QtCore as QtCore
import Sailfish.Silica
import Sailfish.Pickers

// Several files from the file chooser of the xdg desktop portal: accepted with the portal's answer, rejected when
// the portal is cancelled. Without a working portal the files are chosen in a list and accepted in the header.
Dialog {
    id: pickerDialog

    property string title
    property var nameFilters: []
    // url, filePath, fileName, mimeType, fileSize and title of each file
    property ListModel selectedContent: ListModel {}
    // Set by apps for Sailfish's own dialog stack; this dialog is accepted directly
    property var _maskedAcceptDestination

    property string _filterName
    // Adds the filter "All files" after _filterName
    property bool _allFiles: false
    property var _mimeTypes: []
    property url _folder: QtCore.StandardPaths.writableLocation(QtCore.StandardPaths.HomeLocation)
    property bool _asked: false
    property bool _portal: true
    property var _selectedPaths: []

    function _toggle(filePath) {
        var paths = _selectedPaths.slice()
        var index = paths.indexOf(filePath)
        if (index >= 0) {
            paths.splice(index, 1)
            selectedContent.remove(index)
        } else {
            paths.push(filePath)
            selectedContent.append(chooser.contentProperties(filePath))
        }
        _selectedPaths = paths
    }

    canAccept: selectedContent.count > 0

    onStatusChanged: {
        if (status === PageStatus.Active && !_asked) {
            _asked = true
            _portal = chooser.open(title, _folder, _filterName, _mimeTypes, nameFilters, true,
                                   _allFiles ? qsTr("All files") : "")
        }
    }

    PortalFileChooser {
        id: chooser
        onAccepted: (contents) => {
            pickerDialog.selectedContent.clear()
            for (let i = 0; i < contents.length; i++)
                pickerDialog.selectedContent.append(contents[i])
            if (pickerDialog.canAccept)
                pickerDialog.accept()
            else
                pickerDialog.reject()
        }
        onFailed: pickerDialog._portal = false
        onCanceled: pickerDialog.reject()
    }

    BusyLabel {
        anchors.centerIn: parent
        running: pickerDialog._portal && chooser.busy
        text: qsTr("Choose in the file dialog")
    }

    Loader {
        anchors.fill: parent
        active: !pickerDialog._portal
        sourceComponent: FolderPicker {
            folder: pickerDialog._folder
            nameFilters: pickerDialog.nameFilters.length > 0 ? pickerDialog.nameFilters
                                                             : chooser.globPatterns(pickerDialog._mimeTypes)
            selectedPaths: pickerDialog._selectedPaths
            titleHeader: DialogHeader {
                title: pickerDialog.title
                acceptText: qsTr("Select")
            }
            onFileClicked: (filePath) => pickerDialog._toggle(filePath)
        }
    }
}
