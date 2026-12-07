import QtQuick
import Quickshell
import Quickshell.Io

Scope {
    id: root

    required property string block
    required property int interval
    property string heading: ""
    property string content: ""
    // A run already in progress printed text in the old language.
    property bool headerPending: false
    property bool contentPending: false

    // Runs the title and the content again at once, for a language change.
    // The current text stays until the new output arrives.
    function refresh(): void {
        if (headerProcess.running)
            headerPending = true;
        else
            headerProcess.running = true;
        if (contentProcess.running)
            contentPending = true;
        else
            contentProcess.running = true;
    }

    Timer {
        interval: 30000
        running: true
        repeat: true
        triggeredOnStart: true
        onTriggered: headerProcess.running = true
    }

    Timer {
        interval: root.interval * 1000
        running: true
        repeat: true
        triggeredOnStart: true
        onTriggered: contentProcess.running = true
    }

    Process {
        id: headerProcess
        command: ["argvus", "widget-telemetry", "block", "header", root.block]
        stdout: StdioCollector {
            onStreamFinished: root.heading = text.trim()
        }
        onExited: if (root.headerPending) {
            root.headerPending = false;
            Qt.callLater(() => headerProcess.running = true);
        }
    }

    Process {
        id: contentProcess
        command: ["argvus", "widget-telemetry", "block", root.block]
        stdout: StdioCollector {
            onStreamFinished: {
                if (root.block === "keys") {
                    root.content = text.trim();
                    return;
                }
                try {
                    const value = JSON.parse(text).text;
                    root.content = typeof value === "string" ? value : "";
                } catch (_) {
                    // A collector can exit before writing a complete JSON record.
                }
            }
        }
        onExited: if (root.contentPending) {
            root.contentPending = false;
            Qt.callLater(() => contentProcess.running = true);
        }
    }

}
