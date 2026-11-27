import QtQuick
import Quickshell
import Quickshell.Io

Scope {
    id: root
    required property var spec
    property bool enabled: true
    property string label: spec.label ?? ""
    property string tooltip: ""
    property string status: ""
    property string player: ""
    property string trackTitle: ""

    function consume(line: string): void {
        if (spec.tooltipOnly) {
            tooltip = line.trim();
            return;
        }
        try {
            const value = spec.json ? JSON.parse(line) : { text: line.trim() };
            const text = typeof value.text === "string" ? value.text.replace(/<\/?span(?: [^>]*)?>/g, "").trim() : "";
            label = text ? (spec.prefix ?? "") + text + (spec.suffix ?? "") : "";
            tooltip = typeof value.tooltip === "string" ? value.tooltip : "";
            status = typeof value.class === "string" ? value.class : "";
            player = typeof value.player === "string" ? value.player : "";
            trackTitle = typeof value.trackTitle === "string" ? value.trackTitle : "";
        } catch (error) {
            console.warn("Invalid taskbar output for", spec.id, error);
        }
    }

    function togglePicker(): void {
        if (enabled && spec.toggleCommand)
            picker.running = !picker.running;
    }

    Process {
        id: picker
        command: root.spec.toggleCommand ?? []
    }

    function refresh(): void {
        if (enabled && spec.command && !spec.fallbackCommand && !spec.recordingFallbackCommand && !provider.running)
            provider.running = true;
    }

    onEnabledChanged: {
        if (enabled)
            refresh();
        else {
            retry.stop();
            provider.running = false;
        }
    }

    LazyLoader {
        active: root.enabled && !!root.spec.fallbackCommand

        TaskbarNotificationSource {
            command: root.spec.command ?? []
            fallbackCommand: root.spec.fallbackCommand ?? []
            onStatusReceived: line => root.consume(line)
        }
    }

    LazyLoader {
        active: root.enabled && !!root.spec.recordingFallbackCommand

        TaskbarRecordingSource {
            command: root.spec.command ?? []
            fallbackCommand: root.spec.recordingFallbackCommand ?? []
            onStatusReceived: line => root.consume(line)
        }
    }

    Component.onCompleted: refresh()

    Timer {
        interval: (root.spec.interval ?? 0) * 1000
        repeat: true
        running: root.enabled && interval > 0
        onTriggered: root.refresh()
    }

    Timer {
        id: reconnect
        interval: 1500
        onTriggered: root.refresh()
    }

    Timer {
        id: retry
        interval: (root.spec.retryInterval ?? 0) * 1000
        onTriggered: root.refresh()
    }

    Process {
        id: provider
        command: root.spec.command ?? []
        stdout: SplitParser { onRead: line => root.consume(line) }
        onExited: function (exitCode: int): void {
            if (exitCode !== 0)
                root.consume(root.spec.json ? "{}" : "");
            if (root.enabled && retry.interval > 0 && (exitCode !== 0 || root.status === "error"))
                retry.restart();
            else
                retry.stop();
            if (root.enabled && root.spec.stream)
                reconnect.restart();
        }
    }
}
