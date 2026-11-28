import QtQuick
import QtTest
import "../src/usr/share/argvus/shell/qml/dock"
import "../src/usr/share/argvus/shell/qml/dock/DockMotion.js" as Motion

TestCase {
    name: "DockMotion"
    width: 500
    height: 300
    DockBounce { id: bounce; preferences: ({bounce_duration: 150, bounce_height: 12}); edge: "bottom" }
    DockGeometry {
        id: geometry
        iconSize: 48
        margin: 6
        strength: 1.5
        reserve: true
    }
    Item {
        id: shelfScene
        width: 500
        height: 300
        Item {
            id: shelfHost
            x: 100
            y: 40
            width: 200
            height: 200
            Item { id: visualRow; x: -20; y: -20; width: 240; height: 240 }
            DockBackground {
                id: shelf
                presentation: ({layoutVariant: "spaced", radius: 12})
                theme: ({shelfOverlap: 0.28, radius: 12})
                preferences: ({shadow: false, background_opacity: 1, border_width: 0})
                vertical: false
                edge: "bottom"
                iconSize: 48
                padding: 10
                visualStart: visualRow.x
                visualEnd: visualRow.x + visualRow.width
                axisMinimum: -shelfHost.x
                axisMaximum: shelfScene.width - shelfHost.x
            }
        }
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

    function test_shelfFollowsMagnifiedContentWithinOutput() {
        compare(shelf.x, -30);
        compare(shelf.width, 260);

        visualRow.x = -120;
        visualRow.width = 520;
        compare(shelf.x, -100);
        compare(shelf.width, 500);

        visualRow.x = 30;
        visualRow.width = 350;
        compare(shelf.x, 0);
        compare(shelf.width, 390);
    }

    function test_verticalShelfFollowsMagnifiedContent() {
        shelf.vertical = true;
        shelf.edge = "right";
        shelfHost.height = 200;
        visualRow.y = -20;
        visualRow.height = 240;
        shelf.visualStart = visualRow.y;
        shelf.visualEnd = visualRow.y + visualRow.height;
        shelf.axisMinimum = -shelfHost.y;
        shelf.axisMaximum = shelfScene.height - shelfHost.y;

        compare(shelf.y, -30);
        compare(shelf.height, 260);
        compare(shelf.width, shelf.shelfDepth);
        compare(shelf.x, shelfHost.width - shelf.shelfDepth);

        shelf.edge = "left";
        compare(shelf.x, 0);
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
