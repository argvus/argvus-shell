pragma ComponentBehavior: Bound
import QtQuick
import Quickshell
import "../shared/components"

Item {
    id: root
    required property int barHeight
    required property bool bottomBar
    required property bool windowActive
    readonly property bool activatingKeyboard: keyboardGrace.running
    readonly property bool externalKeyboard: panelContent?.choosingFile === true
    property bool focusedOnce: false
    property bool pointerOpenedCalendar: false
    property real lastCalendarDismissal: 0
    property int presentationId: 0
    readonly property var panelContent: panelLoader.item
    readonly property string currentPage: panelContent?.page ?? ""
    property string previousCalendarPage: ""
    readonly property bool calendarDismissalPaused: panelKind === "taskbar-calendar"
        && (calendarSettingsGrace.running || panelContent?.auxiliaryFocus === true)

    onCurrentPageChanged: {
        if (panelOpen && panelKind === "taskbar-calendar") {
            if (currentPage === "settings" || (previousCalendarPage === "settings" && currentPage === "calendar"))
                calendarSettingsGrace.restart()
            previousCalendarPage = currentPage
        }
    }
    onCalendarDismissalPausedChanged: updatePointerDismissal()

    Timer {
        id: calendarSettingsGrace
        interval: 3000
    }

    readonly property bool ready: !!panelContent && (controlPanelOpen || panelContent.backendReady === true)

    onWindowActiveChanged: {
        if (!panelOpen)
            return
        if (windowActive) {
            focusedOnce = true
            if (takePanelFocus)
                Qt.callLater(root.focusPanel)
        } else if (panelKind === "taskbar-calendar" && focusedOnce && !pointerOpenedCalendar && !activatingKeyboard
                   && !panelHover.hovered && !calendarDismissalPaused) {
            lastCalendarDismissal = Date.now()
            closePanel()
        }
    }

    Timer {
        id: keyboardGrace
        interval: root.panelKind === "taskbar-calendar" ? 800 : 180
    }
    required property var theme
    required property color backgroundColor
    required property int screenHeight
    required property int oppositeGap
    readonly property int tooltipCapacity: Math.ceil(fontSize * 9 + 24)
    readonly property int capacity: Math.max(tooltipCapacity, screenHeight - barHeight - oppositeGap + 4)
    property bool panelOpen: false
    property real panelDepth: panelOpen && !externalKeyboard && (panelKind !== "clock" || ready) ? Math.min(Math.max(0, capacity - 4),
        panelContent?.preferredHeight ?? capacity - 4) : 0
    property string panelKind: ""
    property string initialPage: ""
    property url contentSource
    signal loadFailed(string kind)
    signal backendFailed(string kind, bool wasReady)
    signal focusHovered(TaskbarButton button)
    signal clockHovered(TaskbarButton button)
    signal calendarHovered(TaskbarButton button)
    signal projectsHovered(TaskbarButton button)
    signal projectSelected(string name)
    property var projectEntries: []
    property bool calendarHoverEnabled: false
    readonly property bool controlPanelOpen: panelOpen && panelKind === "sidebar"
    property bool panelLoaded: false
    property bool takePanelFocus: true
    readonly property alias panelInput: panelMask
    readonly property bool panelVisible: panelOpen || panelDepth > 0.5
    readonly property url controlPanelSource: Qt.resolvedUrl("../control-panel/EmbeddedPanel.qml")

    function openPanel(button: TaskbarButton, fromShortcut = false): void {
        showContent(button, "sidebar", controlPanelSource, "", fromShortcut)
    }

    function showContent(button: TaskbarButton, kind: string, source: url, page: string, fromShortcut: bool, takeFocus = true): void {
        if (!button?.visible || button.width <= 0)
            return
        presentationId++
        openDelay.stop()
        closeDelay.stop()
        panelCloseDelay.stop()
        shortcutGraceTimer.stop()
        candidate = null
        target = button
        panelKind = kind
        initialPage = page
        takePanelFocus = takeFocus
        pointerOpenedCalendar = kind === "taskbar-calendar" && !takeFocus
        contentSource = source
        opening = false
        focusedOnce = windowActive
        panelOpen = true
        panelLoaded = true
        if (takeFocus)
            keyboardGrace.restart()
        else
            keyboardGrace.stop()
        if (kind !== "sidebar" && kind !== "taskbar-calendar")
            updatePointerDismissal()
        else if (kind === "sidebar" && fromShortcut && !panelHover.hovered && !button.hovered)
            shortcutGraceTimer.restart()
        releaseButtonFocus()
        if (takePanelFocus)
            focusPanel()
    }

    // The bar only has keyboard focus while a panel is open. A button that kept
    // the focus would show its focus border the next time the window activates.
    function releaseButtonFocus(): void {
        root.forceActiveFocus(Qt.OtherFocusReason)
    }

    function closePanel(): void {
        openDelay.stop(); closeDelay.stop(); panelCloseDelay.stop(); shortcutGraceTimer.stop()
        keyboardGrace.stop()
        calendarSettingsGrace.stop()
        previousCalendarPage = ""
        panelOpen = false
        releaseButtonFocus()
        if (panelKind !== "sidebar")
            panelLoaded = false
        pointerOpenedCalendar = false
    }

    function updatePointerDismissal(): void {
        if (panelKind === "sidebar" || (panelKind === "taskbar-calendar" && !pointerOpenedCalendar))
            return
        if (panelOpen && !calendarDismissalPaused && !panelHover.hovered && !target?.hovered)
            panelCloseDelay.restart()
        else
            panelCloseDelay.stop()
    }

    function togglePanel(button: TaskbarButton): void {
        if (controlPanelOpen)
            closePanel()
        else
            openPanel(button, true)
    }

    function requestPage(page: string): void {
        if (panelKind === "clock" && page !== "") {
            initialPage = page
            panelContent?.showPage(page)
        }
    }

    function activatePanelKeyboard(): void {
        takePanelFocus = true
        keyboardGrace.restart()
        focusPanel()
        updatePointerDismissal()
    }

    function focusPanel(): void {
        if (panelOpen && takePanelFocus && panelContent)
            panelContent.focusContent()
    }

    function reloadTheme(): void {
        if (panelKind === "sidebar" && panelContent)
            panelContent.reloadTheme()
    }

    function reloadCards(): void {
        if (panelKind === "sidebar" && panelContent)
            panelContent.reloadCards()
    }

    function reloadLocale(): void {
        if (panelKind === "sidebar" && panelContent)
            panelContent.reloadLocale()
    }

    readonly property int fontSize: theme.fontSize ?? 13
    readonly property bool animated: theme.animations !== false
    property TaskbarButton target: null
    property TaskbarButton candidate: null
    property bool opening: false
    readonly property bool shown: !panelVisible && opening && !!target?.tooltip.trim()
    readonly property int duration: shown ? (depth > 0 ? 200 : 180) : 150
    readonly property real desiredWidth: Math.min(Math.max(0, width - 40), (panelVisible ? (panelContent?.preferredWidth ?? 350) : Math.min(360, Math.max(180, tooltip.implicitWidth + 24))))
    readonly property real edgeInset: Math.max(0, theme.radius ?? 0) + 16
    property real center: {
        if (!target)
            return width / 2;
        let x = target.width / 2;
        for (let item = target; item; item = item.parent)
            x += item.x;
        const inset = Math.min(width / 2, desiredWidth / 2 + edgeInset);
        return Math.max(inset, Math.min(width - inset, x));
    }
    property real span: shown || (panelOpen && !externalKeyboard) ? desiredWidth : 0
    property real depth: panelVisible ? panelDepth : (shown ? Math.min(tooltipCapacity - 2, tooltip.implicitHeight + 24) : 0)
    property real neck: shown || (panelOpen && !externalKeyboard) ? 13 : 0

    function hoverChanged(button: TaskbarButton): void {
        if (panelOpen) {
            if (target === button) {
                updatePointerDismissal();
            } else if (button.hovered && button.visible) {
                closeDelay.stop();
                panelCloseDelay.stop();
                candidate = button;
                openDelay.restart();
            } else if (candidate === button) {
                candidate = null;
                openDelay.stop();
            }
            return;
        }
        if (button.styleKey === "sidebar") {
            if (button.hovered && button.visible) {
                closeDelay.stop();
                panelCloseDelay.stop();
                shortcutGraceTimer.stop();
                if (!panelOpen) {
                    candidate = button;
                    openDelay.restart();
                }
            } else {
                if (candidate === button) {
                    openDelay.stop();
                    candidate = null;
                }
                if (panelOpen && !panelHover.hovered && !shortcutGraceTimer.running)
                    panelCloseDelay.restart();
            }
            return;
        }
        if (button.hovered && button.visible) {
            closeDelay.stop();
            candidate = button;
            if (opening && !["clock", "projects"].includes(button.styleKey))
                target = button;
            else {
                if (button.styleKey === "clock")
                    opening = false;
                openDelay.restart();
            }
        } else {
            if (candidate === button) {
                openDelay.stop();
                candidate = null;
            }
            if (target === button)
                closeDelay.restart();
        }
    }

    function invalidate(button: TaskbarButton): void {
        dismiss(button)
        if (target === button) {
            closePanel()
            target = null
        }
    }

    function dismiss(button: TaskbarButton): void {
        if (candidate === button) {
            candidate = null;
            openDelay.stop();
        }
        if (target === button) {
            closeDelay.stop();
            opening = false;
        }
    }

    Timer {
        id: openDelay
        interval: root.candidate?.styleKey === "clock" ? 60 : 120
        onTriggered: {
            if (root.candidate?.hovered && root.candidate.visible) {
                if (root.candidate.styleKey === "sidebar") {
                    root.openPanel(root.candidate, false);
                } else if (root.candidate.styleKey === "focus") {
                    root.focusHovered(root.candidate);
                } else if (root.candidate.styleKey === "clock") {
                    root.clockHovered(root.candidate);
                } else if (root.candidate.styleKey === "date" && root.calendarHoverEnabled) {
                    root.calendarHovered(root.candidate);
                } else if (root.candidate.styleKey === "projects") {
                    root.projectsHovered(root.candidate);
                } else {
                    if (root.panelOpen)
                        root.closePanel();
                    root.target = root.candidate;
                    root.opening = true;
                }
            }
        }
    }

    Timer {
        id: closeDelay
        interval: 45
        onTriggered: root.opening = false
    }

    Timer {
        id: panelCloseDelay
        interval: root.panelKind === "sidebar" ? 180
            : (["focus", "clock", "taskbar-calendar"].includes(root.panelKind))
                && !root.takePanelFocus ? 80 : 5000
        onTriggered: {
            if (root.panelOpen && !root.calendarDismissalPaused && !shortcutGraceTimer.running && !panelHover.hovered && !root.target?.hovered)
                root.closePanel();
        }
    }

    Timer {
        id: shortcutGraceTimer
        interval: 5000
        onTriggered: {
            if (root.panelOpen && !panelHover.hovered && !root.target?.hovered)
                root.closePanel();
        }
    }

    Behavior on panelDepth {
        enabled: root.animated
        NumberAnimation { duration: root.panelOpen ? 200 : 150; easing.type: Easing.OutCubic }
    }

    Behavior on center {
        enabled: root.animated && root.depth > 0
        NumberAnimation { duration: 200; easing.type: Easing.OutCubic }
    }
    Behavior on span {
        enabled: root.animated
        NumberAnimation { duration: root.duration; easing.type: Easing.OutCubic }
    }
    Behavior on depth {
        enabled: root.animated && !root.panelVisible
        NumberAnimation { duration: root.duration; easing.type: Easing.OutCubic }
    }
    Behavior on neck {
        enabled: root.animated
        NumberAnimation { duration: root.duration; easing.type: Easing.OutCubic }
    }

    MorphingBackground {
        anchors.fill: parent
        barHeight: root.barHeight
        flipped: root.bottomBar
        center: root.center
        span: root.span
        depth: root.depth
        neck: root.neck
        corner: root.theme.radius ?? 0
        stroke: root.theme.borderWidth ?? 1
        borderColor: root.theme.accent ?? "transparent"
        panelFillColor: root.panelOpen
            ? (root.panelContent?.morphingFill ?? "transparent") : "transparent"
        fillColor: Qt.rgba(root.backgroundColor.r, root.backgroundColor.g, root.backgroundColor.b, root.theme.opacity ?? 0.85)
    }

    Item {
        x: root.center - root.span / 2
        y: root.bottomBar ? root.capacity - root.depth : root.barHeight
        width: root.span
        height: root.depth
        clip: true

        Text {
            id: tooltip
            x: 12
            y: 12
            width: Math.max(1, root.desiredWidth - 24)
            textFormat: Text.PlainText
            elide: Text.ElideRight
            maximumLineCount: 6
            wrapMode: Text.Wrap
            visible: !root.panelVisible
            opacity: root.shown && root.depth > 14 ? 1 : 0
            color: root.theme.foreground ?? "white"
            font.family: root.theme.fontFamily ?? "IBM Plex Mono"
            font.pixelSize: root.fontSize
            text: root.target?.tooltip ?? ""
            Behavior on opacity {
                enabled: root.animated
                NumberAnimation { duration: 100 }
            }
        }
    }

    Item {
        id: panelMask
        x: root.center - root.span / 2 + 3
        y: root.bottomBar ? root.capacity - root.depth + 3 : root.barHeight + 3
        width: root.panelOpen && !root.externalKeyboard ? Math.max(0, root.span - 6) : 0
        height: root.panelOpen && !root.externalKeyboard ? Math.max(0, root.depth - 6) : 0
    }

    Item {
        id: panelArea
        visible: !root.externalKeyboard
        x: root.center - root.span / 2 + 3
        y: root.bottomBar ? root.capacity - root.depth + 3 : root.barHeight + 3
        width: root.panelVisible ? Math.max(0, root.span - 6) : 0
        height: root.panelVisible ? Math.max(0, root.depth - 6) : 0
        clip: true
        HoverHandler {
            id: panelHover
            onHoveredChanged: {
                if (root.panelKind !== "sidebar") {
                    root.updatePointerDismissal();
                } else if (hovered) {
                    shortcutGraceTimer.stop();
                    panelCloseDelay.stop();
                } else if (root.panelOpen && !shortcutGraceTimer.running && !root.target?.hovered) {
                    panelCloseDelay.restart();
                }
            }
        }
        Loader {
            id: panelLoader
            width: Math.max(1, root.desiredWidth - 6)
            height: Math.max(1, Math.min(root.capacity - 10, (root.panelContent?.preferredHeight ?? root.capacity) - 6))
            active: root.panelLoaded
            source: root.contentSource
            visible: root.panelVisible
            onLoaded: {
                const content = root.panelContent
                if (root.panelKind === "sidebar")
                    content.sidebarVisible = Qt.binding(() => root.controlPanelOpen)
                else {
                    content.panelTheme = Qt.binding(() => root.theme)
                    content.initialPage = Qt.binding(() => root.initialPage)
                    if (root.panelKind === "projects")
                        content.entries = Qt.binding(() => root.projectEntries)
                    if (["focus", "clock", "taskbar-calendar", "projects"].includes(root.panelKind))
                        content.panelCapacity = Qt.binding(() => root.capacity - 10)
                    if (["focus", "clock", "taskbar-calendar", "projects"].includes(root.panelKind))
                        content.focusOnOpen = Qt.binding(() => root.takePanelFocus)
                }
                if (root.panelOpen && root.takePanelFocus)
                    content.focusContent()
            }
            onStatusChanged: if (status === Loader.Error) {
                console.warn("Cannot load taskbar panel:", source)
                const kind = root.panelKind
                const id = root.presentationId
                Qt.callLater(() => {
                    if (status === Loader.Error && root.presentationId === id) {
                        root.closePanel()
                        root.panelLoaded = false
                        root.loadFailed(kind)
                    }
                })
            }
            Connections {
                target: panelLoader.item
                ignoreUnknownSignals: true
                function onCloseRequested(): void { root.closePanel() }
                function onProjectSelected(name: string): void { root.projectSelected(name) }
                function onKeyboardRequested(): void {
                    if (root.panelOpen) {
                        keyboardGrace.restart()
                        root.focusPanel()
                    }
                }
                function onBackendFailed(wasReady: bool): void {
                    const kind = root.panelKind
                    const id = root.presentationId
                    Qt.callLater(() => {
                        if (root.panelOpen && root.presentationId === id) {
                            root.closePanel()
                            root.backendFailed(kind, wasReady)
                        }
                    })
                }
            }
        }
    }
}
