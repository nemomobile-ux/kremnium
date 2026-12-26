// SPDX-License-Identifier: LGPL-2.1-or-later

import QtCore

PickerPage {
    title: qsTr("Select video")
    _filterName: qsTr("Videos")
    _mimeTypes: ["video/*"]
    _folder: StandardPaths.writableLocation(StandardPaths.MoviesLocation)
}
