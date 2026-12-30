pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Effects
import QtQuick.Controls
import Qt.labs.folderlistmodel
import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import Quickshell.Hyprland
import "../control-panel" as Panel
import "DockMotion.js" as Motion
import "ApplicationModel.js" as ApplicationModel

Scope {
    id: root
    required property var presentation
    property bool desktopAnimationsEnabled: true
    property var snapshot: ({})
    readonly property bool shown: snapshot.floating === true || snapshot.recovering === true
    property bool displayed: true
    // Mandatory in Floating Windows, opt-in in Tile Windows. An empty snapshot
    // (service not connected) never presents the Dock.
    readonly property bool available: snapshot.floating === true
        || (snapshot.floating === false && preferences.tile_mode === true)
    readonly property bool floatingMode: snapshot.floating === true
    onAvailableChanged: if (!available) {
        keyboardActive = false;
        displayed = true;
    }
    // Entering Floating Windows reveals a Dock the user had hidden in Tile.
    onFloatingModeChanged: if (floatingMode) displayed = true
    required property string configPath
    property var runningOrder: []
    property var pins: []
    // Pins of applications that are not installed keep their place in the saved
    // order, but stay out of the Dock until the application is installed.
    readonly property var visiblePins: pins.filter(id => desktopRevision >= 0 && DesktopEntries.byId(id) !== null)
    property var preferences: ({})
    property int desktopRevision: 0
    property string selectedKey: ""
    property bool keyboardActive: false
    signal requestKeyboard()
    signal toggleDocklet(string id)
    Panel.LocaleProvider { id: locale; domain: "control-center" }
    function reloadLocale(): void {
        locale.reload();
        launchEnvironmentQuery.running = false;
        Qt.callLater(() => launchEnvironmentQuery.running = true);
    }

    // The language variables saved in locale.conf (LANG, LC_MESSAGES,
    // LANGUAGE). The Dock keeps the environment of the login, so applications
    // started with it would miss a language changed during the session.
    property var launchEnvironment: null
    Process {
        id: launchEnvironmentQuery
        command: ["argvus", "i18n", "environment"]
        running: true
        stdout: StdioCollector {
            onStreamFinished: {
                try {
                    const value = JSON.parse(text);
                    root.launchEnvironment = typeof value?.LANGUAGE === "string" ? value : null;
                } catch (_) {
                    // An argvus without the command: start applications as before.
                    root.launchEnvironment = null;
                }
            }
        }
    }
    // Starts applications detached, like DesktopEntry.execute(), with that
    // environment. Quickshell 0.3 does not convert a context object passed to
    // Quickshell.execDetached().
    Process { id: detachedLaunch }
    function startApplication(entry: var, executable: var): void {
        if (!launchEnvironment || !(executable?.command?.length > 0)) {
            executable.execute();
            return;
        }
        detachedLaunch.command = executable.command;
        detachedLaunch.workingDirectory = entry?.workingDirectory ?? "";
        detachedLaunch.environment = launchEnvironment;
        detachedLaunch.startDetached();
    }
    function toggleVisibility(): void {
        if (!available) return;
        displayed = !displayed;
        if (!displayed) keyboardActive = false;
    }
    function uiLabel(key: string): string {
        return locale.lookup("control_center.dock_" + key) || locale.lookup("control_center." + key)
    }
    signal itemsChanged(var items)
    property var lastItems: []

    IpcHandler {
        target: "dock"
        function settings(): void { root.openSettings() }
        function toggle(): void { root.toggleVisibility() }
        function pin(id: string): bool {
            if (!root.available || root.preferences.lock_items === true || !DesktopEntries.byId(id))
                return false;
            root.changePin(id, "add");
            return true;
        }
        function focus(): void {
            if (!root.available || !apps.count) return;
            root.displayed = true;
            root.select(Math.max(0, root.selectedIndex));
            root.keyboardActive = true;
            root.requestKeyboard();
        }
    }

    readonly property int applicationCount: apps.count
    ListModel { id: apps }

    FileView {
        id: config
        path: root.configPath
        watchChanges: true
        printErrors: false
        onFileChanged: reload()
        onLoaded: {
            try {
                root.preferences = JSON.parse(text() || "{}") || {};
                // While an order is being saved, the file may still hold an older one.
                if (!savePins.running && root.pendingPins === null)
                    root.pins = ApplicationModel.pinIds(root.preferences.pins);
            } catch (error) {
                console.warn("Invalid Dock configuration:", error);
            }
        }
    }

    FileView {
        id: themeCatalog
        path: Qt.resolvedUrl("themes.json")
        onTextChanged: {
            try { root.themes = JSON.parse(text()).themes ?? {} }
            catch (error) { root.themes = {}; console.warn("Invalid Dock themes:", error) }
        }
    }
    property var themes: ({})
    property var customThemes: ({})
    readonly property var availableThemes: Object.assign({}, themes, customThemes)
    readonly property var palette: {
        const selectedTheme = availableThemes[preferences.theme ?? "native"] ?? {};
        if (!Panel.Theme.highContrast) return selectedTheme;
        return Object.assign({}, selectedTheme, {
            highContrast: true, top: "#000000", bottom: "#000000", opacity: 1, border: "#ffffff", borderWidth: 1,
            popup: "#000000", foreground: "#ffffff", focus: "#ffdf70", indicator: "#ffdf70",
            separator: "#cdcdcd", shadow: false, reflection: false
        });
    }
    FolderListModel {
        id: userThemes
        folder: "file://" + (Quickshell.env("XDG_DATA_HOME") || (Quickshell.env("HOME") + "/.local/share")) + "/argvus/dock/themes"
        nameFilters: ["*.json"]
        showDirs: false
        onCountChanged: listThemes.running = true
        onDataChanged: listThemes.running = true
    }
    Process {
        id: listThemes
        command: ["argvus", "config", "dock-theme", "list"]
        running: true
        stdout: StdioCollector {
            onStreamFinished: {
                try { root.customThemes = JSON.parse(text); }
                catch (error) { root.customThemes = {}; }
            }
        }
    }
    LazyLoader {
        id: settingsLoader
        active: false
        DockSettings {
            preferences: root.preferences
            themes: root.availableThemes
            translate: key => root.uiLabel(key) || root.snapshot.labels?.[key] || ""
            presentation: root.presentation
            dockletIds: Object.keys(root.docklets).filter(id => id !== "launcher")
            onDismiss: settingsLoader.active = false
            onRefreshThemes: listThemes.running = true
        }
    }
    FileView {
        id: iconMode
        path: (Quickshell.env("ARGVUS_DATA_HOME") || root.configPath.replace(/\/config\/dock\.json$/, "/data")) + "/.gtk-mode"
        watchChanges: true
        printErrors: false
        onFileChanged: reload()
    }
    function iconSource(name: string): string {
        if (name.startsWith("/") || name.includes("://"))
            return name;
        const light = iconMode.text().trim() === "light" ? Quickshell.iconPath(name + "-light", true) : "";
        return light || Quickshell.iconPath(name, "application-x-executable");
    }

    Process {
        id: savePins
        onExited: function(code) {
            if (code !== 0)
                console.warn("Could not save Dock pins:", code);
            if (root.pendingPins !== null) Qt.callLater(root.flushPins);
            // Confirms the saved order, or restores it when saving failed.
            else config.reload();
        }
    }
    // Latest order waiting for the running save to finish.
    property var pendingPins: null

    function changePin(id: string, operation: string): void {
        savePinOrder(ApplicationModel.changePin(pins, id, operation, visiblePins));
    }

    // The Dock shows the new order at once and saves it in the background.
    function savePinOrder(next: var): void {
        if (preferences.lock_items === true) return;
        if (JSON.stringify(next) === JSON.stringify(pins)) return;
        pendingPins = next;
        pins = next;
        flushPins();
    }

    function flushPins(): void {
        if (savePins.running || pendingPins === null) return;
        savePins.command = ["argvus", "config", "set", "/dock/pins", JSON.stringify(pendingPins)];
        savePins.running = true;
        pendingPins = null;
    }

    // Moves a dropped item to the place of another one. Only pinned items are
    // saved; the order of running applications lasts for the session.
    function reorder(moved: var, target: var): void {
        if (preferences.lock_items === true) return;
        if (moved.pinned) {
            savePinOrder(ApplicationModel.movePin(pins, moved.desktopId, pins.indexOf(target.desktopId)));
        } else {
            runningOrder = ApplicationModel.moveKey(runningOrder, moved.appKey, runningOrder.indexOf(target.appKey));
            rebuild();
        }
    }

    function label(key: string, fallback: string): string {
        return snapshot.labels?.[key] || uiLabel(key) || fallback;
    }

    function moveSelectedPin(direction: string): void {
        const row = selectedIndex >= 0 ? apps.get(selectedIndex) : null;
        if (row?.pinned) changePin(row.desktopId, direction);
    }

    function setOption(key: string, value: var): void {
        Quickshell.execDetached(["argvus","config","patch",JSON.stringify({["/dock/" + key]: value})]);
    }
    function openSettings(): void {
        keyboardActive = false;
        settingsLoader.active = true;
    }

    property var lastLaunchById: new Map()

    function launch(id: string): bool {
        if (id.startsWith("docklet:")) {
            root.toggleDocklet(id.slice(8));
            keyboardActive = false;
            return false;
        }
        const entry = id ? DesktopEntries.byId(id) : null;
        if (!entry) return false;
        const now = Date.now();
        if (now - (lastLaunchById.get(id) ?? 0) < 1500) return false;
        lastLaunchById.set(id, now);
        keyboardActive = false;
        startApplication(entry, entry);
        return true;
    }

    onPinsChanged: rebuild()
    onPreferencesChanged: rebuild()
    Connections {
        target: DesktopEntries
        function onApplicationsChanged(): void { root.desktopRevision++; root.rebuild(); }
    }
    property int selectedIndex: -1

    function select(index: int): void {
        selectedIndex = index >= 0 && index < apps.count ? index : -1;
        selectedKey = selectedIndex < 0 ? "" : apps.get(selectedIndex).appKey;
    }
    readonly property string monitorPolicy: preferences.monitor_policy ?? "all"
    readonly property var dockScreens: {
        const screens = Quickshell.screens;
        if (!available || screens.length === 0) return [];
        if (monitorPolicy === "active")
            return [screens.find(screen => screen.name === Hyprland.focusedMonitor?.name) ?? screens[0]];
        if (monitorPolicy === "specific") return screens.filter(screen => screen.name === preferences.monitor_name);
        return monitorPolicy === "primary" ? [screens.find(screen => screen.name === snapshot.primary_monitor) ?? screens[0]] : screens;
    }
    readonly property string keyboardOutput: dockScreens.find(screen =>
        screen.name === Hyprland.focusedMonitor?.name)?.name ?? dockScreens[0]?.name ?? ""

    function desktopEntry(id: string): var {
        const entry = declaredEntry(id);
        if (entry) return entry;
        // The terminal and secondary windows of ARGVUS applications use classes
        // that no desktop entry declares, such as argvus-backup-tui.
        for (const candidate of ApplicationModel.argvusEntryIds(id)) {
            const owner = DesktopEntries.byId(candidate);
            if (owner) return owner;
        }
        return null;
    }

    function declaredEntry(id: string): var {
        if (!id) return null;
        const direct = DesktopEntries.byId(id);
        if (direct) return direct;
        const candidate = DesktopEntries.heuristicLookup(id);
        if (!candidate) return null;
        const normalized = id.toLowerCase().replace(/\.desktop$/, "");
        if (candidate.id.toLowerCase().replace(/\.desktop$/, "") === normalized)
            return candidate;
        if (String(candidate.startupClass || "").toLowerCase() !== normalized)
            return null;
        const matches = DesktopEntries.applications.values.filter(entry =>
            String(entry.startupClass || "").toLowerCase() === normalized);
        return matches.length === 1 && matches[0].id === candidate.id ? candidate : null;
    }

    // `application` names the ARGVUS application whose window the docklet opens.
    readonly property var docklets: ({
        launcher: { icon: "view-app-grid-symbolic", command: ["argvus", "launcher"] },
        projects: { icon: "folder-development", application: "projects", command: ["argvus", "projects"] },
        clipboard: { icon: "argvus-clipboard", application: "clipboard", command: ["argvus", "clipboard"] },
        devices: { icon: "argvus-removable-devices", application: "removable-devices", command: ["argvus", "removable-devices", "devices"] },
        separator: { icon: "" },
        trash: { icon: trash.icon }
    })
    DockTrash {
        id: trash
        active: root.available && (root.preferences.docklets ?? []).includes("trash")
    }
    onDockletsChanged: rebuild()
    function openTrash(): void {
        keyboardActive = false;
        startApplication(null, {command: trash.openCommand,
            execute: () => Quickshell.execDetached(trash.openCommand)});
    }
    Connections {
        target: root
        function onToggleDocklet(id: string): void {
            if (id === "launcher") Quickshell.execDetached(root.docklets.launcher.command);
            else if (id === "trash") root.openTrash();
        }
    }

    // Each window-owning docklet has one process controller shared by all screens.
    Instantiator {
        model: ["projects", "clipboard", "devices"]
        delegate: Scope {
            id: docklet
            required property string modelData
            Process {
                id: dockletProcess
                command: root.docklets[docklet.modelData].command
            }
            Connections {
                target: root
                function onToggleDocklet(id: string): void {
                    if (id === docklet.modelData)
                        dockletProcess.running = !dockletProcess.running;
                }
            }
        }
    }

    property var globalApps: new Map()

    function rebuild(): void {
        const grouped = ApplicationModel.groups(snapshot.global_windows ?? snapshot.all_windows ?? snapshot.windows ?? [], function(window) {
            return root.desktopEntry(window.initial_class || "") || root.desktopEntry(window.app_id || "");
        });
        const known = new Map(grouped.map(app => [app.key, app.windows]));
        if (preferences.group_windows === false) {
            const separate = [];
            for (const app of grouped) {
                const windows = app.windows;
                app.windows = windows.slice(0,1);
                for (const window of windows.slice(1))
                    separate.push(Object.assign({}, app, {key: "window:" + window.address, windows: [window]}));
            }
            grouped.push(...separate);
        }
        const byKey = new Map(grouped.map(app => [app.key, app]));
        const stable = runningOrder.filter(key => byKey.has(key));
        const existing = new Set(stable);
        runningOrder = stable.concat(grouped.map(app => app.key).filter(key => !existing.has(key)));
        const pinned = (preferences.show_pinned === false ? [] : pins.filter(id => DesktopEntries.byId(id) !== null)).map(id => {
            const entry = DesktopEntries.byId(id);
            const key = ApplicationModel.desktopKey(id);
            const app = byKey.get(key);
            return { key, desktopId: id, label: entry?.name || id, icon: entry?.icon || id,
                windows: app?.windows || [], pinned: true };
        });
        const pinnedKeys = new Set(pinned.map(app => app.key));
        const extras = [];
        const claimed = [];
        const ids = preferences.docklets ?? [];
        for (const id of new Set((preferences.launcher ? ["launcher"] : []).concat(ids))) {
            const def = docklets[id];
            if (!Object.prototype.hasOwnProperty.call(docklets, id)) continue;
            const key = "docklet:" + id;
            const windows = ApplicationModel.applicationWindows(grouped, def.application);
            claimed.push(...windows);
            known.set(key, windows);
            extras.push({key, desktopId: key, label: label(id, id), icon: def.icon, windows, pinned: false});
        }
        globalApps = known;
        const running = ApplicationModel.withoutClaimed(
            runningOrder.filter(key => !pinnedKeys.has(key)).map(key => byKey.get(key)), claimed);
        const items = ApplicationModel.placeDocklets(pinned.concat(preferences.show_running === false ? [] : running),
            extras, preferences.docklets_position === "start");
        ApplicationModel.reconcile(apps, items);
        lastItems = items;
        itemsChanged(items);
        selectedIndex = ApplicationModel.indexOf(apps, selectedKey);
    }

    // The window service requires a live surface before parking a window.
    Timer {
        interval: 1000
        repeat: true
        triggeredOnStart: true
        running: root.snapshot.floating === true && Quickshell.screens.length > 0
        onTriggered: Quickshell.execDetached(["argvus", "windows", "ready"])
    }

    Timer { id: reconnect; interval: 1000; onTriggered: watch.running = true }
    Process {
        id: watch
        running: true
        command: ["argvus", "windows", "watch", "--json"]
        stdout: SplitParser {
            onRead: function(line: string): void {
                try { const next = JSON.parse(line); if (!next.error) root.snapshot = next; }
                catch (error) { console.warn("Invalid ARGVUS window snapshot:", error); }
            }
        }
        onExited: { root.snapshot = {}; reconnect.restart(); }
    }
    onSnapshotChanged: rebuild()
    function action(name: string, address: string): void {
        if (name === "activate" || name === "restore" || name === "toggle")
            keyboardActive = false;
        Quickshell.execDetached(["argvus", "windows", name, address]);
    }

    Variants {
        model: root.dockScreens
        delegate: PanelWindow {
            id: panel
            required property ShellScreen modelData
            ListModel { id: localApps }
            readonly property var rows: localApps
            function filterItems(items: var): void {
                // Rows must not change under a drag; finishDrag() applies the latest items.
                if (dock.dragging) return;
                const local = [];
                for (const app of items) {
                    const windows = app.windows.filter(w =>
                        (!root.preferences.current_monitor || w.output === modelData.name) &&
                        (root.preferences.all_workspaces !== false ||
                            (w.output === modelData.name && (w.current_workspace ?? true))));
                    if (windows.length || app.pinned || app.key.startsWith("docklet:"))
                        local.push(Object.assign({}, app, {windows}));
                }
                ApplicationModel.reconcile(localApps, local);
            }
            function select(index: int): void {
                root.select(index < 0 || index >= rows.count ? -1 : ApplicationModel.indexOf(apps, rows.get(index).appKey));
            }
            readonly property int current: ApplicationModel.indexOf(rows, root.selectedKey)
            Component.onCompleted: filterItems(root.lastItems)
            screen: modelData
            readonly property string position: root.preferences.position ?? "bottom"
            readonly property bool atTop: position === "top"
            readonly property bool atLeft: position === "left"
            readonly property bool vertical: atLeft || position === "right"
            readonly property real availableLength: vertical ? modelData.height : modelData.width
            anchors { left: !panel.vertical || panel.atLeft; right: !panel.vertical || !panel.atLeft; top: panel.vertical || panel.atTop; bottom: panel.vertical || !panel.atTop }
            readonly property bool intelligentHide: root.preferences.visibility === "intelligent_hide"
            readonly property string visibilityPolicy: root.preferences.visibility ?? "always_visible"
            readonly property bool dodge: ["dodge_active", "dodge_any", "dodge_maximized"].includes(visibilityPolicy)
            readonly property bool overlaps: (intelligentHide || dodge) && (root.snapshot.windows ?? []).some(window => {
                if (window.output !== modelData.name || window.minimized || !window.at || !window.size)
                    return false;
                if (visibilityPolicy === "dodge_active" && !window.active) return false;
                if (visibilityPolicy === "dodge_maximized" && !window.maximized) return false;
                if (intelligentHide && !window.active && !window.maximized) return false;
                const left = modelData.x + (panel.vertical ? (panel.atLeft ? panel.edgeMargin : modelData.width - dock.width - panel.edgeMargin) : dock.x);
                const depth = panel.normalDepth + panel.edgeMargin;
                const top = modelData.y + (panel.vertical ? dock.y : (panel.atTop ? panel.edgeMargin : modelData.height - depth));
                return window.at[0] < left + dock.width && window.at[0] + window.size[0] > left
                    && window.at[1] < top + dock.height && window.at[1] + window.size[1] > top;
            })
            readonly property bool autoHide: root.preferences.visibility === "auto_hide"
            readonly property bool fullscreen: (root.snapshot.windows ?? []).some(window =>
                window.output === modelData.name && !window.minimized && window.fullscreen === true)
                || Hyprland.focusedMonitor?.name === modelData.name
                && Hyprland.activeToplevel?.wayland?.fullscreen === true
            readonly property bool suppressFullscreen: fullscreen && root.preferences.fullscreen_hide !== false
            readonly property bool revealed: root.displayed && !suppressFullscreen && ((!autoHide && !overlaps) || (root.keyboardActive && root.preferences.keyboard_reveal !== false) || hideDelay.running
                || revealTimer.triggeredReveal || dockHover.hovered || (dock.openPopups > 0 && root.preferences.menu_visible !== false) || (dock.dragging && root.preferences.drag_visible !== false))
            onSuppressFullscreenChanged: if (suppressFullscreen && root.keyboardOutput === modelData.name) root.keyboardActive = false
            readonly property real edgeMargin: root.presentation.layoutVariant === "sticky" ? 0 : root.preferences.external_margin >= 0 ? root.preferences.external_margin : Math.max(0, (vertical ? (atLeft ? root.presentation.marginLeft : root.presentation.marginRight) : (atTop ? root.presentation.marginTop : root.presentation.marginBottom)) ?? 0)
            DockGeometry {
                id: geometry
                iconSize: panel.baseIconSize
                padding: panel.padding
                margin: panel.edgeMargin
                reserve: !panel.autoHide && !panel.intelligentHide && !panel.dodge && !panel.fullscreen
                bounceHeight: !root.desktopAnimationsEnabled || root.preferences.bounce_animation === false ? 0 : (root.preferences.bounce_height ?? 12)
                strength: root.preferences.magnification === false ? 1 : (root.preferences.magnification_strength ?? 1.5)
            }
            readonly property int normalDepth: geometry.normalDepth
            exclusiveZone: root.displayed ? geometry.reservation : 0
            property Item bouncingIcon: null
            property DockBounce activeBounce: null
            mask: Region {
                item: panel.revealed ? dock : (root.displayed && !panel.fullscreen ? revealEdge : null)
                Region { intersection: Intersection.Combine; item: panel.revealed ? content : null }
                Region { intersection: Intersection.Combine; item: panel.revealed ? shelf : null }
                Region { intersection: Intersection.Combine; item: panel.revealed ? panel.bouncingIcon : null }
            }
            WlrLayershell.keyboardFocus: trashPrompt.wantsKeyboard || root.displayed && !suppressFullscreen && root.keyboardActive && root.keyboardOutput === panel.modelData.name
                ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None
            Connections {
                target: root
                function onItemsChanged(items: var): void { panel.filterItems(items) }
                function onDisplayedChanged(): void {
                    if (!root.displayed)
                        dockMenu.close();
                }
                function onRequestKeyboard(): void {
                    if (root.keyboardOutput === panel.modelData.name) { if (panel.current < 0) panel.select(0); dock.forceActiveFocus(); }
                }
            }
            Timer { id: hideDelay; interval: Math.max(0, Math.min(3000, root.preferences.hide_delay ?? 250)) }
            Item {
                id: revealEdge
                width: panel.vertical ? (root.preferences.activation_size ?? 2) : dock.width
                height: panel.vertical ? dock.height : (root.preferences.activation_size ?? 2)
                x: panel.vertical ? (panel.atLeft ? 0 : parent.width - width) : dock.x
                y: panel.vertical ? dock.y : (panel.atTop ? 0 : parent.height - height)
                HoverHandler {
                    id: revealHover
                    onHoveredChanged: {
                        if (hovered) revealTimer.restart()
                        else { revealTimer.stop(); if (revealTimer.triggeredReveal) hideDelay.restart(); revealTimer.triggeredReveal = false }
                    }
                }
                Timer {
                    id: revealTimer
                    property bool triggeredReveal: false
                    interval: root.preferences.reveal_delay ?? 0
                    onTriggered: triggeredReveal = revealHover.hovered
                }
            }
            readonly property real padding: root.preferences.padding ?? root.palette.padding ?? 10
            readonly property real axisPadding: root.palette.axisPadding ?? padding
            readonly property real spacing: root.preferences.spacing ?? root.palette.spacing ?? 8
            readonly property real baseIconSize: Math.min(root.preferences.icon_size ?? root.palette.iconSize ?? 48,
                Math.max(16, (availableLength - 16 - 2 * axisPadding) / Math.max(1, panel.rows.count) - spacing - 8))
            implicitHeight: vertical ? availableLength : geometry.surfaceDepth
            implicitWidth: vertical ? geometry.surfaceDepth : availableLength
            color: "transparent"
            WlrLayershell.namespace: "argvus-dock"
            HoverHandler {
                id: dockHover
                enabled: panel.revealed
                blocking: false
                onHoveredChanged: if (!hovered) hideDelay.restart()
            }
            Item {
                id: dock
                readonly property string alignment: root.preferences.alignment ?? "center"
                readonly property real length: alignment === "fill" ? panel.availableLength : Math.min(panel.availableLength - 16, Math.max(0, (panel.baseIconSize + panel.spacing + 8) * panel.rows.count - panel.spacing) + 2 * panel.axisPadding)
                readonly property real offset: alignment === "start" ? panel.edgeMargin : alignment === "end" ? panel.availableLength - length - panel.edgeMargin : (panel.availableLength - length) / 2
                x: panel.vertical ? (panel.atLeft ? panel.edgeMargin : parent.width - width - panel.edgeMargin) : offset
                y: panel.vertical ? offset : (panel.atTop ? panel.edgeMargin : parent.height - height - panel.edgeMargin)
                readonly property real hoverPosition: panel.vertical ? dockHover.point.position.y : dockHover.point.position.x
                // Last pointer position over the Dock. It stays in place while the
                // magnification fades out after the pointer leaves.
                property real pointerPosition: 0
                onHoverPositionChanged: if (dockHover.hovered) pointerPosition = hoverPosition
                readonly property bool magnified: root.desktopAnimationsEnabled && root.preferences.magnification !== false
                    && dockHover.hovered && !dragging && openPopups === 0
                // Only entering and leaving are animated. Over the Dock the icons
                // follow the pointer directly.
                property real magnification: magnified ? 1 : 0
                Behavior on magnification {
                    NumberAnimation { duration: dock.motionDuration; easing.type: Easing.OutCubic }
                }
                readonly property int motionDuration: root.desktopAnimationsEnabled ? (root.preferences.animation_duration ?? 150) : 0
                readonly property real magnificationStrength: root.preferences.magnification === false ? 1
                    : Math.max(1, Math.min(1.8, root.preferences.magnification_strength ?? 1.5))
                readonly property var rowLayout: Motion.layout({
                    count: panel.rows.count, baseSize: panel.baseIconSize, gap: 8, spacing: panel.spacing,
                    start: normalStart - scrollOffset, pointer: pointerPosition - offset,
                    radius: root.preferences.magnification_radius ?? 2, strength: magnificationStrength,
                    amount: magnification, minimum: -offset, maximum: panel.availableLength - offset,
                    anchored: maxScroll === 0
                })

                // Reordering: the dragged icon follows the pointer and the others
                // open its place. The model changes only on drop.
                property string dragKey: ""
                readonly property bool dragging: dragKey !== ""
                property int dragFrom: -1
                property int dragTo: -1
                property var dragRange: null
                property real dragGrab: 0
                // Start of the dragged icon at its normal size, in the coordinates of this item.
                property real dragStart: 0

                function beginDrag(item: var, pointer: real): void {
                    const range = ApplicationModel.dragRange(panel.rows, item.index);
                    if (!range) return;
                    dragRange = range;
                    dragFrom = item.index;
                    dragTo = item.index;
                    // Keep the center in place while the magnification fades out.
                    dragStart = rowLayout.origin + item.axisPosition + (item.axisLength - panel.baseIconSize - 8) / 2;
                    dragGrab = Math.max(0, Math.min(panel.baseIconSize + 8, pointer - dragStart));
                    dragKey = item.appKey;
                    updateDrag(pointer);
                }
                function updateDrag(pointer: real): void {
                    if (!dragging) return;
                    const start = normalStart - scrollOffset;
                    dragStart = Math.max(start + dragRange.first * pitch,
                        Math.min(start + dragRange.last * pitch, pointer - dragGrab));
                    dragTo = Math.round((dragStart - start) / pitch);
                }
                function finishDrag(drop: bool): void {
                    if (!dragging) return;
                    const shown = new Map();
                    for (let i = 0; i < appRepeater.count; i++) {
                        const item = appRepeater.itemAt(i);
                        if (item) shown.set(item.appKey, rowLayout.origin + item.axisPosition);
                    }
                    const moved = drop && dragTo !== dragFrom ? Object.assign({}, panel.rows.get(dragFrom)) : null;
                    const target = moved ? Object.assign({}, panel.rows.get(dragTo)) : null;
                    dragKey = "";
                    dragFrom = -1;
                    dragTo = -1;
                    if (moved) root.reorder(moved, target);
                    panel.filterItems(root.lastItems);
                    // Every icon continues from where it was drawn.
                    for (let i = 0; i < appRepeater.count; i++) {
                        const item = appRepeater.itemAt(i);
                        if (item && shown.has(item.appKey)) item.settleFrom(shown.get(item.appKey) - rowLayout.origin);
                    }
                    hideDelay.restart();
                }

                // Area an icon covers when fully magnified, for the popups next to it.
                function iconArea(index: int): rect {
                    const depth = panel.baseIconSize * (root.desktopAnimationsEnabled ? magnificationStrength : 1);
                    const start = normalStart - scrollOffset + index * pitch;
                    const cross = panel.atLeft || panel.atTop ? panel.padding : panel.normalDepth - panel.padding - depth;
                    return panel.vertical ? Qt.rect(cross, start, depth, panel.baseIconSize + 8)
                        : Qt.rect(start, cross, panel.baseIconSize + 8, depth);
                }

                // One name popup serves every icon, so crossing the Dock does not
                // create a surface for each one.
                property Item namedItem: null
                Timer {
                    id: nameRelease
                    interval: 80
                    onTriggered: dock.namedItem = null
                }
                function hoverItem(item: Item, hovered: bool): void {
                    if (hovered) { nameRelease.stop(); namedItem = item; }
                    else if (namedItem === item) nameRelease.restart();
                }
                readonly property real pitch: panel.baseIconSize + panel.spacing + 8
                readonly property real normalSpan: Math.max(0, panel.rows.count * pitch - panel.spacing)
                readonly property real maxScroll: Math.max(0, normalSpan + 2 * panel.axisPadding - length)
                readonly property real normalStart: maxScroll > 0 ? panel.axisPadding : (length - normalSpan) / 2
                property real scrollOffset: 0
                onMaxScrollChanged: scrollOffset = Math.min(maxScroll, scrollOffset)
                WheelHandler {
                    enabled: dock.maxScroll > 0
                    onWheel: event => {
                        const delta = event.pixelDelta.y || event.pixelDelta.x || event.angleDelta.y / 120 * dock.pitch || event.angleDelta.x / 120 * dock.pitch;
                        dock.scrollOffset = Math.max(0, Math.min(dock.maxScroll, dock.scrollOffset - delta))
                    }
                }
                Connections {
                    target: panel
                    function onCurrentChanged(): void {
                        if (!root.keyboardActive || !dock.maxScroll || panel.current < 0) return
                        const start = panel.current * dock.pitch
                        dock.scrollOffset = Math.max(0, Math.min(dock.maxScroll, Math.max(start + dock.pitch - dock.length + 2 * panel.axisPadding, Math.min(start, dock.scrollOffset))))
                    }
                }
                property int openPopups: 0
                visible: panel.revealed

                width: panel.vertical ? panel.normalDepth : length
                height: panel.vertical ? length : panel.normalDepth
                DockBackground {
                    id: shelf
                    edge: panel.position
                    padding: panel.padding
                    iconSize: panel.baseIconSize
                    presentation: root.presentation
                    theme: root.palette
                    preferences: root.preferences
                    vertical: panel.vertical
                    onContextRequested: dockMenu.popup()
                    visualStart: panel.vertical ? content.y : content.x
                    visualEnd: visualStart + (panel.vertical ? content.height : content.width)
                    axisMinimum: -(panel.vertical ? dock.y : dock.x)
                    axisMaximum: panel.availableLength - (panel.vertical ? dock.y : dock.x)
                }
                TapHandler {
                    acceptedButtons: Qt.RightButton
                    gesturePolicy: TapHandler.WithinBounds
                    onTapped: dockMenu.popup()
                }
                Menu {
                    id: dockMenu
                    palette.window: root.palette.popup ?? Panel.Theme.bg
                    palette.windowText: root.palette.foreground ?? Panel.Theme.fgText
                    popupType: Popup.Window
                            font.family: Panel.Theme.monoFontFamily
                            font.pixelSize: Panel.Theme.monoFontSize
                    onOpened: dock.openPopups++
                    onClosed: { dock.openPopups--; hideDelay.restart() }
                    MenuItem { text: root.label("dock_settings", "ARGVUS Dock Settings"); onTriggered: root.openSettings() }
                    Instantiator {
                        model: ["theme","position","alignment","visibility"]
                        onObjectAdded: (index, object) => dockMenu.insertMenu(index + 1, object)
                        onObjectRemoved: (index, object) => dockMenu.removeMenu(object)
                        delegate: Menu {
                            id: choices
                            required property string modelData
                            title: root.label(({theme:"theme",position:"position",alignment:"dock_alignment",visibility:"dock_visibility"})[modelData], modelData)
                            Instantiator {
                                model: ({theme:Object.keys(root.availableThemes),position:["bottom","top","left","right"],alignment:["start","center","end","fill"],visibility:["always_visible","auto_hide","intelligent_hide","dodge_active","dodge_any","dodge_maximized"]})[choices.modelData]
                                delegate: MenuItem {
                                    required property string modelData
                                    text: choices.modelData === "theme" ? root.availableThemes[modelData].name : root.label(choices.modelData === "alignment" ? "dock_align_" + modelData : modelData, modelData)
                                    onTriggered: root.setOption(choices.modelData, modelData)
                                }
                                onObjectAdded: (index, object) => choices.addItem(object)
                                onObjectRemoved: (index, object) => choices.removeItem(object)
                            }
                        }
                    }
                    MenuItem { text: root.label("lock", "Lock"); checkable: true; checked: root.preferences.lock_items ?? false; onTriggered: root.setOption("lock_items", !root.preferences.lock_items) }
                    MenuItem { text: root.label("reset_defaults", "Reset Defaults"); onTriggered: Quickshell.execDetached(["argvus","config","dock-reset"]) }
                }
                Menu {
                    id: trashMenu
                    property Item target: null
                    palette.window: root.palette.popup ?? Panel.Theme.bg
                    palette.windowText: root.palette.foreground ?? Panel.Theme.fgText
                    popupType: Popup.Window
                    font.family: Panel.Theme.monoFontFamily
                    font.pixelSize: Panel.Theme.monoFontSize
                    onOpened: dock.openPopups++
                    onClosed: { dock.openPopups--; hideDelay.restart() }
                    MenuItem { text: root.label("open", "Open"); onTriggered: root.openTrash() }
                    MenuItem {
                        text: root.label("empty_trash", "Empty the trash")
                        enabled: trash.full
                        // The menu must release its popup grab, and the Dock get the
                        // keyboard, before the prompt opens: either would close it.
                        onTriggered: { trashPrompt.wantsKeyboard = true; promptDelay.start(); }
                    }
                    MenuItem { text: root.label("dock_settings", "ARGVUS Dock Settings"); onTriggered: root.openSettings() }
                }
                Timer { id: promptDelay; interval: 100; onTriggered: trashPrompt.open() }
                DockTrashPrompt {
                    id: trashPrompt
                    property bool wantsKeyboard: false
                    anchorItem: dock
                    iconArea: dock.iconArea(trashMenu.target?.index ?? 0)
                    edge: panel.position
                    maximumWidth: panel.modelData.width
                    question: root.label("empty_trash_question", "Delete the items in the trash permanently ({count})? This cannot be undone.").replace("{count}", trash.count)
                    cancelText: root.label("cancel", "Cancel")
                    acceptText: root.label("empty_trash", "Empty the trash")
                    popupColor: root.palette.popup ?? Panel.Theme.bg
                    foregroundColor: root.palette.foreground ?? Panel.Theme.fgText
                    borderColor: root.palette.border ?? Panel.Theme.borderStrong
                    cornerRadius: root.presentation.radius ?? 0
                    onVisibleChanged: {
                        dock.openPopups += visible ? 1 : -1;
                        if (!visible) { wantsKeyboard = false; hideDelay.restart(); }
                    }
                    onAccepted: trash.empty()
                }
                DockNamePopup {
                    readonly property var target: dock.namedItem
                    anchorItem: dock
                    iconArea: dock.iconArea(target?.index ?? 0)
                    appName: target?.label ?? ""
                    windowCount: target?.windows?.length ?? 0
                    edge: panel.position
                    atLeft: panel.atLeft
                    atTop: panel.atTop
                    screenWidth: panel.modelData.width
                    popupColor: root.palette.popup ?? Panel.Theme.bg
                    foregroundColor: root.palette.foreground ?? Panel.Theme.fgText
                    borderColor: root.palette.border ?? Panel.Theme.borderStrong
                    cornerRadius: root.presentation.elementRadius ?? 4
                    fontFamily: Panel.Theme.monoFontFamily
                    fontSize: Panel.Theme.monoFontSize
                    visible: panel.revealed && target !== null && dock.openPopups === 0 && !dock.dragging
                        && target.appKey !== "docklet:separator" && target.label !== ""
                }
                Item {
                    id: content
                    readonly property real crossLength: Math.max(0, ...dock.rowLayout.sizes)
                    width: panel.vertical ? crossLength : dock.rowLayout.length
                    height: panel.vertical ? dock.rowLayout.length : crossLength
                    x: panel.vertical ? (panel.atLeft ? panel.padding : parent.width - width - panel.padding) : dock.rowLayout.origin
                    y: panel.vertical ? dock.rowLayout.origin : (panel.atTop ? panel.padding : parent.height - height - panel.padding)
                Repeater {
                    id: appRepeater
                    model: panel.rows
                    delegate: Item {
                        id: item
                        function openMenu(): void {
                            if (appKey === "docklet:trash") {
                                trashMenu.target = item;
                                trashMenu.popup(item, panel.vertical ? (panel.atLeft ? item.width : -Math.max(trashMenu.width, trashMenu.implicitWidth)) : 0,
                                    panel.vertical ? item.height - trashMenu.height : panel.atTop ? item.height : -trashMenu.height);
                            }
                            else if (appKey.startsWith("docklet:")) dockMenu.popup();
                            else context.popup();
                        }
                        function launchApp(): void {
                            if (root.launch(desktopId)) playBounce();
                        }
                        function playBounce(): void {
                            if (!bounce.enabled) return;
                            if (panel.activeBounce && panel.activeBounce !== bounce)
                                panel.activeBounce.cancel();
                            panel.activeBounce = bounce;
                            panel.bouncingIcon = icon;
                            bounce.play();
                        }
                        property var pickerWindows: windows
                        property bool pickerMoves: false
                        property bool pickerNewWindowUnavailable: false
                        readonly property var newWindowAction: (entry?.actions ?? []).find(action =>
                            action.id.toLowerCase() === "new-window" && action.command.length > 0)
                        function requestNewWindow(): void {
                            if (!newWindowAction) return;
                            root.keyboardActive = false;
                            root.startApplication(entry, newWindowAction);
                            playBounce();
                        }
                        function selectWindow(window: var, moveHere: bool, toggle: bool): void {
                            if (moveHere) {
                                root.keyboardActive = false;
                                Quickshell.execDetached(["argvus", "windows", "move-here", window.address, panel.modelData.name]);
                                playBounce();
                            } else {
                                root.action(window.minimized ? "restore" : toggle ? "toggle" : "activate", window.address);
                                if (!toggle || window.minimized || !window.active)
                                    playBounce();
                            }
                        }
                        function showWindows(): void {
                            pickerMoves = false;
                            pickerNewWindowUnavailable = false;
                            pickerWindows = windows.length ? windows : knownWindows;
                            selector.open();
                        }
                        readonly property var knownWindows: (root.preferences.group_windows === false && !pinned && !appKey.startsWith("window:")
                            ? root.globalApps.get(appKey)?.slice(0, 1) : root.globalApps.get(appKey))
                            ?? (appKey.startsWith("window:") ? (root.snapshot.global_windows ?? []).filter(w => "window:" + w.address === appKey) : [])
                        readonly property var remoteWindows: knownWindows.filter(window =>
                            window.output !== panel.modelData.name || window.current_workspace !== true)
                        readonly property var contextMenuItems: ApplicationModel.contextMenuItems({
                            launchable: item.launchable,
                            pinned: item.pinned,
                            locked: root.preferences.lock_items === true,
                            windows: item.windows,
                            knownWindows: item.knownWindows,
                            remoteWindows: item.remoteWindows,
                            newWindowAction: item.newWindowAction,
                            desktopActions: item.entry?.actions ?? []
                        })
                        function contextItemText(action: var): string {
                            if (action.id === "desktop_action") return action.action.name;
                            if (action.id === "new_window") return action.action.name;
                            if (action.id === "pin" || action.id === "unpin")
                                return root.label(action.id, action.id === "pin" ? "Pin to Dock" : "Unpin from Dock");
                            if (action.id === "switch_workspace") return root.label("workspace_activation_switch", "Switch to application's workspace");
                            if (action.id === "move_workspace") return root.label("workspace_activation_move", "Move window to current workspace");
                            if (action.id === "settings") return root.label("dock_settings", "ARGVUS Dock Settings");
                            const fallbacks = {
                                open: "Open", move_left: "Move left",
                                move_right: "Move right", show_windows: "Show Windows", minimize: "Minimize",
                                restore: "Restore", maximize: "Maximize", close: "Close Window",
                                focus: "Focus", close_all: "Close all windows"
                            };
                            return root.label(action.id, fallbacks[action.id] ?? action.id);
                        }
                        function triggerContextItem(action: var): void {
                            switch (action.id) {
                            case "settings": root.openSettings(); break;
                            case "open": item.activate(); break;
                            case "pin": root.changePin(item.desktopId, "add"); break;
                            case "unpin": root.changePin(item.desktopId, "remove"); break;
                            case "move_left": root.changePin(item.desktopId, "left"); break;
                            case "move_right": root.changePin(item.desktopId, "right"); break;
                            case "switch_workspace": item.chooseRemote(false); break;
                            case "move_workspace": item.chooseRemote(true); break;
                            case "show_windows": item.showWindows(); break;
                            case "minimize": root.action("minimize", item.windows.find(window => !window.minimized).address); break;
                            case "restore": root.action("restore", item.windows.find(window => window.minimized).address); break;
                            case "maximize": root.action("maximize", item.windows[0].address); break;
                            case "close": root.action("close", item.windows[0].address); break;
                            case "focus": root.action("activate", item.windows[0].address); break;
                            case "close_all":
                                for (const window of item.windows) root.action("close", window.address);
                                break;
                            case "new_window": item.requestNewWindow(); break;
                            case "desktop_action":
                                root.startApplication(item.entry, action.action);
                                if (action.action.id.toLowerCase() === "new-window") item.playBounce();
                                break;
                            }
                        }
                        function chooseRemote(moveHere: bool): void {
                            if (remoteWindows.length === 1) {
                                selectWindow(remoteWindows[0], moveHere, false);
                            } else if (remoteWindows.length > 1) {
                                pickerMoves = moveHere;
                                pickerNewWindowUnavailable = false;
                                pickerWindows = remoteWindows;
                                selector.open();
                            }
                        }
                        function activate(): void {
                            const plan = ApplicationModel.activation(knownWindows, panel.modelData.name,
                                root.preferences.cross_workspace_activation, !!newWindowAction);
                            if (plan.kind === "launch") {
                                if (appKey.startsWith("docklet:") || Array.isArray(root.snapshot.global_windows))
                                    launchApp();
                            } else if (plan.kind === "new") {
                                requestNewWindow();
                            } else if (plan.kind === "unavailable" || plan.windows.length > 1) {
                                pickerMoves = plan.move === true;
                                pickerNewWindowUnavailable = plan.kind === "unavailable";
                                pickerWindows = plan.windows;
                                selector.open();
                            } else {
                                selectWindow(plan.windows[0], plan.move, plan.toggle);
                            }
                        }
                        required property string appKey
                        required property string desktopId
                        required property string label
                        required property string iconName
                        required property string windowJson
                        required property bool pinned
                        required property int index
                        Accessible.name: item.label
                        Accessible.role: Accessible.Button
                        Accessible.onPressAction: item.activate()
                        readonly property var windows: JSON.parse(windowJson)
                        readonly property var entry: {
                            const revision = root.desktopRevision;
                            return revision >= 0 && desktopId ? DesktopEntries.byId(desktopId) : null;
                        }
                        readonly property bool launchable: !!entry
                        readonly property real iconSize: panel.baseIconSize
                        readonly property bool dragged: dock.dragging && dock.dragKey === appKey
                        // Slides aside while another icon is dragged over this place.
                        property real shift: (Motion.dragSlot(index, dock.dragFrom, dock.dragTo) - index) * dock.pitch
                        Behavior on shift {
                            enabled: dock.dragging
                            NumberAnimation { duration: dock.motionDuration; easing.type: Easing.OutCubic }
                        }
                        // Remaining distance to the final place after a drop.
                        property real settle: 0
                        NumberAnimation {
                            id: settleMotion
                            target: item
                            property: "settle"
                            to: 0
                            duration: dock.motionDuration
                            easing.type: Easing.OutCubic
                        }
                        function settleFrom(position: real): void {
                            settleMotion.stop();
                            settle = position - restPosition;
                            settleMotion.start();
                        }
                        readonly property real restPosition: dock.rowLayout.positions[index] ?? index * dock.pitch
                        readonly property real axisLength: panel.vertical ? height : width
                        readonly property real axisPosition: dragged
                            ? dock.dragStart - dock.rowLayout.origin - (axisLength - panel.baseIconSize - 8) / 2
                            : restPosition + shift + settle
                        x: !panel.vertical ? axisPosition : panel.atLeft ? 0 : content.width - width
                        y: panel.vertical ? axisPosition : panel.atTop ? 0 : content.height - height
                        width: icon.width + (panel.vertical ? 0 : 8)
                        height: icon.height + (panel.vertical ? 8 : 0)
                        Image {
                            id: icon
                            opacity: item.dragged ? 0.78 : tap.pressed ? 0.68 : 1
                            x: bounce.x + (parent.width - width) / 2
                            y: bounce.y + (parent.height - height) / 2
                            property DockBounce bounceMotion: DockBounce {
                                id: bounce
                                desktopAnimationsEnabled: root.desktopAnimationsEnabled
                                preferences: root.preferences
                                edge: panel.position
                                onDistanceChanged: {
                                    if (distance === 0 && panel.activeBounce === bounce) {
                                        panel.bouncingIcon = null;
                                        panel.activeBounce = null;
                                    }
                                }
                            }
                            visible: item.appKey !== "docklet:separator" && status !== Image.Error
                            source: item.appKey === "docklet:separator" ? "" : root.iconSource(item.iconName)
                            width: dock.rowLayout.sizes[item.index] ?? item.iconSize
                            height: width
                            fillMode: Image.PreserveAspectFit
                            layer.enabled: GraphicsInfo.api !== GraphicsInfo.Software && root.palette.iconShadow === true && visible
                            layer.effect: MultiEffect {
                                shadowEnabled: true
                                shadowOpacity: 0.16
                                shadowBlur: 0.25
                                shadowVerticalOffset: 1
                            }
                        }
                        Rectangle {
                            anchors.centerIn: parent
                            visible: item.appKey === "docklet:separator"
                            width: panel.vertical ? item.iconSize * 0.65 : 1
                            height: panel.vertical ? 1 : item.iconSize * 0.65
                            color: root.palette.border ?? Panel.Theme.fgText
                        }
                        DockIndicator {
                            parent: shelf.shelf ? dock : item
                            z: shelf.shelf ? 2 : 0
                            readonly property real edgeOffset: root.palette.indicatorOffset ?? 4
                            vertical: panel.vertical
                            active: item.windows.some(window => window.active)
                            minimized: item.windows.every(window => window.minimized)
                            count: item.windows.length
                            style: root.preferences.running_indicators === false ? "none" : (root.preferences.indicator_style ?? root.palette.indicatorStyle ?? "line")
                            thickness: root.palette.indicatorThickness ?? 4
                            tint: root.palette.indicator ?? Panel.Theme.fgText
                            x: shelf.shelf ? (panel.vertical ? (panel.atLeft ? edgeOffset : dock.width - width - edgeOffset) : content.x + item.x + (item.width - width) / 2) : panel.vertical ? (panel.atLeft ? -width - 2 : parent.width + 2) : (parent.width - width) / 2
                            y: shelf.shelf ? (panel.vertical ? content.y + item.y + (item.height - height) / 2 : (panel.atTop ? edgeOffset : dock.height - height - edgeOffset)) : panel.vertical ? (parent.height - height) / 2 : (panel.atTop ? -height - 2 : parent.height + 2)
                        }
                        Rectangle {
                            visible: item.index > 0 && !item.pinned && panel.rows.get(item.index - 1)?.pinned === true
                            // Marks the boundary, so it stays there while the icon moves.
                            x: panel.vertical ? 0 : item.restPosition - item.axisPosition
                            anchors.verticalCenter: parent.verticalCenter
                            width: 1
                            height: item.iconSize / 2
                            color: root.palette.separator ?? root.presentation.border ?? "#55ffffff"
                        }
                        Rectangle {
                            anchors.fill: icon
                            anchors.margins: -2
                            visible: root.keyboardActive && root.keyboardOutput === panel.modelData.name
                                && root.selectedKey === item.appKey
                            color: "transparent"
                            border.color: root.palette.focus ?? root.presentation.accent ?? "white"
                            border.width: 2
                            radius: root.presentation.elementRadius ?? 4
                        }
                        Text {
                            visible: root.preferences.window_count === true && item.windows.length > 1
                            anchors.right: parent.right
                            text: String(item.windows.length)
                            color: Panel.Theme.fgText
                            style: Text.Outline
                            styleColor: Panel.Theme.bg
                        }
                        HoverHandler {
                            id: hover
                            blocking: false
                            onHoveredChanged: {
                                dock.hoverItem(item, hovered);
                                if (hovered && root.preferences.picker_hover && item.windows.length > 1) pickerDelay.restart()
                                else pickerDelay.stop()
                            }
                        }
                        z: dragged ? 200 : hover.hovered ? 100 : 0
                        Timer {
                            id: pickerDelay
                            interval: root.preferences.picker_delay ?? 450
                            onTriggered: if (hover.hovered && !dock.dragging && !dock.openPopups) item.showWindows()
                        }
                        DragHandler {
                            id: reorderDrag
                            target: null
                            enabled: !item.appKey.startsWith("docklet:") && !root.preferences.lock_items
                            xAxis.enabled: !panel.vertical
                            yAxis.enabled: panel.vertical
                            // The scene position does not depend on the moving icon.
                            readonly property real pointer: panel.vertical ? centroid.scenePosition.y - dock.y
                                : centroid.scenePosition.x - dock.x
                            onActiveChanged: if (active) dock.beginDrag(item, pointer)
                            onPointerChanged: if (active) dock.updateDrag(pointer)
                            onGrabChanged: function(transition, point) {
                                if (transition === PointerDevice.UngrabExclusive) dock.finishDrag(true);
                                else if (transition === PointerDevice.CancelGrabExclusive) dock.finishDrag(false);
                            }
                        }
                        Component.onDestruction: if (dragged) dock.finishDrag(false)
                        TapHandler {
                            id: tap
                            parent: icon.visible ? icon : item
                            acceptedButtons: Qt.LeftButton | Qt.RightButton
                            onTapped: function(point, button) {
                                if (button === Qt.RightButton) { item.openMenu(); return; }
                                panel.select(item.index);
                                item.activate();
                            }
                        }
                        Menu { id: context; popupType: Popup.Window
                            font.family: Panel.Theme.monoFontFamily
                            font.pixelSize: Panel.Theme.monoFontSize
                            palette.window: root.palette.popup ?? Panel.Theme.bg
                            palette.windowText: root.palette.foreground ?? Panel.Theme.fgText
                            onOpened: dock.openPopups++
                            onClosed: { dock.openPopups--; hideDelay.restart(); }
                            Instantiator {
                                model: item.contextMenuItems
                                delegate: MenuItem {
                                    required property var modelData
                                    text: item.contextItemText(modelData)
                                    enabled: modelData.id === "move_left" ? root.visiblePins.indexOf(item.desktopId) > 0
                                        : modelData.id === "move_right" ? root.visiblePins.indexOf(item.desktopId) + 1 < root.visiblePins.length : true
                                    onTriggered: item.triggerContextItem(modelData)
                                }
                                onObjectAdded: (index, object) => context.addItem(object)
                                onObjectRemoved: (index, object) => context.removeItem(object)
                            }
                        }
                        Popup { id: selector; popupType: Popup.Window
                            font.family: Panel.Theme.monoFontFamily
                            font.pixelSize: Panel.Theme.monoFontSize
                            padding: 8
                            background: Rectangle { color: root.palette.popup ?? Panel.Theme.bg; radius: root.presentation.radius ?? 0; border.color: root.palette.border ?? Panel.Theme.borderStrong }
                            onOpened: { dock.openPopups++; selectorList.forceActiveFocus(); }
                            onClosed: { dock.openPopups--; hideDelay.restart(); }
                            width: Math.min(300, panel.modelData.width)
                            height: Math.min(320, panel.modelData.height, selectorList.contentHeight + 16)
                            x: panel.vertical ? (panel.atLeft ? item.width : -width) : 0
                            y: panel.vertical ? 0 : (panel.atTop ? item.height : -height)
                            focus: true
                            contentItem: ListView {
                                id: selectorList
                                model: item.pickerWindows
                                header: Label { width: selectorList.width; wrapMode: Text.Wrap; text: item.pickerNewWindowUnavailable ? root.label("new_window_unavailable", "No New Window action. Choose an existing window.") : item.label; color: Panel.Theme.fgText; font.bold: true }
                                Keys.onDeletePressed: if (currentIndex >= 0) root.action("close", item.pickerWindows[currentIndex].address)
                                currentIndex: count > 0 ? 0 : -1
                                Keys.onReturnPressed: if (currentItem) currentItem.clicked()
                                Keys.onEnterPressed: if (currentItem) currentItem.clicked()
                                delegate: ItemDelegate { required property var modelData; width: selectorList.width; text: (modelData.active ? "● " : modelData.minimized ? "− " : "") + (modelData.title || item.label) + " · " + root.label("workspace", "Workspace") + " " + modelData.workspace + " · " + modelData.output
                                    onClicked: { item.selectWindow(modelData, item.pickerMoves, false); selector.close() }
                                }
                            }
                        }
                    }
                }
                }
                function previous(event: var): void {
                    if (event.modifiers & Qt.ControlModifier) root.moveSelectedPin("left");
                    else panel.select(Math.max(0, panel.current - 1));
                }
                function next(event: var): void {
                    if (event.modifiers & Qt.ControlModifier) root.moveSelectedPin("right");
                    else panel.select(Math.min(panel.rows.count - 1, panel.current + 1));
                }
                Keys.onLeftPressed: event => { if (!panel.vertical) previous(event); else event.accepted = false }
                Keys.onRightPressed: event => { if (!panel.vertical) next(event); else event.accepted = false }
                Keys.onUpPressed: event => { if (panel.vertical) previous(event); else event.accepted = false }
                Keys.onDownPressed: event => { if (panel.vertical) next(event); else event.accepted = false }
                Keys.onPressed: function(event) {
                    if (event.key === Qt.Key_Menu || (event.key === Qt.Key_F10 && event.modifiers & Qt.ShiftModifier)) {
                        appRepeater.itemAt(panel.current)?.openMenu();
                        event.accepted = true;
                    } else if (event.key === Qt.Key_Home) { panel.select(0); event.accepted = true; }
                    else if (event.key === Qt.Key_End) { panel.select(panel.rows.count - 1); event.accepted = true; }
                }
                Keys.onTabPressed: if (panel.rows.count > 0) panel.select((panel.current + 1) % panel.rows.count)
                Keys.onBacktabPressed: if (panel.rows.count > 0) panel.select((panel.current - 1 + panel.rows.count) % panel.rows.count)
                Keys.onEscapePressed: { root.keyboardActive = false; panel.select(-1); }
                Keys.onReturnPressed: if (panel.current >= 0 && panel.current < panel.rows.count) {
                    appRepeater.itemAt(panel.current)?.activate();
                }
            }
        }
    }
}
