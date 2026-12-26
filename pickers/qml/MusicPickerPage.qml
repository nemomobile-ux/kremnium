// SPDX-License-Identifier: LGPL-2.1-or-later

import QtCore

PickerPage {
    title: qsTr("Select music")
    _filterName: qsTr("Music")
    _mimeTypes: ["audio/*"]
    _folder: StandardPaths.writableLocation(StandardPaths.MusicLocation)
}
