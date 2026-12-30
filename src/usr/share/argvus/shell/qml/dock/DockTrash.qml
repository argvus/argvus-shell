import QtQuick
import Quickshell
import Quickshell.Io

// State of the desktop trash, through GIO, so the trash folders of other disks
// count too. Nothing runs while the Dock does not show the trash.
Scope {
    id: root
    property bool active: false
    property int count: 0
    readonly property bool full: count > 0
    // Own icons: Qt draws the trash of some icon themes on a black square.
    readonly property string icon: Qt.resolvedUrl(full ? "icons/trash-full.svg" : "icons/trash.svg")
    // ARGVUS Files when it is installed, the default file manager otherwise.
    readonly property var openCommand: ["sh", "-c",
        "command -v argvus-files >/dev/null 2>&1 && exec argvus-files trash:///; exec gio open trash:///"]

    onActiveChanged: {
        if (active) refresh();
        else count = 0;
    }
    Component.onCompleted: if (active) refresh()

    function refresh(): void {
        if (!active) return;
        // A count that is already running may have missed the last change.
        if (query.running) refreshDelay.restart();
        else query.running = true;
    }

    // Deletes every item for good. Callers ask for confirmation first.
    function empty(): void {
        if (full && !emptying.running) emptying.running = true;
    }

    Process {
        id: query
        command: ["gio", "info", "-a", "trash::item-count", "trash:///"]
        stdout: StdioCollector {
            onStreamFinished: {
                const match = /trash::item-count:\s*(\d+)/.exec(text);
                root.count = root.active && match ? Number(match[1]) : 0;
            }
        }
        onExited: code => { if (code !== 0) console.warn("Could not read the trash:", code) }
    }
    Process {
        id: emptying
        command: ["gio", "trash", "--empty"]
        onExited: code => {
            if (code !== 0) console.warn("Could not empty the trash:", code);
            root.refresh();
        }
    }

    // Many files can arrive at once; count them after they settle.
    Timer { id: refreshDelay; interval: 200; onTriggered: root.refresh() }
    Process {
        id: monitor
        command: ["gio", "monitor", "trash:///"]
        running: root.active
        stdout: SplitParser { onRead: refreshDelay.start() }
    }
    // Restores a monitor that stopped and covers a change it did not report.
    Timer {
        interval: 30000
        repeat: true
        running: root.active
        onTriggered: {
            if (!monitor.running) monitor.running = true;
            root.refresh();
        }
    }
}
