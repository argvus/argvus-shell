import QtQuick
import QtQuick.Layouts

// One bordered item of a list: a city, an alarm, a lap or a session.
Rectangle {
    id: item
    required property PanelStyle ui
    default property alias fields: body.data
    Layout.fillWidth: true
    implicitWidth: body.implicitWidth + 24
    implicitHeight: body.implicitHeight + 16
    radius: ui.radius
    color: ui.control
    border.width: 1
    border.color: ui.border

    RowLayout {
        id: body
        anchors.fill: parent
        anchors.leftMargin: 12
        anchors.rightMargin: 12
        anchors.topMargin: 8
        anchors.bottomMargin: 8
        spacing: 10
    }
}
