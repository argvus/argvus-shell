import QtQuick
import QtQuick.Controls

Label {
    required property PanelStyle ui
    property bool muted: false
    color: muted ? ui.muted : ui.foreground
    font.family: ui.fontFamily
    font.pixelSize: ui.fontSize
    // Explicit, so that it follows the layout and not the script of the text.
    horizontalAlignment: Text.AlignLeft
    wrapMode: Text.Wrap
    textFormat: Text.PlainText
}
