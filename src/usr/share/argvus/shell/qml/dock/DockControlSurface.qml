import QtQuick
import QtQuick.Templates as Templates
import "../control-panel" as Panel

Rectangle {
    required property Templates.Control control
    property bool pressed: false
    property bool selected: false
    property int cornerRadius: 0
    radius: cornerRadius
    color: pressed ? Panel.Theme.accentMid
         : selected ? Panel.Theme.bgActive
         : control.hovered ? Panel.Theme.bgItemHover : Panel.Theme.bgItem
    border.color: control.visualFocus ? Panel.Theme.accent : Panel.Theme.borderStrong
    opacity: control.enabled ? 1 : 0.45
}
