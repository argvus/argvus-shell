pragma ComponentBehavior: Bound
import QtQuick
import Quickshell
import "../control-panel" as Panel

Item {
    id: root
    required property var preferences
    required property var presentation
    required property var theme
    readonly property string edge: preferences.position ?? "bottom"
    readonly property bool vertical: edge === "left" || edge === "right"
    readonly property real scaleFactor: vertical ? 0.45 : 0.8
    readonly property real iconSize: (preferences.icon_size ?? 48) * scaleFactor
    readonly property real inset: (preferences.padding ?? theme.padding ?? 10) * scaleFactor
    readonly property string alignment: preferences.alignment ?? "center"

    function offset(length: real, extent: real): real {
        if (alignment === "start") return 0
        if (alignment === "end") return length - extent
        return (length - extent) / 2
    }

    DockBackground {
        presentation: root.presentation
        theme: root.theme
        preferences: root.preferences
        vertical: root.vertical
        width: root.vertical ? root.iconSize + 2 * root.inset : root.alignment === "fill" ? root.width : items.width + 2 * root.inset
        height: root.vertical ? (root.alignment === "fill" ? root.height : items.height + 2 * root.inset) : root.iconSize + 2 * root.inset
        x: root.vertical ? (root.edge === "left" ? 0 : root.width - width) : root.offset(root.width, width)
        y: root.vertical ? root.offset(root.height, height) : (root.edge === "top" ? 0 : root.height - height)
        Grid {
            id: items
            anchors.centerIn: parent
            columns: root.vertical ? 1 : 3
            spacing: (root.preferences.spacing ?? root.theme.spacing ?? 8) * root.scaleFactor
            Repeater {
                model: ["system-file-manager", "utilities-terminal", "web-browser"]
                Item {
                    id: sample
                    required property string modelData
                    required property int index
                    width: root.iconSize
                    height: width
                    HoverHandler { id: hover }
                    Image {
                        id: picture
                        visible: status === Image.Ready
                        anchors.centerIn: parent
                        width: sample.width * (hover.hovered && root.preferences.magnification !== false ? (root.preferences.magnification_strength ?? 1.5) : 1)
                        height: width
                        source: Quickshell.iconPath(sample.modelData, true)
                        Behavior on width { NumberAnimation { duration: 120; easing.type: Easing.OutCubic } }
                    }
                    Text {
                        anchors.centerIn: parent
                        visible: !picture.visible
                        text: ["▤", "›_", "◉"][sample.index]
                        color: Panel.Theme.fgText
                        font.family: Panel.Theme.monoFontFamily
                        font.pixelSize: sample.width * 0.58
                    }
                    DockIndicator {
                        style: root.preferences.running_indicators === false ? "none" : root.preferences.indicator_style ?? "line"
                        count: sample.index
                        active: sample.index === 1
                        minimized: false
                        vertical: root.vertical
                        tint: root.theme.indicator ?? root.presentation.foreground ?? "white"
                        x: root.vertical ? (root.edge === "left" ? -width - 2 : sample.width + 2) : (sample.width - width) / 2
                        y: root.vertical ? (sample.height - height) / 2 : (root.edge === "top" ? -height - 2 : sample.height + 2)
                    }
                }
            }
        }
    }
}
