pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Controls
import QtQuick.Controls.Basic as Basic
import QtQuick.Layouts
import Quickshell
import "DockNamePopup.js" as Geometry
import "../control-panel" as Panel

// Asks before the trash is emptied, next to its icon. Cancel has the focus.
PopupWindow {
    id: root
    required property Item anchorItem
    // Area of the trash icon, in the coordinates of anchorItem.
    required property rect iconArea
    required property string edge
    required property real maximumWidth
    required property string question
    required property string cancelText
    required property string acceptText
    required property color popupColor
    required property color foregroundColor
    required property color borderColor
    required property int cornerRadius
    signal accepted()

    readonly property int padding: 14
    readonly property var placement: Geometry.placement(edge === "left" || edge === "right", edge === "left",
        edge === "top", 6, iconArea.width, iconArea.height, implicitWidth, implicitHeight)
    function open(): void { visible = true; cancel.forceActiveFocus(); }
    function close(): void { visible = false }

    visible: false
    grabFocus: true
    color: "transparent"
    anchor.item: root.anchorItem
    anchor.rect.x: root.iconArea.x + root.placement.x
    anchor.rect.y: root.iconArea.y + root.placement.y
    implicitWidth: Math.min(360, maximumWidth)
    implicitHeight: layout.implicitHeight + 2 * padding

    Rectangle {
        anchors.fill: parent
        color: root.popupColor
        radius: root.cornerRadius
        border.color: root.borderColor
    }

    component Choice: Basic.Button {
        id: choice
        font.family: Panel.Theme.monoFontFamily
        font.pixelSize: Panel.Theme.monoFontSize
        palette.buttonText: root.foregroundColor
        background: DockControlSurface { control: choice; pressed: choice.down; selected: choice.activeFocus; cornerRadius: root.cornerRadius }
        Keys.onReturnPressed: clicked()
        Keys.onEnterPressed: clicked()
        Keys.onEscapePressed: root.close()
        Keys.onLeftPressed: cancel.forceActiveFocus()
        Keys.onRightPressed: accept.forceActiveFocus()
    }

    ColumnLayout {
        id: layout
        anchors.fill: parent
        anchors.margins: root.padding
        spacing: 14
        Label {
            Layout.fillWidth: true
            text: root.question
            wrapMode: Text.Wrap
            color: root.foregroundColor
            font.family: Panel.Theme.monoFontFamily
            font.pixelSize: Panel.Theme.monoFontSize
        }
        RowLayout {
            Layout.alignment: Qt.AlignRight
            spacing: 8
            Choice { id: cancel; text: root.cancelText; onClicked: root.close() }
            Choice {
                id: accept
                text: root.acceptText
                onClicked: { root.close(); root.accepted(); }
            }
        }
    }
}
