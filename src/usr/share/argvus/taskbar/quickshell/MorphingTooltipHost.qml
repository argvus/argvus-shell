pragma ComponentBehavior: Bound
import QtQuick

Item {
    id: root
    required property int barHeight
    required property bool bottomBar
    required property var theme
    required property color backgroundColor
    readonly property int capacity: Math.ceil(fontSize * 9 + 24)
    readonly property int fontSize: theme.fontSize ?? 13
    readonly property bool animated: theme.animations !== false
    property TaskbarButton target: null
    property TaskbarButton candidate: null
    property bool opening: false
    readonly property bool shown: opening && !!target?.tooltip.trim()
    readonly property int duration: shown ? (depth > 0 ? 200 : 180) : 150
    readonly property real desiredWidth: Math.min(Math.max(0, width - 40), Math.min(360, Math.max(180, tooltip.implicitWidth + 24)))
    readonly property real edgeInset: Math.max(0, theme.radius ?? 0) + 16
    property real center: {
        if (!target)
            return width / 2;
        let x = target.width / 2;
        for (let item = target; item; item = item.parent)
            x += item.x;
        const inset = Math.min(width / 2, desiredWidth / 2 + edgeInset);
        return Math.max(inset, Math.min(width - inset, x));
    }
    property real span: shown ? desiredWidth : 0
    property real depth: shown ? Math.min(capacity - 2, tooltip.implicitHeight + 24) : 0
    property real neck: shown ? 13 : 0

    function hoverChanged(button: TaskbarButton): void {
        if (button.hovered && button.visible) {
            closeDelay.stop();
            candidate = button;
            if (opening)
                target = button;
            else
                openDelay.restart();
        } else {
            if (candidate === button) {
                openDelay.stop();
                candidate = null;
            }
            if (target === button)
                closeDelay.restart();
        }
    }

    function dismiss(button: TaskbarButton): void {
        if (candidate === button) {
            candidate = null;
            openDelay.stop();
        }
        if (target === button) {
            closeDelay.stop();
            opening = false;
        }
    }

    Timer {
        id: openDelay
        interval: 120
        onTriggered: {
            if (root.candidate?.hovered && root.candidate.visible) {
                root.target = root.candidate;
                root.opening = true;
            }
        }
    }

    Timer {
        id: closeDelay
        interval: 45
        onTriggered: root.opening = false
    }

    Behavior on center {
        enabled: root.animated && root.depth > 0
        NumberAnimation { duration: 200; easing.type: Easing.OutCubic }
    }
    Behavior on span {
        enabled: root.animated
        NumberAnimation { duration: root.duration; easing.type: Easing.OutCubic }
    }
    Behavior on depth {
        enabled: root.animated
        NumberAnimation { duration: root.duration; easing.type: Easing.OutCubic }
    }
    Behavior on neck {
        enabled: root.animated
        NumberAnimation { duration: root.duration; easing.type: Easing.OutCubic }
    }

    MorphingBackground {
        anchors.fill: parent
        barHeight: root.barHeight
        flipped: root.bottomBar
        center: root.center
        span: root.span
        depth: root.depth
        neck: root.neck
        corner: root.theme.radius ?? 0
        stroke: root.theme.borderWidth ?? 1
        borderColor: root.theme.accent ?? "transparent"
        fillColor: Qt.rgba(root.backgroundColor.r, root.backgroundColor.g, root.backgroundColor.b, root.theme.opacity ?? 0.85)
    }

    Item {
        x: root.center - root.span / 2
        y: root.bottomBar ? root.capacity - root.depth : root.barHeight
        width: root.span
        height: root.depth
        clip: true

        Text {
            id: tooltip
            x: 12
            y: 12
            width: Math.max(1, root.desiredWidth - 24)
            textFormat: Text.PlainText
            elide: Text.ElideRight
            maximumLineCount: 6
            wrapMode: Text.Wrap
            opacity: root.shown && root.depth > 14 ? 1 : 0
            color: root.theme.foreground ?? "white"
            font.family: root.theme.fontFamily ?? "IBM Plex Mono"
            font.pixelSize: root.fontSize
            text: root.target?.tooltip ?? ""
            Behavior on opacity {
                enabled: root.animated
                NumberAnimation { duration: 100 }
            }
        }
    }
}
