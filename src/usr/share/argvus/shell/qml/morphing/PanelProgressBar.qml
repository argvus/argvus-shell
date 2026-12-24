import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

ProgressBar {
    id: control
    required property PanelStyle ui
    Layout.fillWidth: true
    implicitHeight: 6
    padding: 0
    background: Rectangle {
        implicitHeight: 6
        radius: Math.min(height / 2, control.ui.radius)
        color: control.ui.track
    }
    contentItem: Item {
        Rectangle {
            x: control.mirrored ? parent.width - width : 0
            width: control.visualPosition * parent.width
            height: parent.height
            radius: Math.min(height / 2, control.ui.radius)
            color: control.ui.accent
        }
    }
}
