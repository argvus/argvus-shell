pragma ComponentBehavior: Bound
import QtQuick
import "MorphingContrast.js" as Contrast
import QtQuick.Controls
import Quickshell.Io
import QtQuick.Layouts

FocusScope {
    id: root
    property var panelTheme: ({})
    property string initialPage: ""
    property bool focusOnOpen: true
    readonly property int preferredWidth: 940
    readonly property int preferredHeight: Math.ceil(Math.min(
        Math.max(0, pageContent.implicitHeight) + 56,
        Math.max(1, panelCapacity)))
    property int panelCapacity: 640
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
    readonly property bool backendReady: connection.ready
    signal closeRequested()
    signal backendFailed(bool wasReady)
    signal keyboardRequested()

    function label(key: string): string { return snapshot.labels?.[key] ?? "" }

    function focusContent(): void {
        switch (page) {
        case "editor": eventTitle.forceActiveFocus(); break
        case "settings": fontFamily.forceActiveFocus(); break
        default: {
            const index = (snapshot.days ?? []).findIndex(day => day.selected)
            const day = calendarDays.itemAt(Math.max(0, index))
            const target = day ?? calendarGrid
            target.forceActiveFocus(Qt.TabFocusReason)
        }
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
    readonly property color morphingFill: Contrast.panelFill(panelTheme)
    readonly property bool lightTheme: Contrast.isLight(panelTheme)
    readonly property color foreground: Contrast.readableInk(panelTheme.calendar?.foreground ?? panelTheme.foreground ?? "white", lightTheme)
    readonly property color accent: panelTheme.calendar?.focus ?? panelTheme.accent ?? "#8eb9c4"
    readonly property color accentInk: Contrast.readableInk(accent, lightTheme)
    readonly property real elementRadius: Math.max(0, panelTheme.elementRadius ?? panelTheme.radius ?? 0)
    readonly property color surface: Contrast.surfaceColor(
        panelTheme.calendar?.surface ?? panelTheme.systemBackground ?? "#30343b", 0.30, lightTheme)
    readonly property color subtle: Qt.alpha(foreground, 0.10)
    readonly property color divider: Qt.alpha(foreground, 0.24)
    readonly property color accentForeground: Contrast.accentForeground(accent)
    palette.windowText: foreground
    palette.text: foreground
    palette.buttonText: foreground
    palette.highlight: panelTheme.calendar?.focus ?? panelTheme.accent ?? "#a8c7ff"
    palette.base: surface
    palette.button: surface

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
        property bool primary: false
        property bool thinBorder: false
        readonly property bool accentFill: enabled && (checked || down || primary)
        readonly property color buttonInk: accentFill ? root.accentForeground : enabled
            ? root.foreground : Qt.tint(root.foreground, Qt.alpha(root.surface, 0.35))
        property int labelSize: root.snapshot.settings?.font_size ?? root.panelTheme.fontSize ?? 13
        implicitWidth: Math.max(32, contentItem.implicitWidth + 14)
        implicitHeight: Math.max(32, contentItem.implicitHeight + 12)
        background: Rectangle {
            radius: root.elementRadius
            color: control.accentFill ? root.accent
                : control.hovered || control.visualFocus ? Qt.tint(root.surface, root.subtle) : root.surface
            border.width: control.thinBorder ? 1
                : control.visualFocus || control.checked || control.highlighted || control.primary ? 2 : 1
            border.color: control.enabled && (control.visualFocus || control.checked || control.highlighted || control.primary)
                ? root.accentInk : root.divider
        }
        contentItem: RowLayout {
            spacing: control.glyph !== "" && control.text !== "" ? 7 : 0
            Text {
                visible: control.glyph !== ""
                text: control.glyph
                color: control.accentFill || !control.enabled ? control.buttonInk : root.accentInk
                font.family: "Symbols Nerd Font Mono"
                font.pixelSize: control.labelSize
            }
            Text {
                text: control.text
                Layout.fillWidth: true
                horizontalAlignment: control.glyph === "" ? Text.AlignHCenter : Text.AlignLeft
                textFormat: Text.PlainText
                color: control.buttonInk
                font.bold: control.font.bold
                font.family: root.snapshot.settings?.font_family ?? root.panelTheme.applicationFontFamily ?? "monospace"
                font.pixelSize: control.labelSize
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

    component SettingsCard: Rectangle {
        default property alias fields: cardFields.data
        Layout.fillWidth: true
        implicitHeight: cardFields.implicitHeight + 20
        radius: root.elementRadius
        color: root.subtle
        border.color: root.divider

        ColumnLayout {
            id: cardFields
            anchors.fill: parent
            anchors.margins: 10
            spacing: 8
        }
    }

    component SettingsHeading: RowLayout {
        id: heading
        property string glyph
        property string title

        PanelLabel {
            text: heading.glyph
            color: root.accentInk
            font.family: "Symbols Nerd Font Mono"
        }
        PanelLabel { text: heading.title; font.bold: true; font.pixelSize: 15 }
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
        anchors.margins: 20
        contentWidth: availableWidth
        font.family: root.snapshot.settings?.font_family ?? root.panelTheme.applicationFontFamily ?? "monospace"
        font.pixelSize: root.snapshot.settings?.font_size ?? root.panelTheme.fontSize ?? 13
        clip: true
        visible: connection.ready

        ColumnLayout {
            id: pageContent
            width: scroll.availableWidth
            spacing: 14
            PanelLabel { Layout.fillWidth: true; visible: connection.error !== ""; text: connection.error }

            ColumnLayout {
                id: calendarPage
                spacing: 8
                visible: root.page === "calendar"
                Layout.fillWidth: true
                RowLayout {
                    Layout.fillWidth: true
                    Layout.bottomMargin: 4
                    Rectangle {
                        radius: root.elementRadius
                        color: root.accent
                        implicitWidth: brandName.implicitWidth + 16
                        implicitHeight: brandName.implicitHeight + 8
                        Label {
                            id: brandName
                            anchors.centerIn: parent
                            text: "ARGVUS"
                            color: root.accentForeground
                            font.bold: true
                            font.weight: Font.DemiBold
                        }
                    }
                    PanelLabel {
                        text: "Calendar"
                        font.pixelSize: 17
                        font.weight: Font.DemiBold
                    }
                    Item { Layout.fillWidth: true }
                    PanelLabel {
                        Layout.fillWidth: true
                        horizontalAlignment: Text.AlignRight
                        wrapMode: Text.NoWrap
                        text: (root.snapshot.title ?? "").toLocaleUpperCase()
                        color: root.accentInk
                        font.bold: true
                        font.pixelSize: 17
                        font.letterSpacing: 0.5
                        elide: Text.ElideRight
                        maximumLineCount: 1
                    }
                }
                Rectangle { Layout.fillWidth: true; implicitHeight: 1; color: root.divider }

                RowLayout {
                    id: calendarColumns
                    Layout.fillWidth: true
                    spacing: 18
                    ColumnLayout {
                        Layout.fillWidth: true
                        Layout.minimumWidth: root.wideLayout ? 380 : 0
                        Layout.alignment: Qt.AlignTop
                        spacing: 12
                        RowLayout {
                            Layout.alignment: Qt.AlignHCenter
                            spacing: 8
                            PanelButton { labelSize: 14; Layout.preferredWidth: 36; Layout.preferredHeight: 32; text: "«"; Accessible.name: root.label("PreviousYear"); onClicked: connection.send("year", -1) }
                            PanelButton { labelSize: 14; Layout.preferredWidth: 36; Layout.preferredHeight: 32; text: "‹"; Accessible.name: root.label("PreviousMonth"); onClicked: connection.send("month", -1) }
                            PanelButton { labelSize: 14; Layout.preferredHeight: 32; glyph: "\uf05b"; text: root.label("Today"); primary: true; thinBorder: true; onClicked: connection.send("today") }
                            PanelButton { labelSize: 14; Layout.preferredWidth: 36; Layout.preferredHeight: 32; text: "›"; Accessible.name: root.label("NextMonth"); onClicked: connection.send("month", 1) }
                            PanelButton { labelSize: 14; Layout.preferredWidth: 36; Layout.preferredHeight: 32; text: "»"; Accessible.name: root.label("NextYear"); onClicked: connection.send("year", 1) }
                        }

                        GridLayout {
                            id: calendarGrid
                            Accessible.role: Accessible.Table
                            Accessible.name: root.label("Calendar")
                            Accessible.focusable: true
                            Layout.fillWidth: true
                            columns: 7
                            columnSpacing: 4
                            uniformCellWidths: true
                            rowSpacing: 4
                            Repeater {
                                model: root.snapshot.weekdays ?? []
                                delegate: PanelLabel {
                                    required property string modelData
                                    Layout.fillWidth: true
                                    horizontalAlignment: Text.AlignHCenter
                                    text: modelData
                                    font.bold: true
                                    font.pixelSize: 12
                                }
                            }
                            Repeater {
                                id: calendarDays
                                model: root.snapshot.days ?? []
                                delegate: PanelButton {
                                    required property var modelData
                                    Layout.fillWidth: true
                                    Layout.preferredHeight: root.wideLayout ? 42 : 34
                                    Layout.minimumWidth: 12
                                    labelSize: 13
                                    checkable: true
                                    thinBorder: true
                                    leftPadding: 1
                                    rightPadding: 1
                                    id: dayButton
                                    text: String(modelData.day)
                                    contentItem: Item {
                                        Text {
                                            anchors.centerIn: parent
                                            text: dayButton.text
                                            color: dayButton.checked || dayButton.down ? root.accentForeground
                                                : dayButton.modelData.in_month ? root.foreground : Qt.tint(root.foreground, Qt.alpha(root.surface, 0.19))
                                            font.family: scroll.font.family
                                            font.pixelSize: dayButton.labelSize
                                            font.bold: dayButton.checked || dayButton.highlighted
                                        }
                                        Rectangle {
                                            visible: dayButton.modelData.has_event
                                            anchors.horizontalCenter: parent.horizontalCenter
                                            anchors.bottom: parent.bottom
                                            anchors.bottomMargin: -3
                                            width: 4
                                            height: 4
                                            radius: Math.min(2, root.elementRadius)
                                            color: dayButton.checked || dayButton.down ? root.accentForeground : root.accentInk
                                        }
                                    }
                                    Accessible.name: modelData.label
                                    checked: modelData.selected
                                    highlighted: modelData.current
                                    onClicked: connection.send("select", modelData.date)
                                }
                            }
                        }
                    }

                    Rectangle {
                        visible: root.wideLayout
                        Layout.preferredWidth: 1
                        Layout.fillHeight: true
                        color: root.divider
                    }

                    ColumnLayout {
                        Layout.alignment: Qt.AlignTop
                        Layout.preferredWidth: 290
                        Layout.minimumWidth: 0
                        Layout.maximumWidth: 290
                        spacing: 14
                        visible: root.wideLayout
                        Rectangle {
                            Layout.fillWidth: true
                            Layout.preferredHeight: Math.max(96, dateSummary.implicitHeight + 28)
                            radius: root.elementRadius
                            color: root.subtle
                            border.color: root.divider
                            RowLayout {
                                anchors.fill: parent
                                id: dateSummary
                                anchors.margins: 14
                                PanelLabel { text: "\uf073"; color: root.accentInk; font.family: "Symbols Nerd Font Mono"; font.pixelSize: 17 }
                                Rectangle { Layout.preferredWidth: 2; Layout.fillHeight: true; color: root.accent }
                                ColumnLayout {
                                    Layout.fillWidth: true
                                    PanelLabel { Layout.fillWidth: true; text: root.snapshot.agenda ?? ""; font.bold: true; font.pixelSize: 15 }
                                    PanelLabel { Layout.fillWidth: true; text: root.snapshot.title ?? ""; opacity: 0.75; font.pixelSize: 12 }
                                }
                            }
                        }
                        Rectangle {
                            Layout.fillWidth: true
                            Layout.preferredHeight: Math.max(148, agendaContent.implicitHeight + 28)
                            radius: root.elementRadius
                            color: root.subtle
                            border.color: root.divider
                            ColumnLayout {
                                anchors.fill: parent
                                id: agendaContent
                                spacing: 8
                                anchors.margins: 14
                                RowLayout {
                                    PanelLabel { text: "\uf03a"; color: root.accentInk; font.family: "Symbols Nerd Font Mono" }
                                    PanelLabel { text: root.label("Events"); font.bold: true; font.pixelSize: 12 }
                                    PanelLabel { text: "(" + String(root.snapshot.event_count ?? 0) + ")"; opacity: 0.75 }
                                    Item { Layout.fillWidth: true }
                                    PanelButton {
                                        visible: root.snapshot.events_enabled === true
                                        glyph: "\uf271"
                                        text: root.label("AddEvent")
                                        Layout.preferredHeight: 32
                                        labelSize: 12
                                        enabled: root.snapshot.can_add === true
                                        onClicked: connection.send("new")
                                        ToolTip.visible: hovered && !enabled
                                        ToolTip.text: root.label("PastDate")
                                    }
                                }
                                Rectangle { Layout.fillWidth: true; implicitHeight: 1; color: root.divider }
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
                                        Layout.minimumWidth: 0
                                        glyph: "\uf017"
                                        text: modelData.time + "  ·  " + modelData.title
                                        enabled: !!modelData.id
                                        onClicked: connection.send("edit", modelData.id)
                                    }
                                }
                            }
                        }
                        Rectangle {
                            Layout.fillWidth: true
                            Layout.preferredHeight: Math.max(112, statusContent.implicitHeight + 28)
                            radius: root.elementRadius
                            color: root.subtle
                            border.color: root.divider
                            ColumnLayout {
                                anchors.fill: parent
                                id: statusContent
                                spacing: 8
                                anchors.margins: 14
                                PanelLabel { text: "\uf080  " + root.label("Status").toUpperCase(); font.family: "Symbols Nerd Font Mono"; font.bold: true; color: root.accentInk; font.letterSpacing: 1 }
                                Rectangle { Layout.fillWidth: true; implicitHeight: 1; color: root.divider }
                                RowLayout {
                                    PanelLabel { text: root.label("Events") }
                                    Item { Layout.fillWidth: true }
                                    PanelLabel { text: String(root.snapshot.event_count ?? 0) }
                                }
                                Rectangle { Layout.fillWidth: true; implicitHeight: 1; color: root.divider }
                                RowLayout {
                                    PanelLabel { text: "Reminders" }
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

                Rectangle { Layout.fillWidth: true; implicitHeight: 1; color: root.divider }

                GridLayout {
                    Layout.fillWidth: true
                    columns: root.width >= 480 ? 5 : 2
                    columnSpacing: 6
                    rowSpacing: 6
                    PanelButton { labelSize: 12; Layout.fillWidth: true; Layout.preferredHeight: 34; glyph: "\uf013"; text: root.label("Settings"); onClicked: { root.preferences = Object.assign({}, root.snapshot.settings); root.showPage("settings") } }
                    PanelButton { labelSize: 12; Layout.fillWidth: true; Layout.preferredHeight: 34; glyph: "\uf093"; text: root.label("Import") + " ICS"; onClicked: root.selectFile("import") }
                    PanelButton { labelSize: 12; Layout.fillWidth: true; Layout.preferredHeight: 34; glyph: "\uf019"; text: root.label("Export") + " ICS"; onClicked: root.selectFile("export") }
                    PanelButton { labelSize: 12; Layout.fillWidth: true; Layout.preferredHeight: 34; glyph: "\uf05a"; text: root.label("Status"); onClicked: connection.send("status") }
                    PanelButton { labelSize: 12; Layout.fillWidth: true; Layout.preferredHeight: 34; glyph: "\uf021"; text: root.label("Sync"); onClicked: connection.send("sync") }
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
                spacing: 8
                SettingsHeading { glyph: "\uf013"; title: root.label("Settings") }
                SettingsCard {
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
                        popup.popupType: Popup.Item
                        popup.height: Math.min(count * 34 + popup.topPadding + popup.bottomPadding, scroll.availableHeight / 2)
                        popup.y: {
                            const bottom = localeList.mapToItem(scroll, 0, localeList.height).y
                            return bottom + popup.height + 4 <= scroll.height
                                ? localeList.height + 4 : -popup.height - 4
                        }
                        readonly property var tags: ["auto", ...(root.snapshot.locales ?? []).map(locale => locale.tag)]
                        model: [root.label("Automatic"), ...(root.snapshot.locales ?? []).map(locale => locale.name)]
                        currentIndex: Math.max(0, tags.indexOf(root.preferences.language))
                        implicitHeight: 34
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
                            id: localeOption
                            implicitHeight: 34
                            required property string modelData
                            width: localeList.width
                            contentItem: Text {
                                text: localeOption.modelData
                                color: root.foreground
                                font.family: root.snapshot.settings?.font_family ?? root.panelTheme.applicationFontFamily ?? "monospace"
                                font.pixelSize: root.snapshot.settings?.font_size ?? root.panelTheme.fontSize ?? 13
                                verticalAlignment: Text.AlignVCenter
                            }
                            background: Rectangle {
                                radius: root.elementRadius
                                color: localeOption.highlighted ? Qt.tint(root.surface, root.subtle) : root.surface
                                border.color: localeOption.highlighted ? root.accent : "transparent"
                            }
                        }
                    }

                    PanelLabel { text: root.label("WeekStart") }
                    RowLayout {
                        PanelButton {
                            Layout.fillWidth: true
                            text: root.snapshot.monday ?? ""
                            checked: root.preferences.week_start !== "sunday"
                            onClicked: root.preference("week_start", "monday")
                        }
                        PanelButton {
                            Layout.fillWidth: true
                            text: root.snapshot.sunday ?? ""
                            checked: root.preferences.week_start === "sunday"
                            onClicked: root.preference("week_start", "sunday")
                        }
                    }

                }
                SettingsCard {
                    SettingsHeading { glyph: "\uf073"; title: root.label("Events") }
                    PanelCheckBox { text: root.label("Events"); checked: root.preferences.show_events === true; onToggled: root.preference("show_events", checked) }
                    NumberField { title: root.label("DefaultDuration"); current: root.preferences.default_event_duration_minutes ?? 0; maximum: 1440; onEdited: value => root.preference("default_event_duration_minutes", value) }
                    NumberField { title: root.label("DefaultReminder"); current: root.preferences.default_reminder_minutes ?? 0; maximum: 1440; onEdited: value => root.preference("default_reminder_minutes", value) }
                    NumberField { title: root.label("SyncEvery"); current: root.preferences.sync_interval_minutes ?? 1; minimum: 1; maximum: 1440; onEdited: value => root.preference("sync_interval_minutes", value) }
                }
                SettingsCard {
                    SettingsHeading { glyph: "\uf044"; title: root.label("Editor") }
                    TextFieldRow { title: root.label("Command"); current: root.preferences.editor_command ?? ""; onEdited: value => root.preference("editor_command", value) }
                    TextFieldRow { title: root.label("Args"); current: root.preferences.editor_args ?? ""; onEdited: value => root.preference("editor_args", value) }
                    SettingsHeading { glyph: "\uf120"; title: root.label("Terminal") }
                    TextFieldRow { title: root.label("Command"); current: root.preferences.terminal_command ?? ""; onEdited: value => root.preference("terminal_command", value) }
                    TextFieldRow { title: root.label("Args"); current: root.preferences.terminal_args ?? ""; onEdited: value => root.preference("terminal_args", value) }
                }
                Flow {
                    Layout.fillWidth: true
                    spacing: 6
                    PanelButton { glyph: "\uf00d"; text: root.label("Cancel"); onClicked: root.showPage("calendar") }
                    PanelButton { primary: true; glyph: "\uf00c"; text: root.label("Save"); onClicked: connection.send("settings", root.preferences) }
                    PanelButton { glyph: "\uf044"; text: root.label("EditConfigFile"); onClicked: connection.send("open_config") }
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
