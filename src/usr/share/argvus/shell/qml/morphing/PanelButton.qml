import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

// The button of the time panels. It always has a one pixel border, so no state
// moves the layout. `selected` marks the current choice of a group; unlike
// `checked`, a click never changes it. `highlighted` only marks the border.
Button {
    id: control
    required property PanelStyle ui
    property string glyph: ""
    property bool primary: false
    property bool danger: false
    property bool selected: false
    property bool alignLeft: false
    property int labelSize: ui.fontSize

    readonly property color ink: primary ? ui.accentForeground : danger ? ui.dangerInk : ui.foreground
    readonly property color glyphInk: primary || danger ? ink : ui.accentInk

    leftPadding: 12
    rightPadding: 12
    topPadding: 6
    bottomPadding: 6
    implicitHeight: Math.max(32, implicitContentHeight + topPadding + bottomPadding)
    opacity: enabled ? 1 : 0.45
    Accessible.checkable: selected
    Accessible.checked: selected
    Keys.onReturnPressed: click()
    Keys.onEnterPressed: click()

    HoverHandler { cursorShape: Qt.PointingHandCursor }

    background: Rectangle {
        radius: control.ui.radius
        color: control.primary
                ? Qt.tint(control.ui.accent, Qt.alpha(control.ui.accentForeground, control.down ? 0.28 : control.hovered ? 0.14 : 0))
            : control.down ? control.ui.pressed
            : control.selected ? control.ui.selected
            : control.hovered ? control.ui.controlHover : control.ui.control
        border.width: 1
        border.color: control.danger ? control.ui.dangerInk
            : control.primary || control.selected || control.highlighted ? control.ui.accentInk
            : control.hovered || control.visualFocus ? control.ui.strongBorder : control.ui.border
        Behavior on color { ColorAnimation { duration: control.ui.duration } }
        Behavior on border.color { ColorAnimation { duration: control.ui.duration } }

        // Keyboard focus is an inner ring, distinct from the selected state.
        Rectangle {
            anchors.fill: parent
            anchors.margins: 2
            visible: control.visualFocus
            radius: Math.max(0, parent.radius - 2)
            color: "transparent"
            border.width: 1
            border.color: control.primary ? control.ui.accentForeground : control.ui.accentInk
        }
    }

    contentItem: Item {
        implicitWidth: row.implicitWidth
        implicitHeight: row.implicitHeight
        RowLayout {
            id: row
            spacing: 7
            height: parent.height
            width: control.alignLeft ? parent.width : Math.min(implicitWidth, parent.width)
            anchors.centerIn: parent
            Label {
                visible: control.glyph !== ""
                text: control.glyph
                color: control.glyphInk
                font.family: control.ui.iconFont
                font.pixelSize: control.labelSize
                textFormat: Text.PlainText
            }
            Label {
                Layout.fillWidth: true
                visible: control.text !== ""
                text: control.text
                color: control.ink
                font.family: control.ui.fontFamily
                font.pixelSize: control.labelSize
                font.weight: control.primary || control.selected ? Font.DemiBold : Font.Normal
                textFormat: Text.PlainText
                elide: Text.ElideRight
                horizontalAlignment: Text.AlignLeft
                verticalAlignment: Text.AlignVCenter
            }
        }
    }
}
