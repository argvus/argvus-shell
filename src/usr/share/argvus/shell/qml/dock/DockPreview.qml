pragma ComponentBehavior: Bound
import QtQuick
import "DockMotion.js" as Motion
import Quickshell
import "../control-panel" as Panel

Item {
    id: root
    required property var preferences
    required property var presentation
    required property var theme
    readonly property string edge: preferences.position ?? "bottom"
    readonly property bool vertical: edge === "left" || edge === "right"
    clip: true
    readonly property real baseIconSize: preferences.icon_size ?? theme.iconSize ?? 48
    readonly property real scaleFactor: vertical
        ? Math.min(0.45, height / (5.4 * baseIconSize + 96))
        : Math.min(0.8, height / (1.8 * baseIconSize + 64),
            width / (5.4 * baseIconSize + 96))
    readonly property real iconSize: baseIconSize * scaleFactor
    readonly property real inset: (preferences.padding ?? theme.padding ?? 10) * scaleFactor
    readonly property string alignment: preferences.alignment ?? "center"

    function offset(length: real, extent: real): real {
        if (alignment === "start") return 0
        if (alignment === "end") return length - extent
        return (length - extent) / 2
    }

    Item {
        id: backdrop
        width: root.vertical ? root.iconSize + 2 * root.inset : root.alignment === "fill" ? root.width : 3 * root.iconSize + 2 * items.spacing + 2 * root.inset
        height: root.vertical ? (root.alignment === "fill" ? root.height : 3 * root.iconSize + 2 * items.spacing + 2 * root.inset) : root.iconSize + 2 * root.inset
        x: root.vertical ? (root.edge === "left" ? 0 : root.width - width) : root.offset(root.width, width)
        y: root.vertical ? root.offset(root.height, height) : (root.edge === "top" ? 0 : root.height - height)
        z: -1
        DockBackground {
            id: shelf
            presentation: root.presentation
            theme: root.theme
            preferences: root.preferences
            vertical: root.vertical
            edge: root.edge
            padding: root.inset
            iconSize: root.iconSize
            visualStart: (root.vertical ? items.y - backdrop.y : items.x - backdrop.x)
            visualEnd: visualStart + (root.vertical ? items.height : items.width)
            axisMinimum: -(root.vertical ? backdrop.y : backdrop.x)
            axisMaximum: (root.vertical ? root.height - backdrop.y : root.width - backdrop.x)
        }
    }

    HoverHandler { id: pointer; blocking: false }
    Grid {
        id: items
        x: backdrop.x + (root.vertical ? (root.edge === "left" ? root.inset : backdrop.width - width - root.inset)
            : (backdrop.width - width) / 2)
        y: backdrop.y + (root.vertical ? (backdrop.height - height) / 2
            : root.edge === "top" ? root.inset : backdrop.height - height - root.inset)
        horizontalItemAlignment: root.edge === "left" ? Grid.AlignLeft : Grid.AlignRight
        verticalItemAlignment: root.edge === "top" ? Grid.AlignTop : Grid.AlignBottom
        columns: root.vertical ? 1 : 3
        spacing: (root.preferences.spacing ?? root.theme.spacing ?? 8) * root.scaleFactor
        Repeater {
            model: ["system-file-manager", "utilities-terminal", "web-browser"]
            Item {
                id: sample
                required property string modelData
                required property int index
                width: picture.width
                height: width
                readonly property real pitch: root.iconSize + items.spacing
                readonly property real pointerAxis: root.vertical ? pointer.point.position.y - backdrop.y - (backdrop.height - (3 * root.iconSize + 2 * items.spacing)) / 2 : pointer.point.position.x - backdrop.x - (backdrop.width - (3 * root.iconSize + 2 * items.spacing)) / 2
                readonly property real magnification: pointer.hovered && root.preferences.magnification !== false
                    ? Motion.scale(pointerAxis, sample.index * pitch + root.iconSize / 2, pitch,
                        root.preferences.magnification_radius ?? 2, root.preferences.magnification_strength ?? 1.5) : 1
                TapHandler { onTapped: bounce.play() }
                Image {
                    id: picture
                    visible: status === Image.Ready
                    anchors.centerIn: parent
                    width: root.iconSize * sample.magnification
                    transform: DockBounce {
                        id: bounce
                        preferences: root.preferences
                        edge: root.edge
                        pixelScale: root.scaleFactor
                    }
                    height: width
                    source: Quickshell.iconPath(sample.modelData, true)
                    Behavior on width { NumberAnimation { duration: root.preferences.animation_duration ?? 150; easing.type: Easing.OutCubic } }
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
                    parent: shelf.shelf ? root : sample
                    z: shelf.shelf ? 2 : 0
                    style: root.preferences.running_indicators === false ? "none" : root.preferences.indicator_style ?? root.theme.indicatorStyle ?? "line"
                    count: sample.index
                    active: sample.index === 1
                    minimized: false
                    vertical: root.vertical
                    thickness: root.theme.indicatorThickness ?? 4
                    tint: root.theme.indicator ?? root.presentation.foreground ?? "white"
                    x: shelf.shelf ? (root.vertical ? (root.edge === "left" ? 2 : root.width - width - 2) : items.x + sample.x + (sample.width - width) / 2) : root.vertical ? (root.edge === "left" ? -width - 2 : sample.width + 2) : (sample.width - width) / 2
                    y: shelf.shelf ? (root.vertical ? items.y + sample.y + (sample.height - height) / 2 : (root.edge === "top" ? 2 : root.height - height - 2)) : root.vertical ? (sample.height - height) / 2 : (root.edge === "top" ? -height - 2 : sample.height + 2)
                }
            }
        }
    }
}
