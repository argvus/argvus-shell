import QtQuick
import QtQuick.Layouts

Rectangle {
    id: card
    required property PanelStyle ui
    property int padding: 14
    default property alias fields: body.data
    Layout.fillWidth: true
    Layout.alignment: Qt.AlignTop
    implicitWidth: body.implicitWidth + 2 * padding
    implicitHeight: body.implicitHeight + 2 * padding
    radius: ui.radius
    color: ui.card
    border.width: 1
    border.color: ui.divider

    ColumnLayout {
        id: body
        anchors.fill: parent
        anchors.margins: card.padding
        spacing: 10
    }
}
