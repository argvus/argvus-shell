import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

// A message above the page. Without a dismiss label it cannot be closed.
PanelListRow {
    id: notice
    required property string message
    property string dismissLabel: ""
    property bool warning: false
    signal dismissed()
    visible: message !== ""
    border.color: warning ? ui.dangerInk : ui.accentInk

    Label {
        text: notice.warning ? "\uf071" : "\uf05a"
        color: notice.warning ? notice.ui.dangerInk : notice.ui.accentInk
        font.family: notice.ui.iconFont
        font.pixelSize: notice.ui.headingSize
        textFormat: Text.PlainText
    }
    PanelLabel { ui: notice.ui; Layout.fillWidth: true; text: notice.message }
    PanelButton {
        ui: notice.ui
        visible: notice.dismissLabel !== ""
        text: notice.dismissLabel
        onClicked: notice.dismissed()
    }
}
