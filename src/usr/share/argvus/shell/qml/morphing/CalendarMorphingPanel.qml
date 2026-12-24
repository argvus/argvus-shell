pragma ComponentBehavior: Bound
import QtQuick
import Quickshell.Io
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
    readonly property var snapshot: connection.snapshot ?? ({})
    readonly property bool auxiliaryFocus: choosingFile || (localeList.popup?.visible ?? false)
    property string page: "calendar"
    property var editor: null
    property var form: ({})
    property var preferences: ({})
    property string report: ""
    property string transfer: ""
    property bool startPending: false
    property bool choosingFile: false
    property bool confirmingDelete: false
    readonly property bool backendReady: connection.ready
    signal closeRequested()
    signal backendFailed(bool wasReady)
    signal keyboardRequested()

    function label(key: string): string { return snapshot.labels?.[key] ?? "" }

    function focusContent(): void {
        switch (page) {
        case "editor": eventTitle.forceActiveFocus(); break
        case "settings": fontFamily.forceActiveFocus(); break
        case "report": reportBack.forceActiveFocus(Qt.TabFocusReason); break
        default: {
            const index = (snapshot.days ?? []).findIndex(day => day.selected)
            const day = calendarDays.itemAt(Math.max(0, index))
            const target = day ?? calendarGrid
            target.forceActiveFocus(Qt.TabFocusReason)
        }
        }
    }

    function showPage(name: string): void {
        confirmingDelete = false
        page = name
        content.scrollToTop()
        focusContent()
    }

    function back(): void {
        if (confirmingDelete)
            cancelDelete()
        else if (page === "editor")
            connection.send("cancel")
        else if (page === "calendar")
            closeRequested()
        else
            showPage("calendar")
    }

    function cancelDelete(): void {
        confirmingDelete = false
        deleteEvent.forceActiveFocus(Qt.TabFocusReason)
    }

    function edit(field: string, value: var): void {
        form = Object.assign({}, form, { [field]: value })
    }

    function preference(field: string, value: var): void {
        preferences = Object.assign({}, preferences, { [field]: value })
    }

    function changeStart(field: string, value: int): void {
        const previous = form
        edit(field, value)
        startPending = true
        connection.send("editor_start", { hour: form.start_hour, minute: form.start_minute, values: previous })
    }

    function selectFile(action: string): void {
        if (choosingFile)
            return
        transfer = action
        choosingFile = true
        filePicker.running = true
    }

    LayoutMirroring.enabled: snapshot.rtl === true
    LayoutMirroring.childrenInherit: true

    Keys.onPressed: event => {
        if (choosingFile)
            return
        if (event.key === Qt.Key_Escape) {
            back()
        } else if (page === "calendar") {
            const byYear = (event.modifiers & Qt.ControlModifier) !== 0
            switch (event.key) {
            case Qt.Key_T: connection.send("today"); break
            case Qt.Key_N: if (snapshot.can_add) connection.send("new"); break
            case Qt.Key_Left: connection.send("day", snapshot.rtl ? 1 : -1); break
            case Qt.Key_Right: connection.send("day", snapshot.rtl ? -1 : 1); break
            case Qt.Key_Up: connection.send("day", -7); break
            case Qt.Key_Down: connection.send("day", 7); break
            case Qt.Key_PageUp: connection.send(byYear ? "year" : "month", -1); break
            case Qt.Key_PageDown: connection.send(byYear ? "year" : "month", 1); break
            default: return
            }
        } else {
            return
        }
        event.accepted = true
    }

    // Calendar has its own font preference; colors and corners stay shared.
    PanelStyle {
        id: look
        theme: root.panelTheme
        fontFamily: root.snapshot.settings?.font_family || (theme.applicationFontFamily ?? theme.fontFamily ?? "sans-serif")
        fontSize: root.snapshot.settings?.font_size ?? theme.applicationFontSize ?? theme.fontSize ?? 13
    }

    MorphingClient {
        id: connection
        command: "taskbar-calendar"
        pollInterval: 3000
        onReadyChanged: if (ready && root.focusOnOpen) root.focusContent()
        onFailed: root.backendFailed(ready)
        onResult: (action, data) => {
            if (action === "new" || action === "edit") {
                root.editor = data
                root.form = Object.assign({}, data.values)
                root.showPage("editor")
            } else if (action === "editor_start") {
                root.edit("end_hour", data.end_hour)
                root.edit("end_minute", data.end_minute)
                root.startPending = false
            } else if (["save", "delete", "cancel", "settings"].includes(action)) {
                root.showPage("calendar")
            } else if (action === "status" || action === "sync") {
                root.report = data
                root.showPage("report")
            }
        }
        onErrorChanged: if (error !== "") root.startPending = false
    }

    Process {
        id: filePicker
        command: ["argvus", "taskbar-calendar", "--morphing-file", root.transfer]
        stdout: StdioCollector { id: selectedFile }
        stderr: StdioCollector { id: pickerErrors }
        onExited: (exitCode, _) => {
            const path = selectedFile.text.trim()
            if (exitCode === 0 && path !== "")
                connection.send(root.transfer, path)
            else if (exitCode !== 0)
                connection.error = pickerErrors.text.trim()
            restoreKeyboard.restart()
        }
    }

    Timer {
        id: restoreKeyboard
        interval: 150
        onTriggered: {
            root.keyboardRequested()
            root.choosingFile = false
        }
    }

    component TextFieldRow: ColumnLayout {
        id: field
        required property string title
        required property string current
        property alias input: input
        signal edited(string value)
        Layout.fillWidth: true
        spacing: 6
        PanelLabel { ui: look; muted: true; text: field.title }
        PanelTextField {
            id: input
            ui: look
            Accessible.name: field.title
            text: field.current
            onTextEdited: field.edited(text)
        }
    }

    component TimeFields: ColumnLayout {
        id: pair
        required property string title
        required property string hours
        required property string minutes
        property bool movesStart: false
        spacing: 6

        function change(field: string, value: int): void {
            if (movesStart)
                root.changeStart(field, value)
            else
                root.edit(field, value)
        }

        PanelLabel { ui: look; text: pair.title }
        RowLayout {
            spacing: 14
            PanelNumber {
                ui: look
                stacked: true
                title: root.label("HourShort")
                current: root.form[pair.hours] ?? 0
                maximum: 23
                onEdited: value => pair.change(pair.hours, value)
            }
            PanelNumber {
                ui: look
                stacked: true
                title: root.label("MinuteShort")
                current: root.form[pair.minutes] ?? 0
                maximum: 59
                onEdited: value => pair.change(pair.minutes, value)
            }
        }
    }

    PanelPage {
        id: content
        ui: look
        visible: connection.ready

        PanelHeader {
            ui: look
            title: "Calendar"
            subtitle: root.snapshot.title ?? ""
        }

        PanelNotice { ui: look; warning: true; message: connection.error }

        GridLayout {
            id: calendarColumns
            visible: root.page === "calendar"
            Layout.fillWidth: true
            columns: root.wideLayout ? 2 : 1
            columnSpacing: 14
            rowSpacing: 14

            PanelCard {
                ui: look
                Layout.fillHeight: true
                RowLayout {
                    Layout.alignment: Qt.AlignHCenter
                    spacing: 6
                    PanelIconButton { ui: look; glyph: root.snapshot.rtl ? "\uf101" : "\uf100"; hint: root.label("PreviousYear"); onClicked: connection.send("year", -1) }
                    PanelIconButton { ui: look; glyph: root.snapshot.rtl ? "\uf105" : "\uf104"; hint: root.label("PreviousMonth"); onClicked: connection.send("month", -1) }
                    PanelButton { ui: look; primary: true; glyph: "\uf05b"; text: root.label("Today"); onClicked: connection.send("today") }
                    PanelIconButton { ui: look; glyph: root.snapshot.rtl ? "\uf104" : "\uf105"; hint: root.label("NextMonth"); onClicked: connection.send("month", 1) }
                    PanelIconButton { ui: look; glyph: root.snapshot.rtl ? "\uf100" : "\uf101"; hint: root.label("NextYear"); onClicked: connection.send("year", 1) }
                }

                GridLayout {
                    id: calendarGrid
                    Accessible.role: Accessible.Table
                    Accessible.name: root.label("Calendar")
                    Accessible.focusable: true
                    Layout.fillWidth: true
                    Layout.fillHeight: true
                    columns: 7
                    columnSpacing: 4
                    uniformCellWidths: true
                    rowSpacing: 4
                    Repeater {
                        model: root.snapshot.weekdays ?? []
                        delegate: PanelLabel {
                            required property string modelData
                            ui: look
                            muted: true
                            Layout.fillWidth: true
                            horizontalAlignment: Text.AlignHCenter
                            text: modelData
                            wrapMode: Text.NoWrap
                            elide: Text.ElideRight
                            font.weight: Font.DemiBold
                            font.pixelSize: look.smallSize
                        }
                    }
                    Repeater {
                        id: calendarDays
                        model: root.snapshot.days ?? []
                        delegate: PanelButton {
                            id: dayButton
                            required property var modelData
                            // A backend from before the counter only sends has_event.
                            readonly property int events: modelData.event_count ?? (modelData.has_event ? 1 : 0)
                            ui: look
                            Layout.fillWidth: true
                            Layout.fillHeight: true
                            Layout.preferredHeight: root.wideLayout ? 44 : 36
                            Layout.maximumHeight: 64
                            Layout.minimumWidth: 12
                            leftPadding: 1
                            rightPadding: 1
                            text: String(modelData.day)
                            selected: modelData.selected
                            highlighted: modelData.current
                            Accessible.name: modelData.label
                            onClicked: connection.send("select", modelData.date)
                            contentItem: Item {
                                PanelLabel {
                                    ui: look
                                    anchors.centerIn: parent
                                    anchors.verticalCenterOffset: dayButton.events > 0 ? -3 : 0
                                    text: dayButton.text
                                    wrapMode: Text.NoWrap
                                    color: dayButton.highlighted ? look.accentInk : look.foreground
                                    opacity: dayButton.modelData.in_month ? 1 : 0.62
                                    font.weight: dayButton.selected || dayButton.highlighted ? Font.Bold : Font.Normal
                                }
                                Row {
                                    anchors.horizontalCenter: parent.horizontalCenter
                                    anchors.bottom: parent.bottom
                                    spacing: 3
                                    Repeater {
                                        model: Math.min(3, dayButton.events)
                                        delegate: Rectangle {
                                            implicitWidth: 4
                                            implicitHeight: 4
                                            radius: Math.min(2, look.radius)
                                            color: look.accentInk
                                        }
                                    }
                                }
                            }
                        }
                    }
                }
            }

            ColumnLayout {
                Layout.alignment: Qt.AlignTop
                Layout.fillWidth: !root.wideLayout
                Layout.preferredWidth: root.wideLayout ? 310 : -1
                Layout.maximumWidth: root.wideLayout ? 310 : Number.POSITIVE_INFINITY
                Layout.minimumWidth: 0
                spacing: 14

                PanelCard {
                    ui: look
                    PanelHeading { ui: look; glyph: "\uf073"; title: root.snapshot.agenda ?? "" }
                    PanelLabel {
                        ui: look
                        muted: true
                        visible: root.snapshot.events_enabled === true
                        Layout.fillWidth: true
                        text: root.label("Events") + ": " + (root.snapshot.event_count ?? 0) + "  ·  "
                            + (root.label("Reminders") || root.label("Reminder")) + ": " + (root.snapshot.reminder_count ?? 0)
                    }
                    Repeater {
                        model: root.snapshot.errors ?? []
                        delegate: PanelLabel { required property string modelData; ui: look; Layout.fillWidth: true; color: look.dangerInk; text: modelData }
                    }
                    PanelLabel {
                        ui: look
                        visible: root.snapshot.events_enabled === true && !root.snapshot.events?.length && !root.snapshot.daily_error
                        Layout.fillWidth: true
                        Layout.topMargin: 8
                        Layout.bottomMargin: 8
                        horizontalAlignment: Text.AlignHCenter
                        text: root.label("NoEvents")
                    }
                    Repeater {
                        model: root.page === "calendar" ? root.snapshot.events ?? [] : []
                        delegate: PanelButton {
                            required property var modelData
                            ui: look
                            alignLeft: true
                            Layout.fillWidth: true
                            Layout.minimumWidth: 0
                            glyph: "\uf017"
                            text: modelData.time + "  ·  " + modelData.title
                            enabled: !!modelData.id
                            onClicked: connection.send("edit", modelData.id)
                        }
                    }
                    PanelButton {
                        id: addEvent
                        ui: look
                        visible: root.snapshot.events_enabled === true
                        Layout.fillWidth: true
                        glyph: "\uf271"
                        text: root.label("AddEvent")
                        enabled: root.snapshot.can_add === true
                        onClicked: connection.send("new")
                    }
                    PanelLabel {
                        ui: look
                        muted: true
                        visible: addEvent.visible && !addEvent.enabled
                        Layout.fillWidth: true
                        text: root.label("PastDate")
                        font.pixelSize: look.smallSize
                    }
                }

                PanelCard {
                    ui: look
                    visible: !!root.snapshot.upcoming?.length
                    PanelHeading { ui: look; glyph: "\uf133"; title: root.label("Upcoming") }
                    Repeater {
                        model: root.page === "calendar" ? root.snapshot.upcoming ?? [] : []
                        delegate: PanelButton {
                            id: upcoming
                            required property var modelData
                            ui: look
                            Layout.fillWidth: true
                            Layout.minimumWidth: 0
                            text: modelData.title
                            Accessible.name: [modelData.day, modelData.time, modelData.title].join(", ")
                            onClicked: connection.send("select", modelData.date)
                            contentItem: ColumnLayout {
                                spacing: 1
                                PanelLabel {
                                    ui: look
                                    Layout.fillWidth: true
                                    text: upcoming.text
                                    wrapMode: Text.NoWrap
                                    elide: Text.ElideRight
                                }
                                PanelLabel {
                                    ui: look
                                    muted: true
                                    Layout.fillWidth: true
                                    text: upcoming.modelData.day + "  ·  " + upcoming.modelData.time
                                    wrapMode: Text.NoWrap
                                    elide: Text.ElideRight
                                    font.pixelSize: look.smallSize
                                }
                            }
                        }
                    }
                }
            }
        }

        GridLayout {
            visible: root.page === "calendar"
            Layout.fillWidth: true
            columns: root.wideLayout ? 5 : 2
            columnSpacing: 6
            rowSpacing: 6
            PanelButton {
                ui: look
                Layout.fillWidth: true
                glyph: "\uf013"
                text: root.label("Settings")
                onClicked: {
                    root.preferences = Object.assign({}, root.snapshot.settings)
                    root.showPage("settings")
                }
            }
            PanelButton { ui: look; Layout.fillWidth: true; glyph: "\uf093"; text: root.label("Import"); onClicked: root.selectFile("import") }
            PanelButton { ui: look; Layout.fillWidth: true; glyph: "\uf019"; text: root.label("Export"); onClicked: root.selectFile("export") }
            PanelButton { ui: look; Layout.fillWidth: true; glyph: "\uf05a"; text: root.label("Status"); onClicked: connection.send("status") }
            PanelButton { ui: look; Layout.fillWidth: true; glyph: "\uf021"; text: root.label("Sync"); onClicked: connection.send("sync") }
        }

        ColumnLayout {
            visible: root.page === "editor"
            Layout.fillWidth: true
            spacing: 14

            GridLayout {
                Layout.fillWidth: true
                enabled: root.editor?.can_save === true && !root.confirmingDelete
                columns: root.wideLayout ? 2 : 1
                columnSpacing: 14
                rowSpacing: 14
                uniformCellWidths: true

                PanelCard {
                    ui: look
                    PanelHeading { ui: look; glyph: "\uf044"; title: root.label(root.editor?.editing ? "EditEvent" : "NewEvent") }
                    PanelLabel { ui: look; muted: true; Layout.fillWidth: true; text: root.editor?.date ?? "" }
                    TextFieldRow {
                        id: titleRow
                        title: root.label("Title")
                        current: root.form.title ?? ""
                        onEdited: value => root.edit("title", value)
                    }
                    TextFieldRow { title: root.label("Location"); current: root.form.location ?? ""; onEdited: value => root.edit("location", value) }
                    TextFieldRow { title: root.label("Description"); current: root.form.description ?? ""; onEdited: value => root.edit("description", value) }
                }

                ColumnLayout {
                    Layout.fillWidth: true
                    Layout.alignment: Qt.AlignTop
                    spacing: 14
                    PanelCard {
                        ui: look
                        PanelSwitch { ui: look; text: root.label("AllDay"); checked: root.form.all_day === true; onToggled: root.edit("all_day", checked) }
                        TimeFields {
                            title: root.label(root.form.all_day ? "NotifyAt" : "StartTime")
                            hours: "start_hour"
                            minutes: "start_minute"
                            movesStart: true
                            enabled: !root.startPending
                        }
                        TimeFields { visible: !root.form.all_day; enabled: !root.startPending; title: root.label("EndTime"); hours: "end_hour"; minutes: "end_minute" }
                    }
                    PanelCard {
                        ui: look
                        PanelSwitch {
                            ui: look
                            text: root.label("Reminder")
                            checked: root.form.reminder_enabled === true
                            onToggled: root.edit("reminder_enabled", checked)
                        }
                        TimeFields {
                            title: root.label("Before")
                            visible: root.form.reminder_enabled === true
                            hours: "reminder_hours"
                            minutes: "reminder_minutes"
                        }
                        PanelSwitch {
                            ui: look
                            visible: root.form.all_day === true
                            text: root.label("Repeat")
                            checked: root.form.repeat_all_day === true
                            onToggled: root.edit("repeat_all_day", checked)
                        }
                        TimeFields {
                            visible: root.form.all_day === true && root.form.repeat_all_day === true
                            title: root.label("Repeat")
                            hours: "repeat_hours"
                            minutes: "repeat_minutes"
                        }
                    }
                }
            }

            PanelLabel { ui: look; Layout.fillWidth: true; visible: root.editor?.can_save === false; color: look.dangerInk; text: root.label("PastDate") }

            RowLayout {
                visible: !root.confirmingDelete
                spacing: 8
                PanelButton {
                    ui: look
                    primary: true
                    glyph: "\uf00c"
                    text: root.label("Save")
                    enabled: root.editor?.can_save === true && !root.startPending
                    onClicked: connection.send("save", root.form)
                }
                PanelButton { ui: look; glyph: "\uf00d"; text: root.label("Cancel"); onClicked: connection.send("cancel") }
                Item { Layout.fillWidth: true }
                PanelButton {
                    id: deleteEvent
                    ui: look
                    danger: true
                    visible: root.editor?.editing === true
                    glyph: "\uf1f8"
                    text: root.label("Delete")
                    enabled: root.editor?.can_save === true
                    onClicked: {
                        root.confirmingDelete = true
                        deleteConfirmation.focusCancel()
                    }
                }
            }
            PanelConfirm {
                id: deleteConfirmation
                ui: look
                visible: root.confirmingDelete
                question: root.label("DeleteConfirm") || root.label("Delete")
                detail: root.form.title ?? ""
                cancelLabel: root.label("Cancel")
                confirmLabel: root.label("Delete")
                onCanceled: root.cancelDelete()
                onConfirmed: connection.send("delete")
            }
        }

        ColumnLayout {
            visible: root.page === "settings"
            Layout.fillWidth: true
            spacing: 14
            GridLayout {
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
                        PanelHeading { ui: look; glyph: "\uf013"; title: root.label("Settings") }
                        TextFieldRow {
                            id: fontRow
                            title: root.label("FontFamily")
                            current: root.preferences.font_family ?? ""
                            onEdited: value => root.preference("font_family", value)
                        }
                        PanelNumber { ui: look; title: root.label("FontSize"); current: root.preferences.font_size ?? 13; minimum: 8; maximum: 32; onEdited: value => root.preference("font_size", value) }
                        PanelLabel { ui: look; muted: true; text: root.label("Language") }
                        PanelComboBox {
                            id: localeList
                            ui: look
                            viewport: content
                            Accessible.name: root.label("Language")
                            readonly property var tags: ["auto", ...(root.snapshot.locales ?? []).map(locale => locale.tag)]
                            model: [root.label("Automatic"), ...(root.snapshot.locales ?? []).map(locale => locale.name)]
                            currentIndex: Math.max(0, tags.indexOf(root.preferences.language))
                            onActivated: index => root.preference("language", tags[index])
                        }
                        PanelLabel { ui: look; muted: true; text: root.label("WeekStart") }
                        RowLayout {
                            spacing: 6
                            PanelButton {
                                ui: look
                                Layout.fillWidth: true
                                text: root.snapshot.monday ?? ""
                                selected: root.preferences.week_start !== "sunday"
                                onClicked: root.preference("week_start", "monday")
                            }
                            PanelButton {
                                ui: look
                                Layout.fillWidth: true
                                text: root.snapshot.sunday ?? ""
                                selected: root.preferences.week_start === "sunday"
                                onClicked: root.preference("week_start", "sunday")
                            }
                        }
                    }
                }

                ColumnLayout {
                    Layout.fillWidth: true
                    Layout.alignment: Qt.AlignTop
                    spacing: 14
                    PanelCard {
                        ui: look
                        PanelHeading { ui: look; glyph: "\uf073"; title: root.label("Events") }
                        PanelSwitch { ui: look; text: root.label("Events"); checked: root.preferences.show_events === true; onToggled: root.preference("show_events", checked) }
                        PanelNumber { ui: look; title: root.label("DefaultDuration"); current: root.preferences.default_event_duration_minutes ?? 0; maximum: 1440; onEdited: value => root.preference("default_event_duration_minutes", value) }
                        PanelNumber { ui: look; title: root.label("DefaultReminder"); current: root.preferences.default_reminder_minutes ?? 0; maximum: 1440; onEdited: value => root.preference("default_reminder_minutes", value) }
                        PanelNumber { ui: look; title: root.label("SyncEvery"); current: root.preferences.sync_interval_minutes ?? 1; minimum: 1; maximum: 1440; onEdited: value => root.preference("sync_interval_minutes", value) }
                    }
                    PanelCard {
                        ui: look
                        PanelHeading { ui: look; glyph: "\uf044"; title: root.label("Editor") }
                        TextFieldRow { title: root.label("Command"); current: root.preferences.editor_command ?? ""; onEdited: value => root.preference("editor_command", value) }
                        TextFieldRow { title: root.label("Args"); current: root.preferences.editor_args ?? ""; onEdited: value => root.preference("editor_args", value) }
                        PanelHeading { ui: look; glyph: "\uf120"; title: root.label("Terminal") }
                        TextFieldRow { title: root.label("Command"); current: root.preferences.terminal_command ?? ""; onEdited: value => root.preference("terminal_command", value) }
                        TextFieldRow { title: root.label("Args"); current: root.preferences.terminal_args ?? ""; onEdited: value => root.preference("terminal_args", value) }
                    }
                }
            }
            Flow {
                Layout.fillWidth: true
                spacing: 8
                PanelButton { ui: look; primary: true; glyph: "\uf00c"; text: root.label("Save"); onClicked: connection.send("settings", root.preferences) }
                PanelButton { ui: look; glyph: "\uf00d"; text: root.label("Cancel"); onClicked: root.showPage("calendar") }
                PanelButton { ui: look; glyph: "\uf044"; text: root.label("EditConfigFile"); onClicked: connection.send("open_config") }
            }
        }

        PanelCard {
            ui: look
            visible: root.page === "report"
            PanelHeading { ui: look; glyph: "\uf05a"; title: root.label("Status") }
            PanelLabel { ui: look; Layout.fillWidth: true; text: root.report }
            PanelButton {
                id: reportBack
                ui: look
                glyph: root.snapshot.rtl ? "\uf061" : "\uf060"
                text: root.label("Back")
                onClicked: root.showPage("calendar")
            }
        }
    }

    readonly property Item eventTitle: titleRow.input
    readonly property Item fontFamily: fontRow.input
}
