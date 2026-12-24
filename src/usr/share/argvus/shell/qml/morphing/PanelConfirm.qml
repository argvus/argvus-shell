import QtQuick
import QtQuick.Layouts

// Asks before a destructive action. The keyboard starts on Cancel.
PanelCard {
    id: confirm
    required property string question
    required property string cancelLabel
    required property string confirmLabel
    property string detail: ""
    signal canceled()
    signal confirmed()
    border.color: ui.dangerInk

    function focusCancel(): void {
        cancel.forceActiveFocus(Qt.TabFocusReason)
    }

    PanelHeading { ui: confirm.ui; glyph: "\uf071"; title: confirm.question }
    PanelLabel { ui: confirm.ui; Layout.fillWidth: true; visible: text !== ""; text: confirm.detail }
    RowLayout {
        spacing: 8
        PanelButton { id: cancel; ui: confirm.ui; text: confirm.cancelLabel; onClicked: confirm.canceled() }
        PanelButton { ui: confirm.ui; danger: true; glyph: "\uf1f8"; text: confirm.confirmLabel; onClicked: confirm.confirmed() }
    }
}
