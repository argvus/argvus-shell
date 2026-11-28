pragma ComponentBehavior: Bound
import QtQuick

Item {
    id: root
    required property string style
    required property int count
    required property bool vertical
    required property bool active
    required property bool minimized
    required property color tint
    property real thickness: 4
    readonly property bool dots: style === "dot" || style === "multiple_dots"
    readonly property int marks: style === "multiple_dots" ? Math.min(4, count) : 1
    readonly property int extent: dots ? thickness : active ? 17 : 10
    readonly property int span: marks * extent + (marks - 1) * 2
    visible: count > 0 && style !== "none"
    opacity: minimized ? 0.45 : active ? 1 : 0.8
    width: vertical ? thickness : span
    height: vertical ? span : thickness
    Repeater {
        model: root.marks
        Rectangle {
            required property int index
            x: root.vertical ? 0 : index * (root.extent + 2)
            y: root.vertical ? index * (root.extent + 2) : 0
            width: root.vertical ? root.thickness : root.extent
            height: root.vertical ? root.extent : root.thickness
            radius: root.style === "line" ? 0 : root.thickness / 2
            color: root.minimized ? "transparent" : root.tint
            border.color: root.tint
            border.width: root.minimized ? 1 : 0
            Rectangle {
                visible: root.style === "glow"
                anchors.fill: parent; anchors.margins: -2
                radius: 4; opacity: 0.28; color: root.tint
            }
        }
    }
}
