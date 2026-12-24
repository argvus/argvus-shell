import QtQuick
import QtQuick.Controls

ToolTip {
    id: tip
    required property PanelStyle ui
    delay: 400
    padding: 8
    popupType: Popup.Item
    contentItem: PanelLabel { ui: tip.ui; text: tip.text }
    background: Rectangle {
        radius: tip.ui.radius
        color: tip.ui.surface
        border.width: 1
        border.color: tip.ui.strongBorder
    }
}
