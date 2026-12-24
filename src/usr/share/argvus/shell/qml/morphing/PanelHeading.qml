import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

// Title of a card or section. Children are placed at the end of the row.
RowLayout {
    id: heading
    required property PanelStyle ui
    required property string title
    property string glyph: ""
    Layout.fillWidth: true
    spacing: 8

    Label {
        visible: heading.glyph !== ""
        text: heading.glyph
        color: heading.ui.accentInk
        font.family: heading.ui.iconFont
        font.pixelSize: heading.ui.headingSize
        textFormat: Text.PlainText
    }
    PanelLabel {
        ui: heading.ui
        Layout.fillWidth: true
        text: heading.title
        font.pixelSize: heading.ui.headingSize
        font.weight: Font.DemiBold
        Accessible.role: Accessible.Heading
        Accessible.name: text
    }
}
