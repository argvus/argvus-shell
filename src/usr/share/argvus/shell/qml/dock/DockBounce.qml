import QtQuick

Translate {
    id: root
    required property var preferences
    required property string edge
    property real distance: 0
    property real pixelScale: 1
    property bool desktopAnimationsEnabled: true
    readonly property bool enabled: desktopAnimationsEnabled && preferences.bounce_animation !== false
    readonly property int duration: preferences.bounce_duration ?? 450
    x: edge === "left" ? distance : edge === "right" ? -distance : 0
    y: edge === "top" ? distance : edge === "bottom" ? -distance : 0

    function play(): void {
        if (enabled && !animation.running) animation.start();
    }
    function cancel(): void {
        animation.stop();
        distance = 0;
    }
    onEnabledChanged: if (!enabled) cancel()

    property SequentialAnimation animation: SequentialAnimation {
        NumberAnimation {
            target: root; property: "distance"; from: 0
            to: (root.preferences.bounce_height ?? 12) * root.pixelScale
            duration: Math.round(root.duration / 2)
            easing.type: Easing.OutQuad
        }
        NumberAnimation {
            target: root; property: "distance"; to: 0
            duration: Math.floor(root.duration / 2)
            easing.type: Easing.InQuad
        }
    }
}
