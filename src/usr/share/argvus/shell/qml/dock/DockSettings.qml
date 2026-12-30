pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import QtQuick.Dialogs
import Quickshell
import Quickshell.Io
import "../control-panel" as Panel
import QtQuick.Controls.Basic as Basic

FloatingWindow {
    id: root
    required property var dockletIds
    required property var preferences
    required property var themes
    required property var translate
    required property var presentation
    signal dismiss()
    signal refreshThemes()
    title: "ARGVUS " + (label("dock_settings") || "Dock Settings")
    implicitWidth: 780
    implicitHeight: 620
    visible: true
    onClosed: dismiss()
    Shortcut { sequence: "Escape"; onActivated: root.dismiss() }
    function label(key: string): string { return translate(key) || "" }
    function field(key: string, titleKey: string, values: var, fallback: var): var {
        return {key, titleKey, values, fallback}
    }
    readonly property var categoryLabels: ["appearance","behavior","applications","indicators","docklets","advanced"]
    readonly property var categories: [
        [field("theme","theme",Object.keys(themes),"native"),field("position","position",["bottom","top","left","right"],"bottom"),
         field("alignment","dock_alignment",["start","center","end","fill"],"center"),field("icon_size","dock_icon_size",[24,32,40,48,56,64,80,96],48),
         field("spacing","spacing",[0,2,4,6,8,10,12,16,20,24],8),field("padding","padding",[6,8,10,12,16,20,24],10),
         field("external_margin","external_margin",[-1,0,2,4,6,8,12,16,24,32],-1),field("background_opacity","opacity",[-1,0,0.25,0.5,0.75,0.9,1],-1),field("border_width","border_width",[-1,0,1,2,3,4],-1)],
        behaviorFields(),
        [
            {heading: "dock_visibility", key: "", titleKey: "", values: [], fallback: null},
            field("show_running","running",[false,true],true),
            field("show_pinned","dock_pinned",[false,true],true),
            field("all_workspaces","workspace_scope",[true,false],true),
            field("current_monitor","dock_monitor",[false,true],false),
            {heading: "cross_workspace_activation", key: "", titleKey: "", values: [], fallback: null},
            field("cross_workspace_activation","cross_workspace_activation",["switch","move","new_window"],"switch"),
            field("group_windows","group_windows",[false,true],true),
            field("window_count","window_count",[false,true],false),
            field("lock_items","lock",[false,true],false)
        ],
        [field("running_indicators","dock_indicators",[false,true],true),field("indicator_style","style",["none","dot","multiple_dots","line","rounded_line","glow"],"line")],
        [field("launcher","launcher",[false,true],false),field("docklets_position","position",["start","end"],"end")],
        [field("monitor_policy","dock_monitor",["primary","active","all","specific"],"all"),field("monitor_name","dock_monitor",Quickshell.screens.map(s => s.name),"")]
    ]
    readonly property var behaviorGroups: [
        { heading: "dock_visibility", fields: [
            field("tile_mode","tile_mode",[false,true],false),
            field("visibility","dock_visibility",["always_visible","auto_hide","intelligent_hide","dodge_active","dodge_any","dodge_maximized"],"always_visible"),
            field("reveal_delay","reveal_delay",[0,100,250,500,1000,3000],0),
            field("hide_delay","dock_hide_delay",[0,150,250,500,1000,2000,3000],250),
            field("activation_size","activation_size",[1,2,3,4,8,16],2),
            field("fullscreen_hide","fullscreen_hide",[false,true],true), field("keyboard_reveal","keyboard_reveal",[false,true],true),
            field("drag_visible","drag_visible",[false,true],true), field("menu_visible","menu_visible",[false,true],true)] },
        { heading: "dock_magnification", fields: [
            field("magnification","dock_magnification",[false,true],true), field("magnification_strength","dock_strength",[1,1.2,1.5,1.8],1.5),
            field("magnification_radius","magnification_radius",[1,2,3,4,5],2), field("animation_duration","animation_duration",[0,80,150,250,500,1000],150)] },
        { heading: "launch_animation", fields: [
            field("bounce_animation","bounce_animation",[false,true],true),
            field("bounce_height","bounce_height",range(4, 32),12),
            field("bounce_duration","bounce_duration",range(150, 800),450)] },
        { heading: "window_picker", fields: [
            field("picker_hover","picker_hover",[false,true],false),field("picker_delay","picker_delay",[0,200,450,750,1000,2000],450)] }
    ]
    function behaviorFields(): var {
        const result = []
        for (const group of behaviorGroups) {
            result.push({heading: group.heading, key: "", titleKey: "", values: [], fallback: null})
            for (const setting of group.fields)
                result.push(setting)
        }
        return result
    }
    function range(first: int, last: int): var {
        const values = []
        for (let value = first; value <= last; value++)
            values.push(value)
        return values
    }
    function patch(values: var): void {
        if (writer.running) return
        writer.command = ["argvus","config","patch",JSON.stringify(values)]
        writer.running = true
    }
    function reset(groups: var): void {
        const patch = {}
        for (const group of groups)
            for (const setting of group) if (setting.key) patch["/dock/" + setting.key] = setting.fallback
        if (groups.some(group => group.some(setting => setting.key === "docklets_position"))) patch["/dock/docklets"] = ["devices", "clipboard", "trash"]
        // Without a saved theme the Dock is native; the packaged default is ARGVUS Dark.
        if ("/dock/theme" in patch) patch["/dock/theme"] = "argvus-dark"
        root.patch(patch)
    }
    function choice(setting: var, value: var): string {
        if (["bounce_duration","animation_duration","reveal_delay","hide_delay","picker_delay"].includes(setting.key)) return value + " ms"
        if (["bounce_height","activation_size"].includes(setting.key)) return value + " px"
        if (setting.key === "magnification_strength") return Math.round(100 * value) + "%"
        if (value === -1) return label("automatic")
        if (setting.key === "docklets_position") return label("dock_align_" + value)
        if (setting.key === "theme") return themes[value]?.name ?? String(value)
        if (setting.key === "alignment") return label("dock_align_" + value)
        if (setting.key === "all_workspaces") return label(value ? "all_workspaces" : "current_workspace_only")
        if (setting.key === "cross_workspace_activation") return label("workspace_activation_" + value)
        if (typeof value === "boolean") return label(value ? "enabled" : "disabled")
        if (typeof value === "number" || setting.key === "monitor_name") return String(value)
        return label(value === "primary" ? "primary_monitor" : String(value))
    }
    property string errorText: ""
    Process {
        id: writer
        stderr: StdioCollector { onStreamFinished: root.errorText = text.trim() }
        onExited: root.refreshThemes()
    }
    FileDialog {
        id: importer
        nameFilters: ["JSON (*.json)"]
        onAccepted: {
            const url = selectedFile.toString()
            if (!url.startsWith("file:///")) return
            writer.command = ["argvus","config","dock-theme","import",decodeURIComponent(url.slice(7))]
            writer.running = true
        }
    }
    component NativeButton: Basic.Button {
        id: button
        font.family: Panel.Theme.monoFontFamily; font.pixelSize: Panel.Theme.monoFontSize
        palette.buttonText: Panel.Theme.fgText
        background: DockControlSurface { control: button; pressed: button.down; cornerRadius: root.cornerRadius }
    }
    readonly property int cornerRadius: presentation.radius ?? 0
    color: Panel.Theme.bg

    ColumnLayout {
        anchors.fill: parent
        anchors.margins: 14
        spacing: 10
        enabled: !writer.running
        Rectangle {
            Layout.fillWidth: true
            implicitHeight: heading.implicitHeight + 16
            color: Panel.Theme.bgHeader
            radius: root.cornerRadius
            RowLayout {
                id: heading
                anchors.fill: parent
                anchors.margins: 8
                Label { text: root.title; font.family: Panel.Theme.monoFontFamily; font.pixelSize: Panel.Theme.monoFontSize; font.bold: true; color: Panel.Theme.fgText; Layout.fillWidth: true }
            }
        }
        Basic.TabBar {
            clip: true
            id: tabs
            Layout.fillWidth: true
            spacing: 4
            background: Rectangle { color: Panel.Theme.bgHeader }
            Repeater {
                model: root.categoryLabels
                Basic.TabButton {
                    id: tab
                    required property string modelData
                    text: root.label(modelData)
                    width: implicitWidth
                    font.family: Panel.Theme.monoFontFamily; font.pixelSize: Panel.Theme.monoFontSize
                    palette.buttonText: Panel.Theme.fgText
                    contentItem: Text {
                        text: tab.text
                        font: tab.font
                        color: Panel.Theme.fgText
                        horizontalAlignment: Text.AlignHCenter
                        verticalAlignment: Text.AlignVCenter
                    }
                    background: DockControlSurface { control: tab; pressed: tab.down; selected: tab.checked; cornerRadius: root.cornerRadius }
                }
            }
        }
        Rectangle {
            Layout.fillWidth: true
            Layout.preferredHeight: 132
            color: Panel.Theme.bgHeader
            border.color: Panel.Theme.borderStrong
            radius: root.cornerRadius
            DockPreview {
                anchors.fill: parent
                anchors.margins: 8
                preferences: root.preferences
                presentation: root.presentation
                theme: root.themes[root.preferences.theme ?? "native"] ?? {}
            }
        }
        ScrollView {
            Layout.fillWidth: true
            Layout.fillHeight: true
            id: scroll
            contentWidth: availableWidth
            GridLayout {
                width: scroll.availableWidth
                columns: width >= 620 ? 2 : 1
                columnSpacing: 16
                rowSpacing: 8
                Repeater {
                    model: root.categories[tabs.currentIndex] ?? []
                    RowLayout {
                        id: row
                        required property var modelData
                        Layout.fillWidth: true
                        Layout.columnSpan: modelData.heading ? (scroll.availableWidth >= 620 ? 2 : 1) : 1
                        enabled: !["bounce_height", "bounce_duration"].includes(modelData.key) || root.preferences.bounce_animation !== false
                        Label {
                            visible: !!row.modelData.heading
                            text: root.label(row.modelData.heading ?? "")
                            font.bold: true
                            color: Panel.Theme.accent
                            Layout.topMargin: 8
                        }
                        Label { visible: !row.modelData.heading; text: root.label(row.modelData.titleKey); Layout.fillWidth: true; wrapMode: Text.Wrap; color: Panel.Theme.fgText; font.family: Panel.Theme.monoFontFamily; font.pixelSize: Panel.Theme.monoFontSize }
                        Basic.Switch {
                            id: toggle
                            visible: typeof row.modelData.fallback === "boolean" && row.modelData.key !== "all_workspaces"
                            checked: root.preferences[row.modelData.key] ?? row.modelData.fallback
                            onClicked: root.patch({["/dock/" + row.modelData.key]: checked})
                            Accessible.name: root.label(row.modelData.titleKey)
                            indicator: Rectangle {
                                implicitWidth: 38; implicitHeight: 20
                                radius: root.cornerRadius
                                color: toggle.checked ? Panel.Theme.bgActive : Panel.Theme.bgItem
                                border.color: toggle.visualFocus ? Panel.Theme.accent : Panel.Theme.borderStrong
                                Rectangle {
                                    x: toggle.checked ? parent.width - width - 3 : 3
                                    anchors.verticalCenter: parent.verticalCenter
                                    width: 12; height: 12; radius: root.cornerRadius
                                    color: toggle.checked ? Panel.Theme.accent : Panel.Theme.fgDim
                                }
                            }
                        }
                        RowLayout {
                            visible: ["bounce_height", "bounce_duration", "icon_size", "spacing", "padding", "background_opacity", "magnification_strength"].includes(row.modelData.key)
                            id: numberControl
                            Basic.Slider {
                                id: slider
                                Layout.preferredWidth: 88
                                from: 0
                                to: row.modelData.values.length - 1
                                stepSize: 1
                                snapMode: Basic.Slider.SnapAlways
                                value: Math.max(0, row.modelData.values.indexOf(root.preferences[row.modelData.key] ?? row.modelData.fallback))
                                function applyValue(): void {
                                    const setting = row.modelData.values[Math.round(value)]
                                    if (setting !== (root.preferences[row.modelData.key] ?? row.modelData.fallback))
                                        root.patch({["/dock/" + row.modelData.key]: setting})
                                }
                                onMoved: if (!pressed) applyValue()
                                onPressedChanged: if (!pressed && activeFocus) applyValue()
                                Accessible.name: root.label(row.modelData.titleKey)
                                background: Rectangle {
                                    x: slider.leftPadding; y: slider.height / 2 - 2
                                    width: slider.availableWidth; height: 4
                                    color: Panel.Theme.borderStrong
                                    Rectangle { width: parent.width * slider.visualPosition; height: parent.height; color: Panel.Theme.accent }
                                }
                                handle: Rectangle {
                                    x: slider.leftPadding + slider.visualPosition * (slider.availableWidth - width)
                                    y: slider.height / 2 - height / 2
                                    width: 12; height: 16
                                    color: slider.pressed ? Panel.Theme.accent : Panel.Theme.fgDim
                                    border.color: slider.visualFocus ? Panel.Theme.accent : Panel.Theme.borderStrong
                                }
                            }
                            Label {
                                color: Panel.Theme.fgText
                                font.family: Panel.Theme.monoFontFamily
                                text: root.choice(row.modelData, row.modelData.values[Math.round(slider.value)])
                            }
                        }
                        Basic.ComboBox {
                            id: combo
                            visible: !row.modelData.heading && !toggle.visible && !numberControl.visible
                            font.family: Panel.Theme.monoFontFamily; font.pixelSize: Panel.Theme.monoFontSize
                            palette.buttonText: Panel.Theme.fgText
                            palette.text: Panel.Theme.fgText
                            palette.base: Panel.Theme.bg
                            palette.highlight: Panel.Theme.bgActive
                            palette.highlightedText: Panel.Theme.fgText
                            background: DockControlSurface { control: combo; pressed: combo.down; cornerRadius: root.cornerRadius }
                            Layout.preferredWidth: Math.min(220, Math.max(145, row.width * 0.52))
                            model: row.modelData.values.map(v => root.choice(row.modelData, v))
                            currentIndex: row.modelData.values.indexOf(root.preferences[row.modelData.key] ?? row.modelData.fallback)
                            onActivated: index => root.patch({["/dock/" + row.modelData.key]: row.modelData.values[index]})
                        }
                    }
                }
                Repeater {
                    model: tabs.currentIndex === 4 ? root.dockletIds : []
                    RowLayout {
                        id: extra
                        required property string modelData
                        readonly property var ids: {
                            const ids = (root.preferences.docklets ?? []).filter(id => root.dockletIds.includes(id))
                            return ids.filter(id => id !== "trash").concat(ids.filter(id => id === "trash"))
                        }
                        readonly property int slot: ids.indexOf(modelData)
                        Basic.CheckBox {
                            palette.windowText: Panel.Theme.fgText
                            font.family: Panel.Theme.monoFontFamily; font.pixelSize: Panel.Theme.monoFontSize
                            text: root.label(extra.modelData)
                            checked: extra.slot >= 0
                            onClicked: root.patch({"/dock/docklets": checked ? extra.ids.concat(extra.modelData) : extra.ids.filter(id => id !== extra.modelData)})
                        }
                        NativeButton {
                            text: "↑"
                            // The trash is always the last item of the Dock.
                            visible: extra.modelData !== "trash"
                            enabled: extra.slot > 0
                            onClicked: {
                                const ids = extra.ids.slice()
                                ids.splice(extra.slot - 1, 0, ids.splice(extra.slot, 1)[0])
                                root.patch({"/dock/docklets": ids})
                            }
                        }
                    }
                }
                RowLayout {
                    visible: tabs.currentIndex === 0
                    NativeButton { text: root.label("theme_profile_import"); onClicked: importer.open() }
                    NativeButton {
                        text: root.label("theme_profile_delete")
                        enabled: (root.preferences.theme ?? "").startsWith("user-")
                        onClicked: {
                            writer.command = ["argvus","config","dock-theme","remove",root.preferences.theme]
                            writer.running = true
                        }
                    }
                }
            }
        }
        Label { visible: root.errorText !== ""; text: root.errorText; color: Panel.Theme.danger; Layout.fillWidth: true; wrapMode: Text.Wrap }
        RowLayout {
            Layout.fillWidth: true
            NativeButton { text: root.label("reset_defaults") + " · " + root.label(root.categoryLabels[tabs.currentIndex]); onClicked: root.reset([root.categories[tabs.currentIndex]]) }
            NativeButton { text: root.label("reset_defaults"); onClicked: { writer.command = ["argvus","config","dock-reset"]; writer.running = true } }
        }
        Label {
            Layout.fillWidth: true
            text: "Tab / Shift+Tab     ← ↑ ↓ →     Enter     Esc"
            color: Panel.Theme.fgDim
            font.family: Panel.Theme.monoFontFamily; font.pixelSize: Panel.Theme.monoFontSize
        }
    }
}
