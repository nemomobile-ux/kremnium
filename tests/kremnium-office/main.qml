import QtQuick 2.0

QtObject {
    id: root
    property var app: null
    property var candidates: [
        Qt.resolvedUrl("../../../sailfish-office/qml/Main.qml"),
        Qt.resolvedUrl("../../../../sailfish-office/qml/Main.qml"),
        Qt.resolvedUrl("../../sailfish-office/qml/Main.qml"),
        Qt.resolvedUrl("../../../nemomobile/sailfish-office/qml/Main.qml")
    ]
    property int idx: 0

    function tryLoad() {
        if (idx >= candidates.length) {
            console.log("kremnium-office: failed to locate sailfish-office qml/Main.qml")
            return
        }
        var source = candidates[idx]
        idx = idx + 1
        var comp = Qt.createComponent(source)
        function finish(c) {
            if (c.status === Component.Ready) {
                app = c.createObject(null)
                if (!app)
                    console.log("kremnium-office: failed to create office object:", c.errorString())
                else
                    console.log("kremnium-office: loaded", source)
            } else if (c.status === Component.Error) {
                // try next candidate
                tryLoad()
            }
        }
        if (comp.status === Component.Loading)
            comp.statusChanged.connect(function() { finish(comp) })
        else
            finish(comp)
    }

    Component.onCompleted: tryLoad()
}
