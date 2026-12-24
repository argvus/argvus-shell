import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

TextField {
    id: control
    required property PanelStyle ui
    Layout.fillWidth: true
    implicitHeight: 34
    leftPadding: 10
    rightPadding: 10
    color: ui.foreground
    placeholderTextColor: Qt.alpha(ui.foreground, 0.55)
    selectionColor: ui.accent
    selectedTextColor: ui.accentForeground
    font.family: ui.fontFamily
    font.pixelSize: ui.fontSize
    verticalAlignment: TextInput.AlignVCenter
    background: Rectangle {
        radius: control.ui.radius
        color: control.ui.control
        border.width: 1
        border.color: control.activeFocus ? control.ui.accentInk
            : control.hovered ? control.ui.strongBorder : control.ui.border
    }
}
