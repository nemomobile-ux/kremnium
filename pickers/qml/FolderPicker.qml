// SPDX-License-Identifier: LGPL-2.1-or-later

pragma ComponentBehavior: Bound

import QtQuick
import Qt.labs.folderlistmodel
import Sailfish.Silica

// The fallback without a file chooser portal: a plain list of the files of one folder
SilicaListView {
    id: view

    property url folder
    property var nameFilters: []
    // Paths shown as selected
    property var selectedPaths: []
    property Component titleHeader

    signal fileClicked(string filePath)

    model: FolderListModel {
        id: folderModel
        folder: view.folder
        nameFilters: view.nameFilters
        caseSensitive: false
        showDirsFirst: true
    }

    // The page or dialog header, then the parent folder, so that the whole file system can be reached
    header: Column {
        width: view.width

        Loader {
            width: parent.width
            sourceComponent: view.titleHeader
        }
        BackgroundItem {
            visible: view.folder.toString() !== "file:///"
            onClicked: view.folder = folderModel.parentFolder

            Icon {
                id: upIcon
                x: Theme.horizontalPageMargin
                // The theme icon may be larger than a row
                height: parent.height - 2 * Theme.paddingSmall
                width: height
                anchors.verticalCenter: parent.verticalCenter
                source: "image://theme/icon-m-up"
            }
            Label {
                anchors {
                    left: upIcon.right
                    leftMargin: Theme.paddingMedium
                    right: parent.right
                    rightMargin: Theme.horizontalPageMargin
                    verticalCenter: parent.verticalCenter
                }
                text: decodeURIComponent(view.folder.toString().replace("file://", ""))
                color: Theme.secondaryHighlightColor
                truncationMode: TruncationMode.Fade
            }
        }
    }

    delegate: ListItem {
        id: item

        required property string fileName
        required property string filePath
        required property url fileUrl
        required property bool fileIsDir

        highlighted: down || view.selectedPaths.indexOf(filePath) >= 0
        onClicked: {
            if (fileIsDir)
                view.folder = fileUrl
            else
                view.fileClicked(filePath)
        }

        Icon {
            id: icon
            x: Theme.horizontalPageMargin
            // The theme icon may be larger than a row
            height: parent.height - 2 * Theme.paddingSmall
            width: height
            anchors.verticalCenter: parent.verticalCenter
            source: item.fileIsDir ? "image://theme/icon-m-folder" : "image://theme/icon-m-document"
        }
        Label {
            anchors {
                left: icon.right
                leftMargin: Theme.paddingMedium
                right: parent.right
                rightMargin: Theme.horizontalPageMargin
                verticalCenter: parent.verticalCenter
            }
            text: item.fileName
            truncationMode: TruncationMode.Fade
        }
    }

    VerticalScrollDecorator {}
}
