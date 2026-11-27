import QtQuick

PanelContent {
    id: root
    embedded: true
    rightToLeft: selectedLocale === "ar" || selectedLocale === "ur-PK"
    // The Morphing host uses this color in its existing outline. Use the
    // Control Panel palette so its cards and text match the backdrop.
    readonly property color morphingFill: {
        const background = Theme.bgPanel
        const coverage = Theme.controlPanelTransparencyState === "disabled" ? 1
            : Math.min(0.96, Math.max(0.90, 0.96 - Theme.controlPanelTransparency * 0.0006))
        return Qt.alpha(background, coverage)
    }
    readonly property string selectedLocale: localeProvider.selectedLocale

    function reloadTheme(): void { Theme.reloadTheme() }
    function reloadCards(): void { root.loadCards() }
    function reloadLocale(): void { localeProvider.reload() }

    LocaleProvider { id: localeProvider }
}
