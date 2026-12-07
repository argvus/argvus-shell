//@ pragma UseQApplication
pragma ComponentBehavior: Bound
import QtQuick
import Quickshell
import Quickshell.Io
import "./taskbar"
import "./telemetry"
import "./dock"
import "./control-panel" as ControlPanel

ShellRoot {
    id: root

    readonly property string runtimeDirectory: Quickshell.env("XDG_RUNTIME_DIR") + "/argvus/bars"
    readonly property string configurationDirectory: (Quickshell.env("ARGVUS_CONFIG_HOME")
        || Quickshell.env("XDG_CONFIG_HOME") || Quickshell.env("HOME") + "/.config") + "/argvus/config"
    property var presentation: ({})
    property string appliedPresentation: ""
    signal telemetryRefreshRequested()
    readonly property bool controlPanelActive: controlPanelActivation.text() === "enabled\n"
    property int pendingPopupClosures: 0
    property bool controlPanelReady: false
    property bool controlPanelVisible: false

    function finishPopupClose(): void {
        pendingPopupClosures--
        if (pendingPopupClosures <= 0 && controlPanelActive) {
            controlPanelReady = true
            controlPanelVisible = true
        }
    }

    onControlPanelActiveChanged: {
        if (!controlPanelActive) {
            pendingPopupClosures = 0
            controlPanelReady = false
            controlPanelVisible = false
            const bar = taskbar.item as Taskbar
            if (bar)
                bar.closeSidebar()
            return
        }
        const bar = taskbar.item as Taskbar
        if (bar)
            bar.closeSidebar()
        controlPanelReady = false
        controlPanelVisible = false
        pendingPopupClosures = 3
        closeFocusProcess.running = true
        closeClockProcess.running = true
        closeCalendarProcess.running = true
    }

    Process {
        id: closeFocusProcess
        command: ["gapplication", "action", "sh.argvus.Focus", "close"]
        onExited: root.finishPopupClose()
    }
    Process {
        id: closeClockProcess
        command: ["gapplication", "action", "sh.argvus.Clock", "close"]
        onExited: root.finishPopupClose()
    }
    Process {
        id: closeCalendarProcess
        command: ["argvus", "taskbar-calendar", "hide"]
        onExited: root.finishPopupClose()
    }

    function readSettings(contents: string): void {
        if (!contents)
            return;
        try {
            const snapshot = JSON.parse(contents);
            if (snapshot && typeof snapshot === "object" && !Array.isArray(snapshot)) {
                presentation = snapshot;
                appliedPresentation = contents.trim();
            }
        } catch (error) {
            console.warn("Cannot read ARGVUS bars settings:", error);
        }
    }

    Timer {
        id: debounce
        interval: 150
        onTriggered: {
            if (projection.running)
                restart();
            else
                projection.running = true;
        }
    }

    Process {
        id: projection
        command: [(Quickshell.env("ARGVUS_SYSTEM_CONFIG") || "/usr/share/argvus") + "/shell/sh/shared/bars-presentation.sh"]
    }

    Instantiator {
        model: ["taskbar", "layout", "effects", "fonts", "appearance"]
        delegate: FileView {
            required property string modelData
            path: root.configurationDirectory + "/" + modelData + ".json"
            watchChanges: true
            printErrors: false
            onFileChanged: {
                reload();
                debounce.restart();
            }
        }
    }

    FileView {
        path: root.runtimeDirectory + "/presentation.json"
        watchChanges: true
        printErrors: false
        onFileChanged: reload()
        onTextChanged: root.readSettings(text())
    }

    FileView {
        id: telemetryActivation
        path: root.runtimeDirectory + "/widget-telemetry.active"
        watchChanges: true
        printErrors: false
        onFileChanged: reload()
    }

    LazyLoader {
        id: telemetry
        active: telemetryActivation.text() === "enabled\n"

        WidgetTelemetry {
            id: panel
            settings: root.presentation.telemetry || {}
            Connections {
                target: root
                function onTelemetryRefreshRequested(): void { panel.refreshLayout(); }
            }
        }
    }

    FileView {
        id: floatingActivation
        path: root.runtimeDirectory + "/window-bar.active"
        watchChanges: true
        printErrors: false
        onFileChanged: reload()
    }

    LazyLoader {
        id: floating
        active: floatingActivation.text() === "enabled\n"
        Dock {
            presentation: root.presentation.dock || root.presentation.taskbar || {}
            desktopAnimationsEnabled: root.presentation.taskbar?.animations !== false
            configPath: root.configurationDirectory + "/dock.json"
        }
    }

    FileView {
        id: taskbarActivation
        path: root.runtimeDirectory + "/taskbar.active"
        watchChanges: true
        printErrors: false
        onFileChanged: reload()
    }

    FileView {
        id: controlPanelActivation
        path: root.runtimeDirectory + "/control-panel.active"
        watchChanges: true
        printErrors: false
        onFileChanged: reload()
    }

    LazyLoader {
        id: standaloneControlPanel
        active: root.controlPanelActive && root.controlPanelReady && root.controlPanelVisible
        ControlPanel.SidebarWindow {
            sidebarVisible: root.controlPanelVisible
        }
    }

    LazyLoader {
        id: taskbar
        active: taskbarActivation.text() === "enabled\n"
        Taskbar {
            floatingWindows: floating.item?.shown ?? false
            minimizedWorkspaces: floating.item?.snapshot?.minimized_workspaces ?? []
            presentation: root.presentation.taskbar || {}
            sidebarStatePath: (Quickshell.env("XDG_CACHE_HOME") || Quickshell.env("HOME") + "/.cache")
                              + "/argvus/taskbar/control-panel-state"
        }
    }

    IpcHandler {
        target: "bars"

        function active(surface: string): bool {
            switch (surface) {
            case "taskbar": return taskbar.item !== null;
            case "widget-telemetry": return telemetry.item !== null;
            case "window-bar": return floating.item !== null;
            case "control-panel": return standaloneControlPanel.item !== null;
            default: return false;
            }
        }

        function hasPresentation(contents: string): bool {
            return root.appliedPresentation === contents.trim();
        }
    }

    IpcHandler {
        target: "taskbar"

        function toggle(): void {
            // In Floating Windows the same key hides and shows the taskbar and
            // the ARGVUS Dock together; the taskbar is the reference when present.
            const bar = taskbar.item as Taskbar;
            const dock = floating.item as Dock;
            const visible = bar ? !bar.displayed : dock ? !dock.displayed : false;
            if (bar)
                bar.displayed = visible;
            if (dock && dock.displayed !== visible)
                dock.toggleVisibility();
        }
        function refreshUpdates(): void {
            const bar = taskbar.item as Taskbar;
            if (bar)
                bar.refreshUpdates();
        }
    }

    IpcHandler {
        target: "telemetry"

        function refresh(): void {
            root.telemetryRefreshRequested();
        }
    }

    IpcHandler {
        target: "morphing"

        function current(): string {
            const bar = taskbar.item as Taskbar;
            return JSON.stringify(bar?.activeApplication() ?? {});
        }

        function present(payload: string): string {
            const bar = taskbar.item as Taskbar;
            let request;
            try {
                request = JSON.parse(payload);
            } catch (_) {
                return "unavailable";
            }
            if (request?.version !== 1)
                return "incompatible";
            return bar ? bar.presentApplication(request) : "unavailable";
        }
    }

    IpcHandler {
        target: "sidebar"

        function toggle(): void {
            const bar = taskbar.item as Taskbar;
            if (bar) {
                root.controlPanelVisible = false;
                bar.toggleSidebar();
            }
        }

        function open(): void {
            const bar = taskbar.item as Taskbar;
            if (bar) {
                root.controlPanelVisible = false;
                bar.openSidebar();
            }
        }

        function close(): void {
            const bar = taskbar.item as Taskbar;
            if (bar)
                bar.closeSidebar();
        }

        function reloadCards(): void {
            const bar = taskbar.item as Taskbar;
            if (bar)
                bar.reloadSidebarCards();
            const panel = standaloneControlPanel.item as ControlPanel.SidebarWindow;
            if (panel)
                panel.reloadCards();
        }

        function reloadLocale(): void {
            (floating.item as Dock)?.reloadLocale();
            (telemetry.item as WidgetTelemetry)?.reloadLocale();
            const bar = taskbar.item as Taskbar;
            if (bar) {
                bar.reloadLocale();
                bar.reloadSidebarLocale();
            }
            const panel = standaloneControlPanel.item as ControlPanel.SidebarWindow;
            if (panel)
                panel.reloadLocale();
        }
    }

    IpcHandler {
        target: "theme"

        function reload(): void {
            ControlPanel.Theme.reloadTheme();
            debounce.restart();
            const bar = taskbar.item as Taskbar;
            if (bar) {
                bar.reloadSidebarTheme();
                debounce.restart();
            }
            const panel = standaloneControlPanel.item as ControlPanel.SidebarWindow;
            if (panel)
                panel.reloadTheme();
        }
    }
}
