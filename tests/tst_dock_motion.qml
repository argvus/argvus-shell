import QtQuick
import QtTest
import "../src/usr/share/argvus/shell/qml/dock"
import "../src/usr/share/argvus/shell/qml/dock/DockMotion.js" as Motion

TestCase {
    name: "DockMotion"
    DockBounce { id: bounce; preferences: ({bounce_duration: 150, bounce_height: 12}); edge: "bottom" }
    DockGeometry {
        id: geometry
        iconSize: 48
        margin: 6
        strength: 1.5
        reserve: true
    }

    function test_cosineBetweenIcons() {
        const pitch = 64;
        const middle = pitch / 2;
        const left = Motion.scale(middle, 0, pitch, 5, 1.5);
        compare(left, Motion.scale(middle, pitch, pitch, 5, 1.5));
        verify(Math.abs(Motion.scale(middle + 0.1, 0, pitch, 5, 1.5) - left) < 0.001);
        compare(Motion.scale(0, 0, pitch, 5, 1.5), 1.5);
        compare(Motion.scale(pitch * 5, 0, pitch, 5, 1.5), 1);
    }

    function test_bounceDirections_data() {
        return [
            {tag: "bottom", edge: "bottom", x: 0, y: -1},
            {tag: "top", edge: "top", x: 0, y: 1},
            {tag: "left", edge: "left", x: 1, y: 0},
            {tag: "right", edge: "right", x: -1, y: 0}
        ];
    }

    function test_bounceDirections(data) {
        bounce.edge = data.edge;
        geometry.bounceHeight = 12;
        const reservation = geometry.reservation;
        bounce.play();
        tryVerify(() => bounce.distance > 0);
        compare(bounce.x, data.x * bounce.distance);
        compare(bounce.y, data.y * bounce.distance);
        verify(bounce.distance <= 12);
        bounce.play();
        tryCompare(bounce, "distance", 0);
        compare(geometry.reservation, reservation);
        compare(geometry.surfaceDepth, reservation + 24 + 12);
    }

    function test_disabled() {
        const previous = bounce.preferences;
        bounce.preferences = {bounce_animation: false};
        bounce.play();
        compare(bounce.animation.running, false);
        compare(bounce.distance, 0);
        bounce.preferences = previous;
    }
}
