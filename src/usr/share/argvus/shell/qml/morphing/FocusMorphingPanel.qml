pragma ComponentBehavior: Bound
import QtQuick
import "MorphingContrast.js" as Contrast
import QtQuick.Controls
import QtQuick.Layouts

FocusScope {
    id: root
    property var panelTheme: ({})
    property string initialPage: ""
    property bool focusOnOpen: true
    readonly property int preferredWidth: 940
    readonly property int preferredHeight: page === "timer" ? 640 : 620
    readonly property var snapshot: connection.snapshot ?? ({})
    readonly property var settings: snapshot.settings ?? ({})
    readonly property var config: settings.pomodoro ?? ({})
    property string page: "timer"
    property bool confirmingClear: false
    readonly property bool backendReady: connection.ready
    readonly property bool wideLayout: width >= 730
    signal closeRequested()
    signal backendFailed(bool wasReady)

    function label(key: string): string {
        return snapshot.labels?.[key] ?? ""
    }

    function preference(field: string, value: var): void {
        connection.send("preference", { field: field, value: value })
    }

    readonly property string currentPhase: snapshot.phase ?? ""
    onCurrentPhaseChanged: if (visible && activeFocus && currentPhase !== "") {
        const message = label("phase." + currentPhase)
        if (message !== "")
            Accessible.announce(message, Accessible.Polite)
    }

    function focusContent(): void {
        if (page === "timer")
            primary.forceActiveFocus()
        else
            (page === "history" ? historyTab : settingsTab).forceActiveFocus(Qt.TabFocusReason)
    }

    function showPage(name: string): void {
        confirmingClear = false
        page = name
        const viewport = scroll.contentItem as Flickable
        if (viewport)
            viewport.contentY = 0
        focusContent()
    }

    LayoutMirroring.enabled: snapshot.rtl === true
    LayoutMirroring.childrenInherit: true

    // ── Theme-aware color tokens ──────────────────────────────────────
    readonly property color morphingFill: Contrast.panelFill(panelTheme)
    readonly property bool lightTheme: Contrast.isLight(panelTheme)
    readonly property color foreground: Contrast.readableInk(panelTheme.time?.foreground ?? panelTheme.foreground ?? "white", lightTheme)
    readonly property color accentInk: Contrast.readableInk(accent, lightTheme)
    readonly property color accent: panelTheme.time?.focus ?? panelTheme.accent ?? "#8eb9c4"
    readonly property real elementRadius: Math.max(0, panelTheme.elementRadius ?? panelTheme.radius ?? 0)
    readonly property color accentForeground: Contrast.accentForeground(accent)
    readonly property color surface: Contrast.surfaceColor(panelTheme.time?.surface ?? panelTheme.systemBackground ?? "#30343b", 0.30, lightTheme)
    readonly property color subtle: Qt.alpha(foreground, 0.08)
    readonly property color divider: Qt.alpha(foreground, 0.24)
    readonly property color cardBackground: Qt.alpha(foreground, 0.10)
    readonly property color tabActive: Qt.rgba(accent.r, accent.g, accent.b, 0.18)
    readonly property color tabActiveBorder: Qt.rgba(accent.r, accent.g, accent.b, 0.35)

    palette.windowText: foreground
    palette.text: foreground
    palette.buttonText: foreground
    palette.highlight: accent
    palette.base: surface
    palette.button: surface

    Keys.onPressed: event => {
        if (event.key === Qt.Key_Escape) {
            if (confirmingClear)
                confirmingClear = false
            else if (page !== "timer")
                showPage("timer")
            else
                closeRequested()
        } else if (event.key === Qt.Key_Space && page === "timer") {
            connection.send("toggle")
        } else if (event.modifiers === Qt.ControlModifier) {
            switch (event.key) {
            case Qt.Key_Comma: showPage(page === "settings" ? "timer" : "settings"); break
            case Qt.Key_H: showPage(page === "history" ? "timer" : "history"); break
            case Qt.Key_W: closeRequested(); break
            case Qt.Key_Q: connection.send("quit"); break
            default: return
            }
        } else {
            return
        }
        event.accepted = true
    }

    MorphingClient {
        id: connection
        command: "focus"
        onReadyChanged: if (ready && root.focusOnOpen) root.focusContent()
        onFailed: root.backendFailed(ready)
        onQuitAccepted: root.closeRequested()
    }

    // ── Reusable inline components ────────────────────────────────────

    component PanelLabel: Label {
        color: root.palette.windowText
        wrapMode: Text.Wrap
        textFormat: Text.PlainText
    }

    // Icon label used in card section headers (e.g. "📊 Quick summary").
    component SectionIcon: Label {
        color: root.accent
        font.pixelSize: 15
        textFormat: Text.PlainText
    }

    // Boxed tabs echo the inverse-color selection used by ARGVUS TUI.
    component PillTab: Button {
        id: pill
        property bool accent: false
        leftPadding: 16
        rightPadding: 16
        topPadding: 5
        bottomPadding: 5
        background: Rectangle {
            radius: root.elementRadius
            color: pill.checked ? (pill.accent ? root.tabActive : root.subtle) : "transparent"
            border.width: pill.checked || pill.visualFocus ? 1 : 0
            border.color: pill.visualFocus || pill.checked ? root.accentInk : "transparent"
        }
        contentItem: Label {
            text: pill.text
            color: root.foreground
            font: pill.font
            horizontalAlignment: Text.AlignHCenter
            verticalAlignment: Text.AlignVCenter
            opacity: pill.checked ? 1 : 0.72
        }
    }

    // Theme geometry controls card corners: Sticky is square, while
    // Spaced follows the effective Control Center rounding setting.
    component InfoCard: Rectangle {
        default property alias content: cardColumn.data
        radius: root.elementRadius
        color: root.cardBackground
        border.color: root.divider
        border.width: 1
        Layout.fillWidth: true
        implicitHeight: cardColumn.implicitHeight + 28
        ColumnLayout {
            id: cardColumn
            anchors.fill: parent
            anchors.margins: 14
            spacing: 8
        }
    }

    // Key-value row inside a card: label on the left, value on the right.
    component StatRow: RowLayout {
        required property string icon
        required property string title
        required property string value
        Layout.fillWidth: true
        RowLayout {
            spacing: 6
            Layout.fillWidth: true
            Label {
                text: parent.parent.icon
                color: root.accent
                font.pixelSize: 13
                textFormat: Text.PlainText
            }
            PanelLabel {
                text: parent.parent.title
                Layout.fillWidth: true
                opacity: 0.82
            }
        }
        PanelLabel {
            text: parent.value
            horizontalAlignment: Text.AlignRight
            font.weight: Font.Medium
        }
    }

    // Styled action button used in the bottom row (Cancel / Start / Complete).
    component ActionButton: Button {
        id: actionBtn
        property bool primary: false
        leftPadding: 18
        rightPadding: 18
        topPadding: 7
        bottomPadding: 7
        background: Rectangle {
            radius: root.elementRadius
            color: actionBtn.primary ? root.accent : "transparent"
            border.color: actionBtn.primary ? root.accent : (actionBtn.visualFocus ? root.accent : root.divider)
            border.width: 1
            opacity: actionBtn.enabled ? 1 : 0.4
        }
        contentItem: Label {
            text: actionBtn.text
            color: actionBtn.primary ? root.accentForeground : root.foreground
            font.family: actionBtn.font.family
            font.pixelSize: actionBtn.font.pixelSize
            font.weight: actionBtn.primary ? Font.DemiBold : Font.Normal
            horizontalAlignment: Text.AlignHCenter
            verticalAlignment: Text.AlignVCenter
        }
    }

    component SettingNumber: RowLayout {
        required property string field
        required property string title
        required property int current
        property int minimum: 1
        property int maximum: 240
        Layout.fillWidth: true
        PanelLabel { text: parent.title; Layout.fillWidth: true }
        SpinBox {
            id: input
            Accessible.name: parent.title
            from: parent.minimum
            to: parent.maximum
            value: parent.current
            editable: true
            background: Rectangle {
                radius: root.elementRadius
                color: root.cardBackground
                border.color: input.visualFocus ? root.accent : root.divider
            }
            onValueModified: root.preference(parent.field, value)
        }
    }

    component SettingToggle: CheckBox {
        id: toggle
        required property string field
        required property bool current
        Layout.fillWidth: true
        checked: current
        indicator: Rectangle {
            implicitWidth: 18
            implicitHeight: 18
            x: toggle.mirrored ? toggle.width - width : 0
            y: toggle.topPadding + (toggle.availableHeight - height) / 2
                                    radius: root.elementRadius
            color: toggle.checked ? root.accent : "transparent"
            border.color: toggle.visualFocus || toggle.checked ? root.accent : root.divider
            Text {
                anchors.centerIn: parent
                visible: toggle.checked
                text: "✓"
                color: root.accentForeground
                font.pixelSize: 13
                font.bold: true
            }
        }
        contentItem: PanelLabel {
            text: toggle.text
            leftPadding: toggle.indicator.width + toggle.spacing
            verticalAlignment: Text.AlignVCenter
        }
        onToggled: root.preference(field, checked)
    }

    // ── Main scrollable content ───────────────────────────────────────

    ScrollView {
        id: scroll
        anchors.fill: parent
        anchors.margins: 20
        font.family: root.panelTheme.applicationFontFamily ?? root.panelTheme.fontFamily ?? "sans-serif"
        font.pixelSize: root.panelTheme.applicationFontSize ?? root.panelTheme.fontSize ?? 13
        contentWidth: availableWidth
        clip: true
        visible: connection.ready

        ColumnLayout {
            width: scroll.availableWidth
            spacing: 16

            // ── Header row: logo + title + navigation tabs ────────
            RowLayout {
                Layout.fillWidth: true
                spacing: 16

                // App title
                RowLayout {
                    spacing: 10
                    Layout.alignment: Qt.AlignLeft | Qt.AlignVCenter

                    Rectangle {
                        radius: root.elementRadius
                        color: root.accent
                        implicitWidth: brandName.implicitWidth + 16
                        implicitHeight: brandName.implicitHeight + 8
                        Layout.alignment: Qt.AlignVCenter
                        Label {
                            id: brandName
                            anchors.centerIn: parent
                            text: "ARGVUS"
                            color: root.accentForeground
                            font.bold: true
                            font.weight: Font.DemiBold
                            textFormat: Text.PlainText
                        }
                    }
                    PanelLabel {
                        text: "Focus"
                        font.pixelSize: 20
                        font.weight: Font.DemiBold
                        Layout.alignment: Qt.AlignVCenter
                    }
                }

                Item { Layout.fillWidth: true }

                // Top-level navigation pills
                Row {
                    id: navigation
                    spacing: 4
                    Layout.alignment: Qt.AlignRight | Qt.AlignVCenter
                    Layout.fillWidth: false
                    activeFocusOnTab: true

                    PillTab {
                        text: root.label("mode." + (root.snapshot.mode ?? "pomodoro"))
                        checked: root.page === "timer"
                        accent: true
                        onClicked: root.showPage("timer")
                    }
                    PillTab {
                        id: settingsTab
                        text: root.label("action.settings")
                        checked: root.page === "settings"
                        accent: true
                        onClicked: root.showPage("settings")
                    }
                    PillTab {
                        id: historyTab
                        text: root.label("action.history")
                        checked: root.page === "history"
                        accent: true
                        onClicked: root.showPage("history")
                    }
                }
            }

            // Thin accent divider below the header
            Rectangle { Layout.fillWidth: true; height: 1; color: root.divider }

            // ── Error / notice rows ───────────────────────────────
            PanelLabel {
                Layout.fillWidth: true
                visible: connection.error !== ""
                text: connection.error
            }

            RowLayout {
                visible: !!root.snapshot.notice
                PanelLabel { Layout.fillWidth: true; text: root.snapshot.notice?.[0] ?? "" }
                ActionButton {
                    text: root.label("action.dismiss")
                    onClicked: connection.send("dismiss_notice")
                }
            }

            // ── Timer page ────────────────────────────────────────
            RowLayout {
                visible: root.page === "timer"
                Layout.fillWidth: true
                spacing: 18
                readonly property bool started: root.snapshot.status === "running" || root.snapshot.status === "paused"
                readonly property bool onBreak: root.snapshot.phase !== "focus"
                id: timerPage

                // ── Left column: mode selector + ring + actions ───
                ColumnLayout {
                    Layout.fillWidth: true
                    Layout.minimumWidth: root.wideLayout ? 380 : 0
                    spacing: 12

                    // Mode sub-tabs (Pomodoro / Single session)
                    Row {
                        Layout.alignment: Qt.AlignHCenter
                        spacing: 4
                        Repeater {
                            model: ["pomodoro", "single"]
                            delegate: PillTab {
                                required property string modelData
                                text: root.label("mode." + modelData)
                                checked: root.snapshot.mode === modelData
                                enabled: !timerPage.started
                                onClicked: connection.send("mode", modelData)
                            }
                        }
                    }

                    // ── Timer ring ────────────────────────────────
                    Item {
                        Layout.alignment: Qt.AlignHCenter
                        Layout.preferredHeight: 240
                        Layout.preferredWidth: 240
                        Accessible.role: Accessible.ProgressBar
                        Accessible.name: root.label("a11y.ring")
                        Accessible.description: remaining.text + " · " + status.text

                        Canvas {
                            id: ring
                            anchors.fill: parent
                            readonly property real progress: root.snapshot.progress ?? 0
                            readonly property color phaseColor: root.snapshot.phase === "long_break" ? (root.panelTheme.time?.longBreak ?? root.accent)
                                : root.snapshot.phase === "short_break" ? (root.panelTheme.time?.shortBreak ?? root.accent) : root.accent
                            onProgressChanged: requestPaint()
                            onPhaseColorChanged: requestPaint()
                            onPaint: {
                                const ctx = getContext("2d")
                                ctx.clearRect(0, 0, width, height)

                                const lineWidth = 12
                                ctx.lineCap = "round"
                                const startAngle = -Math.PI / 2
                                const radius = width / 2 - lineWidth - 4

                                // Track ring (subtle background)
                                ctx.lineWidth = lineWidth
                                ctx.beginPath()
                                ctx.strokeStyle = Qt.rgba(phaseColor.r, phaseColor.g, phaseColor.b, 0.18)
                                ctx.arc(width / 2, height / 2, radius, 0, Math.PI * 2)
                                ctx.stroke()

                                // Progress arc
                                if (progress > 0) {
                                    ctx.lineWidth = lineWidth
                                    ctx.beginPath()
                                    ctx.strokeStyle = phaseColor
                                    ctx.arc(width / 2, height / 2, radius, startAngle, startAngle + progress * Math.PI * 2)
                                    ctx.stroke()
                                }
                            }
                        }

                        TextMetrics {
                            id: remainingMetrics
                            text: remaining.text
                            font.family: root.panelTheme.applicationFontFamily ?? root.panelTheme.fontFamily ?? "sans-serif"
                            font.pixelSize: 48
                            font.weight: Font.Light
                            font.letterSpacing: 2
                        }

                        ColumnLayout {
                            anchors.centerIn: parent
                            spacing: 2
                            PanelLabel {
                                id: remaining
                                Layout.alignment: Qt.AlignHCenter
                                Layout.maximumWidth: 180
                                text: root.snapshot.remaining ?? ""
                                wrapMode: Text.NoWrap
                                font.pixelSize: Math.max(28, Math.min(48,
                                    168 * 48 / Math.max(168, remainingMetrics.width)))
                                font.weight: Font.Light
                                font.letterSpacing: 1.5
                            }
                            PanelLabel {
                                id: status
                                Layout.alignment: Qt.AlignHCenter
                                text: root.label("status." + (root.snapshot.status ?? "ready"))
                                opacity: 0.7
                                font.pixelSize: 14
                            }
                        }
                    }

                    // ── Cycle indicator dots ──────────────────────
                    Row {
                        Layout.alignment: Qt.AlignHCenter
                        visible: root.snapshot.mode === "pomodoro"
                        spacing: 8
                        Repeater {
                            model: root.snapshot.cycle_length ?? 0
                            delegate: Rectangle {
                                required property int index
                                implicitWidth: 10
                                implicitHeight: 10
                                radius: 5
                                color: index < (root.snapshot.done ?? 0) ? root.accent : root.subtle
                                border.width: index < (root.snapshot.done ?? 0) ? 0 : 1
                                border.color: root.divider
                            }
                        }
                    }
                    PanelLabel {
                        Layout.alignment: Qt.AlignHCenter
                        text: root.snapshot.cycle ?? ""
                        font.pixelSize: 12
                        opacity: 0.7
                    }

                    // ── Action buttons ────────────────────────────
                    RowLayout {
                        Layout.alignment: Qt.AlignHCenter
                        spacing: 10
                        ActionButton {
                            text: root.label("action.cancel")
                            enabled: timerPage.started
                            onClicked: connection.send("cancel")
                        }
                        ActionButton {
                            id: primary
                            primary: true
                            text: root.label(root.snapshot.status === "running" ? "action.pause"
                                : root.snapshot.status === "paused" ? "action.resume"
                                : timerPage.onBreak ? "action.start_break" : "action.start_focus")
                            onClicked: connection.send("toggle")
                        }
                        ActionButton {
                            text: root.label(timerPage.onBreak ? "action.skip_break" : "action.complete")
                            enabled: timerPage.started || timerPage.onBreak
                            onClicked: connection.send(timerPage.onBreak ? "skip_break" : "complete")
                        }
                    }

                    PanelLabel {
                        Layout.alignment: Qt.AlignHCenter
                        text: root.snapshot.today ?? ""
                        opacity: 0.65
                        font.pixelSize: 12
                    }
                }

                // ── Vertical divider ──────────────────────────────
                Rectangle { width: 1; Layout.fillHeight: true; color: root.divider; visible: root.wideLayout }

                // ── Right column: info cards ──────────────────────
                ColumnLayout {
                    visible: root.wideLayout
                    Layout.preferredWidth: 290
                    Layout.alignment: Qt.AlignTop
                    spacing: 14

                    // Quick summary card
                    InfoCard {
                        RowLayout {
                            spacing: 6
                            SectionIcon { text: "󰄬" }
                            PanelLabel { text: root.label("history.title"); font.weight: Font.DemiBold; font.pixelSize: 14 }
                        }
                        Rectangle { Layout.fillWidth: true; height: 1; color: root.divider }

                        StatRow { icon: "☑"; title: root.label("status.ready"); value: root.snapshot.today ?? "" }
                        StatRow { icon: "⏱"; title: root.label("phase.focus"); value: root.snapshot.total ?? "" }
                        StatRow { icon: "◎"; title: root.label("action.complete"); value: root.snapshot.cycle ?? "" }

                        // Mini progress bar
                        Rectangle {
                            Layout.fillWidth: true
                            height: 6
                            radius: root.elementRadius
                            color: root.subtle
                            Rectangle {
                                width: parent.width * Math.max(0, Math.min(1, root.snapshot.progress ?? 0))
                                height: parent.height
                                radius: parent.radius
                                color: root.accent
                                Behavior on width { NumberAnimation { duration: 300; easing.type: Easing.OutCubic } }
                            }
                        }
                    }

                    // Session details card
                    InfoCard {
                        RowLayout {
                            spacing: 6
                            SectionIcon { text: "󰋼" }
                            PanelLabel { text: root.label("action.settings"); font.weight: Font.DemiBold; font.pixelSize: 14 }
                        }
                        Rectangle { Layout.fillWidth: true; height: 1; color: root.divider }

                        StatRow {
                            icon: ""; title: "Mode"
                            value: root.label("mode." + (root.snapshot.mode ?? "pomodoro"))
                        }
                        StatRow {
                            icon: ""; title: root.label("settings.focus_minutes")
                            value: (root.config.focus_minutes ?? 25) + " min"
                        }
                        StatRow {
                            icon: ""; title: root.label("settings.short_break_minutes")
                            value: (root.config.short_break_minutes ?? 5) + " min"
                        }
                        StatRow {
                            icon: ""; title: root.label("settings.sessions_before_long_break")
                            value: String(root.config.sessions_before_long_break ?? 4)
                        }
                    }

                    // Presets card
                    InfoCard {
                        RowLayout {
                            spacing: 6
                            SectionIcon { text: "󰓦" }
                            PanelLabel { text: root.label("settings.preset"); font.weight: Font.DemiBold; font.pixelSize: 14 }
                        }
                        Rectangle { Layout.fillWidth: true; height: 1; color: root.divider }
                        Repeater {
                            model: ["classic", "extended", "deep"]
                            delegate: PillTab {
                                required property string modelData
                                Layout.fillWidth: true
                                text: root.label("preset." + modelData)
                                checked: root.snapshot.preset === modelData
                                onClicked: root.preference("preset", modelData)
                                background: Rectangle {
                                    radius: root.elementRadius
                                    color: parent.checked ? root.tabActive : "transparent"
                                    border.color: parent.checked ? root.tabActiveBorder : "transparent"
                                    border.width: parent.checked ? 1 : 0
                                }
                            }
                        }
                        PillTab {
                            Layout.fillWidth: true
                            text: root.label("preset.custom")
                            checked: root.snapshot.preset === "custom"
                            onClicked: root.showPage("settings")
                        }
                    }
                }
            }

            // ── Settings page ─────────────────────────────────────
            ColumnLayout {
                visible: root.page === "settings"
                Layout.fillWidth: true
                spacing: 10
                PanelLabel { text: root.label("settings.preset"); font.weight: Font.DemiBold }
                Flow {
                    Layout.fillWidth: true
                    spacing: 6
                    Repeater {
                        model: ["classic", "extended", "deep", "custom"]
                        delegate: PillTab {
                            required property string modelData
                            text: root.label("preset." + modelData)
                            checked: root.snapshot.preset === modelData
                            enabled: modelData !== "custom"
                            onClicked: root.preference("preset", modelData)
                        }
                    }
                }
                PanelLabel { text: root.label("settings.section.durations"); font.weight: Font.DemiBold }
                SettingNumber { field: "focus_minutes"; title: root.label("settings.focus_minutes"); current: root.config.focus_minutes ?? 25 }
                SettingNumber { field: "short_break_minutes"; title: root.label("settings.short_break_minutes"); current: root.config.short_break_minutes ?? 5 }
                SettingNumber { field: "long_break_minutes"; title: root.label("settings.long_break_minutes"); current: root.config.long_break_minutes ?? 15 }
                SettingNumber { field: "single_session_minutes"; title: root.label("settings.single_minutes"); current: root.config.single_session_minutes ?? 45 }
                PanelLabel { text: root.label("settings.section.cycle"); font.weight: Font.DemiBold }
                SettingNumber {
                    field: "sessions_before_long_break"
                    title: root.label("settings.sessions_before_long_break")
                    current: root.config.sessions_before_long_break ?? 4
                    maximum: 12
                }
                SettingToggle { field: "auto_start_breaks"; text: root.label("settings.auto_start_breaks"); current: root.config.auto_start_breaks === true }
                SettingToggle { field: "auto_start_focus"; text: root.label("settings.auto_start_focus"); current: root.config.auto_start_focus === true }
                PanelLabel { text: root.label("settings.section.alerts"); font.weight: Font.DemiBold }
                SettingToggle { field: "notifications"; text: root.label("settings.notifications"); current: root.settings.notifications === true }
                SettingToggle { field: "sounds"; text: root.label("settings.sounds"); current: root.settings.sounds === true }
                SettingNumber { field: "volume"; title: root.label("settings.volume"); current: root.settings.volume ?? 70; minimum: 0; maximum: 100 }
                ActionButton { text: root.label("action.test_sound"); onClicked: connection.send("test_sound") }
            }

            // ── History page ──────────────────────────────────────
            ColumnLayout {
                visible: root.page === "history"
                Layout.fillWidth: true
                spacing: 10
                PanelLabel { Layout.fillWidth: true; text: root.snapshot.today ?? "" }
                PanelLabel { Layout.fillWidth: true; text: root.snapshot.total ?? "" }
                PanelLabel { text: root.label("history.recent_title"); font.weight: Font.DemiBold }
                PanelLabel { visible: !root.snapshot.recent?.length; text: root.label("history.empty") }
                Repeater {
                    model: root.page === "history" ? root.snapshot.recent ?? [] : []
                    delegate: RowLayout {
                        required property var modelData
                        Layout.fillWidth: true
                        PanelLabel { Layout.fillWidth: true; text: parent.modelData.when }
                        PanelLabel {
                            text: parent.modelData.length + (parent.modelData.early ? " · " + root.label("history.early") : "")
                        }
                    }
                }
                ActionButton {
                    visible: !root.confirmingClear && (root.snapshot.recent?.length ?? 0) > 0
                    text: root.label("action.clear_history")
                    onClicked: {
                        root.confirmingClear = true
                        cancelClear.forceActiveFocus()
                    }
                }
                PanelLabel { visible: root.confirmingClear; text: root.label("history.clear.confirm"); font.weight: Font.DemiBold }
                PanelLabel { Layout.fillWidth: true; visible: root.confirmingClear; text: root.label("history.clear.detail") }
                RowLayout {
                    visible: root.confirmingClear
                    spacing: 10
                    ActionButton {
                        id: cancelClear
                        text: root.label("action.cancel")
                        onClicked: root.confirmingClear = false
                    }
                    ActionButton {
                        primary: true
                        text: root.label("action.clear_history")
                        onClicked: {
                            connection.send("clear_history", true)
                            root.confirmingClear = false
                        }
                    }
                }
            }
        }
    }
}
