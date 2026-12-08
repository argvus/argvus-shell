import QtQuick
import QtTest
import "../src/usr/share/argvus/shell/qml/morphing/MorphingContrast.js" as Contrast

TestCase {
    name: "MorphingContrast"

    function test_lightBackgroundStaysLight() {
        const theme = { background: "#C0C0C0", opacity: 1 }
        verify(Contrast.isLight(theme))
        verify(Qt.colorEqual(Contrast.panelFill(theme), "#C0C0C0"))
        verify(Qt.colorEqual(Contrast.surfaceColor("#DFDFDF", 0.30, true), "#DFDFDF"))
        verify(Qt.colorEqual(Contrast.readableInk("#000000", true), "#000000"))
        verify(Qt.colorEqual(Contrast.readableInk("#000080", true), "#000080"))
    }

    function test_paleAccentIsDarkenedOnLightBackground() {
        verify(Contrast.luminance(Contrast.readableInk("#FAA2CA", true)) <= 0.12)
    }

    function test_darkBackgroundKeepsDarkTreatment() {
        const theme = { background: "#1E1E2E", opacity: 0.85 }
        verify(!Contrast.isLight(theme))
        const fill = Contrast.panelFill(theme)
        verify(Math.max(fill.r, fill.g, fill.b) <= 0.201)
        fuzzyCompare(fill.a, 0.90, 0.01)
        verify(Math.max(Contrast.surfaceColor("#808080", 0.30, false).r, 0) <= 0.301)
        const ink = Contrast.readableInk("#000080", false)
        verify(Math.min(ink.r, ink.g, ink.b) >= 0.71)
    }
}
