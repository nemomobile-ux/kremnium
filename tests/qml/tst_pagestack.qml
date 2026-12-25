import QtQuick
import QtTest
import Sailfish.Silica

Item {
    id: root
    width: 480
    height: 800

    Component {
        id: firstPage
        Page { }
    }
    Component {
        id: otherPage
        Page { }
    }

    ApplicationWindow {
        id: window
        anchors.fill: parent
        initialPage: firstPage
    }

    TestCase {
        name: "PageStack"
        when: windowShown

        // As in Silica, previousPage() and nextPage() are functions; harbour-fahrplan2 returns to the page below its
        // station dialog with acceptDestination = pageStack.previousPage()
        function test_previousAndNextPage() {
            var first = window.pageStack.currentPage
            var other = window.pageStack.push(otherPage)
            tryCompare(window.pageStack, "busy", false)
            compare(window.pageStack.previousPage(), first, "below the current page")
            compare(window.pageStack.previousPage(other), first)
            compare(window.pageStack.previousPage(first), null, "nothing below the first page")
            compare(window.pageStack.nextPage(first), other)
            compare(window.pageStack.nextPage(), null, "nothing above the current page")
            window.pageStack.pop()
            tryCompare(window.pageStack, "depth", 1)
        }

        // harbour-foilnotes PlaintextPage: isCurrentPage looks for the page with find()
        function test_find() {
            var first = window.pageStack.currentPage
            var other = window.pageStack.push(otherPage)
            tryCompare(window.pageStack, "busy", false)
            compare(window.pageStack.find(function(page) { return page === first }), first)
            compare(window.pageStack.find(function(page) { return true }), other, "from the top")
            compare(window.pageStack.find(function(page) { return false }), null)
            window.pageStack.pop()
            tryCompare(window.pageStack, "depth", 1)
        }

        function test_failedPushKeepsStack() {
            // A page that fails to load must not leave an empty entry: the next page would show the first one through it
            var first = window.pageStack.currentPage
            ignoreWarning(new RegExp(".*NoSuchType is not a type.*"))
            var item = window.pageStack.push(Qt.resolvedUrl("data/BrokenPage.qml"))
            compare(item, null)
            compare(window.pageStack.depth, 1)
            compare(window.pageStack.currentPage, first)

            window.pageStack.push(otherPage)
            tryCompare(window.pageStack, "busy", false)
            compare(window.pageStack.depth, 2)
            tryCompare(first, "visible", false)
            window.pageStack.pop()
            tryCompare(window.pageStack, "depth", 1)
        }

        // Silica apps push Silica pages by type name, e.g. harbour-fahrplan2 the date picker, the component gallery
        // the color picker
        function test_pushByTypeName() {
            var dialog = window.pageStack.push("Sailfish.Silica.DatePickerDialog", { "date": new Date(2026, 11, 22) })
            verify(dialog !== null, "pushed")
            tryCompare(window.pageStack, "busy", false)
            compare(window.pageStack.depth, 2)
            compare(window.pageStack.currentPage, dialog)
            compare(dialog.year, 2026)
            var replaced = window.pageStack.replace("Sailfish.Silica.ColorPickerPage")
            verify(replaced !== null, "replaced")
            tryCompare(window.pageStack, "busy", false)
            compare(window.pageStack.depth, 2)
            window.pageStack.pop()
            tryCompare(window.pageStack, "depth", 1)
        }
    }
}
