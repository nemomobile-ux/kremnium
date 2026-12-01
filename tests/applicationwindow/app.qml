import QtQuick
import Sailfish.Silica

ApplicationWindow {
    initialPage: Component {
        Page {
            objectName: "initialPage"

            Label {
                anchors.centerIn: parent
                text: "Hello"
            }
        }
    }
}
