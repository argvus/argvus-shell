pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Controls

SpinBox {
    id: control
    required property PanelStyle ui
    editable: true
    implicitWidth: 128
    implicitHeight: 32
    leftPadding: 34
    rightPadding: 34
    topPadding: 0
    bottomPadding: 0
    opacity: enabled ? 1 : 0.45
    font.family: ui.fontFamily
    font.pixelSize: ui.fontSize

    component StepButton: Rectangle {
        required property string symbol
        required property bool active
        required property bool hovered
        required property bool pressed
        implicitWidth: 32
        height: control.height
        radius: control.ui.radius
        color: pressed ? control.ui.pressed : hovered && active ? control.ui.controlHover : control.ui.control
        border.width: 1
        border.color: hovered && active ? control.ui.strongBorder : control.ui.border
        Label {
            anchors.centerIn: parent
            text: parent.symbol
            color: control.ui.accentInk
            opacity: parent.active ? 1 : 0.4
            font.family: control.ui.fontFamily
            font.pixelSize: control.ui.headingSize
            textFormat: Text.PlainText
        }
    }

    background: Rectangle {
        radius: control.ui.radius
        color: control.ui.control
        border.width: 1
        border.color: control.activeFocus ? control.ui.accentInk
            : control.hovered ? control.ui.strongBorder : control.ui.border
    }
    contentItem: TextInput {
        text: control.displayText
        color: control.ui.foreground
        selectionColor: control.ui.accent
        selectedTextColor: control.ui.accentForeground
        font: control.font
        horizontalAlignment: Qt.AlignHCenter
        verticalAlignment: Qt.AlignVCenter
        readOnly: !control.editable
        validator: control.validator
        inputMethodHints: control.inputMethodHints
        selectByMouse: true
        clip: true
    }
    down.indicator: StepButton {
        x: control.mirrored ? control.width - width : 0
        symbol: "−"
        active: control.value > control.from
        hovered: control.down.hovered
        pressed: control.down.pressed
    }
    up.indicator: StepButton {
        x: control.mirrored ? 0 : control.width - width
        symbol: "+"
        active: control.value < control.to
        hovered: control.up.hovered
        pressed: control.up.pressed
    }
}
