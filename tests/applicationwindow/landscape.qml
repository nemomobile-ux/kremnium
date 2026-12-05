import QtQuick
import Sailfish.Silica

// The layout of harbour-sudoku's number pad: the anchor is set only in portrait.
ApplicationWindow {
    initialPage: Component {
        Page {
            id: page
            objectName: "initialPage"

            Rectangle {
                objectName: "pad"
                width: 100
                height: 100
                x: page.isLandscape ? 300 : 0
                anchors.horizontalCenter: page.isLandscape ? undefined : parent.horizontalCenter
            }
        }
    }
}
