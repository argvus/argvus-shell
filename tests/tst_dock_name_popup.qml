import QtTest
import "../src/usr/share/argvus/shell/qml/dock/DockNamePopup.js" as Geometry

TestCase {
    name: "DockNamePopupPlacement"

    function test_placementForEachEdge() {
        let position;

        position = Geometry.placement(false, false, false, 6, 56, 56, 100, 20);
        compare(position.x, -22);
        compare(position.y, -26);

        position = Geometry.placement(false, false, true, 6, 56, 56, 100, 20);
        compare(position.x, -22);
        compare(position.y, 62);

        position = Geometry.placement(true, true, false, 6, 56, 56, 100, 20);
        compare(position.x, 62);
        compare(position.y, 18);

        position = Geometry.placement(true, false, false, 6, 56, 56, 100, 20);
        compare(position.x, -106);
        compare(position.y, 18);
    }
}
