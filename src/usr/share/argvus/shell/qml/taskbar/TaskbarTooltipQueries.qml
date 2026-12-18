pragma ComponentBehavior: Bound
import QtQuick
import Quickshell
import Quickshell.Io

// The clock has no query: hovering it opens the Clock panel, and a short-lived
// `argvus clock --tooltip` would take the application name from that session.
Scope {
    id: root
    property string date: ""

    function requestDate(): void {
        if (calendarQuery.running)
            return;
        date = "";
        calendarQuery.running = true;
    }

    Process {
        id: calendarQuery
        command: ["argvus", "taskbar-calendar", "tooltip"]
        stdout: StdioCollector { onStreamFinished: root.date = text.trim() }
    }
}
