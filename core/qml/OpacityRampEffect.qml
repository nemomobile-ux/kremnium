import QtQuick 2.0

Item {
    id: root
    property var sourceItem
    property real offset: 0.5
    property real slope: 2.0
    property int direction: 0
    // Not in the public Silica docs; cooktimer sets it
    property real clampFactor: 0.0
    // Placeholder: effect not implemented
}
