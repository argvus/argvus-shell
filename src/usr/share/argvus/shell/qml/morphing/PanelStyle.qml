import QtQuick
import "MorphingContrast.js" as Contrast

// Colors, corners and typography shared by the Focus, Clock and Calendar
// panels. Every value follows the active theme; the panels and their controls
// hold no colors of their own.
QtObject {
    property var theme: ({})
    property string fontFamily: theme.applicationFontFamily ?? theme.fontFamily ?? "sans-serif"
    property int fontSize: theme.applicationFontSize ?? theme.fontSize ?? 13

    readonly property string iconFont: "Symbols Nerd Font Mono"
    readonly property int smallSize: Math.max(10, fontSize - 1)
    readonly property int headingSize: fontSize + 2
    readonly property int titleSize: fontSize + 7
    readonly property real radius: Math.max(0, theme.elementRadius ?? theme.radius ?? 0)
    readonly property int duration: theme.animations === false ? 0 : 120

    readonly property bool light: Contrast.isLight(theme)
    readonly property bool highContrast: theme.highContrast === true
    readonly property color panelFill: Contrast.panelFill(theme)
    readonly property color foreground: ink(theme.time?.foreground ?? theme.foreground ?? "#dfe5ea")
    readonly property color accent: theme.time?.focus ?? theme.accent ?? "#3590bd"
    readonly property color accentInk: ink(accent)
    readonly property color accentForeground: Contrast.accentForeground(accent)
    readonly property color danger: theme.time?.danger ?? "#e06c75"
    // The theme's own red stays when it is readable on the panel.
    readonly property color dangerInk: Contrast.contrast(danger, panelFill) >= 4.5 ? danger : ink(danger)
    readonly property color shortBreak: theme.time?.shortBreak ?? accent
    readonly property color longBreak: theme.time?.longBreak ?? accent
    // Opaque, for popups that cover other content.
    readonly property color surface: Contrast.surfaceColor(
        theme.time?.surface ?? theme.systemBackground ?? "#262933", 0.30, light)

    readonly property color muted: Qt.alpha(foreground, highContrast ? 1 : 0.74)
    readonly property color divider: Qt.alpha(foreground, highContrast ? 1 : 0.16)
    readonly property color border: Qt.alpha(foreground, highContrast ? 1 : 0.30)
    readonly property color strongBorder: Qt.alpha(foreground, highContrast ? 1 : 0.58)
    readonly property color card: Qt.alpha(foreground, 0.05)
    readonly property color control: Qt.alpha(foreground, 0.07)
    readonly property color controlHover: Qt.alpha(foreground, 0.15)
    readonly property color track: Qt.alpha(foreground, 0.18)
    readonly property color selected: Qt.alpha(accent, 0.24)
    readonly property color pressed: Qt.alpha(accent, 0.36)

    function ink(color: color): color {
        return Contrast.readableInk(color, light)
    }

    function phaseColor(phase: string): color {
        return phase === "long_break" ? longBreak : phase === "short_break" ? shortBreak : accent
    }
}
