// SPDX-License-Identifier: LGPL-2.1-or-later

import QtCore

PickerPage {
    title: qsTr("Select picture")
    _filterName: qsTr("Pictures")
    _mimeTypes: ["image/*"]
    _folder: StandardPaths.writableLocation(StandardPaths.PicturesLocation)
}
