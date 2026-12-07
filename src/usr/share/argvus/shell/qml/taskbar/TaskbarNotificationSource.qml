import QtQuick
import Quickshell
import Quickshell.Io

Scope {
    id: root

    required property var command
    required property var fallbackCommand
    signal statusReceived(line: string)

    property bool streamReady: false
    property bool fallbackActive: false
    property int fallbackGeneration: 0
    property int fallbackRequest: -1
    property int reconnectDelay: 1500

    function pollFallback(): void {
        if (fallbackActive && !legacy.running) {
            fallbackRequest = fallbackGeneration;
            legacy.running = true;
        }
    }

    function setFallback(active: bool): void {
        if (fallbackActive === active)
            return;
        ++fallbackGeneration;
        fallbackActive = active;
        if (active)
            pollFallback();
        // An in-flight one-shot may finish, but its generation is now stale.
        // Let the legacy wrapper reap its own children.
    }

    // Set while the stream stops for a language change: its exit then neither
    // switches to the legacy command nor waits for the reconnect delay.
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
            if (value?.fallback === true) {
                streamReady = true;
                setFallback(true);
            } else if (typeof value?.text === "string" && typeof value?.tooltip === "string"
                       && typeof value?.class === "string") {
                streamReady = true;
                setFallback(false);
                reconnectDelay = 1500;
                statusReceived(line);
            }
        } catch (error) {
            console.warn("Invalid notifications taskbar output:", error);
        }
    }

    Timer {
        id: reconnect
        interval: root.reconnectDelay
        onTriggered: {
            root.reconnectDelay = Math.min(root.reconnectDelay * 2, 30000);
            provider.running = true;
        }
    }

    Timer {
        interval: 2000
        repeat: true
        running: root.fallbackActive
        onTriggered: root.pollFallback()
    }

    Process {
        id: legacy
        command: root.fallbackCommand
        stdout: SplitParser {
            onRead: line => {
                if (root.fallbackActive && root.fallbackRequest === root.fallbackGeneration)
                    root.statusReceived(line);
            }
        }
        onExited: function (exitCode: int): void {
            if (!root.fallbackActive)
                return;
            if (root.fallbackRequest !== root.fallbackGeneration)
                root.pollFallback();
            else if (exitCode !== 0)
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
                Qt.callLater(() => provider.running = true);
                return;
            }
            root.setFallback(true);
            // Old dispatchers exit before producing a protocol line.
            if (root.streamReady)
                reconnect.restart();
        }
    }
}
