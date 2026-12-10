import QtQuick
import QtTest
import QtGraphicalEffects 1.0

TestCase {
    name: "ReExport"

    DropShadow {
        id: shadow
    }

    RadialGradient {
        id: gradient
    }

    function test_typesResolve() {
        compare(shadow.stubName, "DropShadow")
        compare(gradient.stubName, "RadialGradient")
    }
}
