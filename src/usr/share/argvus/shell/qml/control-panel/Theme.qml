pragma Singleton
import QtQuick
import QtCore
import Quickshell
import Quickshell.Io

Singleton {
    id: root

    property string themeName: "argvus-dark"
    property string activeThemeFromFile: ""
    property string gtkMode: "dark"
    property bool highContrast: false
    property string animationsState: "enabled"
    property string controlPanelTransparencyState: "enabled"
    property int controlPanelTransparency: 50
    property string fontFamily: "IBM Plex Mono"
    property string monoFontFamily: "IBM Plex Mono"
    property int fontSize: 14
    property int monoFontSize: 14
    property bool bordersRounded: false
    property int bordersRounding: 0
    property bool widgetTelemetryEnabled: true
    readonly property bool widgetTelemetrySurfaceActive:
        widgetTelemetryEnabled && telemetryActivation.text() === "enabled\n"

    FileView {
        id: telemetryActivation
        path: Quickshell.env("XDG_RUNTIME_DIR") + "/argvus/bars/widget-telemetry.active"
        watchChanges: true
        printErrors: false
        onFileChanged: reload()
    }
    // True when blur or any effect surface transparency is on, which is what
    // `argvus effects-toggle effects status` reports. Animations are separate.
    property bool effectsEnabled: true
    // Set by the sidebar while it is visible; gates the periodic refresh below.
    property bool active: false
    property int sessionLockMinutes: 30
    property bool keepAwake: false
    readonly property string configHome: Quickshell.env("ARGVUS_CONFIG_HOME") ||
        StandardPaths.writableLocation(StandardPaths.GenericConfigLocation)
    readonly property string systemConfig: Quickshell.env("ARGVUS_SYSTEM_CONFIG") || "/usr/share/argvus"
    readonly property string generatedConfig: configHome + "/argvus/data/generated"
    // Runtime data root. Managed user copies and state markers live here.
    readonly property string dataConfig: configHome + "/argvus/data"

    FileView { id: appearanceConfigFile; path: root.configHome + "/argvus/config/appearance.json"; onTextChanged: root.loadAppearance(text()) }
    FileView {
        id: effectsConfigFile
        path: root.configHome + "/argvus/config/effects.json"
        printErrors: false
        watchChanges: true
        onFileChanged: reload()
        onTextChanged: root.loadEffects(text())
        onLoadFailed: root.highContrast = false
    }
    FileView { id: layoutConfigFile; path: root.configHome + "/argvus/config/layout.json"; onTextChanged: root.loadLayout(text()) }
    FileView { id: powerConfigFile; path: root.configHome + "/argvus/config/power.json"; onTextChanged: root.loadPower(text()) }

    FileView {
        id: themeNameFile
        path: root.configHome + "/argvus/data/.active-theme"
        onTextChanged: {
            var n = text().trim()
            if (n === "") return
            // The resolved marker includes the layout suffix (e.g. `-spaced`),
            // so it is the authority for the theme file.
            root.activeThemeFromFile = n
            root.themeName = n
        }
    }

    FileView {
        id: gtkModeFile
        path: root.configHome + "/argvus/data/.gtk-mode"
        onTextChanged: {
            var m = text().trim()
            if (m === "light" || m === "dark") root.gtkMode = m
        }
    }

    FileView {
        id: fontsFile
        path: root.configHome + "/argvus/data/generated/fonts.conf"
        // Optional file: defaults apply when it has not been generated yet.
        printErrors: false
        onTextChanged: root.loadFonts(text())
    }

    property var themeObj: null

    // The theme build (`argvus theme`) renders this panel's colours for the
    // active theme, layout and accent. Its path never changes: a switch points
    // `current` at another build and calls `theme reload` over IPC. Without a
    // build the defaults below apply.
    readonly property string currentBuild: root.generatedConfig + "/theme/current"

    FileView {
        id: themeFile
        path: root.currentBuild + "/control-panel/Theme.qml"
        blockLoading: true
        printErrors: false
        onTextChanged: {
            var qml = text().trim()
            if (qml === "") return
            var obj = Qt.createQmlObject(qml, root, "themeLoader")
            if (obj) {
                if (root.themeObj && root.themeObj !== obj) root.themeObj.destroy()
                root.themeObj = obj
            }
        }
    }

    function loadTheme() {
        themeFile.reload()
    }

    function reloadActiveTheme() {
        themeNameFile.reload()
    }

    function reloadCanonicalConfig() {
        appearanceConfigFile.reload()
        effectsConfigFile.reload()
        layoutConfigFile.reload()
        powerConfigFile.reload()
    }

    function reloadAccent() { themeFile.reload() }

    // Called by `qs ipc call theme reload` after a theme or accent change: the
    // build path stays the same, so nothing else tells the panel to re-read it.
    function reloadTheme() {
        root.refresh()
        loadTheme()
    }

    function fontValue(contents, key, fallback) {
        var lines = contents.split("\n")
        for (var i = 0; i < lines.length; i++) {
            var line = lines[i].trim()
            if (line === "" || line[0] === "#") continue
            var eq = line.indexOf("=")
            if (eq <= 0) continue
            if (line.substring(0, eq).trim() === key) {
                var value = line.substring(eq + 1).trim()
                return value === "" ? fallback : value
            }
        }
        return fallback
    }

    function loadFonts(contents) {
        root.fontFamily = fontValue(contents, "control_panel_family", fontValue(contents, "default_family", "IBM Plex Mono"))
        root.monoFontFamily = fontValue(contents, "control_panel_family", fontValue(contents, "monospace_family", root.fontFamily))
        root.fontSize = parseInt(fontValue(contents, "control_panel_size", fontValue(contents, "default_size", "14")), 10)
        root.monoFontSize = parseInt(fontValue(contents, "control_panel_size", fontValue(contents, "monospace_size", "14")), 10)
        if (isNaN(root.fontSize) || root.fontSize < 8) root.fontSize = 14
        if (isNaN(root.monoFontSize) || root.monoFontSize < 8) root.monoFontSize = root.fontSize
    }

    function effectValue(contents, key, fallback) {
        var lines = contents.split("\n")
        for (var i = 0; i < lines.length; i++) {
            var line = lines[i].trim()
            if (line.indexOf(key + "=") !== 0) continue
            var parsed = parseInt(line.substring(key.length + 1), 10)
            if (!isNaN(parsed)) return Math.min(Math.max(parsed, 0), 100)
        }
        return fallback
    }

    function loadEffectSettings(contents) {
        root.controlPanelTransparency = root.effectValue(
            contents, "control-panel.transparency", 50)
        root.controlPanelTransparencyState = root.effectState(
            contents, "control-panel.transparency.enabled", "enabled")
    }

    function parseSection(contents) {
        if (!contents || contents.trim() === "") return
        try { return JSON.parse(contents) } catch (error) { return null }
    }

    function loadAppearance(contents) {
        var appearance = parseSection(contents)
        if (!appearance) return
        // appearance.json holds the base theme ID without the layout suffix.
        // Use it only when the resolved `.active-theme` marker is unavailable,
        // otherwise the two sources race and the wrong variant is loaded.
        if (root.activeThemeFromFile === "" && typeof appearance.theme === "string" && appearance.theme !== "")
            root.themeName = appearance.theme
        if (appearance.gtk_mode === "light" || appearance.gtk_mode === "dark") root.gtkMode = appearance.gtk_mode
    }

    function loadEffects(contents) {
        var effects = parseSection(contents)
        root.highContrast = effects?.high_contrast === true
        if (!effects) return
        if (typeof effects.animations === "boolean") root.animationsState = effects.animations ? "enabled" : "disabled"
        if (typeof effects.widget_telemetry_enabled === "boolean") root.widgetTelemetryEnabled = effects.widget_telemetry_enabled
        // EFFECTS covers blur and the transparency of the taskbar, widget
        // telemetry, control panel, terminal and launchers; animations have their
        // own switch. It reads as on when any of them is on, as the CLI does.
        // A missing switch counts as enabled, matching the CLI defaults.
        var anyEnabled = effects.blur_global_enabled !== false
        var surfaces = ["taskbar", "control-panel", "widget-telemetry", "terminal", "launchers"]
        for (var index = 0; index < surfaces.length; index++) {
            if (effects["transparency_" + surfaces[index] + "_enabled"] !== false)
                anyEnabled = true
        }
        root.effectsEnabled = anyEnabled
        if (typeof effects["transparency_control-panel_value"] === "number")
            root.controlPanelTransparency = Math.min(Math.max(effects["transparency_control-panel_value"], 0), 100)
        if (typeof effects["transparency_control-panel_enabled"] === "boolean")
            root.controlPanelTransparencyState = effects["transparency_control-panel_enabled"] ? "enabled" : "disabled"
    }

    function loadLayout(contents) {
        var layout = parseSection(contents)
        if (!layout) return
        var windowLayout = layout.window || {}
        var taskbar = layout.taskbar || {}
        if (typeof windowLayout.rounded === "boolean") root.bordersRounded = windowLayout.rounded
        if (typeof windowLayout.rounding === "number") root.bordersRounding = Math.min(Math.max(windowLayout.rounding, 0), 10)

        var top = Number(windowLayout.gaps_out_top)
        var right = Number(windowLayout.gaps_out_right)
        var bottom = Number(windowLayout.gaps_out_bottom)
        var left = Number(windowLayout.gaps_out_left)
        if (isNaN(top)) top = 0
        if (isNaN(right)) right = 0
        if (isNaN(bottom)) bottom = 0
        if (isNaN(left)) left = 0
        var taskbarTop = Number(taskbar.margin_top)
        var taskbarBottom = Number(taskbar.margin_bottom)
        if (isNaN(taskbarTop)) taskbarTop = 0
        if (isNaN(taskbarBottom)) taskbarBottom = 0
        if (taskbar.position === "top") top = Math.max(0, top - taskbarBottom)
        if (taskbar.position === "bottom") bottom = Math.max(0, bottom - taskbarTop)
        root._effectiveTop = top
        root._effectiveRight = right
        root._effectiveBottom = bottom
        root._effectiveLeft = left
    }

    function loadPower(contents) {
        var power = parseSection(contents)
        if (!power) return
        if (typeof power.lock_minutes === "number") root.sessionLockMinutes = Math.max(0, power.lock_minutes)
        if (typeof power.keep_awake === "boolean") root.keepAwake = power.keep_awake
    }

    function effectState(contents, key, fallback) {
        var lines = contents.split("\n")
        for (var i = 0; i < lines.length; i++) {
            var line = lines[i].trim()
            if (line.indexOf(key + "=") !== 0) continue
            var value = line.substring(key.length + 1).trim()
            if (value === "enabled" || value === "disabled") return value
        }
        return fallback
    }

    function scaledFont(baseSize) {
        var scale = Math.max(0.7, Math.min(1.8, root.fontSize / 13.0))
        return Math.max(8, Math.round(baseSize * scale))
    }

    function refresh() {
        themeNameFile.reload()
        gtkModeFile.reload()
        root.reloadCanonicalConfig()
        fontsFile.reload()
    }

    // A FileView only re-reads on reload(). Its watchChanges option catches
    // in-place writes but not the atomic rename `argvus config` uses, so the
    // visible panel re-reads these files on a short interval. Nothing is drawn
    // while the sidebar is hidden, and it refreshes as soon as it opens.
    Timer {
        interval: 2000
        running: root.active
        repeat: true
        triggeredOnStart: true
        onTriggered: root.refresh()
    }

    onThemeNameChanged: {
        loadTheme()
        root.reloadCanonicalConfig()
    }
    Component.onCompleted: {
        loadTheme()
        fontsFile.reload()
        root.reloadCanonicalConfig()
    }

    // modeColors — non-null when theme declares a `light` QtObject and gtkMode is "light"
    readonly property var modeColors: gtkMode === "light" && themeObj && themeObj.light
        ? themeObj.light : null

    readonly property color accent:          highContrast ? "#ffdf70" : (themeObj ? themeObj.accent          : "#3590bd")
    readonly property color accentDim:       highContrast ? "#333333" : (themeObj ? themeObj.accentDim       : "#223590bd")
    readonly property color accentMid:       highContrast ? "#555555" : (themeObj ? themeObj.accentMid       : "#553590bd")
    readonly property color accentFaint:     highContrast ? "#202020" : (themeObj ? themeObj.accentFaint     : "#0f3590bd")
    readonly property color accentLight:     highContrast ? "#ffdf70" : (themeObj ? themeObj.accentLight     : "#3590bd")
    readonly property color fgTitle:         highContrast ? "#ffdf70" : (themeObj ? themeObj.fgTitle         : "#3590bd")
    readonly property color fgText:          highContrast ? "#ffffff" : (modeColors ? modeColors.fgText          : (themeObj ? themeObj.fgText         : "#cdd6f4"))
    readonly property color fgDim:           highContrast ? "#e5e5e5" : (modeColors ? modeColors.fgDim           : (themeObj ? themeObj.fgDim          : "#bac2de"))
    readonly property color fgSubtle:        highContrast ? "#cdcdcd" : (modeColors ? modeColors.fgSubtle        : (themeObj ? themeObj.fgSubtle       : "#a6adc8"))
    readonly property color fgFaint:         highContrast ? "#b8b8b8" : (modeColors ? modeColors.fgFaint         : (themeObj ? themeObj.fgFaint        : "#6c7086"))
    readonly property color fgOnAccent:      highContrast ? "#000000" : (themeObj ? themeObj.fgOnAccent      : "#111316")
    readonly property color bg:              highContrast ? "#000000" : (modeColors ? modeColors.bg              : (themeObj ? themeObj.bg             : "#1e1e2e"))
    // Cards sit on top of the panel, so their alpha is scaled down. Otherwise the
    // stacked layers reach 1-(1-a)^n opacity and the slider barely changes what is seen.
    readonly property real nestedLayerAlphaScale: 0.5
    function solidWhenTransparencyDisabled(c, layerScale) {
        if (controlPanelTransparencyState === "disabled")
            return Qt.rgba(c.r, c.g, c.b, 1)
        var scale = layerScale === undefined ? 1.0 : layerScale
        var factor = Math.max(0, Math.min(1, (100 - controlPanelTransparency) / 100.0)) * scale
        return Qt.rgba(c.r, c.g, c.b, factor)
    }
    readonly property color bgPanel:         highContrast ? "#000000" : (solidWhenTransparencyDisabled(modeColors ? modeColors.bgPanel : (themeObj ? themeObj.bgPanel   : "#b01e1e2e")))
    readonly property color bgCard:          highContrast ? "#202020" : (solidWhenTransparencyDisabled(modeColors ? modeColors.bgCard  : (themeObj ? themeObj.bgCard    : "#b0313244"), nestedLayerAlphaScale))
    readonly property color bgCardAlt:       highContrast ? "#303030" : (solidWhenTransparencyDisabled(modeColors ? modeColors.bgCardAlt : (themeObj ? themeObj.bgCardAlt : "#b045475a"), nestedLayerAlphaScale))
    readonly property color bgHeader:        highContrast ? "#000000" : (solidWhenTransparencyDisabled(modeColors ? modeColors.bgHeader : (themeObj ? themeObj.bgHeader  : "#b011111b"), nestedLayerAlphaScale))
    readonly property color bgItem:          highContrast ? "#202020" : (modeColors ? modeColors.bgItem          : (themeObj ? themeObj.bgItem         : "#0acdd6f4"))
    readonly property color bgItemHover:     highContrast ? "#404040" : (modeColors ? modeColors.bgItemHover     : (themeObj ? themeObj.bgItemHover    : "#14cdd6f4"))
    readonly property color bgActive:        highContrast ? "#404040" : (themeObj ? themeObj.bgActive        : "#223590bd")
    readonly property color border:          highContrast ? "#cdcdcd" : (themeObj ? themeObj.border          : "#223590bd")
    readonly property color borderStrong:    highContrast ? "#ffdf70" : (themeObj ? themeObj.borderStrong    : "#553590bd")
    readonly property color borderItem:      highContrast ? "#b8b8b8" : (themeObj ? themeObj.borderItem      : "#0f3590bd")
    readonly property color borderSubtle:    highContrast ? "#b8b8b8" : (modeColors ? modeColors.borderSubtle    : (themeObj ? themeObj.borderSubtle   : "#45475a"))
    readonly property color scrollbarFg:     highContrast ? "#ffffff" : (modeColors ? modeColors.scrollbarFg     : (themeObj ? themeObj.scrollbarFg    : "#cdd6f4"))
    readonly property color scrollbarBg:     highContrast ? "#202020" : (modeColors ? modeColors.scrollbarBg     : (themeObj ? themeObj.scrollbarBg    : "#45475a"))
    readonly property color danger:          highContrast ? "#ffacac" : (modeColors ? modeColors.danger          : (themeObj ? themeObj.danger         : "#f38ba8"))
    readonly property color dangerDim:       highContrast ? "#482828" : (modeColors ? modeColors.dangerDim       : (themeObj ? themeObj.dangerDim      : "#f38ba866"))
    readonly property color warn:            highContrast ? "#ffdf70" : (modeColors ? modeColors.warn            : (themeObj ? themeObj.warn           : "#f9e2af"))
    readonly property color ok:              highContrast ? "#a6ffb4" : (modeColors ? modeColors.ok              : (themeObj ? themeObj.ok             : "#a6e3a1"))
    readonly property string fontMono:       monoFontFamily
    readonly property string fontIcon:       "Symbols Nerd Font Mono"
    readonly property int borderRadius:      bordersRounded ? Math.min(Math.max(bordersRounding, 2), 10) : 0
    readonly property int radius:            borderRadius
    readonly property int radiusPill:        borderRadius
    readonly property int radiusSmall:       borderRadius
    readonly property bool animationsEnabled: animationsState !== "disabled"
    readonly property int animFast:          animationsEnabled ? (modeColors ? modeColors.animFast        : (themeObj ? themeObj.animFast       : 150)) : 0
    readonly property int animNormal:        animationsEnabled ? (modeColors ? modeColors.animNormal      : (themeObj ? themeObj.animNormal     : 220)) : 0
    property int _effectiveTop: 1
    property int _effectiveRight: 1
    property int _effectiveBottom: 1
    property int _effectiveLeft: 1
    readonly property int sidebarMarginTop: _effectiveTop
    readonly property int sidebarMarginRight: _effectiveRight
    readonly property int sidebarMarginBottom: _effectiveBottom
    readonly property int marginTop:         modeColors ? modeColors.marginTop       : (themeObj ? themeObj.marginTop      : 15)
    readonly property int marginBottom:      modeColors ? modeColors.marginBottom    : (themeObj ? themeObj.marginBottom   : 15)
    readonly property int marginRight:       modeColors ? modeColors.marginRight     : (themeObj ? themeObj.marginRight    : 15)
    readonly property int sidebarWidth:      modeColors ? modeColors.sidebarWidth    : (themeObj ? themeObj.sidebarWidth   : 350)
}
