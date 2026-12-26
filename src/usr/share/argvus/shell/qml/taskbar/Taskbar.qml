pragma ComponentBehavior: Bound
import QtQuick
import Quickshell
import Quickshell.Hyprland
import Quickshell.Io
import Quickshell.Wayland
import Quickshell.Services.Mpris
import Quickshell.Services.Pipewire
import Quickshell.Services.SystemTray
import Quickshell.Services.UPower
import "../shared/components"
import "../morphing"
import "MediaWindow.js" as MediaWindow
import "Workspaces.js" as Workspaces
import "TrayWindow.js" as TrayWindow

Scope {
    id: root
    // Icon size follows the Control Center font size. Spacing is in pixels.
    readonly property int iconSizeOffset: 1
    readonly property int iconSpacing: 8
    // sizeOffset adjusts the glyph or image. The four margins are outside the button.
    readonly property var iconAdjustments: ({
		launcher: { sizeOffset: 0, left: 0, right: 0, top: 0, bottom: 0 },
		workspace: { sizeOffset: 0, left: 0, right: 0, top: 0, bottom: 0 },
		spotify: { sizeOffset: 0, left: 0, right: 0, top: 0, bottom: 0 },
		media: { sizeOffset: 0, left: 0, right: 0, top: 0, bottom: 0 },
		window_title: { sizeOffset: 0, left: 0, right: 0, top: 0, bottom: 0 },
		tray: { sizeOffset: 0, left: 0, right: 0, top: 0, bottom: 0 },
		expander: { sizeOffset: 0, left: 0, right: 0, top: 0, bottom: 0 },
		mode: { sizeOffset: -4, left: 4, right: 4, top: 0, bottom: 0 },
        ai_agents: { sizeOffset: -3, left: 2, right: 2, top: 0, bottom: 0 },
        screen_reader: { sizeOffset: -1, left: 2, right: 2, top: 1, bottom: 0 },
		speech_recognition: { sizeOffset: -3, left: 2, right: 2, top: 1, bottom: 0 },
		password_generator: { sizeOffset: -1, left: 2, right: 2, top: 1, bottom: 0 },
		wellness: { sizeOffset: -2, left: 2, right: 2, top: 0, bottom: 0 },
		projects: { sizeOffset: -3, left: 2, right: 2, top: 0, bottom: 0 },
		notifications: { sizeOffset: -2, left: 2, right: 2, top: 0, bottom: 0 },
		removable_devices: { sizeOffset: -2, left: 1, right: 1, top: 0, bottom: 0 },
		recording: { sizeOffset: 0, left: 2, right: 2, top: 0, bottom: 0 },
		bluetooth: { sizeOffset: 0, left: 2, right: 2, top: 0, bottom: 0 },
		clipboard: { sizeOffset: -3, left: 2, right: 2, top: -2, bottom: 0 },
		audio_input: { sizeOffset: -2, left: 2, right: 2, top: -1, bottom: 0 },
		audio_output: { sizeOffset: 0, left: 2, right: 2, top: 0, bottom: 0 },
		keep_awake: { sizeOffset: -3, left: 2, right: 2, top: -1, bottom: 0 },
		update_status: { sizeOffset: 0, left: 0, right: 0, top: 0, bottom: 0 },
		network: { sizeOffset: -1, left: 2, right: 2, top: 1, bottom: 0 },
		power_profile: { sizeOffset: -1, left: 2, right: 2, top: 0, bottom: 0 },
		keyboard_layout: { sizeOffset: 0, left: 2, right: 2, top: 0, bottom: 0 },
		battery: { sizeOffset: 0, left: 2, right: 2, top: 0, bottom: 0 },
		memory: { sizeOffset: 0, left: 2, right: 2, top: 0, bottom: 0 },
		cpu: { sizeOffset: 0, left: 2, right: 2, top: 0, bottom: 0 },
		cpu_temperature: { sizeOffset: -1, left: 1, right: 1, top: 1, bottom: 0 },
		gpu_temperature: { sizeOffset: 0, left: 2, right: 2, top: 0, bottom: 0 },
		focus: { sizeOffset: 0, left: 0, right: 0, top: 0, bottom: 0 },
		date: { sizeOffset: 0, left: 0, right: 0, top: 0, bottom: 0 },
		clock: { sizeOffset: 0, left: 0, right: 0, top: 0, bottom: 0 },
		power: { sizeOffset: 2, left: 2, right: 2, top: 0, bottom: 0 },
		sidebar: { sizeOffset: 0, left: 2, right: 2, top: 0, bottom: 0 }
    })

    function leadingIcon(text: string): string {
        const code = text.codePointAt(0) ?? 0;
        if (code >= 0xe000 && code <= 0xf8ff)
            return text.slice(0, 1);
        if (code >= 0xf0000 && code <= 0xffffd)
            return text.slice(0, 2);
        if (code >= 0x100000 && code <= 0x10fffd)
            return text.slice(0, 2);
        return "";
    }

    required property var presentation
    function workspaceAppIcon(appId: string): string {
        const direct = DesktopEntries.byId(appId);
        const matching = !direct && appId ? DesktopEntries.applications.values.filter(entry =>
            String(entry.startupClass || "").toLowerCase() === appId.toLowerCase()) : [];
        const entry = direct || (matching.length === 1 ? matching[0] : null);
        return Quickshell.iconPath(entry?.icon || appId, "application-x-executable");
    }

    property bool displayed: true
    // The layer surfaces stay mapped while the shelf fades out, so hiding by
    // the shortcut animates instead of unmapping the taskbar in one frame.
    property bool mapped: true
    property real shelfOpacity: 1
    readonly property int fadeDuration: presentation.animations === false ? 0 : 150
    onDisplayedChanged: {
        if (displayed) {
            stopHideFade();
            if (!mapped) {
                // Map the surfaces transparent and raise the opacity on the
                // next frame, so a remapped surface fades in instead of
                // appearing already complete. Never wait for the delegate's
                // Component.onCompleted: it does not run again for a surface
                // that was only unmapped, which would leave it invisible.
                shelfOpacity = fadeDuration > 0 ? 0 : 1;
                mapped = true;
            }
            if (fadeDuration > 0)
                startShowFade();
            else
                shelfOpacity = 1;
        } else {
            stopShowFade();
            shelfOpacity = 0;
            startHideFade();
        }
    }
    Timer {
        id: showFade
        // One frame, so the remapped surface is visible before it reaches full
        // opacity.
        interval: 16
        onTriggered: root.shelfOpacity = 1
    }
    Timer {
        id: hideFade
        // Wait for the opacity animation to finish before unmapping, otherwise
        // the compositor can show the last partially visible frame.
        interval: root.fadeDuration + (root.fadeDuration > 0 ? 20 : 0)
        onTriggered: root.mapped = false
    }
    // Functions keep the timers reachable from the PanelWindow delegates, where
    // an object id is not a property of the root.
    function startShowFade(): void { showFade.restart() }
    function stopShowFade(): void { showFade.stop() }
    function startHideFade(): void { hideFade.restart() }
    function stopHideFade(): void { hideFade.stop() }
    property var layerOrigins: ({})
    property string activePanelScreen: ""
    signal sidebarCommand(string action, string targetScreen)
    property var minimizedWorkspaces: []
    property bool floatingWindows: false
    property var panelWindows: ({})
    function activeApplication(): var {
        return panelWindows[activePanelScreen]?.activeApplication() ?? {};
    }

    function presentApplication(request: var): string {
        const { kind, action, page, anchor } = request;
        if (!displayed || !["focus", "clock", "taskbar-calendar"].includes(kind) || !["show", "toggle", "hide"].includes(action))
            return "unavailable";
        if (action === "hide") {
            return panelWindows[activePanelScreen]?.hideApplication(kind) ? "accepted" : "unavailable";
        }
        if (anchor && (!Number.isInteger(anchor.x) || !Number.isInteger(anchor.y)))
            return "unavailable";
        const screen = anchor
            ? Quickshell.screens.find(screen => anchor.x >= screen.x && anchor.x < screen.x + screen.width
                && anchor.y >= screen.y && anchor.y < screen.y + screen.height)?.name
            : Hyprland.focusedMonitor?.name ?? Quickshell.screens[0]?.name;
        if (!screen || !panelWindows[screen])
            return "unavailable";
        return panelWindows[screen].presentApplication(kind, action, page ?? "", anchor)
            ? "accepted" : "unavailable";
    }

    function closeCompetingPopups(selected = ""): void {
        if (selected !== "focus")
            invoke(["gapplication", "action", "sh.argvus.Focus", "close"], 0, 0);
        if (selected !== "clock")
            invoke(["gapplication", "action", "sh.argvus.Clock", "close"], 0, 0);
        if (selected !== "taskbar-calendar")
            invoke(["env", "ARGVUS_TASKBAR_GTK=1", "argvus", "taskbar-calendar", "hide"], 0, 0);
    }

    function toggleSidebar(): void {
        if (activePanelScreen !== "")
            closeSidebar();
        else
            openSidebar();
    }

    function openSidebar(): void {
        if (!controlPanelEnabled)
            return;
        closeCompetingPopups();
        const target = Hyprland.focusedMonitor?.name ?? Quickshell.screens[0]?.name ?? "";
        if (target !== "")
            sidebarCommand("open", target);
    }

    function closeSidebar(): void {
        sidebarCommand("close", "");
    }

    function reloadSidebarTheme(): void {
        sidebarCommand("reload-theme", "");
    }

    function reloadSidebarCards(): void {
        sidebarCommand("reload-cards", "");
    }

    // The indicators get their text from commands; they run again at once
    // instead of waiting for their interval or for the next login.
    function reloadLocale(): void {
        tooltipLabels.reload();
        for (const indicator of Object.values(indicators))
            indicator?.reloadLocale();
    }

    function reloadSidebarLocale(): void {
        sidebarCommand("reload-locale", "");
    }
    readonly property var battery: UPower.displayDevice
    readonly property int batteryPercent: Math.round((battery?.percentage ?? 0) * 100)
    property bool controlPanelEnabled: true
    onControlPanelEnabledChanged: if (!controlPanelEnabled) closeSidebar()
    readonly property string dateFormat: presentation.dateFormat ?? "weekday_day_month"
    readonly property var icons: presentation.icons ?? {}
    readonly property var media: Mpris.players.values.find(player => {
        const service = player.dbusName.replace(/^org\.mpris\.MediaPlayer2\./i, "").toLowerCase();
        const app = (player.desktopEntry ?? "").toLowerCase();
        // These native players and verified Spotify web sessions use the Spotify button.
        if (/^(spotify|audacious|rhythmbox|strawberry|lollypop)(\.|$)/.test(service))
            return false;
        const browser = /chrome|chromium|firefox|brave|msedge|microsoft-edge|vivaldi|opera|plasma.browser.integration|kdeconnect|playerctld/;
        if (browser.test(service) || browser.test(app))
            return false;
        const url = String(player.metadata?.["xesam:url"] ?? "");
        if (/^https?:\/\/(?:[^/]+\.)?(?:youtube\.com|youtu\.be|youtube-nocookie\.com)(?:[/:?#]|$)/i.test(url))
            return false;
        const categories = (app ? DesktopEntries.byId(player.desktopEntry)?.categories : null) ?? [];
        return !categories.includes("WebBrowser") && !categories.includes("Video")
            && (categories.includes("Audio") || categories.includes("Music"));
    })
    readonly property var input: Pipewire.defaultAudioSource
    readonly property var output: Pipewire.defaultAudioSink

    MorphingTooltipLabels {
        id: tooltipLabels
    }

    TaskbarTooltipQueries { id: tooltipQueries }

    PwObjectTracker { objects: [root.input, root.output].filter(node => node != null) }

    FileView {
        id: assistiveManifest
        path: (Quickshell.env("ARGVUS_SYSTEM_CONFIG") || "/usr/share/argvus") + "/assistive-tools/keybindings.json"
        printErrors: false
        watchChanges: true
        onFileChanged: reload()
    }

    Timer {
        interval: 3000
        repeat: true
        running: !assistiveManifest.loaded
        onTriggered: assistiveManifest.reload()
    }

    readonly property var utilitySpecs: [
        { id: "spotify", command: [script("spotify-mpris")], interval: 5, json: true,
          left: [script("spotify-playpause")], right: [script("spotify-focus")] },
        { id: "mode", command: ["argvus", "window-mode-menu", "--status"], interval: 2, json: true, optIn: true, left: ["argvus", "window-mode-menu"] },
        { id: "ai_agents", command: ["sh", "-c",
            // The packaged status already discovers agents and returns empty JSON when none are available.
            "agent=$(command -v argvus-ai) || exit 1; "
            + "if [ \"$agent\" != /usr/bin/argvus-ai ]; then argvus-ai status --check || exit 1; fi; "
            + "exec argvus-ai status"], interval: 5, json: true,
          toggleCommand: ["env", "ARGVUS_AI_MANAGED_MENU=1", "argvus-ai", "menu"] },
        { id: "screen_reader", command: ["argvus", "screen-reader", "status", "--taskbar"], interval: 2, json: true,
          assistive: true, left: ["argvus", "screen-reader", "toggle"] },
        { id: "speech_recognition", command: ["argvus", "dictation", "status", "--taskbar"], interval: 2, json: true,
          assistive: true, left: ["argvus", "dictation", "toggle"] },
        { id: "password_generator", label: "󰌆", left: ["argvus", "password-generator"] },
        // Off by default. Without the optional package the check runs once a minute.
        { id: "wellness", command: ["sh", "-c",
            "command -v argvus-wellness >/dev/null || exec sleep 60; exec argvus wellness status --taskbar --follow"],
          stream: true, json: true, optIn: true,
          left: ["argvus", "wellness"], right: ["argvus", "wellness", "pause", "--toggle"] },
        { id: "notifications", command: ["argvus", "notifications", "taskbar", "--follow"],
          stream: true, json: true, fallbackCommand: [script("notifications")],
          left: ["argvus", "notifications", "dnd", "toggle"] },
        { id: "removable_devices", command: ["argvus", "--removable-devices", "watch"], json: true, stream: true, left: ["/usr/share/argvus/removable-devices/sh/removable-devices-menu.sh", "--root", "{x}", "{y}"] },
        { id: "recording", command: ["argvus", "hypr-screenshot", "status", "--taskbar", "--follow"],
          stream: true, json: true, recordingFallbackCommand: ["/usr/share/argvus/hyprland/sh/hypr-screenshot.sh", "--video-full-status"],
          left: ["/usr/share/argvus/hyprland/sh/hypr-screenshot.sh", "--video-full"], right: ["/usr/share/argvus/hyprland/sh/hypr-screenshot.sh", "--video-full-stop"] },
        { id: "bluetooth", command: ["sh", "-c", "argvus bluetooth available && exec argvus bluetooth taskbar"], interval: 30, json: true, left: ["argvus", "bluetooth", "toggle"], right: ["argvus", "bluetooth", "manager"] },
        { id: "clipboard", label: "󰅌", command: ["argvus", "i18n", "get", "clipboard", "title"], tooltipOnly: true, toggleCommand: ["argvus", "clipboard"] },
        { id: "audio_input",
          left: ["argvus", "--control-center", "audio", "input"], right: ["wpctl", "set-mute", "@DEFAULT_AUDIO_SOURCE@", "toggle"],
          up: ["wpctl", "set-volume", "@DEFAULT_AUDIO_SOURCE@", "1%+", "-l", "1.0"],
          down: ["wpctl", "set-volume", "@DEFAULT_AUDIO_SOURCE@", "1%-"] },
        { id: "audio_output",
          left: ["argvus", "--control-center", "audio", "output"], right: ["argvus", "config", "audio", "mute", "toggle"],
          up: ["argvus", "config", "audio", "volume", "+2"], down: ["argvus", "config", "audio", "volume", "-2"] },
        { id: "keep_awake", command: [script("keep-awake")], interval: 2, json: true, left: ["/usr/share/argvus/power/sh/keep-awake.sh", "toggle"] }
    ]
    readonly property var rightSpecs: [
        { id: "update_status", command: [script("update-status"), "--cached-first"], prefix: "󰚰 ", interval: 3600, retryInterval: 30, json: true, left: ["argvus", "control-center", "packages", "updates"] },
        { id: "network", command: ["argvus", "networkctl", "taskbar", "--follow"], json: true, stream: true, left: ["argvus", "networkctl", "manager"], right: ["argvus", "networkctl", "toggle"] },
        { id: "keyboard_layout", label: "󰌌", left: ["argvus", "taskbar-actions", "--layout-keyboard"], right: ["argvus", "taskbar-actions", "--layout-keyboard-settings"] },
        { id: "battery" },
        { id: "power_profile" },
        { id: "cpu", label: "", left: ["argvus", "taskbar-actions", "--cpu"] },
        { id: "memory", label: "", left: ["argvus", "taskbar-actions", "--mem"] },
        { id: "cpu_temperature", command: ["sh", "-c", "argvus widget-telemetry block cpu-temp --available && exec argvus widget-telemetry block cpu-temp"], prefix: "", suffix: "°C", interval: 10, left: ["argvus", "taskbar-actions", "--cpu-temp"] },
        { id: "gpu_temperature", command: ["sh", "-c", "argvus widget-telemetry block gpu --available && exec argvus widget-telemetry block gpu --temp"], prefix: "󰢮 ", interval: 15, left: ["argvus", "taskbar-actions", "--gpu-temp"] },
        { id: "focus", command: ["argvus", "focus", "status", "--taskbar", "--follow"], stream: true, json: true, left: ["argvus", "focus", "--toggle", "--x", "{x}", "--y", "{y}"] },
        { id: "date", command: [script("date"), dateFormat], prefix: "󰸗 ", interval: 30, left: ["argvus", "taskbar-calendar", "toggle", "--x", "{x}", "--y", "{y}"] }
    ]

    TaskbarMetrics {
        id: metrics
        cpuEnabled: root.icons.cpu_enabled !== false
        memoryEnabled: root.icons.memory_enabled !== false
        keyboardEnabled: root.icons.keyboard_layout_enabled !== false
    }

    Timer {
        id: geometryRefresh
        interval: 200
        onTriggered: layers.running = true
    }

    Process {
        id: layers
        command: ["hyprctl", "-j", "layers"]
        stdout: StdioCollector {
            onStreamFinished: {
                try {
                    const origins = {};
                    for (const [output, layers] of Object.entries(JSON.parse(text))) {
                        const bar = [].concat(...Object.values(layers.levels)).find(layer =>
                            layer.namespace === "argvus-taskbar");
                        if (bar)
                            origins[output] = { x: bar.x, y: bar.y };
                    }
                    root.layerOrigins = origins;
                } catch (error) {
                    console.warn("Cannot read ARGVUS bar geometry:", error);
                }
            }
        }
    }

    onPresentationChanged: geometryRefresh.restart()

    Connections {
        target: Hyprland
        function onRawEvent(event: HyprlandEvent): void {
            if (["monitoradded", "monitorremoved", "configreloaded"].includes(event.name))
                geometryRefresh.restart();
        }
    }

    function indicatorColor(name: string, status: string): color {
        if (status === "error" || status === "bluetooth-off")
            return presentation.danger ?? "#e06c75";
        if (name === "battery" && batteryPercent <= 30)
            return batteryPercent <= 15 ? (presentation.danger ?? "#e06c75") : (presentation.warning ?? "#e5c07b");
        if (status === "paused")
            return presentation.paused ?? "#e5a0a4";
        if (status === "focus" || status === "reminder")
            return presentation.accent ?? "#a8c7ff";
        if (status === "stopped" || status === "short-break" || status === "long-break")
            return presentation.secondaryForeground ?? "#b5bbc6";
        return presentation.foreground ?? "white";
    }

    function batteryLabel(): string {
        if (!battery?.isLaptopBattery || !battery.isPresent)
            return "";
        const icons = ["󰂎", "󰁺", "󰁻", "󰁼", "󰁽", "󰁾", "󰁿", "󰂀", "󰂁", "󰂂", "󰁹"];
        const icon = battery.state === UPowerDeviceState.Charging ? "󰂄"
            : battery.state === UPowerDeviceState.FullyCharged ? "󰁹"
            : !UPower.onBattery ? "󰚥" : icons[Math.max(0, Math.min(10, Math.floor(batteryPercent / 10)))];
        return icon + " " + batteryPercent + "%";
    }

    function batteryTooltip(): string {
        if (!battery?.isLaptopBattery || !battery.isPresent)
            return "";
        const seconds = UPower.onBattery ? battery.timeToEmpty : battery.timeToFull;
        const time = seconds > 0 ? Math.floor(seconds / 3600) + "h " + Math.floor((seconds % 3600) / 60) + "m • " : "";
        return time + battery.changeRate.toFixed(1) + " W";
    }

    function cyclePowerProfile(): void {
        const profiles = [PowerProfile.PowerSaver, PowerProfile.Balanced];
        if (PowerProfiles.hasPerformanceProfile)
            profiles.push(PowerProfile.Performance);
        PowerProfiles.profile = profiles[(profiles.indexOf(PowerProfiles.profile) + 1) % profiles.length];
    }

    function indicatorLabel(indicator: TaskbarIndicator): string {
        switch (indicator.spec.id) {
        case "audio_input":
            return input?.audio ? (input.audio.muted ? "󰍭" : "󰍬") : "";
        case "audio_output":
            if (!output?.audio)
                return "";
            if (output.audio.muted)
                return "";
            const volume = output.audio.volume;
            return volume < 0.33 ? "" : volume < 0.66 ? "" : "";
        case "battery":
            return batteryLabel();
        case "power_profile":
            return PowerProfiles.profile === PowerProfile.Performance ? "󰓅"
                : PowerProfiles.profile === PowerProfile.PowerSaver ? "󰾆" : "󰾅";
        default:
            return [indicator.label, metric(indicator.spec.id)].filter(value => value).join(" ");
        }
    }

    function audioTooltip(node, inputDevice: bool): string {
        if (!node?.audio)
            return "";
        const labels = tooltipLabels.values ?? {};
        const device = (node.description || node.name || "—").replace(/[\r\n]/g, " ");
        const role = inputDevice ? labels.input : labels.output;
        return [
            labels.audio ? labels.audio + " »" : "",
            role ? role + ": " + device : device,
            (labels.volume ? labels.volume + ": " : "") + Math.round(node.audio.volume * 100) + "%",
            labels.muted && labels.yes && labels.no
                ? labels.muted + ": " + (node.audio.muted ? labels.yes : labels.no) : ""
        ].filter(Boolean).join("\n");
    }

    function indicatorTooltip(indicator: TaskbarIndicator): string {
        const labels = tooltipLabels.values ?? {};
        const id = indicator.spec.id;
        const value = indicator.label.slice(leadingIcon(indicator.label).length).trim();
        switch (id) {
        case "date":
            return tooltipQueries.date ? [indicator.label, tooltipQueries.date].filter(Boolean).join("\n") : "";
        case "audio_input": return audioTooltip(input, true);
        case "audio_output": return audioTooltip(output, false);
        case "battery": return [labels.battery, batteryTooltip()].filter(Boolean).join("\n");
        case "power_profile": {
            const profile = PowerProfiles.profile;
            const key = profile === PowerProfile.Performance ? "performance"
                : profile === PowerProfile.PowerSaver ? "power_saver" : "balanced";
            return [labels.power_profile, labels[key] || PowerProfile.toString(profile)].filter(Boolean).join("\n");
        }
        case "memory": return [labels.memory, metrics.memoryDetails].filter(Boolean).join("\n");
        case "cpu":
        case "keyboard_layout": return [labels[id], metric(id)].filter(Boolean).join("\n");
        case "cpu_temperature":
        case "gpu_temperature": return [labels[id], value].filter(Boolean).join("\n");
        default: return indicator.tooltip || labels[id] || value;
        }
    }

    function metric(id: string): string {
        switch (id) {
        case "cpu": return metrics.cpu;
        case "memory": return metrics.memory;
        case "keyboard_layout": return metrics.keyboard;
        default: return "";
        }
    }

    function script(name: string): string {
        return (Quickshell.env("ARGVUS_SYSTEM_CONFIG") || "/usr/share/argvus")
            + "/shell/sh/taskbar/taskbar-" + name + ".sh";
    }

    function invoke(command: var, x: real, y: real): void {
        if (command)
            Quickshell.execDetached(command.map(arg => arg === "{x}" ? String(Math.round(x))
                : arg === "{y}" ? String(Math.round(y)) : arg));
    }

    // Activates the window that hosts the player (switching to its workspace).
    // Returns false when no window belongs to the player.
    function focusPlayerWindow(service: string, desktopEntry: string, trackTitle: string): bool {
        const window = MediaWindow.findWindow(Hyprland.toplevels.values, service, desktopEntry, trackTitle);
        const address = String(window?.lastIpcObject?.address || window?.address || "");
        if (!address)
            return false;
        Quickshell.execDetached(["argvus", "windows", "activate",
            address.startsWith("0x") ? address : "0x" + address]);
        return true;
    }

    property var indicators: ({})

    function refreshUpdates(): void {
        indicators.update_status?.refresh();
    }

    FileView {
        id: projects
        path: Quickshell.env("XDG_RUNTIME_DIR") + "/argvus/project-workspaces.json"
        printErrors: false
        watchChanges: true
        onFileChanged: reload()
    }

    readonly property var projectNames: {
        try {
            const metadata = JSON.parse(projects.text());
            return metadata && typeof metadata === "object" && !Array.isArray(metadata) ? metadata : {};
        } catch (_) {
            return {};
        }
    }

    readonly property var openProjects: Workspaces.projectEntries(
        Hyprland.workspaces.values, minimizedWorkspaces, projectNames)

    Instantiator {
        model: root.utilitySpecs.concat(root.rightSpecs)
        onObjectAdded: (_, object) => {
            const item = object as TaskbarIndicator;
            root.indicators = Object.assign({}, root.indicators, { [item.spec.id]: item });
        }
        onObjectRemoved: (_, object) => {
            const entries = Object.assign({}, root.indicators);
            for (const name of Object.keys(entries)) {
                if (entries[name] === object) {
                    delete entries[name];
                    root.indicators = entries;
                    break;
                }
            }
        }
        delegate: TaskbarIndicator {
            required property var modelData

            spec: modelData
            enabled: (spec.optIn ? root.icons[spec.id + "_enabled"] === true : root.icons[spec.id + "_enabled"] !== false)
                && (spec.id !== "spotify" || root.icons.audio_player_enabled !== false)
                && (!spec.assistive || assistiveManifest.loaded)
        }
    }

    SystemClock {
        id: clock
        precision: root.presentation.timeSeconds ? SystemClock.Seconds : SystemClock.Minutes
    }

    Variants {
        model: root.mapped ? Quickshell.screens : []
        delegate: PanelWindow {
            id: bar
            required property ShellScreen modelData
            property bool revealed: false
            readonly property bool expanded: root.presentation.utilityExpanded === true || revealed

            property string registeredScreen: ""
            Component.onCompleted: {
                registeredScreen = modelData.name
                root.panelWindows[registeredScreen] = bar
            }
            Component.onDestruction: {
                if (root.panelWindows[registeredScreen] === bar) {
                    delete root.panelWindows[registeredScreen]
                    if (root.activePanelScreen === registeredScreen)
                        root.activePanelScreen = ""
                }
            }

            property var gtkFallback: null
            readonly property bool projectsOpen: morph.panelOpen && morph.panelKind === "projects"

            function presentProjects(button: TaskbarButton, x: real, y: real): void {
                const point = bar.absolutePosition(x, y);
                if (projectsOpen) {
                    morph.closePanel();
                    return;
                }
                root.closeCompetingPopups();
                morph.projectEntries = root.openProjects;
                morph.showContent(button, "projects", Qt.resolvedUrl("ProjectsPanel.qml"), "", false, true);
            }

            function activeApplication(): var {
                return morph.panelOpen
                    ? { kind: morph.panelKind, screen: registeredScreen, ready: morph.ready, page: morph.currentPage }
                    : {};
            }

            function hideApplication(kind: string): bool {
                if (!morph.panelOpen || morph.panelKind !== kind)
                    return false;
                morph.closePanel();
                return true;
            }

            function presentApplication(kind: string, action: string, page: string, position: var, takeFocus = true): bool {
                const anchor = kind === "focus" ? focusButton : kind === "clock" ? clockButton : dateButton;
                if (!anchor.visible || anchor.width <= 0)
                    return false;
                if (kind === "taskbar-calendar" && action === "toggle"
                    && Date.now() - morph.lastCalendarDismissal < 400)
                    return true;
                if (morph.panelOpen && morph.panelKind === kind) {
                    if (kind === "clock" && !takeFocus)
                        return true;
                    if (kind === "clock" && !morph.takePanelFocus) {
                        morph.activatePanelKeyboard();
                        morph.requestPage(page);
                        return true;
                    }
                    if (action === "toggle")
                        morph.closePanel();
                    else {
                        morph.requestPage(page);
                        morph.focusPanel();
                    }
                    return true;
                }
                gtkFallback = ["env", "ARGVUS_TASKBAR_GTK=1", "argvus", kind];
                if (kind === "clock" && page)
                    gtkFallback.push("--page", page);
                if (kind === "taskbar-calendar")
                    gtkFallback.push("show");
                if (position) {
                    gtkFallback.push("--x", String(position.x), "--y", String(position.y));
                    if (Number.isInteger(position.bar_bottom))
                        gtkFallback.push("--bar-bottom", String(position.bar_bottom));
                    if (Number.isInteger(position.bar_right))
                        gtkFallback.push("--bar-right", String(position.bar_right));
                }
                root.closeCompetingPopups(kind);
                const source = kind === "focus" ? "../morphing/FocusMorphingPanel.qml"
                    : kind === "clock" ? "../morphing/ClockMorphingPanel.qml"
                    : "../morphing/CalendarMorphingPanel.qml";
                morph.showContent(anchor, kind, Qt.resolvedUrl(source), page, false, takeFocus);
                return true;
            }

            function fallback(): void {
                if (gtkFallback) {
                    root.invoke(gtkFallback, 0, 0);
                    gtkFallback = null;
                }
            }

            Timer {
                id: revealDelay
                interval: 80
                onTriggered: bar.revealed = true
            }
            readonly property var monitor: Hyprland.monitorFor(modelData)

            screen: modelData
            anchors {
                left: true
                right: true
                top: root.presentation.position !== "bottom"
                bottom: root.presentation.position === "bottom"
            }
            WlrLayershell.namespace: "argvus-taskbar-visual"
            exclusionMode: ExclusionMode.Ignore
            WlrLayershell.keyboardFocus: !root.displayed || !morph.panelOpen || morph.externalKeyboard ? WlrKeyboardFocus.None
                : morph.activatingKeyboard ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.OnDemand
            mask: Region {
                item: root.displayed ? barContent : null
                Region { item: root.displayed ? morph.panelInput : null; intersection: Intersection.Combine }
            }

            PanelWindow {
                screen: bar.modelData
                anchors {
                    left: true
                    right: true
                    top: !bar.bottomBar
                    bottom: bar.bottomBar
                }
                WlrLayershell.namespace: "argvus-taskbar"
                WlrLayershell.margins {
                    top: root.presentation.marginTop ?? 0
                    right: root.presentation.marginRight ?? 0
                    bottom: root.presentation.marginBottom ?? 0
                    left: root.presentation.marginLeft ?? 0
                }
                implicitHeight: bar.barHeight
                color: "transparent"
                mask: Region {}
                onWindowConnected: geometryRefresh.restart()
            }
            WlrLayershell.margins {
                top: root.presentation.marginTop ?? 0
                right: root.presentation.marginRight ?? 0
                bottom: root.presentation.marginBottom ?? 0
                left: root.presentation.marginLeft ?? 0
            }
            readonly property color backgroundColor: root.presentation.background ?? "#252830"
            readonly property color highlight: root.presentation.accent ?? "#a8c7ff"
            readonly property color groupBorder: paletteColor(root.presentation.groupBorder,
                Qt.rgba(highlight.r, highlight.g, highlight.b, 0.25))
            readonly property bool bottomBar: root.presentation.position === "bottom"
            readonly property int barHeight: root.presentation.height ?? 24
            readonly property int frameHeight: Math.max(0, barHeight - 6)
            readonly property int iconBudget: Math.min(frameHeight, Math.max(1, (root.presentation.fontSize ?? 13) + root.iconSizeOffset)) + root.iconSpacing
            readonly property int frameWidth: root.presentation.borderWidth ?? 1

            function paletteColor(rgba: var, fallback: color): color {
                return rgba ? Qt.rgba(rgba[0], rgba[1], rgba[2], rgba[3]) : fallback;
            }
            color: "transparent"
            implicitHeight: barHeight + morph.capacity

            Item {
                id: barContent
                width: parent.width
                height: bar.barHeight
                y: bar.bottomBar ? morph.capacity : 0
                z: 1
                opacity: root.shelfOpacity
                Behavior on opacity {
                    enabled: root.fadeDuration > 0
                    NumberAnimation { duration: root.fadeDuration; easing.type: Easing.OutCubic }
                }
            }

            MorphingTooltipHost {
                id: morph
                anchors.fill: parent
                // The shelf background and the morphing tooltips share the
                // taskbar fade.
                opacity: barContent.opacity
                barHeight: bar.barHeight
                screenHeight: (bar.modelData?.height ?? 0) - (bar.bottomBar ? (root.presentation.marginBottom ?? 0) : (root.presentation.marginTop ?? 0))
                oppositeGap: bar.bottomBar ? (root.presentation.windowGapTop ?? 0) : (root.presentation.windowGapBottom ?? 0)
                bottomBar: bar.bottomBar
                windowActive: bar.contentItem.Window.active
                theme: root.presentation
                backgroundColor: bar.backgroundColor
                calendarHoverEnabled: true
                onFocusHovered: button => {
                    const position = bar.absolutePosition(button.width / 2, button.height / 2);
                    if (!bar.presentApplication("focus", "show", "", position, false))
                        root.invoke(["argvus", "focus", "--toggle", "--x", String(position?.x ?? 0), "--y", String(position?.y ?? 0)], 0, 0);
                }
                onClockHovered: button => {
                    bar.presentApplication("clock", "show", "", bar.absolutePosition(button.width / 2, button.height / 2), false);
                }
                onCalendarHovered: button => {
                    const position = bar.absolutePosition(button.width / 2, button.height / 2);
                    bar.presentApplication("taskbar-calendar", "show", "", position, false);
                }
                onProjectsHovered: button => bar.presentProjects(button, button.width / 2, button.height / 2)
                onProjectSelected: name => {
                    const entry = root.openProjects.find(project => project.name === name);
                    if (entry?.live)
                        entry.live.activate();
                    else if (entry) {
                        const command = Workspaces.activationCommand(entry.name, entry.output);
                        if (command.length)
                            root.invoke(command, 0, 0);
                    }
                    morph.closePanel();
                }
                onLoadFailed: kind => {
                    if (kind !== "sidebar" && (kind !== "clock" || takePanelFocus))
                        bar.fallback();
                }
                onBackendFailed: (kind, wasReady) => {
                    if (!wasReady && (kind !== "clock" || takePanelFocus))
                        bar.fallback();
                }
                onPanelOpenChanged: {
                    if (panelOpen) {
                        root.activePanelScreen = bar.registeredScreen;
                        root.sidebarCommand("close-others", bar.registeredScreen);
                    } else if (root.activePanelScreen === bar.registeredScreen) {
                        root.activePanelScreen = "";
                    }
                }
            }

            Connections {
                target: root
                function onDisplayedChanged(): void {
                }

                function onSidebarCommand(action: string, targetScreen: string): void {
                    if (action === "open" && bar.registeredScreen === targetScreen)
                        morph.openPanel(sidebarButton, true);
                    else if (action === "close")
                        morph.closePanel();
                    else if (action === "close-others" && bar.registeredScreen !== targetScreen)
                        morph.closePanel();
                    else if (action === "reload-theme")
                        morph.reloadTheme();
                    else if (action === "reload-cards")
                        morph.reloadCards();
                    else if (action === "reload-locale")
                        morph.reloadLocale();
                }
            }

            onWindowConnected: geometryRefresh.restart()

            function absolutePosition(x: real, y: real): var {
                const origin = root.layerOrigins[modelData.name];
                return origin ? { x: Math.round(x + origin.x), y: Math.round(y - barContent.y + origin.y) }
                    : { x: Math.round(x + modelData.x), y: Math.round(y + modelData.y) };
            }

            function invoke(command: var, x: real, y: real): void {
                const origin = root.layerOrigins[modelData.name];
                if (command?.includes("{x}") && !origin)
                    return;
                root.invoke(command, x + (origin?.x ?? 0), y - barContent.y + (origin?.y ?? 0));
            }

            Row {
                parent: barContent
                id: leftItems
                // Leave room for the focused window even while media is playing.
                readonly property int titleReserve: Math.max(0, Math.min(160,
                    Math.floor((bar.width - rightItems.width - widthWithoutMedia) / 3)))
                readonly property int mediaWidth: Math.max(0, Math.min(297,
                    Math.floor((bar.width - rightItems.width - widthWithoutMedia - titleReserve - 24)
                        / Math.max(1, Number(spotifyButton.mediaText !== "") + Number(mediaButton.mediaText !== ""))) - 27 - bar.iconBudget))
                readonly property int widthWithoutMedia: (launcherButton.visible ? launcherButton.width : 0)
                    + workspaceRow.width + 9
                x: bar.frameWidth
                height: parent.height
                StyledButton {
                    id: launcherButton
                    styleKey: "launcher"
                    leftPadding: 6
                    rightPadding: 2
                    label: ""
                    iconPath: root.presentation.launcherIcon ?? "/usr/share/argvus/svg/menu-default-dark.svg"
                    height: leftItems.height
                    visible: root.icons.launcher_enabled !== false
                    onClicked: (_, _, button) => {
                        if (button === Qt.LeftButton)
                            root.invoke(["argvus", "launcher"], 0, 0);
                    }
                }
                Row {
                    id: workspaceRow
                    height: leftItems.height
                    leftPadding: 4
                    rightPadding: 4

                    Repeater {
                        model: Workspaces.entries(Hyprland.workspaces.values, root.minimizedWorkspaces, bar.monitor?.name ?? "")
                            .filter(entry => Workspaces.shouldShowWorkspace(entry, root.projectNames))
                        delegate: StyledButton {
                            styleKey: "workspace"
                                required property var modelData

                            height: Math.max(0, workspaceRow.height - 8)
                            y: 4
                            workspace: true
                            bold: true
                            leftPadding: 9
                            workspaceText: bar.backgroundColor
                            readonly property var project: root.projectNames[modelData?.name] ?? null
                            readonly property bool activeProject: !!project && modelData?.live?.active === true
                            readonly property string workspaceLabel: Workspaces.workspaceLabel(modelData?.name ?? "", activeProject, root.projectNames)
                            glyph: root.leadingIcon(workspaceLabel)
                            label: glyph ? workspaceLabel.slice(glyph.length).trim() : workspaceLabel
                            tooltip: {
                                const title = [tooltipLabels.values?.workspace, modelData?.live?.id ?? modelData?.name].filter(Boolean).join(" ");
                                const windows = root.floatingWindows ? [] : (modelData?.live?.toplevels.values ?? [])
                                    .map(window => window?.title).filter(Boolean);
                                return [title, project?.tooltip || "", ...windows].filter(Boolean).join("\n");
                            }
                            appIcons: !root.floatingWindows && root.presentation.workspacePresentation === "app-icons"
                                ? (modelData?.live?.toplevels.values ?? []).map(window =>
                                    root.workspaceAppIcon(window?.wayland?.appId ?? ""))
                                : []
                            selected: modelData?.live?.active ?? false
                                // Minimized-only workspaces may no longer exist in Hyprland's
                                // live model; activate them on the monitor that owns this bar.
                            readonly property var minimizedWorkspaceCommand: modelData?.hasMinimized
                                ? Workspaces.activationCommand(modelData.name, bar.monitor?.name ?? "") : []
                            foreground: modelData?.live?.urgent ? (root.presentation.danger ?? "#e06c75")
                                : (root.presentation.foreground ?? "white")
                            onClicked: (_, _, button) => { if (button === Qt.LeftButton) {
                                if (minimizedWorkspaceCommand.length)
                                    root.invoke(minimizedWorkspaceCommand, 0, 0);
                                else if (modelData.live)
                                    modelData.live.activate();
                                else
                                    Quickshell.execDetached(["hyprctl", "dispatch", "workspace", /^\d+$/.test(modelData.name) ? modelData.name : "name:" + modelData.name]);
                            } }
                            onScrolled: direction => root.invoke(["argvus", "config", "workspace-cycle", direction > 0 ? "next" : "previous", "--monitor", "cursor"], 0, 0)
                        }
                    }
                }

                MediaButton {
                    id: spotifyButton
                    styleKey: "spotify"
                    maximumLabelWidth: leftItems.mediaWidth < 12 ? 0 : leftItems.mediaWidth
                    readonly property TaskbarIndicator player: root.indicators.spotify ?? null

                    mediaText: player?.enabled ? player.label.slice(0, 80) : ""
                    tooltip: player?.tooltip ?? ""
                    onClicked: (x, y, button) => {
                        if (button === Qt.RightButton
                                && root.focusPlayerWindow(player?.player ?? "", "", player?.trackTitle ?? ""))
                            return;
                        root.invoke(button === Qt.LeftButton
                            ? player?.spec.left : button === Qt.RightButton ? player?.spec.right : null, x, y);
                    }
                }

                MediaButton {
                    id: mediaButton
                    styleKey: "media"
                    maximumLabelWidth: leftItems.mediaWidth < 12 ? 0 : leftItems.mediaWidth
                    actionable: root.media?.canTogglePlaying === true || root.media?.canRaise === true
                    mediaText: root.icons.audio_player_enabled === false || !root.media?.trackTitle
                        ? "" : ((root.media.isPlaying ? "󰎇 " : "󰏥 ") + root.media.trackTitle).slice(0, 80)
                    tooltip: [root.media?.trackTitle, root.media?.trackArtist, root.media?.trackAlbum,
                        root.media?.identity].filter(Boolean).join("\n")
                    onClicked: (_, _, button) => {
                        if (button === Qt.LeftButton && root.media?.canTogglePlaying)
                            root.media.togglePlaying();
                        if (button !== Qt.RightButton)
                            return;
                        if (!root.focusPlayerWindow(root.media?.dbusName ?? "",
                                root.media?.desktopEntry ?? "", root.media?.trackTitle ?? "")
                                && root.media?.canRaise)
                            root.media.raise();
                    }
                }
            }

            StyledButton {
                parent: barContent
                anchors.verticalCenter: parent.verticalCenter
                styleKey: "window_title"
                visible: !root.floatingWindows
                readonly property real leftEdge: leftItems.x + leftItems.width + 12
                readonly property real rightEdge: rightItems.x
                x: leftEdge + Math.round((Math.max(0, rightEdge - leftEdge) - width) / 2)
                height: bar.barHeight
                leftPadding: 0
                actionable: false
                readonly property int availableWidth: Math.floor(rightEdge - leftEdge)
                maximumLabelWidth: Math.max(0, availableWidth - glyphWidth - contentSpacing)
                glyph: label && !mediaWindowFocused && maximumLabelWidth > 0 ? "" : ""
                readonly property bool mediaWindowFocused: {
                    const title = String(Hyprland.activeToplevel?.title ?? "");
                    const appId = String(Hyprland.activeToplevel?.wayland?.appId ?? "");
                    const spotify = spotifyButton.player;
                    const hideSpotifyTitle = spotifyButton.visible && spotifyButton.mediaText !== ""
                        && MediaWindow.matches(appId, title, spotify?.player ?? "", "", spotify?.trackTitle ?? "");
                    const hideMediaTitle = mediaButton.visible && mediaButton.mediaText !== ""
                        && MediaWindow.matches(appId, title, root.media?.dbusName ?? "",
                            root.media?.desktopEntry ?? "", root.media?.trackTitle ?? "");
                    return hideSpotifyTitle || hideMediaTitle;
                }
                label: MediaWindow.displayTitle(Hyprland.activeToplevel?.title ?? "", metrics.submap, mediaWindowFocused)
                tooltip: mediaWindowFocused ? label : (Hyprland.activeToplevel?.title || label)
                foreground: root.presentation.windowForeground ?? root.presentation.foreground ?? "white"
            }

            component StyledButton: TaskbarButton {
                id: button
                tooltip: tooltipLabels.values?.[styleKey] || label
                readonly property var adjustment: root.iconAdjustments[styleKey] ?? ({})
                marginLeft: Math.max(0, adjustment.left ?? 0)
                marginRight: Math.max(0, adjustment.right ?? 0)
                marginTop: Math.max(0, adjustment.top ?? 0)
                marginBottom: Math.max(0, adjustment.bottom ?? 0)
                fontFamily: root.presentation.fontFamily ?? "IBM Plex Mono"
                fontSize: root.presentation.fontSize ?? 13
                foreground: root.presentation.foreground ?? "white"
                animated: root.presentation.animations !== false
                iconSize: Math.max(1, fontSize + root.iconSizeOffset + (adjustment.sizeOffset ?? 0))
                contentSpacing: root.iconSpacing
                onHoveredChanged: {
                    if (hovered && styleKey === "date")
                        tooltipQueries.requestDate();
                    morph.hoverChanged(button);
                }
                onVisibleChanged: if (!visible || width <= 0) morph.invalidate(button)
                onWidthChanged: if (width <= 0) morph.invalidate(button)
                onTooltipDismissed: {
                    morph.dismiss(button);
                    if (morph.controlPanelOpen && styleKey !== "sidebar")
                        morph.closePanel();
                }
                Component.onDestruction: morph.invalidate(button)
            }

            component MediaButton: StyledButton {
                property string mediaText: ""
                readonly property string mediaIcon: root.leadingIcon(mediaText)
                glyph: maximumLabelWidth > 0 ? mediaIcon : ""
                label: mediaText.slice(mediaIcon.length).trim()
                anchors.verticalCenter: parent.verticalCenter
                height: bar.frameHeight
                frameInset: 5
                leftPadding: 16
                rightPadding: 11
                readonly property color mediaColor: bar.paletteColor(root.presentation.mediaBackground,
                    root.presentation.systemBackground ?? "#30343b")
                background: Qt.rgba(mediaColor.r, mediaColor.g, mediaColor.b,
                    mediaColor.a * (root.presentation.opacity ?? 1))
                borderColor: bar.paletteColor(root.presentation.mediaBorder, bar.groupBorder)
                borderWidth: bar.frameWidth
            }

            component Chip: TaskbarGroup {
                anchors.verticalCenter: parent.verticalCenter
                height: bar.frameHeight
                color: root.presentation.utilityBackground ?? "#303039"
                border.color: bar.groupBorder
                border.width: bar.frameWidth
            }

            component IndicatorButton: StyledButton {
                styleKey: providerId
                id: indicatorButton
                required property string providerId
                property bool revealed: true
                leftPadding: 0
                actionable: providerId === "power_profile" || !!(indicator?.spec.toggleCommand || indicator?.spec.left || indicator?.spec.right
                    || indicator?.spec.up || indicator?.spec.down)
                readonly property TaskbarIndicator indicator: root.indicators[providerId] ?? null

                readonly property string statusLabel: indicator && indicator.enabled && revealed
                    ? root.indicatorLabel(indicator) : ""
                glyph: root.leadingIcon(statusLabel)
                label: glyph ? statusLabel.slice(glyph.length).trim() : statusLabel
                tooltip: indicator ? root.indicatorTooltip(indicator) : ""
                Accessible.name: indicator?.spec.assistive ? tooltip : (label || tooltip)
                foreground: root.indicatorColor(providerId, indicator?.status ?? "")
                SequentialAnimation on opacity {
                    running: root.presentation.animations !== false && indicatorButton.indicator?.status === "recording"
                    loops: Animation.Infinite
                    NumberAnimation { to: 0.4; duration: 600; easing.type: Easing.InOutQuad }
                    NumberAnimation { to: 1; duration: 600; easing.type: Easing.InOutQuad }
                    onStopped: indicatorButton.opacity = 1
                }
                fontFamily: root.presentation.fontFamily ?? "IBM Plex Mono"
                fontSize: root.presentation.fontSize ?? 13
                onClicked: (x, y, button) => {
                    if (button === Qt.LeftButton && providerId === "power_profile")
                        root.cyclePowerProfile();
                    else if (button === Qt.LeftButton && (providerId === "focus" || providerId === "date")
                        && bar.presentApplication(providerId === "focus" ? "focus" : "taskbar-calendar",
                            "toggle", "", bar.absolutePosition(x, y)))
                        return;
                    else if (button === Qt.LeftButton && indicator?.spec.toggleCommand)
                        indicator.togglePicker();
                    else
                        bar.invoke(button === Qt.RightButton ? indicator?.spec.right
                            : button === Qt.LeftButton ? indicator?.spec.left : null, x, y);
                }
                onScrolled: direction => root.invoke(direction > 0 ? indicator?.spec.up : indicator?.spec.down, 0, 0)
            }

            Row {
                parent: barContent
                id: rightItems
                anchors.right: parent.right
                anchors.rightMargin: bar.frameWidth
                height: parent.height

                Row {
                    height: rightItems.height
                    spacing: root.iconSpacing
                    leftPadding: 9
                    rightPadding: 9
                    width: implicitWidth > leftPadding + rightPadding ? implicitWidth : 0

                    Repeater {
                        model: root.icons.tray_enabled === false ? null : SystemTray.items
                        delegate: StyledButton {
                            id: trayButton
                            styleKey: "tray"
                            required property SystemTrayItem modelData

                            height: rightItems.height
                            leftPadding: 0
                            iconPath: trayButton.modelData && trayButton.modelData.status !== Status.Passive ? trayButton.modelData.icon : ""
                            label: ""
                            tooltip: trayButton.modelData?.tooltipTitle || trayButton.modelData?.title || ""
                            function showMenu(): void {
                                const point = trayButton.mapToItem(bar.contentItem, 0, bar.bottomBar ? 0 : height);
                                modelData.display(bar, Math.round(point.x), Math.round(point.y));
                            }

                            onClicked: (x, y, button) => {
                                const item = trayButton.modelData;
                                if (!item)
                                    return;
                                if (button === Qt.RightButton) {
                                    trayButton.showMenu();
                                } else if (button === Qt.MiddleButton) {
                                    item.secondaryActivate();
                                } else if (button === Qt.LeftButton) {
                                    const window = TrayWindow.find(item.id, Hyprland.toplevels.values);
                                    if (window) {
                                        const address = window.lastIpcObject?.address || window.address;
                                        Quickshell.execDetached(["argvus", "windows", "activate",
                                            address.startsWith("0x") ? address : "0x" + address]);
                                        return;
                                    }
                                    const library = item.id.toLowerCase() === "steam"
                                        ? DesktopEntries.byId("steam")?.actions.find(action => action.id === "Library") : null;
                                    if (library)
                                        library.execute();
                                    else if (item.onlyMenu)
                                        trayButton.showMenu();
                                    else
                                        item.activate();
                                }
                            }
                            onScrolled: direction => trayButton.modelData?.scroll(direction * 120, false)
                        }
                    }
                }

                Chip {
                    id: utilityGroup
                    horizontalPadding: 11
                    animated: root.presentation.animations !== false && root.presentation.utilityExpanded !== true

                    HoverHandler {
                        id: utilityHover
                        onHoveredChanged: {
                            if (!hovered) {
                                revealDelay.stop();
                                bar.revealed = false;
                            }
                        }
                    }

                    StyledButton {
                        height: utilityGroup.buttonHeight
                        foreground: bar.highlight
                        label: ""
                        styleKey: "expander"
                        glyph: root.presentation.utilityExpanded === true ? "" : "‹"
                        HoverHandler {
                            onHoveredChanged: if (hovered) revealDelay.restart()
                        }
                    }

                    UtilityButton { providerId: "mode" }
                    UtilityButton { providerId: "ai_agents" }
                    UtilityButton { providerId: "screen_reader" }
                    UtilityButton { providerId: "speech_recognition" }
                    UtilityButton { providerId: "password_generator" }
                    UtilityButton { providerId: "wellness" }

                    StyledButton {
                        id: projectsButton
                        styleKey: "projects"
                        height: utilityGroup.buttonHeight
                        leftPadding: Math.floor(root.iconSpacing / 2)
                        rightPadding: Math.ceil(root.iconSpacing / 2)
                        glyph: root.openProjects.length ? "\uf0f2" : ""
                        label: ""
                        tooltip: "Projects"
                        onClicked: (x, y, button) => {
                            if (button === Qt.LeftButton && root.openProjects.length > 0)
                                bar.presentProjects(projectsButton, x, y);
                        }
                    }

                    component UtilityButton: IndicatorButton {
                        leftPadding: Math.floor(root.iconSpacing / 2)
                        rightPadding: Math.ceil(root.iconSpacing / 2)
                        revealed: bar.expanded
                        height: utilityGroup.buttonHeight
                    }

                    Repeater {
                        model: ["notifications", "removable_devices", "recording",
                                "bluetooth", "clipboard", "audio_input", "audio_output", "keep_awake"]
                        delegate: UtilityButton {
                            required property string modelData
                            providerId: modelData
                        }
                    }
                }

                Chip {
                    id: updateGroup
                    IndicatorButton { providerId: "update_status"; height: updateGroup.buttonHeight }
                }

                Chip {
                    id: systemGroup
                    horizontalPadding: 11
                    buttonSpacing: root.iconSpacing
                    color: root.presentation.systemBackground ?? "#30343b"
                    Repeater {
                        model: ["network", "power_profile", "keyboard_layout", "battery", "memory",
                                "cpu", "cpu_temperature", "gpu_temperature"]
                        delegate: IndicatorButton {
                            required property string modelData

                            providerId: modelData
                            height: systemGroup.buttonHeight
                        }
                    }
                }

                Chip {
                    id: focusGroup
                    IndicatorButton {
                        id: focusButton
                        providerId: "focus"
                        height: focusGroup.buttonHeight
                    }
                }

                Chip {
                    id: dateGroup
                    horizontalPadding: 19
                    buttonSpacing: root.iconSpacing
                    IndicatorButton {
                        id: dateButton
                        providerId: "date"
                        height: dateGroup.buttonHeight
                    }
                    StyledButton {
                        height: dateGroup.buttonHeight
                        id: clockButton
                        styleKey: "clock"
                        glyph: label ? "󰅐" : ""
                        leftPadding: 0
                        label: root.icons.clock_enabled === false ? "" : Qt.formatTime(clock.date, root.presentation.timeFormat === "12h"
                            ? (root.presentation.timeSeconds ? "hh:mm:ss AP" : "hh:mm AP")
                            : (root.presentation.timeSeconds ? "HH:mm:ss" : "HH:mm"))
                        foreground: root.presentation.foreground ?? "white"
                        fontFamily: root.presentation.fontFamily ?? "IBM Plex Mono"
                        fontSize: root.presentation.fontSize ?? 13
                        onClicked: (x, y, button) => {
                            if (button === Qt.LeftButton && !bar.presentApplication("clock", "toggle", "", bar.absolutePosition(x, y)))
                                bar.invoke(["argvus", "clock", "--toggle", "--x", "{x}", "--y", "{y}"], x, y);
                        }
                    }
                }

                StyledButton {
                    height: rightItems.height
                    label: ""
                    leftPadding: Math.floor(root.iconSpacing / 2)
                    rightPadding: Math.ceil(root.iconSpacing / 2)
                    styleKey: "power"
                    tooltip: ["lock", "suspend", "logout", "reboot", "shutdown"]
                        .map(action => tooltipLabels.values?.[action]).filter(Boolean).join("\n")
                    glyph: "󰐥"
                    foreground: root.presentation.powerForeground ?? bar.highlight
                    onClicked: (_, _, button) => {
                        if (button === Qt.LeftButton)
                            root.invoke(["argvus", "taskbar-actions", "--power-menu"], 0, 0);
                    }
                }

                StyledButton {
                    height: rightItems.height
                    label: ""
                    leftPadding: Math.floor(root.iconSpacing / 2)
                    rightPadding: Math.ceil(root.iconSpacing / 2)
                    id: sidebarButton
                    styleKey: "sidebar"
                    visible: root.controlPanelEnabled
                    glyph: morph.controlPanelOpen ? "" : "󰍜"
                    onClicked: (_, _, button) => {
                        if (button === Qt.LeftButton) {
                            if (!morph.controlPanelOpen)
                                root.closeCompetingPopups();
                            morph.togglePanel(sidebarButton);
                        }
                    }
                }
            }
        }
    }
}
