import QtQuick 2.0
ListModel {
    property var sourceModel
    property var filterRegExp
    property int sortRole
    property int sortOrder: Qt.AscendingOrder
    property int sortParameter: 0
}
