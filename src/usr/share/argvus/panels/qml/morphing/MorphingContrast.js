.pragma library

function limitBrightness(color, ceiling) {
    color = Qt.alpha(color, 1)
    const factor = Math.min(1, ceiling / Math.max(color.r, color.g, color.b, 0.001))
    return Qt.rgba(color.r * factor, color.g * factor, color.b * factor, 1)
}

function readableInk(color) {
    color = Qt.alpha(color, 1)
    const floor = Math.min(color.r, color.g, color.b)
    const lift = Math.max(0, (0.72 - floor) / Math.max(0.001, 1 - floor))
    return Qt.tint(color, Qt.rgba(1, 1, 1, lift))
}

function linearChannel(channel) {
    return channel <= 0.04045 ? channel / 12.92 : Math.pow((channel + 0.055) / 1.055, 2.4)
}

// Keep the backdrop visible while limiting the contribution of bright windows.
function panelFill(theme) {
    return Qt.alpha(limitBrightness(theme.background ?? "#252830", 0.20),
        Math.min(0.96, Math.max(0.90, theme.opacity ?? 0.85)))
}

function accentForeground(accent) {
    const luminance = 0.2126 * linearChannel(accent.r) + 0.7152 * linearChannel(accent.g)
        + 0.0722 * linearChannel(accent.b)
    return luminance >= 0.179 ? "#000000" : "#ffffff"
}
