// SPDX-License-Identifier: LGPL-2.1-or-later

import QtQuick
import QtCore as QtCore
import QtTest
import Sailfish.Silica
import Sailfish.Pickers

Item {
    id: root
    width: 480
    height: 800

    property var result: null
    property url content

    Component {
        id: imagePicker
        ImagePickerPage {
            onSelectedContentPropertiesChanged: root.result = selectedContentProperties
        }
    }
    Component {
        id: filePicker
        FilePickerPage {
            nameFilters: ["*.gpx"]
            onSelectedContentPropertiesChanged: root.result = selectedContentProperties
        }
    }
    Component {
        id: mainPage
        Page {}
    }

    ApplicationWindow {
        id: window
        anchors.fill: parent
        initialPage: mainPage
    }

    TestCase {
        name: "Pickers"
        when: windowShown

        function init() {
            fakePortal.setRegistered(true)
            fakePortal.response = 0
            fakePortal.uris = []
            fakePortal.calls = 0
            root.result = null
            root.content = ""
            tryCompare(window.pageStack, "depth", 1)
            tryCompare(window.pageStack, "busy", false)
        }

        function cleanup() {
            while (window.pageStack.depth > 1)
                window.pageStack.pop(undefined, PageStackAction.Immediate)
        }

        function fileUrl(name) {
            return "file://" + fakePortal.dataDir + "/" + name
        }

        // Null-terminated, as the portal gets the folder
        function homeFolder() {
            var home = QtCore.StandardPaths.writableLocation(QtCore.StandardPaths.HomeLocation)
            return String(home).replace("file://", "") + "\u0000"
        }

        function findByFileName(item, fileName) {
            if (item.fileName === fileName)
                return item
            for (var i = 0; i < item.children.length; i++) {
                var found = findByFileName(item.children[i], fileName)
                if (found)
                    return found
            }
            return null
        }

        function test_imageAccepted() {
            fakePortal.uris = [fileUrl("a.png")]
            window.pageStack.push(imagePicker, { _folder: "file://" + fakePortal.dataDir })
            tryVerify(function() { return root.result !== null })
            // The portal starts in the folder of the picker type, given null-terminated
            compare(fakePortal.lastFolder, fakePortal.dataDir + "\u0000")
            compare(fakePortal.calls, 1)
            compare(fakePortal.lastTitle, "Select picture")
            compare(fakePortal.lastMultiple, false)
            compare(fakePortal.lastFilters, "Pictures:1:image/*")
            compare(root.result.url, fileUrl("a.png"))
            compare(root.result.filePath, fakePortal.dataDir + "/a.png")
            compare(root.result.fileName, "a.png")
            compare(root.result.mimeType, "image/png")
            compare(root.result.fileSize, 4)
            // The page goes back by itself
            tryCompare(window.pageStack, "depth", 1)
        }

        function test_cancelGoesBack() {
            fakePortal.response = 1
            window.pageStack.push(imagePicker)
            tryCompare(fakePortal, "calls", 1)
            tryCompare(window.pageStack, "depth", 1)
            compare(root.result, null)
        }

        function test_nameFilters() {
            fakePortal.response = 1
            window.pageStack.push(filePicker)
            tryCompare(fakePortal, "calls", 1)
            compare(fakePortal.lastFilters, "Files:0:*.gpx;All files:0:*")
            // The default folder of a file picker is the home folder
            compare(fakePortal.lastFolder, homeFolder())
        }

        // As harbour-barcode: pushed by its type name, the result read from selectedContent
        function test_pushByName() {
            fakePortal.uris = [fileUrl("a.png")]
            var picker = window.pageStack.push("Sailfish.Pickers.ImagePickerPage")
            verify(picker)
            picker.selectedContentChanged.connect(function() { root.content = picker.selectedContent })
            tryCompare(root, "content", fileUrl("a.png"))
        }

        // As harbour-fernschreiber
        function test_multiDialog() {
            fakePortal.uris = [fileUrl("a.png"), fileUrl("b.txt")]
            var dialog = window.pageStack.push("Sailfish.Pickers.MultiFilePickerDialog", {
                nameFilters: ["*.png", "*.txt"],
                acceptDestinationAction: PageStackAction.Pop,
                _maskedAcceptDestination: window.pageStack.currentPage
            })
            var files = []
            dialog.accepted.connect(function() {
                for (var i = 0; i < dialog.selectedContent.count; i++)
                    files.push(dialog.selectedContent.get(i).fileName)
            })
            tryCompare(window.pageStack, "depth", 1)
            compare(fakePortal.lastMultiple, true)
            compare(fakePortal.lastFolder, homeFolder())
            compare(fakePortal.lastFilters, "Files:0:*.png,0:*.txt;All files:0:*")
            compare(files, ["a.png", "b.txt"])
        }

        function test_popClosesRequest() {
            fakePortal.response = -1
            var closed = fakePortal.closeCount
            window.pageStack.push(imagePicker)
            tryCompare(fakePortal, "calls", 1)
            window.pageStack.pop()
            tryCompare(fakePortal, "closeCount", closed + 1)
        }

        // Without a portal the page lists the files itself
        function test_fallback() {
            fakePortal.setRegistered(false)
            pickFromList()
            compare(fakePortal.calls, 0)
        }

        // A portal without a file chooser backend
        function test_portalErrorFallsBack() {
            fakePortal.response = -2
            pickFromList()
            compare(fakePortal.calls, 1)
        }

        function pickFromList() {
            var page = window.pageStack.push(imagePicker, { _folder: "file://" + fakePortal.dataDir })
            tryCompare(window.pageStack, "busy", false)
            var item = null
            tryVerify(function() { item = findByFileName(page, "a.png"); return item !== null })
            compare(findByFileName(page, "b.txt"), null)
            verify(findByFileName(page, "sub") !== null)
            mouseClick(item)
            tryCompare(window.pageStack, "depth", 1)
            compare(root.result.fileName, "a.png")
        }

        function test_multiFallback() {
            fakePortal.setRegistered(false)
            var dialog = window.pageStack.push("Sailfish.Pickers.MultiImagePickerDialog",
                                               { _folder: "file://" + fakePortal.dataDir })
            tryCompare(window.pageStack, "busy", false)
            var item = null
            tryVerify(function() { item = findByFileName(dialog, "a.png"); return item !== null })
            verify(!dialog.canAccept)
            mouseClick(item)
            compare(dialog.selectedContent.count, 1)
            compare(dialog.selectedContent.get(0).mimeType, "image/png")
            // A second tap takes the file back
            mouseClick(item)
            compare(dialog.selectedContent.count, 0)
            mouseClick(item)
            dialog.accept()
            tryCompare(window.pageStack, "depth", 1)
            compare(fakePortal.calls, 0)
        }
    }
}
