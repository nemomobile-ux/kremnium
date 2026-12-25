// SPDX-License-Identifier: LGPL-2.1-or-later

import QtCore

MultiPickerDialog {
    title: qsTr("Select videos")
    _filterName: qsTr("Videos")
    _mimeTypes: ["video/*"]
    _folder: StandardPaths.writableLocation(StandardPaths.MoviesLocation)
}
