import QtQuick
import Quickshell
import Quickshell.Io

ShellRoot {
    id: root
    property bool pendingExclusiveOpen: false
    property int pendingPopupClosures: 0

    function openExclusive() {
        if (sidebarWin.sidebarVisible || pendingExclusiveOpen)
            return
        pendingExclusiveOpen = true
        pendingPopupClosures = 3
        closeFocusProcess.running = true
        closeClockProcess.running = true
        closeCalendarProcess.running = true
    }

    function finishPopupClose() {
        pendingPopupClosures -= 1
        if (pendingPopupClosures <= 0 && pendingExclusiveOpen) {
            pendingExclusiveOpen = false
            sidebarWin.sidebarVisible = true
        }
    }

    function closeExclusive() {
        pendingExclusiveOpen = false
        pendingPopupClosures = 0
        sidebarWin.sidebarVisible = false
    }

    Process {
        id: closeFocusProcess
        command: ["gapplication", "action", "sh.argvus.Focus", "close"]
        onExited: function(code) { root.finishPopupClose() }
    }

    Process {
        id: closeClockProcess
        command: ["gapplication", "action", "sh.argvus.Clock", "close"]
        onExited: function(code) { root.finishPopupClose() }
    }

    Process {
        id: closeCalendarProcess
        command: ["argvus", "taskbar-calendar", "hide"]
        onExited: function(code) { root.finishPopupClose() }
    }

    // Standalone fallback: qs -c argvus-control-panel ipc call sidebar toggle
    IpcHandler {
        target: "theme"
        function reload(): void { Theme.reloadTheme() }
    }

    IpcHandler {
        target: "sidebar"
        function toggle(): void {
            if (sidebarWin.sidebarVisible || root.pendingExclusiveOpen)
                root.closeExclusive()
            else
                root.openExclusive()
        }
        function open(): void { root.openExclusive() }
        function close(): void { root.closeExclusive() }
    }

    SidebarWindow {
        id: sidebarWin
    }
}
