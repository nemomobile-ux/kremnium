import QtQuick 2.0
QtObject {
    property var model: ListModel {}
    property int count: model.count
    property bool ready: true
    property string error: ""
    function deleteFile(src) { }
}
