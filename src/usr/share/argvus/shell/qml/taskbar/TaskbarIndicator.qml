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
            // A list ends with the most specific class: ["focus", "paused"].
            const state = Array.isArray(value.class) ? value.class[value.class.length - 1] : value.class;
            status = typeof state === "string" ? state : "";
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

    // Set while the provider stops for a language change, so its exit neither
    // clears the label nor waits for the reconnect delay.
    property bool restarting: false
    // A run that was already in progress printed text in the old language.
    property bool rerunPending: false

    // Runs the provider again at once, so the text follows the language just
    // selected. The current text stays until the new output arrives.
    function reloadLocale(): void {
        if (!enabled || !spec.command)
            return;
        if (spec.fallbackCommand || spec.recordingFallbackCommand) {
            const source = (spec.fallbackCommand ? notificationSource : recordingSource).item;
            if (source)
                source.restart();
            return;
        }
        if (!provider.running) {
            refresh();
        } else if (spec.stream) {
            restarting = true;
            provider.running = false;
        } else {
            rerunPending = true;
        }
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
        id: notificationSource
        active: root.enabled && !!root.spec.fallbackCommand

        TaskbarNotificationSource {
            command: root.spec.command ?? []
            fallbackCommand: root.spec.fallbackCommand ?? []
            onStatusReceived: line => root.consume(line)
        }
    }

    LazyLoader {
        id: recordingSource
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
            if (root.restarting || root.rerunPending) {
                root.restarting = false;
                root.rerunPending = false;
                // After the exit handler, so the process counts as stopped.
                Qt.callLater(root.refresh);
                return;
            }
            if (exitCode !== 0)
                root.consume(root.spec.json ? "{}" : "");
            // "stale" shows the last known result, so it still needs a new check.
            if (root.enabled && retry.interval > 0 && (exitCode !== 0 || ["error", "stale"].includes(root.status)))
                retry.restart();
            else
                retry.stop();
            if (root.enabled && root.spec.stream)
                reconnect.restart();
        }
    }
}
