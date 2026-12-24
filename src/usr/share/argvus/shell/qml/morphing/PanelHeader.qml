pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

// Brand, application name, a line of context and the page tabs.
ColumnLayout {
    id: header
    required property PanelStyle ui
    required property string title
    property string subtitle: ""
    // [{ page, glyph, key }]. Keep the array stable: a new one rebuilds the tabs
    // and drops the keyboard focus. The text comes from `labels[key]`.
    property var tabs: []
    property var labels: ({})
    property string currentPage: ""
    signal pageRequested(string page)
    Layout.fillWidth: true
    spacing: 12

    // Moves the keyboard to the tab of `page`, unless a click already did.
    function focusTab(page: string): void {
        const index = tabs.findIndex(tab => tab.page === page)
        const tab = tabButtons.itemAt(Math.max(0, index))
        if (tab && !tab.activeFocus)
            tab.forceActiveFocus(Qt.TabFocusReason)
    }

    RowLayout {
        Layout.fillWidth: true
        spacing: 10
        Rectangle {
            radius: header.ui.radius
            color: header.ui.accent
            implicitWidth: brand.implicitWidth + 16
            implicitHeight: brand.implicitHeight + 8
            Label {
                id: brand
                anchors.centerIn: parent
                text: "ARGVUS"
                color: header.ui.accentForeground
                font.family: header.ui.fontFamily
                font.pixelSize: header.ui.fontSize
                font.weight: Font.DemiBold
                textFormat: Text.PlainText
            }
        }
        PanelLabel {
            ui: header.ui
            text: header.title
            wrapMode: Text.NoWrap
            font.pixelSize: header.ui.titleSize
            font.weight: Font.DemiBold
        }
        PanelLabel {
            ui: header.ui
            muted: true
            Layout.fillWidth: true
            horizontalAlignment: Text.AlignRight
            text: header.subtitle
            wrapMode: Text.NoWrap
            elide: Text.ElideRight
        }
    }

    Flow {
        Layout.fillWidth: true
        visible: header.tabs.length > 0
        spacing: 6
        Accessible.role: Accessible.PageTabList
        Repeater {
            id: tabButtons
            model: header.tabs
            delegate: PanelButton {
                required property var modelData
                ui: header.ui
                glyph: modelData.glyph
                text: header.labels[modelData.key] ?? ""
                selected: header.currentPage === modelData.page
                Accessible.role: Accessible.PageTab
                onClicked: header.pageRequested(modelData.page)
            }
        }
    }

    Rectangle { Layout.fillWidth: true; implicitHeight: 1; color: header.ui.divider }
}
