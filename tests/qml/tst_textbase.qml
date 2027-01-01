// SPDX-License-Identifier: LGPL-2.1-or-later
import QtQuick
import QtTest
import Sailfish.Silica

// The TextBase API of Silica that TextField and TextArea share: clicked(mouse), textVerticalCenterOffset and
// deselect(). Sailfish apps (harbour-sailbabel, harbour-unitconverter, cooktimer) use them; a page with onClicked
// on a text field did not load. The fields are created from strings, so that a missing API fails one test only.
Item {
    id: root
    width: 480
    height: 800

    TestCase {
        name: "TextBase"
        when: windowShown

        function create(type, properties) {
            return Qt.createQmlObject('import QtQuick; import Sailfish.Silica; ' + type + ' {'
                                      + ' property int clicks: 0; property real clickY: -1;'
                                      + ' onClicked: function(mouse) { clicks++; clickY = mouse.y }; '
                                      + properties + ' }', root)
        }

        function test_clicked_data() {
            return [
                { tag: "TextField", type: "TextField", properties: 'label: "Name"' },
                { tag: "TextArea", type: "TextArea", properties: 'label: "Notes"' },
                // cooktimer: a read-only field used as a button
                { tag: "read-only TextField", type: "TextField", properties: 'readOnly: true; text: "1:00"' },
            ]
        }

        function test_clicked(data) {
            const field = create(data.type, data.properties)
            const editor = field._editor
            const middle = editor.mapToItem(field, editor.width / 2, editor.height / 2)
            mouseClick(field, middle.x, middle.y)
            compare(field.clicks, 1)
            fuzzyCompare(field.clickY, middle.y, 1)
            if (!field.readOnly) {
                // The tap still reaches the editor
                verify(editor.activeFocus, "focus")
            }
            field.destroy()
        }

        function test_textVerticalCenterOffset() {
            const field = create("TextField", 'label: "Name"; text: "Joe"')
            const editor = field._editor
            fuzzyCompare(field.textVerticalCenterOffset, editor.mapToItem(field, 0, editor.height / 2).y, 1)
            verify(field.textVerticalCenterOffset > 0)
            field.destroy()

            // A text area: the middle of the first line, not of the whole text
            const area = create("TextArea", 'label: "Notes"; text: "one\\ntwo\\nthree\\nfour"')
            const line = area._editor.positionToRectangle(0)
            const firstLine = area._editor.mapToItem(area, 0, line.y + line.height / 2).y
            fuzzyCompare(area.textVerticalCenterOffset, firstLine, 1)
            verify(area.textVerticalCenterOffset < area._editor.mapToItem(area, 0, area._editor.height / 2).y)
            area.destroy()
        }

        function test_deselect_data() {
            return [ { tag: "TextField", type: "TextField" }, { tag: "TextArea", type: "TextArea" } ]
        }

        function test_deselect(data) {
            const field = create(data.type, 'text: "hello"')
            field.selectAll()
            compare(field.selectedText, "hello")
            field.deselect()
            compare(field.selectedText, "")
            compare(field.text, "hello")
            field.destroy()
        }
    }
}
