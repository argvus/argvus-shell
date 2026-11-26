pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

FocusScope {
    id: root
    property var panelTheme: ({})
    property string initialPage: ""
    readonly property int preferredWidth: 560
    readonly property int preferredHeight: page === "clock" && !snapshot.ringing?.length ? 270 : 570
    readonly property var snapshot: connection.snapshot ?? ({})
    readonly property var settings: snapshot.settings ?? ({})
    readonly property var timer: snapshot.timer ?? ({})
    readonly property var stopwatch: snapshot.stopwatch ?? ({})
    readonly property var pages: ["clock", "world", "stopwatch", "timer", "alarms", "settings"]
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

    function focusContent(): void {
        if (page === "add_city")
            search.forceActiveFocus()
        else if (page === "alarm_editor")
            alarmName.forceActiveFocus()
        else
            pageTabs.forceActiveFocus()
    }

    function showPage(name: string): void {
        if (!pages.includes(name) && name !== "add_city" && name !== "alarm_editor")
            return
        if (pages.includes(name) && name !== "settings")
            lastTab = name
        page = name
        const viewport = scroll.contentItem as Flickable
        if (viewport)
            viewport.contentY = 0
        focusContent()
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

    onInitialPageChanged: if (initialPage !== "") showPage(initialPage)

    LayoutMirroring.enabled: snapshot.rtl === true
    LayoutMirroring.childrenInherit: true
    readonly property color foreground: panelTheme.time?.foreground ?? panelTheme.foreground ?? "white"
    palette.windowText: foreground
    palette.text: foreground
    palette.buttonText: foreground
    palette.highlight: panelTheme.time?.focus ?? panelTheme.accent ?? "#a8c7ff"
    palette.base: panelTheme.background ?? "#252830"
    palette.button: panelTheme.time?.surface ?? panelTheme.systemBackground ?? "#30343b"

    Keys.onPressed: event => {
        if (event.key === Qt.Key_Escape) {
            if (page === "alarm_editor" || page === "add_city" || page === "settings")
                showPage(lastTab)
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

    MorphingClient {
        id: connection
        command: "clock"
        onReadyChanged: if (ready) {
            root.configuredDuration = root.settings.timer_seconds ?? 300
            root.focusContent()
        }
        onFailed: root.backendFailed(ready)
        onQuitAccepted: root.closeRequested()
        onResult: (action, data) => {
            if (action === "city_search")
                root.cities = data.cities ?? []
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
        running: root.page === "stopwatch" && root.stopwatch.running === true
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

    component PanelLabel: Label {
        color: root.palette.windowText
        wrapMode: Text.Wrap
        textFormat: Text.PlainText
    }

    component PanelNumber: ColumnLayout {
        id: field
        required property string title
        required property int current
        property int minimum: 0
        required property int maximum
        signal edited(int number)
        PanelLabel { text: field.title }
        SpinBox {
            Accessible.name: field.title
            from: field.minimum
            to: field.maximum
            value: field.current
            editable: true
            onValueModified: field.edited(value)
        }
    }

    component SoundOptions: RowLayout {
        id: options
        property string selected: ""
        signal select(string id)
        Repeater {
            model: ["chime", "beacon"]
            delegate: Button {
                required property string modelData
                text: root.label("sound." + modelData)
                checked: options.selected === modelData
                onClicked: options.select(modelData)
            }
        }
    }

    ScrollView {
        id: scroll
        anchors.fill: parent
        anchors.margins: 12
        contentWidth: availableWidth
        font.family: root.panelTheme.applicationFontFamily ?? root.panelTheme.fontFamily ?? "sans-serif"
        font.pixelSize: root.panelTheme.applicationFontSize ?? root.panelTheme.fontSize ?? 13
        clip: true
        visible: connection.ready

        ColumnLayout {
            width: scroll.availableWidth
            spacing: 10

            Flow {
                id: pageTabs
                Layout.fillWidth: true
                spacing: 4
                activeFocusOnTab: true
                Repeater {
                    model: root.pages
                    delegate: Button {
                        required property string modelData
                        text: root.label("page." + modelData)
                        checked: root.page === modelData
                        onClicked: root.showPage(modelData)
                    }
                }
            }

            RowLayout {
                visible: !!root.snapshot.notice
                PanelLabel { text: root.snapshot.notice?.[0] ?? ""; Layout.fillWidth: true }
                Button { text: root.label("action.dismiss"); onClicked: connection.send("dismiss_notice") }
            }
            PanelLabel {
                Layout.fillWidth: true
                visible: !!root.snapshot.audio_error || connection.error !== ""
                text: root.snapshot.audio_error ?? connection.error
            }
            Repeater {
                model: root.snapshot.ringing ?? []
                delegate: RowLayout {
                    required property var modelData
                    PanelLabel {
                        Layout.fillWidth: true
                        text: [parent.modelData.title, parent.modelData.time, parent.modelData.late].filter(Boolean).join(" · ")
                    }
                    Button {
                        visible: !!parent.modelData.snooze
                        text: parent.modelData.snooze ?? ""
                        onClicked: connection.send("alarm_snooze", parent.modelData.id)
                    }
                    Button {
                        text: root.label("action.dismiss")
                        onClicked: connection.send("ring_dismiss", parent.modelData.id)
                    }
                }
            }

            ColumnLayout {
                visible: root.page === "clock"
                Layout.fillWidth: true
                PanelLabel { Layout.alignment: Qt.AlignHCenter; font.pixelSize: 54; text: root.snapshot.time ?? "" }
                PanelLabel { Layout.alignment: Qt.AlignHCenter; text: root.snapshot.date ?? "" }
                PanelLabel { Layout.alignment: Qt.AlignHCenter; text: root.snapshot.zone ?? "" }
                PanelLabel { Layout.alignment: Qt.AlignHCenter; text: root.snapshot.next ?? "" }
            }

            ColumnLayout {
                visible: root.page === "world"
                Layout.fillWidth: true
                PanelLabel { visible: !root.snapshot.cities?.length; text: root.label("world.empty") }
                Repeater {
                    model: root.page === "world" ? root.snapshot.cities ?? [] : []
                    delegate: ColumnLayout {
                        id: city
                        required property var modelData
                        required property int index
                        PanelLabel { Layout.fillWidth: true; text: city.modelData.name + " · " + city.modelData.region; font.bold: true }
                        PanelLabel { text: city.modelData.time + " · " + city.modelData.relative }
                        RowLayout {
                            Button {
                                text: root.label("world.move_up")
                                enabled: city.index > 0
                                onClicked: connection.send("city_move", { zone: city.modelData.zone, direction: -1 })
                            }
                            Button {
                                text: root.label("world.move_down")
                                enabled: city.index + 1 < root.snapshot.cities.length
                                onClicked: connection.send("city_move", { zone: city.modelData.zone, direction: 1 })
                            }
                            Button { text: root.label("world.remove"); onClicked: connection.send("city_remove", city.modelData.zone) }
                        }
                    }
                }
                Button {
                    text: root.label("world.add")
                    onClicked: {
                        search.clear()
                        root.showPage("add_city")
                        searchDelay.restart()
                    }
                }
            }

            ColumnLayout {
                visible: root.page === "add_city"
                Layout.fillWidth: true
                TextField {
                    id: search
                    Layout.fillWidth: true
                    placeholderText: root.label("world.search_placeholder")
                    Accessible.name: placeholderText
                    onTextEdited: searchDelay.restart()
                    onAccepted: if (root.cities.length) connection.send("city_add", root.cities[0].zone)
                }
                Repeater {
                    model: root.page === "add_city" ? root.cities : []
                    delegate: Button {
                        required property var modelData
                        Layout.fillWidth: true
                        text: modelData.name + " · " + modelData.region
                        onClicked: connection.send("city_add", modelData.zone)
                    }
                }
            }

            ColumnLayout {
                visible: root.page === "stopwatch"
                Layout.fillWidth: true
                PanelLabel { Layout.alignment: Qt.AlignHCenter; font.pixelSize: 44; text: root.stopwatchText }
                RowLayout {
                    Layout.alignment: Qt.AlignHCenter
                    Button {
                        text: root.label(root.stopwatch.running ? "action.pause" : root.stopwatch.started ? "action.resume" : "action.start")
                        onClicked: connection.send("stopwatch_toggle")
                    }
                    Button { text: root.label("stopwatch.lap"); enabled: root.stopwatch.running === true; onClicked: connection.send("stopwatch_lap") }
                    Button { text: root.label("action.reset"); enabled: root.stopwatch.started === true; onClicked: connection.send("stopwatch_reset") }
                }
                PanelLabel { visible: !!root.stopwatch.laps?.length; text: root.label("stopwatch.laps") }
                Repeater {
                    model: root.page === "stopwatch" ? root.stopwatch.laps ?? [] : []
                    delegate: PanelLabel {
                        required property var modelData
                        text: modelData.name + " · " + modelData.split + " · " + modelData.total
                    }
                }
            }

            ColumnLayout {
                visible: root.page === "timer"
                Layout.fillWidth: true
                PanelLabel {
                    Layout.alignment: Qt.AlignHCenter
                    font.pixelSize: 44
                    text: root.timer.remaining ?? ""
                    visible: root.timer.status !== "ready"
                }
                ProgressBar {
                    Layout.fillWidth: true
                    visible: root.timer.status !== "ready"
                    value: root.timer.progress ?? 0
                    Accessible.name: root.label("timer.progress")
                }
                RowLayout {
                    visible: root.timer.status === "ready"
                    PanelNumber {
                        title: root.label("timer.hours")
                        current: Math.floor(root.configuredDuration / 3600)
                        maximum: 23
                        onEdited: value => root.configuredDuration = root.configuredDuration % 3600 + value * 3600
                    }
                    PanelNumber {
                        title: root.label("timer.minutes")
                        current: Math.floor(root.configuredDuration / 60) % 60
                        maximum: 59
                        onEdited: value => root.configuredDuration = Math.floor(root.configuredDuration / 3600) * 3600 + value * 60 + root.configuredDuration % 60
                    }
                    PanelNumber {
                        title: root.label("timer.seconds")
                        current: root.configuredDuration % 60
                        maximum: 59
                        onEdited: value => root.configuredDuration = Math.floor(root.configuredDuration / 60) * 60 + value
                    }
                }
                Flow {
                    visible: root.timer.status === "ready"
                    Layout.fillWidth: true
                    spacing: 5
                    Repeater {
                        model: root.snapshot.presets ?? []
                        delegate: Button {
                            required property var modelData
                            text: modelData.label
                            onClicked: {
                                root.configuredDuration = modelData.seconds
                                connection.send("timer_start", root.configuredDuration)
                            }
                        }
                    }
                }
                RowLayout {
                    Button {
                        text: root.label(root.timer.status === "running" ? "action.pause"
                            : root.timer.status === "paused" ? "action.resume" : "action.start")
                        enabled: root.timer.status !== "ready" || root.configuredDuration > 0
                        onClicked: {
                            if (root.timer.status === "ready")
                                connection.send("timer_start", root.configuredDuration)
                            else
                                connection.send("timer_toggle")
                        }
                    }
                    Button { visible: root.timer.status !== "ready"; text: root.label("timer.restart"); onClicked: connection.send("timer_restart") }
                    Button { visible: root.timer.status !== "ready"; text: root.label("action.cancel"); onClicked: connection.send("timer_cancel") }
                }
            }

            ColumnLayout {
                visible: root.page === "alarms"
                Layout.fillWidth: true
                PanelLabel { visible: !!root.snapshot.missed?.length; text: root.label("alarms.missed_title") }
                Repeater {
                    model: root.page === "alarms" ? root.snapshot.missed ?? [] : []
                    delegate: PanelLabel { required property string modelData; text: modelData }
                }
                Button { visible: !!root.snapshot.missed?.length; text: root.label("action.dismiss"); onClicked: connection.send("clear_missed") }
                PanelLabel { visible: !root.snapshot.alarms?.length; text: root.label("alarms.empty") }
                Repeater {
                    model: root.page === "alarms" ? root.snapshot.alarms ?? [] : []
                    delegate: RowLayout {
                        id: alarm
                        required property var modelData
                        Button {
                            Layout.fillWidth: true
                            text: [alarm.modelData.time, alarm.modelData.title, alarm.modelData.repeat,
                                alarm.modelData.snoozed, alarm.modelData.next].filter(Boolean).join(" · ")
                            onClicked: root.editAlarm(alarm.modelData.draft)
                        }
                        Switch {
                            Accessible.name: alarm.modelData.accessibility
                            checked: alarm.modelData.enabled
                            onToggled: connection.send("alarm_enable", { id: alarm.modelData.draft.id, enabled: checked })
                        }
                    }
                }
                Button { text: root.label("alarms.add"); onClicked: root.editAlarm(root.snapshot.new_alarm) }
            }

            ColumnLayout {
                visible: root.page === "alarm_editor"
                Layout.fillWidth: true
                TextField {
                    id: alarmName
                    text: root.draft?.label ?? ""
                    placeholderText: root.label("editor.name")
                    Accessible.name: placeholderText
                    Layout.fillWidth: true
                    onTextEdited: root.edit("label", text)
                }
                RowLayout {
                    PanelNumber { title: root.label("editor.hour"); current: root.draft?.hour ?? 0; maximum: 23; onEdited: value => root.edit("hour", value) }
                    PanelNumber { title: root.label("editor.minute"); current: root.draft?.minute ?? 0; maximum: 59; onEdited: value => root.edit("minute", value) }
                }
                PanelLabel { Layout.fillWidth: true; text: root.preview }
                PanelLabel { text: root.label("editor.repeat") }
                Flow {
                    Layout.fillWidth: true
                    spacing: 4
                    Repeater {
                        model: root.snapshot.weekdays ?? []
                        delegate: CheckBox {
                            required property int index
                            required property string modelData
                            text: modelData
                            checked: root.draft?.repeat[index] === true
                            onToggled: {
                                const values = root.draft.repeat.slice()
                                values[index] = checked
                                root.edit("repeat", values)
                            }
                        }
                    }
                }
                PanelLabel { visible: !root.draft?.repeat.some(day => day); text: root.label("editor.rings_once") }
                PanelLabel { text: root.label("editor.sound") }
                SoundOptions { selected: root.draft?.sound ?? ""; onSelect: choice => root.edit("sound", choice) }
                Button {
                    text: root.label("editor.sound_test")
                    onClicked: connection.send("test_alarm_sound", root.draft)
                }
                PanelNumber { title: root.label("editor.snooze"); minimum: 1; maximum: root.snapshot.snooze_max ?? 60; current: root.draft?.snooze ?? 5; onEdited: value => root.edit("snooze", value) }
                Flow {
                    Layout.fillWidth: true
                    spacing: 4
                    Button { text: root.label("editor.save"); onClicked: connection.send("alarm_save", root.draft) }
                    Button { text: root.label("action.cancel"); onClicked: root.showPage("alarms") }
                    Button { visible: !!root.draft?.id; text: root.label("editor.delete"); onClicked: connection.send("alarm_delete", root.draft.id) }
                }
            }

            ColumnLayout {
                visible: root.page === "settings"
                Layout.fillWidth: true
                PanelLabel { text: root.label("settings.section.display"); font.bold: true }
                RowLayout {
                    PanelLabel { text: root.label("settings.hour_cycle") }
                    Button {
                        text: root.label("settings.hour_12")
                        checked: root.settings.hour_cycle === "h12"
                        onClicked: root.preference("hour_cycle", "h12")
                    }
                    Button {
                        text: root.label("settings.hour_24")
                        checked: root.settings.hour_cycle === "h24"
                        onClicked: root.preference("hour_cycle", "h24")
                    }
                }
                CheckBox {
                    text: root.label("settings.show_seconds")
                    checked: root.settings.show_seconds === true
                    onToggled: root.preference("show_seconds", checked)
                }
                PanelLabel { text: root.label("settings.section.sounds"); font.bold: true }
                PanelNumber {
                    title: root.label("settings.volume")
                    minimum: 10
                    maximum: 100
                    current: root.settings.alarm_volume ?? 80
                    onEdited: value => root.preference("alarm_volume", value)
                }
                Button { text: root.label("settings.sound_test"); onClicked: connection.send("test_sound", "chime") }
                PanelLabel { text: root.label("settings.timer_sound") }
                SoundOptions { selected: root.settings.timer_sound?.sound ?? ""; onSelect: choice => root.preference("timer_sound", choice) }
                Button { text: root.label("action.test_sound"); onClicked: connection.send("test_sound") }
                PanelLabel { text: root.label("settings.ring_limit") }
                Flow {
                    Layout.fillWidth: true
                    spacing: 4
                    Repeater {
                        model: root.snapshot.ring_limits ?? []
                        delegate: Button {
                            required property var modelData
                            text: modelData.label
                            checked: root.settings.ring_limit_minutes === modelData.minutes
                            onClicked: root.preference("ring_limit_minutes", modelData.minutes)
                        }
                    }
                }
                PanelLabel { text: root.label("settings.section.running"); font.bold: true }
                CheckBox {
                    text: root.label("settings.background")
                    checked: root.settings.keep_in_background === true
                    onToggled: root.preference("keep_in_background", checked)
                }
                CheckBox {
                    text: root.label("settings.autostart")
                    enabled: typeof root.snapshot.autostart === "boolean"
                    checked: root.snapshot.autostart === true
                    onToggled: root.preference("autostart", checked)
                }
                PanelLabel {
                    Layout.fillWidth: true
                    text: root.label(typeof root.snapshot.autostart === "boolean" ? "settings.autostart_hint" : "settings.autostart_unavailable")
                }
                PanelLabel { Layout.fillWidth: true; text: root.label("settings.reliability") }
            }
        }
    }
}
