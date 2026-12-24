pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

ComboBox {
    id: control
    required property PanelStyle ui
    // The item the list must stay inside of.
    required property Item viewport
    Layout.fillWidth: true
    implicitHeight: 34
    font.family: ui.fontFamily
    font.pixelSize: ui.fontSize

    popup.popupType: Popup.Item
    popup.height: Math.min(count * 34 + popup.topPadding + popup.bottomPadding, viewport.height / 2)
    popup.y: {
        const bottom = control.mapToItem(viewport, 0, control.height).y
        return bottom + popup.height + 4 <= viewport.height ? control.height + 4 : -popup.height - 4
    }
    popup.background: Rectangle {
        color: control.ui.surface
        border.width: 1
        border.color: control.ui.strongBorder
        radius: control.ui.radius
    }
    background: Rectangle {
        radius: control.ui.radius
        color: control.ui.control
        border.width: 1
        border.color: control.visualFocus ? control.ui.accentInk
            : control.hovered ? control.ui.strongBorder : control.ui.border
    }
    indicator: Label {
        x: control.mirrored ? 10 : control.width - width - 10
        y: (control.height - height) / 2
        text: "\uf078"
        color: control.ui.accentInk
        font.family: control.ui.iconFont
        font.pixelSize: control.ui.smallSize
        textFormat: Text.PlainText
    }
    contentItem: PanelLabel {
        ui: control.ui
        leftPadding: control.mirrored ? 30 : 10
        rightPadding: control.mirrored ? 10 : 30
        text: control.displayText
        wrapMode: Text.NoWrap
        verticalAlignment: Text.AlignVCenter
        elide: Text.ElideRight
    }
    delegate: ItemDelegate {
        id: option
        required property string modelData
        required property int index
        width: ListView.view?.width ?? control.width
        implicitHeight: 34
        highlighted: control.highlightedIndex === index
        contentItem: PanelLabel {
            ui: control.ui
            text: option.modelData
            wrapMode: Text.NoWrap
            elide: Text.ElideRight
            verticalAlignment: Text.AlignVCenter
        }
        background: Rectangle {
            radius: control.ui.radius
            color: option.highlighted ? control.ui.selected : "transparent"
            border.width: 1
            border.color: option.highlighted ? control.ui.accentInk : "transparent"
        }
    }
}
