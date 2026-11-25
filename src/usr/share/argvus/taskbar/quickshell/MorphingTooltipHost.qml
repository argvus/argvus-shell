pragma ComponentBehavior: Bound
import QtQuick
import Quickshell

Item {
    id: root
    required property int barHeight
    required property bool bottomBar
    required property var theme
    required property color backgroundColor
    required property int screenHeight
    required property int oppositeGap
    readonly property int tooltipCapacity: Math.ceil(fontSize * 9 + 24)
    readonly property int capacity: Math.max(tooltipCapacity, screenHeight - barHeight - oppositeGap + 4)
    property bool panelOpen: false
    property real panelDepth: panelOpen ? Math.max(0, capacity - 4) : 0
    property bool panelLoaded: false
    readonly property alias panelInput: panelMask
    readonly property bool panelVisible: panelOpen || panelDepth > 0.5
    readonly property string panelSource: "file://" + (Quickshell.env("ARGVUS_CONTROL_PANEL_QML")
        || (Quickshell.env("ARGVUS_SYSTEM_CONFIG") || "/usr/share/argvus")
        + "/control-panel/config/quickshell/argvus-control-panel") + "/EmbeddedPanel.qml"

    function openPanel(button: TaskbarButton, fromShortcut = false): void {
        openDelay.stop(); closeDelay.stop(); panelCloseDelay.stop(); shortcutGraceTimer.stop(); candidate = null
        target = button
        opening = false
        panelLoaded = true
        panelOpen = true
        if (fromShortcut && !panelHover.hovered && !button.hovered)
            shortcutGraceTimer.restart()
    }

    function closePanel(): void {
        openDelay.stop(); closeDelay.stop(); panelCloseDelay.stop(); shortcutGraceTimer.stop()
        panelOpen = false
    }

    function togglePanel(button: TaskbarButton): void {
        if (panelOpen)
            closePanel()
        else
            openPanel(button, true)
    }

    function focusPanel(): void {
        if (panelLoader.item)
            panelLoader.item.focusContent()
    }

    function reloadTheme(): void {
        if (panelLoader.item)
            panelLoader.item.reloadTheme()
    }

    function reloadCards(): void {
        if (panelLoader.item)
            panelLoader.item.reloadCards()
    }

    readonly property int fontSize: theme.fontSize ?? 13
    readonly property bool animated: theme.animations !== false
    property TaskbarButton target: null
    property TaskbarButton candidate: null
    property bool opening: false
    readonly property bool shown: !panelVisible && opening && !!target?.tooltip.trim()
    readonly property int duration: shown ? (depth > 0 ? 200 : 180) : 150
    readonly property real desiredWidth: Math.min(Math.max(0, width - 40), (panelVisible ? (panelLoader.item?.preferredWidth ?? 350) : Math.min(360, Math.max(180, tooltip.implicitWidth + 24))))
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
    property real span: shown || panelOpen ? desiredWidth : 0
    property real depth: panelVisible ? panelDepth : (shown ? Math.min(tooltipCapacity - 2, tooltip.implicitHeight + 24) : 0)
    property real neck: shown || panelOpen ? 13 : 0

    function hoverChanged(button: TaskbarButton): void {
        if (button.styleKey === "sidebar") {
            if (button.hovered && button.visible) {
                closeDelay.stop();
                panelCloseDelay.stop();
                shortcutGraceTimer.stop();
                if (!panelOpen) {
                    candidate = button;
                    openDelay.restart();
                }
            } else {
                if (candidate === button) {
                    openDelay.stop();
                    candidate = null;
                }
                if (panelOpen && !panelHover.hovered && !shortcutGraceTimer.running)
                    panelCloseDelay.restart();
            }
            return;
        }
        if (panelVisible) return;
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
                if (root.candidate.styleKey === "sidebar") {
                    root.openPanel(root.candidate, false);
                } else {
                    root.target = root.candidate;
                    root.opening = true;
                }
            }
        }
    }

    Timer {
        id: closeDelay
        interval: 45
        onTriggered: root.opening = false
    }

    Timer {
        id: panelCloseDelay
        interval: 180
        onTriggered: {
            if (root.panelOpen && !shortcutGraceTimer.running && !panelHover.hovered && !root.target?.hovered)
                root.closePanel();
        }
    }

    Timer {
        id: shortcutGraceTimer
        interval: 5000
        onTriggered: {
            if (root.panelOpen && !panelHover.hovered && !root.target?.hovered)
                root.closePanel();
        }
    }

    Behavior on panelDepth {
        enabled: root.animated
        NumberAnimation { duration: root.panelOpen ? 200 : 150; easing.type: Easing.OutCubic }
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
        enabled: root.animated && !root.panelVisible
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
            visible: !root.panelVisible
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

    Item {
        id: panelMask
        x: root.center - root.span / 2 + 3
        y: root.bottomBar ? root.capacity - root.depth + 3 : root.barHeight + 3
        width: root.panelOpen ? Math.max(0, root.span - 6) : 0
        height: root.panelOpen ? Math.max(0, root.depth - 6) : 0
    }

    Item {
        id: panelArea
        x: root.center - root.span / 2 + 3
        y: root.bottomBar ? root.capacity - root.depth + 3 : root.barHeight + 3
        width: root.panelVisible ? Math.max(0, root.span - 6) : 0
        height: root.panelVisible ? Math.max(0, root.depth - 6) : 0
        clip: true
        HoverHandler {
            id: panelHover
            onHoveredChanged: {
                if (hovered) {
                    shortcutGraceTimer.stop();
                    panelCloseDelay.stop();
                } else if (root.panelOpen && !shortcutGraceTimer.running && !root.target?.hovered) {
                    panelCloseDelay.restart();
                }
            }
        }
        Loader {
            id: panelLoader
            width: Math.max(1, root.desiredWidth - 6)
            height: Math.max(1, root.capacity - 10)
            active: root.panelLoaded
            source: root.panelSource
            visible: root.panelVisible
            onLoaded: {
                item.sidebarVisible = Qt.binding(() => root.panelOpen)
                if (root.panelOpen)
                    item.focusContent()
            }
            onStatusChanged: if (status === Loader.Error) {
                console.warn("Cannot load Control Panel:", source)
                root.panelOpen = false
                root.panelLoaded = false
            }
            Connections {
                target: panelLoader.item
                function onCloseRequested(): void { root.panelOpen = false }
            }
        }
    }
}
