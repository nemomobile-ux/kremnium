// SPDX-License-Identifier: LGPL-2.1-or-later
import QtQuick
import QtTest
import Sailfish.Silica

Item {
    id: root
    width: 480
    height: 800

    property int calls: 0

    Item {
        id: note
        width: 200
        height: 100
    }

    // harbour-foilnotes NotesGridView
    Component {
        id: remorseComponent
        RemorseItem {
            leftMargin: Theme.paddingLarge
            rightMargin: Theme.paddingLarge
            wrapMode: Text.Wrap
        }
    }

    // harbour-foilnotes EncryptedNotesView
    RemorsePopup {
        id: popup
    }

    SignalSpy {
        id: popupTriggered
        target: popup
        signalName: "triggered"
    }

    TestCase {
        name: "Remorse"
        when: windowShown

        function init() {
            root.calls = 0
        }

        function test_itemRunsAfterTimeout() {
            var remorse = createTemporaryObject(remorseComponent, note)
            remorse.execute(note, "Deleting", function() { root.calls++ }, 100)
            verify(remorse.pending)
            verify(remorse.visible)
            compare(remorse.width, note.width)
            tryCompare(root, "calls", 1)
            verify(!remorse.pending)
            verify(!remorse.visible)
        }

        function test_tapCancels() {
            var remorse = createTemporaryObject(remorseComponent, note)
            var canceled = createTemporaryObject(signalSpyComponent, root, { target: remorse, signalName: "canceled" })
            remorse.execute(note, "Deleting", function() { root.calls++ }, 300)
            mouseClick(remorse)
            compare(canceled.count, 1)
            verify(!remorse.pending)
            wait(400)
            compare(root.calls, 0)
        }

        function test_popup() {
            popup.execute("Deleting 2 notes", function() { root.calls++ }, 100)
            verify(popup.visible)
            compare(popup.width, root.width)
            tryCompare(root, "calls", 1)
            compare(popupTriggered.count, 1)
            verify(!popup.visible)
        }

        function test_smallProperties() {
            var circle = createTemporaryObject(circleComponent, root)
            verify(circle.inAlternateCycle)
            var header = createTemporaryObject(headerComponent, root)
            compare(header.height, Theme.itemSizeLarge - Theme.paddingLarge)
        }
    }

    Component {
        id: signalSpyComponent
        SignalSpy { }
    }
    // harbour-books BooksShelfItem
    Component {
        id: circleComponent
        ProgressCircle {
            inAlternateCycle: true
        }
    }
    // harbour-books BooksImport
    Component {
        id: headerComponent
        DialogHeader {
            spacing: 0
        }
    }
}
