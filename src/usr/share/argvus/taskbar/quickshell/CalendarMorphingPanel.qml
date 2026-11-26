pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Controls
import Quickshell.Io
import QtQuick.Layouts

FocusScope {
    id: root
    property var panelTheme: ({})
    property string initialPage: ""
    property bool focusOnOpen: true
    readonly property int preferredWidth: page === "calendar" ? 820 : 600
    readonly property int preferredHeight: page === "calendar" ? 560 : 600
    readonly property bool wideLayout: width >= 780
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
    readonly property bool backendReady: connection.ready
    signal closeRequested()
    signal backendFailed(bool wasReady)
    signal keyboardRequested()

    function label(key: string): string { return snapshot.labels?.[key] ?? "" }

    function focusContent(): void {
        switch (page) {
        case "editor": eventTitle.forceActiveFocus(); break
        case "settings": fontFamily.forceActiveFocus(); break
        default: calendarGrid.forceActiveFocus()
        }
    }

    function showPage(name: string): void {
        page = name
        const viewport = scroll.contentItem as Flickable
        if (viewport)
            viewport.contentY = 0
        focusContent()
    }

    function back(): void {
        if (page === "editor")
            connection.send("cancel")
        else if (page === "calendar")
            closeRequested()
        else
            showPage("calendar")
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
    readonly property color foreground: panelTheme.calendar?.foreground ?? panelTheme.foreground ?? "white"
    readonly property color accent: panelTheme.calendar?.focus ?? panelTheme.accent ?? "#8eb9c4"
    readonly property real elementRadius: Math.max(0, panelTheme.elementRadius ?? panelTheme.radius ?? 0)
    readonly property color surface: panelTheme.calendar?.surface ?? panelTheme.systemBackground ?? "#30343b"
    readonly property color subtle: Qt.rgba(foreground.r, foreground.g, foreground.b, 0.06)
    readonly property color divider: Qt.rgba(foreground.r, foreground.g, foreground.b, 0.16)
    readonly property color accentForeground: {
        const luminance = 0.2126 * accent.r + 0.7152 * accent.g + 0.0722 * accent.b
        return panelTheme.selectedForeground ?? (luminance > 0.55 ? "#17191d" : "#ffffff")
    }
    palette.windowText: foreground
    palette.text: foreground
    palette.buttonText: foreground
    palette.highlight: panelTheme.calendar?.focus ?? panelTheme.accent ?? "#a8c7ff"
    palette.base: panelTheme.background ?? "#252830"
    palette.button: panelTheme.calendar?.surface ?? panelTheme.systemBackground ?? "#30343b"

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

    component PanelLabel: Label {
        color: root.palette.windowText
        wrapMode: Text.Wrap
        textFormat: Text.PlainText
        font.family: root.snapshot.settings?.font_family ?? root.panelTheme.applicationFontFamily ?? "monospace"
    }

    component PanelButton: Button {
        id: control
        property string glyph: ""
        implicitWidth: Math.max(40, contentItem.implicitWidth + 18)
        implicitHeight: Math.max(32, contentItem.implicitHeight + 12)
        background: Rectangle {
            radius: root.elementRadius
            color: control.checked || control.down ? root.accent : control.hovered || control.visualFocus ? root.subtle : root.surface
            border.width: control.visualFocus || control.checked || control.highlighted ? 2 : 1
            border.color: control.visualFocus || control.checked || control.highlighted ? root.accent : root.divider
        }
        contentItem: Row {
            spacing: control.glyph !== "" && control.text !== "" ? 7 : 0
            Text {
                visible: control.glyph !== ""
                text: control.glyph
                color: control.checked || control.down ? root.accentForeground : root.accent
                font.family: "Symbols Nerd Font Mono"
                font.pixelSize: root.snapshot.settings?.font_size ?? root.panelTheme.fontSize ?? 13
                anchors.verticalCenter: parent.verticalCenter
            }
            Text {
                text: control.text
                color: control.checked || control.down ? root.accentForeground : root.foreground
                font.bold: control.font.bold
                font.family: root.snapshot.settings?.font_family ?? root.panelTheme.applicationFontFamily ?? "monospace"
                font.pixelSize: root.snapshot.settings?.font_size ?? root.panelTheme.fontSize ?? 13
                anchors.verticalCenter: parent.verticalCenter
                elide: Text.ElideRight
            }
        }
    }

    component PanelCheckBox: CheckBox {
        id: control
        contentItem: Text {
            text: control.text
            color: root.foreground
            font.family: root.snapshot.settings?.font_family ?? root.panelTheme.applicationFontFamily ?? "monospace"
            font.pixelSize: root.snapshot.settings?.font_size ?? root.panelTheme.fontSize ?? 13
            verticalAlignment: Text.AlignVCenter
            leftPadding: control.indicator.width + control.spacing
        }
        indicator: Rectangle {
            implicitWidth: 20
            implicitHeight: 20
            x: control.leftPadding
            y: control.height / 2 - height / 2
            radius: root.elementRadius
            color: control.checked ? root.accent : root.surface
            border.color: control.checked || control.visualFocus ? root.accent : root.divider
            Text {
                anchors.centerIn: parent
                text: control.checked ? "✓" : ""
                color: root.accentForeground
                font.bold: true
            }
        }
    }

    component NumberField: ColumnLayout {
        id: field
        required property string title
        required property int current
        required property int maximum
        property int minimum: 0
        signal edited(int number)
        PanelLabel { text: field.title }
        SpinBox {
            Accessible.name: field.title
            from: field.minimum
            to: field.maximum
            value: field.current
            editable: true
            onValueModified: field.edited(value)
            background: Rectangle { radius: root.elementRadius; color: root.surface; border.color: field.activeFocus ? root.accent : root.divider }
        }
    }

    component TextFieldRow: ColumnLayout {
        id: field
        required property string title
        required property string current
        property alias input: input
        signal edited(string value)
        Layout.fillWidth: true
        PanelLabel { text: field.title }
        TextField {
            id: input
            Accessible.name: field.title
            Layout.fillWidth: true
            text: field.current
            onTextEdited: field.edited(text)
            background: Rectangle { radius: root.elementRadius; color: root.surface; border.color: input.activeFocus ? root.accent : root.divider }
        }
    }

    component TimeFields: ColumnLayout {
        id: pair
        required property string title
        required property string hours
        required property string minutes
        property bool movesStart: false
        PanelLabel { text: pair.title }
        RowLayout {
            NumberField {
                title: root.label("HourShort")
                current: root.form[pair.hours] ?? 0
                maximum: 23
                onEdited: value => {
                    if (pair.movesStart)
                        root.changeStart(pair.hours, value)
                    else
                        root.edit(pair.hours, value)
                }
            }
            NumberField {
                title: root.label("MinuteShort")
                current: root.form[pair.minutes] ?? 0
                maximum: 59
                onEdited: value => {
                    if (pair.movesStart)
                        root.changeStart(pair.minutes, value)
                    else
                        root.edit(pair.minutes, value)
                }
            }
        }
    }

    ScrollView {
        id: scroll
        anchors.fill: parent
        anchors.margins: 12
        contentWidth: availableWidth
        font.family: root.snapshot.settings?.font_family ?? root.panelTheme.applicationFontFamily ?? "monospace"
        font.pixelSize: root.snapshot.settings?.font_size ?? root.panelTheme.fontSize ?? 13
        clip: true
        visible: connection.ready

        ColumnLayout {
            width: scroll.availableWidth
            spacing: 8
            PanelLabel { Layout.fillWidth: true; visible: connection.error !== ""; text: connection.error }

            ColumnLayout {
                visible: root.page === "calendar"
                Layout.fillWidth: true
                RowLayout {
                    Layout.fillWidth: true
                    Layout.bottomMargin: 4
                    PanelLabel { text: "\uf073"; color: root.accent; font.family: "Symbols Nerd Font Mono"; font.pixelSize: 19; Accessible.name: root.label("Date") }
                    Rectangle { Layout.preferredWidth: 2; Layout.preferredHeight: 22; color: root.accent }
                    PanelLabel { Layout.fillWidth: true; text: root.snapshot.title ?? ""; font.bold: true; font.pixelSize: 18; font.letterSpacing: 0.5; elide: Text.ElideRight; maximumLineCount: 1 }
                    PanelLabel { visible: root.wideLayout; text: "ARGVUS  CALENDAR"; color: root.accent; font.letterSpacing: 1 }
                }
                Rectangle { Layout.fillWidth: true; height: 1; color: root.divider }

                RowLayout {
                    Layout.fillWidth: true
                    Layout.alignment: Qt.AlignHCenter
                    PanelButton { text: "«"; Accessible.name: root.label("PreviousYear"); onClicked: connection.send("year", -1) }
                    PanelButton { text: "‹"; Accessible.name: root.label("PreviousMonth"); onClicked: connection.send("month", -1) }
                    PanelButton { glyph: "\uf05b"; text: root.label("Today"); onClicked: connection.send("today") }
                    PanelButton { text: "›"; Accessible.name: root.label("NextMonth"); onClicked: connection.send("month", 1) }
                    PanelButton { text: "»"; Accessible.name: root.label("NextYear"); onClicked: connection.send("year", 1) }
                }

                RowLayout {
                    id: calendarColumns
                    Layout.fillWidth: true
                    spacing: 12
                    ColumnLayout {
                        Layout.fillWidth: true
                        Layout.minimumWidth: 0
                        Layout.preferredWidth: 480
                        GridLayout {
                            id: calendarGrid
                            Layout.fillWidth: true
                            columns: 7
                            columnSpacing: 4
                            rowSpacing: 4
                            Repeater {
                                model: root.snapshot.weekdays ?? []
                                delegate: PanelLabel {
                                    required property string modelData
                                    Layout.fillWidth: true
                                    horizontalAlignment: Text.AlignHCenter
                                    text: modelData
                                    font.bold: true
                                }
                            }
                            Repeater {
                                model: root.snapshot.days ?? []
                                delegate: PanelButton {
                                    required property var modelData
                                    Layout.fillWidth: true
                                    Layout.preferredHeight: 34
                                    Layout.minimumWidth: 12
                                    checkable: true
                                    leftPadding: 1
                                    rightPadding: 1
                                    text: String(modelData.day).padStart(2, "0") + (modelData.has_event ? "  •" : "")
                                    Accessible.name: modelData.label
                                    checked: modelData.selected
                                    highlighted: modelData.current
                                    opacity: modelData.in_month ? 1 : 0.58
                                    onClicked: connection.send("select", modelData.date)
                                }
                            }
                        }
                    }

                    ColumnLayout {
                        Layout.fillWidth: true
                        Layout.preferredWidth: 270
                        Layout.minimumWidth: 0
                        visible: root.wideLayout
                        Rectangle {
                            Layout.fillWidth: true
                            Layout.preferredHeight: 58
                            radius: root.elementRadius
                            color: root.subtle
                            border.color: root.divider
                            RowLayout {
                                anchors.fill: parent
                                anchors.margins: 8
                                PanelLabel { text: "\uf073"; color: root.accent; font.family: "Symbols Nerd Font Mono"; font.pixelSize: 17 }
                                Rectangle { Layout.preferredWidth: 2; Layout.fillHeight: true; color: root.accent }
                                ColumnLayout {
                                    PanelLabel { text: root.snapshot.agenda ?? ""; font.bold: true; font.pixelSize: 14 }
                                    PanelLabel { text: root.snapshot.title ?? ""; color: Qt.darker(root.foreground, 1.25) }
                                }
                            }
                        }
                        Rectangle {
                            Layout.fillWidth: true
                            Layout.fillHeight: true
                            Layout.minimumHeight: 140
                            radius: root.elementRadius
                            color: root.subtle
                            border.color: root.divider
                            ColumnLayout {
                                anchors.fill: parent
                                anchors.margins: 8
                                RowLayout {
                                    PanelLabel { text: "\uf073"; color: root.accent; font.family: "Symbols Nerd Font Mono" }
                                    PanelLabel { text: root.label("Events").toUpperCase(); font.bold: true; font.letterSpacing: 1 }
                                    Item { Layout.fillWidth: true }
                                    PanelButton { visible: !root.wideLayout; glyph: "\uf271"; text: root.label("AddEvent"); enabled: root.snapshot.can_add === true; onClicked: connection.send("new") }
                                }
                                Repeater {
                                    model: root.snapshot.errors ?? []
                                    delegate: PanelLabel { required property string modelData; Layout.fillWidth: true; text: modelData }
                                }
                                PanelLabel {
                                    visible: root.snapshot.events_enabled === true && !root.snapshot.events?.length && !root.snapshot.daily_error
                                    Layout.fillWidth: true
                                    Layout.fillHeight: true
                                    horizontalAlignment: Text.AlignHCenter
                                    verticalAlignment: Text.AlignVCenter
                                    text: root.label("NoEvents")
                                }
                                Repeater {
                                    model: root.page === "calendar" ? root.snapshot.events ?? [] : []
                                    delegate: PanelButton {
                                        required property var modelData
                                        Layout.fillWidth: true
                                        text: modelData.time + "  ·  " + modelData.title
                                        enabled: !!modelData.id
                                        onClicked: connection.send("edit", modelData.id)
                                    }
                                }
                                PanelButton {
                                    visible: root.snapshot.events_enabled === true && root.wideLayout
                                    glyph: "\uf271"
                                    text: "+  " + root.label("AddEvent")
                                    enabled: root.snapshot.can_add === true
                                    onClicked: connection.send("new")
                                    ToolTip.visible: hovered && !enabled
                                    ToolTip.text: root.label("PastDate")
                                }
                            }
                        }
                        Rectangle {
                            Layout.fillWidth: true
                            Layout.preferredHeight: 80
                            radius: root.elementRadius
                            color: root.subtle
                            border.color: root.divider
                            ColumnLayout {
                                anchors.fill: parent
                                anchors.margins: 8
                                PanelLabel { text: "\uf080  " + root.label("Status").toUpperCase(); font.family: "Symbols Nerd Font Mono"; font.bold: true; color: root.accent; font.letterSpacing: 1 }
                                RowLayout {
                                    PanelLabel { text: root.label("Events") }
                                    Item { Layout.fillWidth: true }
                                    PanelLabel { text: String(root.snapshot.event_count ?? 0) }
                                }
                                RowLayout {
                                    PanelLabel { text: root.label("Reminder") }
                                    Item { Layout.fillWidth: true }
                                    PanelLabel { text: String(root.snapshot.reminder_count ?? 0) }
                                }
                            }
                        }
                    }
                }

                RowLayout {
                    visible: !root.wideLayout && root.snapshot.events_enabled === true
                    PanelLabel { Layout.fillWidth: true; text: root.snapshot.agenda ?? ""; font.bold: true }
                    PanelButton { glyph: "\uf271"; text: root.label("AddEvent"); enabled: root.snapshot.can_add === true; onClicked: connection.send("new") }
                }
                Repeater {
                    model: !root.wideLayout ? root.snapshot.errors ?? [] : []
                    delegate: PanelLabel { required property string modelData; Layout.fillWidth: true; text: modelData }
                }
                PanelLabel {
                    visible: !root.wideLayout && root.snapshot.events_enabled === true
                        && !root.snapshot.events?.length && !root.snapshot.daily_error
                    text: root.label("NoEvents")
                }
                Repeater {
                    model: !root.wideLayout && root.page === "calendar" ? root.snapshot.events ?? [] : []
                    delegate: PanelButton { required property var modelData; Layout.fillWidth: true; text: modelData.time + " · " + modelData.title; enabled: !!modelData.id; onClicked: connection.send("edit", modelData.id) }
                }

                Flow {
                    Layout.fillWidth: true
                    spacing: 6
                    PanelButton { glyph: "\uf013"; text: root.label("Settings"); onClicked: { root.preferences = Object.assign({}, root.snapshot.settings); root.showPage("settings") } }
                    PanelButton { glyph: "\uf093"; text: root.label("Import"); onClicked: root.selectFile("import") }
                    PanelButton { glyph: "\uf019"; text: root.label("Export"); onClicked: root.selectFile("export") }
                    PanelButton { glyph: "\uf05a"; text: root.label("Status"); onClicked: connection.send("status") }
                    PanelButton { glyph: "\uf021"; text: root.label("Sync"); onClicked: connection.send("sync") }
                }
            }

            ColumnLayout {
                visible: root.page === "editor"
                Layout.fillWidth: true
                enabled: root.editor?.can_save === true
                PanelLabel { text: root.label(root.editor?.editing ? "EditEvent" : "NewEvent"); font.bold: true }
                PanelLabel { text: root.editor?.date ?? "" }
                TextFieldRow {
                    id: titleRow
                    title: root.label("Title")
                    current: root.form.title ?? ""
                    onEdited: value => root.edit("title", value)
                }
                TextFieldRow { title: root.label("Location"); current: root.form.location ?? ""; onEdited: value => root.edit("location", value) }
                TextFieldRow { title: root.label("Description"); current: root.form.description ?? ""; onEdited: value => root.edit("description", value) }
                PanelCheckBox { text: root.label("AllDay"); checked: root.form.all_day === true; onToggled: root.edit("all_day", checked) }
                RowLayout {
                    TimeFields {
                        title: root.label(root.form.all_day ? "NotifyAt" : "StartTime")
                        hours: "start_hour"
                        minutes: "start_minute"
                        movesStart: true
                        enabled: !root.startPending
                    }
                    TimeFields { visible: !root.form.all_day; enabled: !root.startPending; title: root.label("EndTime"); hours: "end_hour"; minutes: "end_minute" }
                }
                PanelCheckBox {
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
                PanelCheckBox {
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

            RowLayout {
                visible: root.page === "editor"
                PanelButton { text: root.label("Cancel"); onClicked: connection.send("cancel") }
                PanelButton {
                    text: root.label("Save")
                    enabled: root.editor?.can_save === true && !root.startPending
                    onClicked: connection.send("save", root.form)
                }
                PanelButton {
                    visible: root.editor?.editing === true
                    text: root.label("Delete")
                    enabled: root.editor?.can_save === true
                    onClicked: connection.send("delete")
                }
                PanelLabel { visible: root.editor?.can_save === false; text: root.label("PastDate") }
            }

            ColumnLayout {
                visible: root.page === "settings"
                Layout.fillWidth: true
                TextFieldRow {
                    id: fontRow
                    title: root.label("FontFamily")
                    current: root.preferences.font_family ?? ""
                    onEdited: value => root.preference("font_family", value)
                }
                NumberField { title: root.label("FontSize"); current: root.preferences.font_size ?? 13; minimum: 8; maximum: 32; onEdited: value => root.preference("font_size", value) }

                PanelLabel { text: root.label("Language") }
                ComboBox {
                    id: localeList
                    Layout.fillWidth: true
                    Accessible.name: root.label("Language")
                    readonly property var tags: ["auto", ...(root.snapshot.locales ?? []).map(locale => locale.tag)]
                    model: [root.label("Automatic"), ...(root.snapshot.locales ?? []).map(locale => locale.name)]
                    currentIndex: Math.max(0, tags.indexOf(root.preferences.language))
                    onActivated: index => root.preference("language", tags[index])
                    background: Rectangle { radius: root.elementRadius; color: root.surface; border.color: localeList.visualFocus ? root.accent : root.divider }
                    contentItem: Text {
                        leftPadding: 10
                        rightPadding: localeList.indicator.width + localeList.spacing
                        text: localeList.displayText
                        color: root.foreground
                        font.family: root.snapshot.settings?.font_family ?? root.panelTheme.applicationFontFamily ?? "monospace"
                        font.pixelSize: root.snapshot.settings?.font_size ?? root.panelTheme.fontSize ?? 13
                        verticalAlignment: Text.AlignVCenter
                        elide: Text.ElideRight
                    }
                    popup.background: Rectangle { color: root.surface; border.color: root.divider; radius: root.elementRadius }
                    delegate: ItemDelegate {
                        required property string modelData
                        width: localeList.width
                        contentItem: Text {
                            text: modelData
                            color: root.foreground
                            font.family: root.snapshot.settings?.font_family ?? root.panelTheme.applicationFontFamily ?? "monospace"
                            font.pixelSize: root.snapshot.settings?.font_size ?? root.panelTheme.fontSize ?? 13
                            verticalAlignment: Text.AlignVCenter
                        }
                        background: Rectangle {
                            radius: root.elementRadius
                            color: highlighted ? root.subtle : root.surface
                            border.color: highlighted ? root.accent : "transparent"
                        }
                    }
                }

                PanelLabel { text: root.label("WeekStart") }
                RowLayout {
                    PanelButton {
                        text: root.snapshot.monday ?? ""
                        checked: root.preferences.week_start !== "sunday"
                        onClicked: root.preference("week_start", "monday")
                    }
                    PanelButton {
                        text: root.snapshot.sunday ?? ""
                        checked: root.preferences.week_start === "sunday"
                        onClicked: root.preference("week_start", "sunday")
                    }
                }

                PanelCheckBox { text: root.label("Events"); checked: root.preferences.show_events === true; onToggled: root.preference("show_events", checked) }
                NumberField { title: root.label("DefaultDuration"); current: root.preferences.default_event_duration_minutes ?? 0; maximum: 1440; onEdited: value => root.preference("default_event_duration_minutes", value) }
                NumberField { title: root.label("DefaultReminder"); current: root.preferences.default_reminder_minutes ?? 0; maximum: 1440; onEdited: value => root.preference("default_reminder_minutes", value) }
                NumberField { title: root.label("SyncEvery"); current: root.preferences.sync_interval_minutes ?? 1; minimum: 1; maximum: 1440; onEdited: value => root.preference("sync_interval_minutes", value) }
                PanelLabel { text: root.label("Editor"); font.bold: true }
                TextFieldRow { title: root.label("Command"); current: root.preferences.editor_command ?? ""; onEdited: value => root.preference("editor_command", value) }
                TextFieldRow { title: root.label("Args"); current: root.preferences.editor_args ?? ""; onEdited: value => root.preference("editor_args", value) }
                PanelLabel { text: root.label("Terminal"); font.bold: true }
                TextFieldRow { title: root.label("Command"); current: root.preferences.terminal_command ?? ""; onEdited: value => root.preference("terminal_command", value) }
                TextFieldRow { title: root.label("Args"); current: root.preferences.terminal_args ?? ""; onEdited: value => root.preference("terminal_args", value) }
                Flow {
                    Layout.fillWidth: true
                    spacing: 4
                    PanelButton { text: root.label("Cancel"); onClicked: root.showPage("calendar") }
                    PanelButton { text: root.label("Save"); onClicked: connection.send("settings", root.preferences) }
                    PanelButton { text: root.label("EditConfigFile"); onClicked: connection.send("open_config") }
                }
            }

            ColumnLayout {
                visible: root.page === "report"
                Layout.fillWidth: true
                PanelLabel { Layout.fillWidth: true; text: root.report }
                PanelButton { text: root.label("Back"); onClicked: root.showPage("calendar") }
            }
        }
    }

    readonly property Item eventTitle: titleRow.input
    readonly property Item fontFamily: fontRow.input
}
