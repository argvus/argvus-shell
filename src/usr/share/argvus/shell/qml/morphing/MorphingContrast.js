.pragma library

// Relative luminance above which a theme background calls for dark text.
const LIGHT_BACKGROUND = 0.4
// Highest luminance of text and accent ink on a light background.
const LIGHT_INK_CEILING = 0.1

function linearChannel(channel) {
    return channel <= 0.04045 ? channel / 12.92 : Math.pow((channel + 0.055) / 1.055, 2.4)
}

function luminance(color) {
    return 0.2126 * linearChannel(color.r) + 0.7152 * linearChannel(color.g)
        + 0.0722 * linearChannel(color.b)
}

// WCAG contrast ratio of two opaque colors.
function contrast(first, second) {
    const [low, high] = [luminance(first), luminance(second)].sort((a, b) => a - b)
    return (high + 0.05) / (low + 0.05)
}

function isLight(theme) {
    return luminance(Qt.alpha(theme.background ?? "#252830", 1)) >= LIGHT_BACKGROUND
}

function scale(color, factor) {
    return Qt.rgba(color.r * factor, color.g * factor, color.b * factor, 1)
}

// Card and control background: dark themes cap its brightness.
function surfaceColor(color, ceiling, light) {
    color = Qt.alpha(color, 1)
    if (light)
        return color
    return scale(color, Math.min(1, ceiling / Math.max(color.r, color.g, color.b, 0.001)))
}

// Lift the ink on dark backgrounds, darken it on light ones.
function readableInk(color, light) {
    color = Qt.alpha(color, 1)
    if (light)
        return scale(color, Math.min(1, Math.pow(LIGHT_INK_CEILING / Math.max(luminance(color), 0.001), 1 / 2.2)))
    const floor = Math.min(color.r, color.g, color.b)
    const lift = Math.max(0, (0.72 - floor) / Math.max(0.001, 1 - floor))
    return Qt.tint(color, Qt.rgba(1, 1, 1, lift))
}

// Keep the backdrop visible while limiting its contribution to the panel.
function panelFill(theme) {
    const background = theme.background ?? "#252830"
    const opacity = Math.max(0.90, theme.opacity ?? 0.85)
    if (isLight(theme))
        return Qt.alpha(background, Math.min(1, opacity))
    return Qt.alpha(surfaceColor(background, 0.20, false), Math.min(0.96, opacity))
}

function accentForeground(accent) {
    return luminance(accent) >= 0.179 ? "#000000" : "#ffffff"
}
