import QtQuick

// A button with only a symbol; `hint` names it in a tooltip and to assistive
// technology.
PanelButton {
    id: control
    required property string hint
    implicitWidth: Math.max(36, implicitContentWidth + leftPadding + rightPadding)
    leftPadding: 8
    rightPadding: 8
    Accessible.name: hint

    PanelToolTip {
        ui: control.ui
        text: control.hint
        visible: text !== "" && (control.hovered || control.visualFocus)
    }
}
