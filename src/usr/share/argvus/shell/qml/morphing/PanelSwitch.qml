import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

// An on/off setting, with the label at the start and the switch at the end.
Switch {
    id: control
    required property PanelStyle ui
    Layout.fillWidth: text !== ""
    leftPadding: 0
    rightPadding: 0
    topPadding: 4
    bottomPadding: 4
    implicitWidth: text === "" ? indicator.implicitWidth : contentItem.implicitWidth
    implicitHeight: Math.max(indicator.implicitHeight, contentItem.implicitHeight) + topPadding + bottomPadding
    opacity: enabled ? 1 : 0.45

    HoverHandler { cursorShape: Qt.PointingHandCursor }

    indicator: Rectangle {
        implicitWidth: 40
        implicitHeight: 22
        x: control.mirrored ? 0 : control.width - width
        y: (control.height - height) / 2
        radius: Math.min(height / 2, control.ui.radius * 2)
        color: control.checked ? control.ui.accent : control.hovered ? control.ui.controlHover : control.ui.control
        border.width: 1
        border.color: control.visualFocus || control.checked ? control.ui.accentInk
            : control.hovered ? control.ui.strongBorder : control.ui.border
        Behavior on color { ColorAnimation { duration: control.ui.duration } }

        Rectangle {
            readonly property bool atEnd: control.checked !== control.mirrored
            x: atEnd ? parent.width - width - 4 : 4
            y: 4
            width: 14
            height: 14
            radius: Math.min(height / 2, control.ui.radius * 2)
            color: control.checked ? control.ui.accentForeground : control.ui.muted
            Behavior on x { NumberAnimation { duration: control.ui.duration } }
        }
        Rectangle {
            anchors.fill: parent
            anchors.margins: -3
            visible: control.visualFocus
            radius: parent.radius
            color: "transparent"
            border.width: 1
            border.color: control.ui.accentInk
        }
    }
    contentItem: PanelLabel {
        ui: control.ui
        text: control.text
        leftPadding: control.mirrored ? control.indicator.width + 12 : 0
        rightPadding: control.mirrored ? 0 : control.indicator.width + 12
        verticalAlignment: Text.AlignVCenter
    }
}
