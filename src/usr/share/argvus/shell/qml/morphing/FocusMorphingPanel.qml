pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

FocusScope {
    id: root
    property var panelTheme: ({})
    property string initialPage: ""
    property bool focusOnOpen: true
    property int panelCapacity: 640
    readonly property int preferredWidth: 940
    readonly property int preferredHeight: Math.min(content.preferredHeight, Math.max(1, panelCapacity))
    readonly property color morphingFill: look.panelFill
    readonly property var snapshot: connection.snapshot ?? ({})
    readonly property var settings: snapshot.settings ?? ({})
    readonly property var config: settings.pomodoro ?? ({})
    property string page: "timer"
    property bool confirmingClear: false
    readonly property bool backendReady: connection.ready
    readonly property bool wideLayout: width >= 730
    readonly property string mode: snapshot.mode ?? "pomodoro"
    readonly property string status: snapshot.status ?? "ready"
    readonly property bool started: status === "running" || status === "paused"
    readonly property bool onBreak: currentPhase !== "focus"
    readonly property int dailyGoal: settings.daily_goal ?? 0
    // A backend from before these additions sends none of them.
    readonly property bool hasStatistics: snapshot.week !== undefined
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
            header.focusTab(page)
    }

    function showPage(name: string): void {
        confirmingClear = false
        page = name
        content.scrollToTop()
        focusContent()
    }

    function cancelClear(): void {
        confirmingClear = false
        clearHistory.forceActiveFocus(Qt.TabFocusReason)
    }

    LayoutMirroring.enabled: snapshot.rtl === true
    LayoutMirroring.childrenInherit: true

    Keys.onPressed: event => {
        if (event.key === Qt.Key_Escape) {
            if (confirmingClear)
                cancelClear()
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

    PanelStyle { id: look; theme: root.panelTheme }

    MorphingClient {
        id: connection
        command: "focus"
        onReadyChanged: if (ready && root.focusOnOpen) root.focusContent()
        onFailed: root.backendFailed(ready)
        onQuitAccepted: root.closeRequested()
    }

    component SettingNumber: PanelNumber {
        required property string field
        ui: look
        minimum: 1
        maximum: 240
        onEdited: number => root.preference(field, number)
    }

    component SettingSwitch: PanelSwitch {
        required property string field
        required property bool current
        ui: look
        checked: current
        onToggled: root.preference(field, checked)
    }

    component Presets: ColumnLayout {
        Layout.fillWidth: true
        spacing: 6
        Repeater {
            model: ["classic", "extended", "deep"]
            delegate: PanelButton {
                required property string modelData
                ui: look
                Layout.fillWidth: true
                text: root.label("preset." + modelData)
                selected: root.snapshot.preset === modelData
                onClicked: root.preference("preset", modelData)
            }
        }
        PanelButton {
            ui: look
            Layout.fillWidth: true
            glyph: "\uf013"
            text: root.label("preset.custom")
            selected: root.snapshot.preset === "custom"
            // Custom lengths are set on the settings page.
            onClicked: if (root.page !== "settings") root.showPage("settings")
        }
    }

    component Goal: ColumnLayout {
        Layout.fillWidth: true
        visible: root.hasStatistics && root.dailyGoal > 0
        spacing: 6
        RowLayout {
            PanelLabel { ui: look; Layout.fillWidth: true; text: root.label("stats.goal") }
            PanelLabel { ui: look; text: (root.snapshot.today_sessions ?? 0) + " / " + root.dailyGoal; font.weight: Font.DemiBold }
        }
        PanelProgressBar {
            ui: look
            value: Math.min(1, (root.snapshot.today_sessions ?? 0) / Math.max(1, root.dailyGoal))
            Accessible.name: root.label("stats.goal")
        }
    }

    component Streak: RowLayout {
        Layout.fillWidth: true
        visible: root.hasStatistics
        spacing: 8
        Label { text: "\uf06d"; color: look.accentInk; font.family: look.iconFont; font.pixelSize: look.fontSize }
        PanelLabel { ui: look; Layout.fillWidth: true; text: root.label("stats.streak") }
        PanelLabel { ui: look; text: root.snapshot.streak ?? ""; font.weight: Font.DemiBold }
    }

    PanelPage {
        id: content
        ui: look
        visible: connection.ready

        PanelHeader {
            id: header
            ui: look
            title: "Focus"
            subtitle: root.snapshot.today ?? ""
            labels: root.snapshot.labels ?? {}
            currentPage: root.page
            tabs: [
                { page: "timer", glyph: "\uf017", key: "mode." + root.mode },
                { page: "history", glyph: "\uf080", key: "action.history" },
                { page: "settings", glyph: "\uf013", key: "action.settings" }
            ]
            onPageRequested: page => root.showPage(page)
        }

        PanelNotice { ui: look; warning: true; message: connection.error }
        PanelNotice {
            ui: look
            message: root.snapshot.notice?.[0] ?? ""
            dismissLabel: root.label("action.dismiss")
            onDismissed: connection.send("dismiss_notice")
        }

        GridLayout {
            visible: root.page === "timer"
            Layout.fillWidth: true
            columns: root.wideLayout ? 2 : 1
            columnSpacing: 14
            rowSpacing: 14

            PanelCard {
                ui: look
                Layout.fillHeight: true

                PanelFlow {
                    Accessible.role: Accessible.Grouping
                    Accessible.name: root.label("a11y.mode")
                    Repeater {
                        model: ["pomodoro", "single"]
                        delegate: PanelButton {
                            required property string modelData
                            ui: look
                            text: root.label("mode." + modelData)
                            selected: root.mode === modelData
                            enabled: !root.started
                            onClicked: connection.send("mode", modelData)
                        }
                    }
                }

                Item { Layout.fillHeight: true }

                ProgressRing {
                    ui: look
                    progress: root.snapshot.progress ?? 0
                    ringColor: look.phaseColor(root.currentPhase)
                    time: root.snapshot.remaining ?? ""
                    caption: [root.label("phase." + root.currentPhase), root.label("status." + root.status)].filter(Boolean).join("\n")
                    Accessible.name: root.label("a11y.ring")
                }

                Row {
                    Layout.alignment: Qt.AlignHCenter
                    visible: root.mode === "pomodoro"
                    spacing: 8
                    Repeater {
                        model: root.snapshot.cycle_length ?? 0
                        delegate: Rectangle {
                            required property int index
                            readonly property bool done: index < (root.snapshot.done ?? 0)
                            implicitWidth: 10
                            implicitHeight: 10
                            radius: Math.min(5, look.radius)
                            color: done ? look.accent : "transparent"
                            border.width: 1
                            border.color: done ? look.accentInk : look.strongBorder
                        }
                    }
                }
                PanelLabel {
                    ui: look
                    muted: true
                    Layout.fillWidth: true
                    horizontalAlignment: Text.AlignHCenter
                    text: root.snapshot.cycle ?? ""
                }

                Item { Layout.fillHeight: true }

                PanelFlow {
                    spacing: 8
                    PanelButton {
                        ui: look
                        glyph: "\uf00d"
                        text: root.label("action.cancel")
                        enabled: root.started
                        onClicked: connection.send("cancel")
                    }
                    PanelButton {
                        id: primary
                        ui: look
                        primary: true
                        focus: true
                        glyph: root.status === "running" ? "\uf04c" : "\uf04b"
                        text: root.label(root.status === "running" ? "action.pause"
                            : root.status === "paused" ? "action.resume"
                            : root.onBreak ? "action.start_break" : "action.start_focus")
                        onClicked: connection.send("toggle")
                    }
                    PanelButton {
                        ui: look
                        visible: !!root.snapshot.extend
                        text: root.snapshot.extend?.label ?? ""
                        enabled: root.started
                        Accessible.name: root.snapshot.extend?.description ?? ""
                        onClicked: connection.send("extend")
                    }
                    PanelButton {
                        ui: look
                        glyph: root.onBreak ? "\uf051" : "\uf00c"
                        text: root.label(root.onBreak ? "action.skip_break" : "action.complete")
                        enabled: root.started || root.onBreak
                        onClicked: connection.send(root.onBreak ? "skip_break" : "complete")
                    }
                }
            }

            ColumnLayout {
                Layout.fillWidth: !root.wideLayout
                Layout.preferredWidth: root.wideLayout ? 310 : -1
                Layout.alignment: Qt.AlignTop
                spacing: 14

                PanelCard {
                    ui: look
                    PanelHeading {
                        ui: look
                        glyph: "\uf080"
                        title: root.label(root.hasStatistics ? "stats.week" : "action.history")
                    }
                    WeekChart {
                        ui: look
                        visible: root.hasStatistics
                        days: root.snapshot.week ?? []
                    }
                    Goal {}
                    Streak {}
                    PanelLabel {
                        ui: look
                        muted: true
                        Layout.fillWidth: true
                        text: root.snapshot.total ?? ""
                        font.pixelSize: look.smallSize
                    }
                }

                PanelCard {
                    ui: look
                    PanelHeading { ui: look; glyph: "\uf0ca"; title: root.label("settings.preset") }
                    Presets {}
                }
            }
        }

        GridLayout {
            visible: root.page === "settings"
            Layout.fillWidth: true
            columns: root.wideLayout ? 2 : 1
            columnSpacing: 14
            rowSpacing: 14
            uniformCellWidths: true

            ColumnLayout {
                Layout.fillWidth: true
                Layout.alignment: Qt.AlignTop
                spacing: 14
                PanelCard {
                    ui: look
                    PanelHeading { ui: look; glyph: "\uf0ca"; title: root.label("settings.preset") }
                    Presets {}
                }
                PanelCard {
                    ui: look
                    PanelHeading { ui: look; glyph: "\uf0f3"; title: root.label("settings.section.alerts") }
                    SettingSwitch { field: "notifications"; text: root.label("settings.notifications"); current: root.settings.notifications === true }
                    SettingSwitch { field: "sounds"; text: root.label("settings.sounds"); current: root.settings.sounds === true }
                    SettingNumber { field: "volume"; title: root.label("settings.volume"); current: root.settings.volume ?? 70; minimum: 0; maximum: 100 }
                    PanelButton { ui: look; glyph: "\uf028"; text: root.label("action.test_sound"); onClicked: connection.send("test_sound") }
                }
            }

            ColumnLayout {
                Layout.fillWidth: true
                Layout.alignment: Qt.AlignTop
                spacing: 14
                PanelCard {
                    ui: look
                    PanelHeading { ui: look; glyph: "\uf017"; title: root.label("settings.section.durations") }
                    SettingNumber { field: "focus_minutes"; title: root.label("settings.focus_minutes"); current: root.config.focus_minutes ?? 25 }
                    SettingNumber { field: "short_break_minutes"; title: root.label("settings.short_break_minutes"); current: root.config.short_break_minutes ?? 5 }
                    SettingNumber { field: "long_break_minutes"; title: root.label("settings.long_break_minutes"); current: root.config.long_break_minutes ?? 15 }
                    SettingNumber { field: "single_session_minutes"; title: root.label("settings.single_minutes"); current: root.config.single_session_minutes ?? 45 }
                }
                PanelCard {
                    ui: look
                    PanelHeading { ui: look; glyph: "\uf01e"; title: root.label("settings.section.cycle") }
                    SettingNumber {
                        field: "sessions_before_long_break"
                        title: root.label("settings.sessions_before_long_break")
                        current: root.config.sessions_before_long_break ?? 4
                        maximum: 12
                    }
                    SettingNumber {
                        visible: root.settings.daily_goal !== undefined
                        field: "daily_goal"
                        title: root.label("settings.daily_goal")
                        current: root.dailyGoal
                        minimum: 0
                        maximum: 12
                    }
                    SettingSwitch { field: "auto_start_breaks"; text: root.label("settings.auto_start_breaks"); current: root.config.auto_start_breaks === true }
                    SettingSwitch { field: "auto_start_focus"; text: root.label("settings.auto_start_focus"); current: root.config.auto_start_focus === true }
                }
            }
        }

        ColumnLayout {
            visible: root.page === "history"
            Layout.fillWidth: true
            spacing: 14

            PanelCard {
                ui: look
                visible: root.hasStatistics
                PanelHeading { ui: look; glyph: "\uf080"; title: root.label("stats.week") }
                WeekChart { ui: look; plotHeight: 130; days: root.snapshot.week ?? [] }
                Goal {}
                Streak {}
            }

            PanelCard {
                ui: look
                PanelHeading {
                    ui: look
                    glyph: "\uf1da"
                    title: root.label("history.recent_title")
                    PanelButton {
                        id: clearHistory
                        ui: look
                        danger: true
                        visible: !root.confirmingClear && (root.snapshot.recent?.length ?? 0) > 0
                        glyph: "\uf1f8"
                        text: root.label("action.clear_history")
                        onClicked: {
                            root.confirmingClear = true
                            clearConfirmation.focusCancel()
                        }
                    }
                }
                PanelConfirm {
                    id: clearConfirmation
                    ui: look
                    visible: root.confirmingClear
                    question: root.label("history.clear.confirm")
                    detail: root.label("history.clear.detail")
                    cancelLabel: root.label("action.back") || root.label("action.cancel")
                    confirmLabel: root.label("action.clear_history")
                    onCanceled: root.cancelClear()
                    onConfirmed: {
                        connection.send("clear_history", true)
                        root.showPage("history")
                    }
                }
                PanelLabel { ui: look; muted: true; Layout.fillWidth: true; text: root.snapshot.total ?? "" }
                PanelLabel { ui: look; Layout.fillWidth: true; visible: !root.snapshot.recent?.length; text: root.label("history.empty") }
                Repeater {
                    model: root.page === "history" ? root.snapshot.recent ?? [] : []
                    delegate: PanelListRow {
                        id: session
                        required property var modelData
                        ui: look
                        PanelLabel { ui: look; Layout.fillWidth: true; text: session.modelData.when }
                        PanelLabel { ui: look; muted: true; visible: session.modelData.early === true; text: root.label("history.early") }
                        PanelLabel { ui: look; text: session.modelData.length; font.weight: Font.DemiBold }
                    }
                }
            }
        }
    }
}
