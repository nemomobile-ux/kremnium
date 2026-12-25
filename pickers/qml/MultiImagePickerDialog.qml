// SPDX-License-Identifier: LGPL-2.1-or-later

import QtCore

MultiPickerDialog {
    title: qsTr("Select pictures")
    _filterName: qsTr("Pictures")
    _mimeTypes: ["image/*"]
    _folder: StandardPaths.writableLocation(StandardPaths.PicturesLocation)
}
