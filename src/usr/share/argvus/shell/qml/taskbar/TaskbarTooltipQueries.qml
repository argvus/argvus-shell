pragma ComponentBehavior: Bound
import QtQuick
import Quickshell
import Quickshell.Io

Scope {
    id: root
    property string date: ""
    property string clock: ""

    function request(key: string): void {
        const query = key === "date" ? calendarQuery : clockQuery;
        if (query.running)
            return;
        if (key === "date")
            date = "";
        else
            clock = "";
        query.running = true;
    }

    Process {
        id: calendarQuery
        command: ["argvus", "taskbar-calendar", "tooltip"]
        stdout: StdioCollector { onStreamFinished: root.date = text.trim() }
    }

    Process {
        id: clockQuery
        command: ["argvus", "clock", "--tooltip"]
        stdout: StdioCollector { onStreamFinished: root.clock = text.trim() }
    }
}
