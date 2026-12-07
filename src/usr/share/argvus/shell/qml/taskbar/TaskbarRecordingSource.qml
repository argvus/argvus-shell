import QtQuick
import Quickshell
import Quickshell.Io

Scope {
    id: root

    required property var command
    required property var fallbackCommand
    signal statusReceived(line: string)

    property bool recognized: false
    property bool awaitingFirstLine: true
    property bool fallbackActive: false
    property int generation: 0
    property int legacyGeneration: -1
    property int retryDelay: 1000

    function pollFallback(): void {
        if (fallbackActive && !legacy.running) {
            legacyGeneration = generation;
            legacy.running = true;
        }
    }

    function setFallback(active: bool): void {
        if (fallbackActive === active)
            return;
        ++generation;
        fallbackActive = active;
        if (active)
            pollFallback();
    }

    // Set while the stream stops for a language change: its exit then neither
    // switches to the legacy command nor waits for the retry delay.
    property bool restarting: false

    // Prints the status again in the language just selected. The current
    // status stays until the new line arrives.
    function restart(): void {
        if (fallbackActive)
            pollFallback();
        if (provider.running) {
            restarting = true;
            provider.running = false;
        }
    }

    function consume(line: string): void {
        try {
            const value = JSON.parse(line);
            const status = typeof value?.text === "string" && typeof value?.tooltip === "string"
                && ["stopped", "recording", "paused"].includes(value?.class);
            if (!status && value?.fallback !== true)
                return;
            recognized = true;
            awaitingFirstLine = false;
            setFallback(!status);
            if (status) {
                retryDelay = 1000;
                statusReceived(line);
            }
        } catch (error) {
            console.warn("Invalid recording taskbar output:", error);
        }
    }

    Timer {
        interval: 5000
        running: root.awaitingFirstLine
        onTriggered: {
            root.awaitingFirstLine = false;
            root.setFallback(true);
            provider.running = false;
        }
    }

    Timer {
        id: retry
        interval: root.retryDelay
        onTriggered: {
            root.retryDelay = Math.min(root.retryDelay * 2, 30000);
            root.awaitingFirstLine = true;
            provider.running = true;
        }
    }

    Timer {
        interval: 1000
        repeat: true
        running: root.fallbackActive
        onTriggered: root.pollFallback()
    }

    Process {
        id: legacy
        command: root.fallbackCommand
        stdout: SplitParser {
            onRead: line => {
                if (root.fallbackActive && root.legacyGeneration === root.generation)
                    root.statusReceived(line);
            }
        }
        onExited: function (exitCode: int): void {
            if (root.fallbackActive && root.legacyGeneration === root.generation && exitCode !== 0)
                root.statusReceived("{}");
        }
    }

    Process {
        id: provider
        command: root.command
        running: true
        stdout: SplitParser { onRead: line => root.consume(line) }
        onExited: {
            if (root.restarting) {
                root.restarting = false;
                root.awaitingFirstLine = true;
                Qt.callLater(() => provider.running = true);
                return;
            }
            root.awaitingFirstLine = false;
            root.setFallback(true);
            if (root.recognized)
                retry.restart();
        }
    }
}
