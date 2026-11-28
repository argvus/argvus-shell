import QtTest
import "../src/usr/share/argvus/shell/qml/dock"

TestCase {
    name: "DockGeometry"
    DockGeometry { id: geometry; iconSize: 48; margin: 6; strength: 1; reserve: true }

    function test_reservation() {
        compare(geometry.reservation, 74)
        geometry.strength = 1.8
        compare(geometry.surfaceDepth, 113)
        compare(geometry.reservation, 74)
        geometry.margin = 0
        geometry.iconSize = 96
        compare(geometry.reservation, 116)
        geometry.reserve = false
        compare(geometry.reservation, 0)
        verify(geometry.surfaceDepth >= 96 * 1.8)
    }
}
