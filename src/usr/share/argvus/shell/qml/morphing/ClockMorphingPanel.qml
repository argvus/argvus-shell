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
    readonly property bool wideLayout: width >= 730
    readonly property var pageIcons: ({
        clock: "\uf017", world: "\uf0ac", stopwatch: "\uf252", timer: "\uf250",
        alarms: "\uf0f3", settings: "\uf013", add_city: "\uf067", alarm_editor: "\uf044"
    })
    readonly property var snapshot: connection.snapshot ?? ({})
    readonly property var settings: snapshot.settings ?? ({})
    readonly property var timer: snapshot.timer ?? ({})
    readonly property var stopwatch: snapshot.stopwatch ?? ({})
    readonly property var pages: ["clock", "world", "stopwatch", "timer", "alarms", "settings"]
    readonly property bool timerActive: timer.status === "running" || timer.status === "paused"
    property string page: "clock"
    property string lastTab: "clock"
    property real stopwatchAnchor: 0
    property string stopwatchText: ""
    onStopwatchChanged: {
        stopwatchAnchor = Date.now()
        stopwatchText = stopwatch.time ?? ""
    }

    function formatStopwatch(milliseconds: real): string {
        const wholeSeconds = Math.floor(milliseconds / 1000)
        const seconds = String(wholeSeconds % 60).padStart(2, "0")
        const minutes = String(Math.floor(wholeSeconds / 60) % 60).padStart(2, "0")
        const hours = Math.floor(wholeSeconds / 3600)
        const hundredths = String(Math.floor(milliseconds / 10) % 100).padStart(2, "0")
        return (hours ? String(hours) + ":" : "") + minutes + ":" + seconds + "." + hundredths
    }

    function formatDuration(wholeSeconds: int): string {
        const seconds = String(wholeSeconds % 60).padStart(2, "0")
        const minutes = String(Math.floor(wholeSeconds / 60) % 60).padStart(2, "0")
        const hours = Math.floor(wholeSeconds / 3600)
        return (hours ? String(hours) + ":" : "") + minutes + ":" + seconds
    }

    property var cities: []
    property var draft: null
    property string preview: ""
    property int configuredDuration: 300
    readonly property bool backendReady: connection.ready
    signal closeRequested()
    signal backendFailed(bool wasReady)

    function label(key: string): string {
        return snapshot.labels?.[key] ?? ""
    }

    function preference(field: string, value: var): void {
        connection.send("preference", { field: field, value: value })
    }

    readonly property string spokenNotice: snapshot.notice?.[0] ?? ""
    onSpokenNoticeChanged: if (visible && activeFocus && spokenNotice !== "")
        Accessible.announce(spokenNotice, Accessible.Polite)

    function focusContent(): void {
        if (page === "add_city")
            search.forceActiveFocus()
        else if (page === "alarm_editor")
            alarmName.forceActiveFocus()
        else
            header.focusTab(page)
    }

    function showPage(name: string): void {
        if (!pages.includes(name) && name !== "add_city" && name !== "alarm_editor")
            return
        if (pages.includes(name) && name !== "settings")
            lastTab = name
        page = name
        content.scrollToTop()
        focusContent()
    }

    function goBack(): void {
        showPage(page === "alarm_editor" ? "alarms" : page === "add_city" ? "world" : lastTab)
    }

    function editAlarm(values: var): void {
        if (!values)
            return
        draft = JSON.parse(JSON.stringify(values))
        preview = ""
        showPage("alarm_editor")
        previewDelay.restart()
    }

    function edit(field: string, value: var): void {
        draft = Object.assign({}, draft, { [field]: value })
        previewDelay.restart()
    }

    function toggleTimer(): void {
        if (timerActive)
            connection.send("timer_toggle")
        else
            connection.send("timer_start", configuredDuration)
    }

    onInitialPageChanged: if (initialPage !== "") showPage(initialPage)

    LayoutMirroring.enabled: snapshot.rtl === true
    LayoutMirroring.childrenInherit: true

    Keys.onPressed: event => {
        if (event.key === Qt.Key_Escape) {
            if (!pages.includes(page) || page === "settings")
                goBack()
            else
                closeRequested()
        } else if (event.modifiers === Qt.ControlModifier) {
            if (event.key >= Qt.Key_1 && event.key <= Qt.Key_5)
                showPage(pages[event.key - Qt.Key_1])
            else if (event.key === Qt.Key_N)
                editAlarm(snapshot.new_alarm)
            else if (event.key === Qt.Key_Comma)
                showPage(page === "settings" ? lastTab : "settings")
            else if (event.key === Qt.Key_W)
                closeRequested()
            else if (event.key === Qt.Key_Q)
                connection.send("quit")
            else
                return
        } else {
            return
        }
        event.accepted = true
    }

    PanelStyle { id: look; theme: root.panelTheme }

    MorphingClient {
        id: connection
        command: "clock"
        onReadyChanged: if (ready) {
            root.configuredDuration = root.settings.timer_seconds ?? 300
            if (root.focusOnOpen)
                root.focusContent()
        }
        onFailed: root.backendFailed(ready)
        onQuitAccepted: root.closeRequested()
        onResult: (action, data) => {
            if (action === "city_search")
                root.cities = (data.cities ?? []).filter(city =>
                    !root.snapshot.cities?.some(saved => saved.zone === city.zone))
            else if (action === "alarm_preview")
                root.preview = data.preview ?? ""
            else if (action === "alarm_save" || action === "alarm_delete")
                root.showPage("alarms")
            else if (action === "city_add")
                root.showPage("world")
        }
    }

    Timer {
        interval: 33
        repeat: true
        running: (root.page === "clock" || root.page === "stopwatch") && root.stopwatch.running === true
        onTriggered: root.stopwatchText = root.formatStopwatch(
            root.stopwatch.elapsed_ms + Math.max(0, Date.now() - root.stopwatchAnchor))
    }

    Timer {
        id: searchDelay
        interval: 160
        onTriggered: connection.send("city_search", search.text)
    }

    Timer {
        id: previewDelay
        interval: 160
        onTriggered: if (root.page === "alarm_editor") connection.send("alarm_preview", root.draft)
    }

    component SoundOptions: Flow {
        id: options
        property string choice: ""
        signal choose(string id)
        Layout.fillWidth: true
        spacing: 6
        Repeater {
            model: ["chime", "beacon"]
            delegate: PanelButton {
                required property string modelData
                ui: look
                text: root.label("sound." + modelData)
                selected: options.choice === modelData
                onClicked: options.choose(modelData)
            }
        }
    }

    component TimerToggle: PanelButton {
        ui: look
        glyph: root.timer.status === "running" ? "\uf04c" : "\uf04b"
        text: root.label(root.timer.status === "running" ? "action.pause"
            : root.timer.status === "paused" ? "action.resume" : "action.start")
        enabled: root.timerActive || root.configuredDuration > 0
        onClicked: root.toggleTimer()
    }

    component TimerExtend: PanelButton {
        ui: look
        visible: root.timerActive && !!root.timer.extend
        text: root.timer.extend?.label ?? ""
        Accessible.name: root.timer.extend?.description ?? ""
        onClicked: connection.send("timer_extend")
    }

    component StopwatchToggle: PanelButton {
        ui: look
        glyph: root.stopwatch.running ? "\uf04c" : "\uf04b"
        text: root.label(root.stopwatch.running ? "action.pause" : root.stopwatch.started ? "action.resume" : "action.start")
        onClicked: connection.send("stopwatch_toggle")
    }

    component AddAlarm: PanelButton {
        ui: look
        glyph: "\uf067"
        text: root.label("alarms.add")
        onClicked: root.editAlarm(root.snapshot.new_alarm)
    }

    PanelPage {
        id: content
        ui: look
        visible: connection.ready

        PanelHeader {
            id: header
            ui: look
            title: "Clock"
            subtitle: root.page === "clock" ? "" : root.snapshot.time ?? ""
            labels: root.snapshot.labels ?? {}
            currentPage: root.page === "alarm_editor" ? "alarms" : root.page === "add_city" ? "world" : root.page
            tabs: root.pages.map(page => ({ page: page, glyph: root.pageIcons[page], key: "page." + page }))
            onPageRequested: page => root.showPage(page)
        }

        PanelNotice {
            ui: look
            message: root.snapshot.notice?.[0] ?? ""
            dismissLabel: root.label("action.dismiss")
            onDismissed: connection.send("dismiss_notice")
        }
        PanelNotice {
            ui: look
            warning: true
            message: [root.snapshot.audio_error, connection.error].filter(Boolean).join("\n")
        }
        Repeater {
            model: root.snapshot.ringing ?? []
            delegate: PanelListRow {
                id: ring
                required property var modelData
                ui: look
                border.color: look.accentInk
                Label { text: root.pageIcons.alarms; color: look.accentInk; font.family: look.iconFont; font.pixelSize: look.headingSize }
                PanelLabel {
                    ui: look
                    Layout.fillWidth: true
                    text: [ring.modelData.title, ring.modelData.time, ring.modelData.late].filter(Boolean).join(" · ")
                    font.weight: Font.DemiBold
                }
                PanelButton {
                    ui: look
                    visible: !!ring.modelData.snooze
                    text: ring.modelData.snooze ?? ""
                    onClicked: connection.send("alarm_snooze", ring.modelData.id)
                }
                PanelButton {
                    ui: look
                    primary: true
                    text: root.label("action.dismiss")
                    onClicked: connection.send("ring_dismiss", ring.modelData.id)
                }
            }
        }

        GridLayout {
            id: overview
            visible: root.page === "clock"
            Layout.fillWidth: true
            columns: root.wideLayout ? 2 : 1
            columnSpacing: 14
            rowSpacing: 14

            ColumnLayout {
                Layout.fillWidth: true
                Layout.alignment: Qt.AlignTop
                spacing: 14

                PanelCard {
                    ui: look
                    PanelHeading { ui: look; glyph: root.pageIcons.clock; title: root.label("page.clock") }
                    PanelLabel {
                        ui: look
                        Layout.fillWidth: true
                        text: root.snapshot.time ?? ""
                        font.pixelSize: root.wideLayout ? 66 : 42
                        font.weight: Font.DemiBold
                    }
                    PanelLabel { ui: look; Layout.fillWidth: true; text: root.snapshot.date ?? ""; font.pixelSize: look.headingSize + 2 }
                    PanelLabel { ui: look; muted: true; Layout.fillWidth: true; text: root.snapshot.zone ?? "" }
                }

                PanelCard {
                    ui: look
                    PanelHeading { ui: look; glyph: root.pageIcons.alarms; title: root.label("page.alarms") }
                    PanelLabel { ui: look; Layout.fillWidth: true; text: root.snapshot.next ?? "" }
                    AddAlarm {}
                }
            }

            ColumnLayout {
                id: summaries
                Layout.fillWidth: !root.wideLayout
                Layout.preferredWidth: root.wideLayout ? 310 : -1
                Layout.minimumWidth: 0
                Layout.alignment: Qt.AlignTop
                spacing: 14

                PanelCard {
                    ui: look
                    PanelHeading { ui: look; glyph: root.pageIcons.world; title: root.label("page.world") }
                    PanelLabel { ui: look; muted: true; visible: !root.snapshot.cities?.length; text: root.label("world.empty"); Layout.fillWidth: true }
                    Repeater {
                        model: root.page === "clock" ? (root.snapshot.cities ?? []).slice(0, 3) : []
                        delegate: RowLayout {
                            id: overviewCity
                            required property var modelData
                            Layout.fillWidth: true
                            PanelLabel {
                                ui: look
                                Layout.fillWidth: true
                                text: overviewCity.modelData.name
                                maximumLineCount: 1
                                elide: Text.ElideRight
                            }
                            PanelLabel { ui: look; text: overviewCity.modelData.time; font.weight: Font.DemiBold }
                        }
                    }
                }

                PanelCard {
                    ui: look
                    PanelHeading { ui: look; glyph: root.pageIcons.timer; title: root.label("page.timer") }
                    PanelLabel {
                        ui: look
                        muted: !root.timerActive
                        text: root.timerActive ? root.timer.remaining ?? "" : root.formatDuration(root.configuredDuration)
                        font.pixelSize: 24
                    }
                    PanelProgressBar {
                        ui: look
                        visible: root.timerActive
                        value: 1 - (root.timer.progress ?? 0)
                        Accessible.name: root.label("timer.progress")
                    }
                    RowLayout {
                        spacing: 8
                        TimerToggle {}
                        TimerExtend {}
                    }
                }

                PanelCard {
                    ui: look
                    PanelHeading { ui: look; glyph: root.pageIcons.stopwatch; title: root.label("page.stopwatch") }
                    PanelLabel { ui: look; muted: root.stopwatch.started !== true; text: root.stopwatchText; font.pixelSize: 24 }
                    StopwatchToggle {}
                }
            }
        }

        PanelCard {
            ui: look
            visible: root.page === "world"
            PanelHeading {
                ui: look
                glyph: root.pageIcons.world
                title: root.label("page.world")
                PanelButton {
                    ui: look
                    primary: true
                    glyph: "\uf067"
                    text: root.label("world.add")
                    onClicked: {
                        search.clear()
                        root.cities = []
                        root.showPage("add_city")
                        searchDelay.restart()
                    }
                }
            }
            PanelLabel { ui: look; muted: true; Layout.fillWidth: true; visible: !root.snapshot.cities?.length; text: root.label("world.empty") }
            Repeater {
                model: root.page === "world" ? root.snapshot.cities ?? [] : []
                delegate: PanelListRow {
                    id: city
                    required property var modelData
                    required property int index
                    ui: look
                    ColumnLayout {
                        Layout.fillWidth: true
                        spacing: 2
                        PanelLabel { ui: look; Layout.fillWidth: true; text: city.modelData.name; font.weight: Font.DemiBold }
                        PanelLabel {
                            ui: look
                            muted: true
                            Layout.fillWidth: true
                            text: [city.modelData.region, city.modelData.relative].filter(Boolean).join(" · ")
                            font.pixelSize: look.smallSize
                        }
                    }
                    PanelLabel { ui: look; text: city.modelData.time; font.pixelSize: look.titleSize; font.weight: Font.DemiBold }
                    PanelIconButton {
                        ui: look
                        glyph: "\uf062"
                        hint: root.label("world.move_up")
                        enabled: city.index > 0
                        onClicked: connection.send("city_move", { zone: city.modelData.zone, direction: -1 })
                    }
                    PanelIconButton {
                        ui: look
                        glyph: "\uf063"
                        hint: root.label("world.move_down")
                        enabled: city.index + 1 < root.snapshot.cities.length
                        onClicked: connection.send("city_move", { zone: city.modelData.zone, direction: 1 })
                    }
                    PanelIconButton {
                        ui: look
                        danger: true
                        glyph: "\uf1f8"
                        hint: root.label("world.remove")
                        onClicked: connection.send("city_remove", city.modelData.zone)
                    }
                }
            }
        }

        PanelCard {
            ui: look
            visible: root.page === "add_city"
            PanelHeading {
                ui: look
                glyph: root.pageIcons.add_city
                title: root.label("page.add_city")
                PanelButton { ui: look; text: root.label("action.cancel"); onClicked: root.goBack() }
            }
            PanelTextField {
                id: search
                ui: look
                placeholderText: root.label("world.search_placeholder")
                Accessible.name: placeholderText
                onTextEdited: searchDelay.restart()
                onAccepted: if (root.cities.length) connection.send("city_add", root.cities[0].zone)
            }
            Repeater {
                model: root.page === "add_city" ? root.cities : []
                delegate: PanelButton {
                    required property var modelData
                    ui: look
                    alignLeft: true
                    glyph: "\uf067"
                    Layout.fillWidth: true
                    text: modelData.name + " · " + modelData.region
                    onClicked: connection.send("city_add", modelData.zone)
                }
            }
        }

        PanelCard {
            ui: look
            visible: root.page === "stopwatch"
            PanelHeading { ui: look; glyph: root.pageIcons.stopwatch; title: root.label("page.stopwatch") }
            PanelLabel { ui: look; Layout.alignment: Qt.AlignHCenter; font.pixelSize: 54; font.weight: Font.Light; text: root.stopwatchText }
            RowLayout {
                Layout.alignment: Qt.AlignHCenter
                spacing: 8
                StopwatchToggle { primary: true }
                PanelButton { ui: look; glyph: "\uf024"; text: root.label("stopwatch.lap"); enabled: root.stopwatch.running === true; onClicked: connection.send("stopwatch_lap") }
                PanelButton { ui: look; glyph: "\uf0e2"; text: root.label("action.reset"); enabled: root.stopwatch.started === true; onClicked: connection.send("stopwatch_reset") }
            }
            PanelHeading { ui: look; visible: !!root.stopwatch.laps?.length; glyph: "\uf0cb"; title: root.label("stopwatch.laps") }
            Repeater {
                model: root.page === "stopwatch" ? root.stopwatch.laps ?? [] : []
                delegate: PanelListRow {
                    id: lap
                    required property var modelData
                    ui: look
                    PanelLabel { ui: look; Layout.fillWidth: true; text: lap.modelData.name }
                    PanelLabel { ui: look; muted: true; text: lap.modelData.split }
                    PanelLabel { ui: look; text: lap.modelData.total; font.weight: Font.DemiBold }
                }
            }
        }

        PanelCard {
            ui: look
            visible: root.page === "timer"
            PanelHeading { ui: look; glyph: root.pageIcons.timer; title: root.label("page.timer") }
            ProgressRing {
                ui: look
                visible: root.timerActive
                progress: 1 - (root.timer.progress ?? 0)
                time: root.timer.remaining ?? ""
                caption: root.label("timer.progress")
                Accessible.name: root.label("timer.progress")
            }
            PanelFlow {
                visible: !root.timerActive
                spacing: 14
                PanelNumber {
                    ui: look
                    stacked: true
                    title: root.label("timer.hours")
                    current: Math.floor(root.configuredDuration / 3600)
                    maximum: 23
                    onEdited: value => root.configuredDuration = root.configuredDuration % 3600 + value * 3600
                }
                PanelNumber {
                    ui: look
                    stacked: true
                    title: root.label("timer.minutes")
                    current: Math.floor(root.configuredDuration / 60) % 60
                    maximum: 59
                    onEdited: value => root.configuredDuration = Math.floor(root.configuredDuration / 3600) * 3600 + value * 60 + root.configuredDuration % 60
                }
                PanelNumber {
                    ui: look
                    stacked: true
                    title: root.label("timer.seconds")
                    current: root.configuredDuration % 60
                    maximum: 59
                    onEdited: value => root.configuredDuration = Math.floor(root.configuredDuration / 60) * 60 + value
                }
            }
            PanelFlow {
                visible: !root.timerActive
                spacing: 6
                Accessible.role: Accessible.Grouping
                Accessible.name: root.label("timer.presets")
                Repeater {
                    model: root.snapshot.presets ?? []
                    delegate: PanelButton {
                        required property var modelData
                        ui: look
                        text: modelData.label
                        onClicked: {
                            root.configuredDuration = modelData.seconds
                            connection.send("timer_start", root.configuredDuration)
                        }
                    }
                }
            }
            PanelFlow {
                spacing: 8
                TimerToggle { primary: true }
                TimerExtend {}
                PanelButton { ui: look; visible: root.timerActive; glyph: "\uf0e2"; text: root.label("timer.restart"); onClicked: connection.send("timer_restart") }
                PanelButton { ui: look; visible: root.timerActive; glyph: "\uf00d"; text: root.label("action.cancel"); onClicked: connection.send("timer_cancel") }
            }
        }

        PanelCard {
            ui: look
            visible: root.page === "alarms"
            PanelHeading {
                ui: look
                glyph: root.pageIcons.alarms
                title: root.label("page.alarms")
                AddAlarm { primary: true }
            }
            PanelNotice {
                ui: look
                warning: true
                message: root.snapshot.missed?.length
                    ? [root.label("alarms.missed_title"), ...root.snapshot.missed].join("\n") : ""
                dismissLabel: root.label("action.dismiss")
                onDismissed: connection.send("clear_missed")
            }
            PanelLabel { ui: look; muted: true; Layout.fillWidth: true; visible: !root.snapshot.alarms?.length; text: root.label("alarms.empty") }
            Repeater {
                model: root.page === "alarms" ? root.snapshot.alarms ?? [] : []
                delegate: PanelListRow {
                    id: alarm
                    required property var modelData
                    ui: look
                    PanelLabel {
                        ui: look
                        muted: !alarm.modelData.enabled
                        text: alarm.modelData.time ?? ""
                        font.pixelSize: look.titleSize
                        font.weight: Font.DemiBold
                    }
                    ColumnLayout {
                        Layout.fillWidth: true
                        spacing: 2
                        PanelLabel { ui: look; Layout.fillWidth: true; text: alarm.modelData.title; font.weight: Font.DemiBold }
                        PanelLabel {
                            ui: look
                            muted: true
                            Layout.fillWidth: true
                            text: [alarm.modelData.repeat, alarm.modelData.snoozed, alarm.modelData.next].filter(Boolean).join(" · ")
                            font.pixelSize: look.smallSize
                        }
                    }
                    PanelIconButton {
                        ui: look
                        glyph: root.pageIcons.alarm_editor
                        hint: alarm.modelData.title
                        onClicked: root.editAlarm(alarm.modelData.draft)
                    }
                    PanelSwitch {
                        ui: look
                        Accessible.name: alarm.modelData.accessibility
                        checked: alarm.modelData.enabled
                        onToggled: connection.send("alarm_enable", { id: alarm.modelData.draft.id, enabled: checked })
                    }
                }
            }
        }

        PanelCard {
            ui: look
            visible: root.page === "alarm_editor"
            PanelHeading { ui: look; glyph: root.pageIcons.alarm_editor; title: root.label("page.alarm_editor") }
            PanelTextField {
                id: alarmName
                ui: look
                text: root.draft?.label ?? ""
                placeholderText: root.label("editor.name")
                Accessible.name: placeholderText
                onTextEdited: root.edit("label", text)
            }
            Flow {
                Layout.fillWidth: true
                spacing: 14
                PanelNumber { ui: look; stacked: true; title: root.label("editor.hour"); current: root.draft?.hour ?? 0; maximum: 23; onEdited: value => root.edit("hour", value) }
                PanelNumber { ui: look; stacked: true; title: root.label("editor.minute"); current: root.draft?.minute ?? 0; maximum: 59; onEdited: value => root.edit("minute", value) }
                PanelNumber { ui: look; stacked: true; title: root.label("editor.snooze"); minimum: 1; maximum: root.snapshot.snooze_max ?? 60; current: root.draft?.snooze ?? 5; onEdited: value => root.edit("snooze", value) }
            }
            PanelLabel { ui: look; muted: true; Layout.fillWidth: true; text: root.preview }
            PanelLabel { ui: look; text: root.label("editor.repeat"); font.weight: Font.DemiBold }
            Flow {
                Layout.fillWidth: true
                spacing: 6
                Repeater {
                    model: root.snapshot.weekdays ?? []
                    delegate: PanelButton {
                        required property int index
                        required property string modelData
                        ui: look
                        text: modelData
                        selected: root.draft?.repeat?.[index] === true
                        onClicked: {
                            const values = root.draft.repeat.slice()
                            values[index] = !values[index]
                            root.edit("repeat", values)
                        }
                    }
                }
            }
            PanelLabel { ui: look; muted: true; Layout.fillWidth: true; visible: !root.draft?.repeat?.some(day => day); text: root.label("editor.rings_once") }
            PanelLabel { ui: look; text: root.label("editor.sound"); font.weight: Font.DemiBold }
            SoundOptions { choice: root.draft?.sound ?? ""; onChoose: id => root.edit("sound", id) }
            PanelButton {
                ui: look
                glyph: "\uf028"
                text: root.label("editor.sound_test")
                onClicked: connection.send("test_alarm_sound", root.draft)
            }
            Rectangle { Layout.fillWidth: true; implicitHeight: 1; color: look.divider }
            RowLayout {
                spacing: 8
                PanelButton { ui: look; primary: true; glyph: "\uf00c"; text: root.label("editor.save"); onClicked: connection.send("alarm_save", root.draft) }
                PanelButton { ui: look; glyph: "\uf00d"; text: root.label("action.cancel"); onClicked: root.showPage("alarms") }
                Item { Layout.fillWidth: true }
                PanelButton { ui: look; danger: true; visible: !!root.draft?.id; glyph: "\uf1f8"; text: root.label("editor.delete"); onClicked: connection.send("alarm_delete", root.draft.id) }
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
                    PanelHeading { ui: look; glyph: "\uf108"; title: root.label("settings.section.display") }
                    PanelLabel { ui: look; text: root.label("settings.hour_cycle") }
                    Flow {
                        Layout.fillWidth: true
                        spacing: 6
                        PanelButton {
                            ui: look
                            text: root.label("settings.hour_12")
                            selected: root.settings.hour_cycle === "h12"
                            onClicked: root.preference("hour_cycle", "h12")
                        }
                        PanelButton {
                            ui: look
                            text: root.label("settings.hour_24")
                            selected: root.settings.hour_cycle === "h24"
                            onClicked: root.preference("hour_cycle", "h24")
                        }
                    }
                    PanelSwitch {
                        ui: look
                        text: root.label("settings.show_seconds")
                        checked: root.settings.show_seconds === true
                        onToggled: root.preference("show_seconds", checked)
                    }
                }
                PanelCard {
                    ui: look
                    PanelHeading { ui: look; glyph: "\uf011"; title: root.label("settings.section.running") }
                    PanelSwitch {
                        ui: look
                        text: root.label("settings.background")
                        checked: root.settings.keep_in_background === true
                        onToggled: root.preference("keep_in_background", checked)
                    }
                    PanelSwitch {
                        ui: look
                        text: root.label("settings.autostart")
                        enabled: typeof root.snapshot.autostart === "boolean"
                        checked: root.snapshot.autostart === true
                        onToggled: root.preference("autostart", checked)
                    }
                    PanelLabel {
                        ui: look
                        muted: true
                        Layout.fillWidth: true
                        text: root.label(typeof root.snapshot.autostart === "boolean" ? "settings.autostart_hint" : "settings.autostart_unavailable")
                        font.pixelSize: look.smallSize
                    }
                    PanelLabel { ui: look; muted: true; Layout.fillWidth: true; text: root.label("settings.reliability"); font.pixelSize: look.smallSize }
                }
            }

            PanelCard {
                ui: look
                PanelHeading { ui: look; glyph: "\uf028"; title: root.label("settings.section.sounds") }
                PanelNumber {
                    ui: look
                    title: root.label("settings.volume")
                    minimum: 10
                    maximum: 100
                    current: root.settings.alarm_volume ?? 80
                    onEdited: value => root.preference("alarm_volume", value)
                }
                PanelButton { ui: look; glyph: "\uf028"; text: root.label("settings.sound_test"); onClicked: connection.send("test_sound", "chime") }
                PanelLabel { ui: look; Layout.fillWidth: true; text: root.label("settings.timer_sound") }
                SoundOptions { choice: root.settings.timer_sound?.sound ?? ""; onChoose: id => root.preference("timer_sound", id) }
                PanelButton { ui: look; glyph: "\uf028"; text: root.label("action.test_sound"); onClicked: connection.send("test_sound") }
                PanelLabel { ui: look; Layout.fillWidth: true; text: root.label("settings.ring_limit") }
                Flow {
                    Layout.fillWidth: true
                    spacing: 6
                    Repeater {
                        model: root.snapshot.ring_limits ?? []
                        delegate: PanelButton {
                            required property var modelData
                            ui: look
                            text: modelData.label
                            selected: root.settings.ring_limit_minutes === modelData.minutes
                            onClicked: root.preference("ring_limit_minutes", modelData.minutes)
                        }
                    }
                }
            }
        }
    }
}
