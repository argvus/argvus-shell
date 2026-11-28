pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Controls
import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import Quickshell.Hyprland
import "ApplicationModel.js" as ApplicationModel

Scope {
    id: root
    required property var presentation
    property var snapshot: ({})
    readonly property bool shown: snapshot.floating === true || snapshot.recovering === true
    required property string configPath
    property var runningOrder: []
    property var pins: []
    property var preferences: ({})
    property int desktopRevision: 0
    property string selectedKey: ""
    property bool keyboardActive: false
    signal requestKeyboard()

    IpcHandler {
        target: "dock"
        function focus(): void {
            if (root.snapshot.floating !== true || !apps.count) return;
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
        onTextChanged: {
            try {
                root.preferences = JSON.parse(text() || "{}") || {};
                root.pins = ApplicationModel.pinIds(root.preferences.pins);
            } catch (error) {
                console.warn("Invalid Dock configuration:", error);
            }
        }
    }

    Process {
        id: savePins
        onExited: function(code) {
            if (code !== 0)
                console.warn("Could not save Dock pins:", code);
            config.reload();
        }
    }

    function changePin(id: string, operation: string): void {
        if (savePins.running) return;
        savePinOrder(ApplicationModel.changePin(pins, id, operation));
    }

    function savePinOrder(next: var): void {
        if (savePins.running) return;
        if (JSON.stringify(next) === JSON.stringify(pins)) return;
        savePins.command = ["argvus", "config", "set", "/dock/pins", JSON.stringify(next)];
        savePins.running = true;
    }

    function label(key: string, fallback: string): string {
        return snapshot.labels?.[key] ?? fallback;
    }

    function moveSelectedPin(direction: string): void {
        const row = selectedIndex >= 0 ? apps.get(selectedIndex) : null;
        if (row?.pinned) changePin(row.desktopId, direction);
    }

    function launch(id: string): void {
        const entry = id ? DesktopEntries.byId(id) : null;
        if (!entry) return;
        keyboardActive = false;
        entry.execute();
    }

    onPinsChanged: rebuild()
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
        if (snapshot.floating !== true || screens.length === 0) return [];
        if (monitorPolicy === "active")
            return [screens.find(screen => screen.name === Hyprland.focusedMonitor?.name) ?? screens[0]];
        return monitorPolicy === "primary" ? [screens[0]] : screens;
    }
    readonly property string keyboardOutput: dockScreens.find(screen =>
        screen.name === Hyprland.focusedMonitor?.name)?.name ?? dockScreens[0]?.name ?? ""

    function desktopEntry(id: string): var {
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

    function rebuild(): void {
        const grouped = ApplicationModel.groups(snapshot.windows ?? [], function(window) {
            return root.desktopEntry(window.initial_class || "") || root.desktopEntry(window.app_id || "");
        });
        const byKey = new Map(grouped.map(app => [app.key, app]));
        const stable = runningOrder.filter(key => byKey.has(key));
        const existing = new Set(stable);
        runningOrder = stable.concat(grouped.map(app => app.key).filter(key => !existing.has(key)));
        const pinned = pins.map(id => {
            const entry = DesktopEntries.byId(id);
            const key = ApplicationModel.desktopKey(id);
            const app = byKey.get(key);
            return { key, desktopId: id, label: entry?.name || id, icon: entry?.icon || id,
                windows: app?.windows || [], pinned: true };
        });
        const pinnedKeys = new Set(pinned.map(app => app.key));
        const running = runningOrder.filter(key => !pinnedKeys.has(key)).map(key => byKey.get(key));
        ApplicationModel.reconcile(apps, pinned.concat(running));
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
    onSnapshotChanged: {
        if (snapshot.floating !== true) keyboardActive = false;
        rebuild();
    }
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
            screen: modelData
            readonly property bool atTop: root.preferences.position === "top"
            anchors { left: true; right: true; top: panel.atTop; bottom: !panel.atTop }
            readonly property bool intelligentHide: root.preferences.visibility === "intelligent_hide"
            readonly property bool overlaps: intelligentHide && (root.snapshot.windows ?? []).some(window => {
                if (window.output !== modelData.name || window.minimized || !window.at || !window.size)
                    return false;
                const left = modelData.x + (modelData.width - dock.width) / 2;
                const depth = Math.ceil(panel.baseIconSize + 20);
                const top = modelData.y + (panel.atTop ? 0 : modelData.height - depth);
                return window.at[0] < left + dock.width && window.at[0] + window.size[0] > left
                    && window.at[1] < top + depth && window.at[1] + window.size[1] > top;
            })
            readonly property bool autoHide: root.preferences.visibility === "auto_hide"
            readonly property bool fullscreen: (root.snapshot.windows ?? []).some(window =>
                window.output === modelData.name && !window.minimized && window.fullscreen === true)
                || Hyprland.focusedMonitor?.name === modelData.name
                && Hyprland.activeToplevel?.wayland?.fullscreen === true
            readonly property bool revealed: !fullscreen && ((!autoHide && !overlaps) || root.keyboardActive || hideDelay.running
                || revealHover.hovered || dockHover.hovered || dock.openPopups > 0)
            onFullscreenChanged: if (fullscreen && root.keyboardOutput === modelData.name) root.keyboardActive = false
            exclusiveZone: autoHide || intelligentHide || fullscreen ? 0 : Math.ceil((root.preferences.icon_size ?? 48) + 20)
            mask: Region {
                item: panel.revealed ? dock : (panel.fullscreen ? null : revealEdge)
                Region { item: panel.revealed ? content : null }
            }
            WlrLayershell.keyboardFocus: !fullscreen && root.keyboardActive && root.keyboardOutput === panel.modelData.name
                ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None
            Connections {
                target: root
                function onRequestKeyboard(): void {
                    if (root.keyboardOutput === panel.modelData.name) dock.forceActiveFocus();
                }
            }
            Timer { id: hideDelay; interval: 250 }
            Item {
                id: revealEdge
                width: dock.width
                height: 2
                anchors.horizontalCenter: parent.horizontalCenter
                anchors.top: panel.atTop ? parent.top : undefined
                anchors.bottom: panel.atTop ? undefined : parent.bottom
                HoverHandler { id: revealHover; onHoveredChanged: if (!hovered) hideDelay.restart() }
            }
            readonly property real baseIconSize: Math.min(root.preferences.icon_size ?? 48,
                Math.max(16, (width - 36) / Math.max(1, apps.count) - 16))
            implicitHeight: (root.preferences.icon_size ?? 48) * 1.8 + 12
            color: "transparent"
            WlrLayershell.namespace: "argvus-dock"
            Item {
                id: dock
                anchors.horizontalCenter: parent.horizontalCenter
                anchors.top: panel.atTop ? parent.top : undefined
                anchors.bottom: panel.atTop ? undefined : parent.bottom
                anchors.topMargin: root.presentation.marginTop ?? 0
                anchors.bottomMargin: root.presentation.marginBottom ?? 0
                property int openPopups: 0
                property bool draggingPin: false
                visible: panel.revealed
                HoverHandler { id: dockHover; onHoveredChanged: if (!hovered) hideDelay.restart() }
                width: Math.min(parent.width - 16, (panel.baseIconSize + 16) * apps.count + 20)
                height: content.implicitHeight + 20
                Rectangle {
                    anchors.fill: parent; z: -1; radius: root.presentation.radius ?? 0
                    color: root.presentation.background ?? "#252830"
                    opacity: root.presentation.opacity ?? 0.85
                    border.color: root.presentation.border ?? "#55ffffff"; border.width: 1
                }
                Row { id: content; anchors.centerIn: parent; spacing: 8
                Repeater {
                    id: appRepeater
                    model: apps
                    delegate: Item {
                        id: item
                        function openMenu(): void { context.popup(); }
                        function showWindows(): void { selector.open(); }
                        required property string appKey
                        required property string desktopId
                        required property string label
                        required property string iconName
                        required property string windowJson
                        required property bool pinned
                        required property int index
                        Accessible.name: item.label
                        Accessible.role: Accessible.Button
                        readonly property var windows: JSON.parse(windowJson)
                        readonly property bool launchable: {
                            const revision = root.desktopRevision;
                            return revision >= 0 && !!desktopId && !!DesktopEntries.byId(desktopId);
                        }
                        property real iconSize: panel.baseIconSize
                        readonly property real scaleFactor: {
                            if (dock.draggingPin || !dockHover.hovered || root.preferences.magnification === false)
                                return 1;
                            const center = panel.width / 2 + (index - (apps.count - 1) / 2) * (iconSize + 16);
                            const proximity = Math.max(0, 1 - Math.abs(center - (dock.x + dockHover.point.position.x)) / (2 * (iconSize + 16)));
                            return 1 + (Math.max(1, Math.min(1.8, root.preferences.magnification_strength ?? 1.5)) - 1) * proximity;
                        }
                        width: icon.width + 8; height: Math.ceil(panel.implicitHeight - 32)
                        Image {
                            id: icon
                            anchors.horizontalCenter: parent.horizontalCenter
                            anchors.top: panel.atTop ? parent.top : undefined
                            anchors.bottom: panel.atTop ? undefined : parent.bottom
                            source: item.iconName.startsWith("/") ? item.iconName : Quickshell.iconPath(item.iconName, "application-x-executable")
                            width: item.iconSize * item.scaleFactor
                            height: width
                            fillMode: Image.PreserveAspectFit
                            Behavior on width { NumberAnimation { duration: 150; easing.type: Easing.OutCubic } }
                            Behavior on height { NumberAnimation { duration: 150; easing.type: Easing.OutCubic } }
                        }
                        Rectangle {
                            visible: (root.preferences.running_indicators ?? true) && item.windows.length > 0
                            width: item.windows.some(window => window.active) ? 12 : 5
                            height: 5
                            radius: 3
                            color: root.presentation.foreground ?? "white"
                            opacity: item.windows.every(window => window.minimized) ? 0.5 : 1
                            anchors.horizontalCenter: parent.horizontalCenter; anchors.bottom: parent.bottom
                        }
                        Rectangle {
                            visible: item.index === root.pins.length && root.pins.length > 0
                            anchors.left: parent.left
                            anchors.verticalCenter: parent.verticalCenter
                            width: 1
                            height: item.iconSize / 2
                            color: root.presentation.border ?? "#55ffffff"
                        }
                        Rectangle {
                            anchors.fill: icon
                            anchors.margins: -2
                            visible: root.keyboardActive && root.keyboardOutput === panel.modelData.name
                                && root.selectedKey === item.appKey
                            color: "transparent"
                            border.color: root.presentation.accent ?? "white"
                            border.width: 2
                            radius: root.presentation.elementRadius ?? 4
                        }
                        HoverHandler { id: hover }
                        DragHandler {
                            id: pinDrag
                            target: null
                            enabled: item.pinned && !savePins.running
                            xAxis.enabled: true
                            yAxis.enabled: false
                            onActiveChanged: if (active) dock.draggingPin = true
                            onGrabChanged: function(transition, point) {
                                if (transition !== PointerDevice.UngrabExclusive &&
                                    transition !== PointerDevice.CancelGrabExclusive) return;
                                dock.draggingPin = false;
                                if (transition !== PointerDevice.UngrabExclusive) return;
                                const drop = item.mapToItem(content, point.position.x, point.position.y).x;
                                let destination = 0;
                                while (destination + 1 < root.pins.length) {
                                    const neighbor = appRepeater.itemAt(destination);
                                    if (!neighbor || drop < neighbor.x + neighbor.width / 2) break;
                                    destination++;
                                }
                                root.savePinOrder(ApplicationModel.movePin(root.pins, item.desktopId, destination));
                            }
                        }
                        ToolTip.visible: hover.hovered
                        ToolTip.text: item.label + (item.windows.length > 1 ? " (" + item.windows.length + ")" : "")
                        TapHandler {
                            acceptedButtons: Qt.LeftButton | Qt.RightButton
                            onTapped: function(point, button) {
                                if (button === Qt.RightButton) { context.popup(); return; }
                                root.select(item.index);
                                const list = item.windows;
                                if (list.length > 1) selector.open();
                                else if (list.length) root.action(list[0].minimized ? "restore" : "toggle", list[0].address);
                                else root.launch(item.desktopId);
                            }
                        }
                        Menu { id: context; popupType: Popup.Window
                            onOpened: dock.openPopups++
                            onClosed: { dock.openPopups--; hideDelay.restart(); }
                            MenuItem { text: root.label("open", "Open"); visible: item.launchable; onTriggered: root.launch(item.desktopId) }
                            MenuItem {
                                text: item.pinned ? root.label("unpin", "Unpin from Dock") : root.label("pin", "Pin to Dock")
                                visible: item.pinned || item.launchable
                                enabled: !savePins.running
                                onTriggered: root.changePin(item.desktopId, item.pinned ? "remove" : "add")
                            }
                            MenuItem { text: root.label("move_left", "Move left"); visible: item.pinned; enabled: item.index > 0 && !savePins.running; onTriggered: root.changePin(item.desktopId, "left") }
                            MenuItem { text: root.label("move_right", "Move right"); visible: item.pinned; enabled: item.index + 1 < root.pins.length && !savePins.running; onTriggered: root.changePin(item.desktopId, "right") }
                            MenuItem { text: root.label("show_windows", "Show Windows"); enabled: item.windows.length > 1; onTriggered: selector.open() }
                            MenuItem { text: root.label("minimize", "Minimize"); enabled: item.windows.length > 0; onTriggered: root.action("minimize", item.windows[0].address) }
                            MenuItem { text: root.label("restore", "Restore"); enabled: item.windows.some(window => window.minimized); onTriggered: root.action("restore", item.windows.find(window => window.minimized).address) }
                            MenuItem { text: root.label("maximize", "Maximize"); enabled: item.windows.length === 1 && !item.windows[0].minimized; onTriggered: root.action("maximize", item.windows[0].address) }
                            MenuItem { text: root.label("close", "Close Window"); enabled: item.windows.length > 0; onTriggered: root.action("close", item.windows[0].address) }
                        }
                        Popup { id: selector; popupType: Popup.Window
                            onOpened: { dock.openPopups++; selectorList.forceActiveFocus(); }
                            onClosed: { dock.openPopups--; hideDelay.restart(); }
                            width: 260; height: Math.min(320, selectorList.contentHeight + 16); x: 0; y: panel.atTop ? item.height : -height
                            focus: true
                            contentItem: ListView {
                                id: selectorList
                                model: item.windows
                                currentIndex: count > 0 ? 0 : -1
                                Keys.onReturnPressed: if (currentItem) currentItem.clicked()
                                Keys.onEnterPressed: if (currentItem) currentItem.clicked()
                                delegate: ItemDelegate { required property var modelData; width: selectorList.width; text: modelData.title || item.label
                                    onClicked: { root.action(modelData.minimized ? "restore" : "activate", modelData.address); selector.close() }
                                }
                            }
                        }
                    }
                }
                }
                Keys.onLeftPressed: function(event) {
                    if (event.modifiers & Qt.ControlModifier) root.moveSelectedPin("left");
                    else root.select(Math.max(0, root.selectedIndex - 1));
                }
                Keys.onRightPressed: function(event) {
                    if (event.modifiers & Qt.ControlModifier) root.moveSelectedPin("right");
                    else root.select(Math.min(apps.count - 1, root.selectedIndex + 1));
                }
                Keys.onPressed: function(event) {
                    if (event.key === Qt.Key_Menu || (event.key === Qt.Key_F10 && event.modifiers & Qt.ShiftModifier)) {
                        appRepeater.itemAt(root.selectedIndex)?.openMenu();
                        event.accepted = true;
                    } else if (event.key === Qt.Key_Home) { root.select(0); event.accepted = true; }
                    else if (event.key === Qt.Key_End) { root.select(apps.count - 1); event.accepted = true; }
                }
                Keys.onTabPressed: if (apps.count > 0) root.select((root.selectedIndex + 1) % apps.count)
                Keys.onBacktabPressed: if (apps.count > 0) root.select((root.selectedIndex - 1 + apps.count) % apps.count)
                Keys.onEscapePressed: { root.keyboardActive = false; root.select(-1); }
                Keys.onReturnPressed: if (root.selectedIndex >= 0 && root.selectedIndex < apps.count) {
                    const app = apps.get(root.selectedIndex);
                    const windows = JSON.parse(app.windowJson);
                    if (!windows.length) root.launch(app.desktopId);
                    if (windows.length > 1) appRepeater.itemAt(root.selectedIndex)?.showWindows();
                    else {
                        root.keyboardActive = false;
                        if (windows.length) root.action(windows[0].minimized ? "restore" : "activate", windows[0].address);
                    }
                }
            }
        }
    }
}
