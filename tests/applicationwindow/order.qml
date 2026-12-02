import QtQuick
import Sailfish.Silica

// harbour-ostos and harbour-budgetbook open their database in the window's Component.onCompleted.
ApplicationWindow {
    id: app

    property bool started: false
    property bool startedBeforePage: false

    initialPage: Component {
        Page {
            objectName: "initialPage"
            Component.onCompleted: app.startedBeforePage = app.started
        }
    }

    Component.onCompleted: started = true
}
