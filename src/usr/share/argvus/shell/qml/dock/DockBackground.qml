pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Effects

Rectangle {
    id: root
    signal contextRequested()
    required property var presentation
    required property var theme
    property var preferences: ({})
    property bool vertical: false
    property string edge: "bottom"
    property real iconSize: 0
    property real padding: 0
    property real visualStart: 0
    property real visualEnd: vertical ? parent.height : parent.width
    property real axisMinimum: 0
    property real axisMaximum: vertical ? parent.height : parent.width
    readonly property bool shelf: (theme.shelfOverlap ?? 0) > 0
    readonly property real shelfDepth: padding + iconSize * (theme.shelfOverlap ?? 0)
    readonly property real axisStart: Math.max(axisMinimum, Math.min(0, visualStart - padding))
    readonly property real axisEnd: Math.min(axisMaximum, Math.max(vertical ? parent.height : parent.width, visualEnd + padding))
    width: shelf && vertical ? shelfDepth : shelf ? Math.max(0, axisEnd - axisStart) : parent.width
    height: shelf && !vertical ? shelfDepth : shelf ? Math.max(0, axisEnd - axisStart) : parent.height
    x: shelf && vertical && edge === "right" ? parent.width - width : shelf && !vertical ? axisStart : 0
    y: shelf && vertical ? axisStart : shelf && edge === "bottom" ? parent.height - height : 0
    // Keep the shelf behind delegates. Its lower edge sits under the icons,
    // while the icons remain fully visible in the foreground.
    z: -1
    radius: root.presentation.layoutVariant === "sticky" || !root.presentation.radius ? 0 : (root.theme.radius ?? root.presentation.radius)
    layer.enabled: GraphicsInfo.api !== GraphicsInfo.Software && (root.preferences.shadow ?? root.theme.shadow ?? false) && opacity > 0
    layer.effect: MultiEffect {
        shadowEnabled: true
        shadowOpacity: root.theme.shadowOpacity ?? 0.28
        shadowBlur: root.theme.shadowBlur ?? 0.3
        shadowVerticalOffset: 2
    }
    Rectangle {
        visible: root.theme.reflection === true
        x: root.radius; y: 1
        width: Math.max(0, parent.width - 2 * root.radius); height: 1
        color: "#55ffffff"
    }
    gradient: Gradient {
        orientation: root.vertical ? Gradient.Horizontal : Gradient.Vertical
        GradientStop { position: 0; color: root.theme.top ?? root.presentation.background ?? "#252830" }
        GradientStop { position: 1; color: root.theme.bottom ?? root.presentation.background ?? "#252830" }
    }
    opacity: root.theme.highContrast === true ? 1
        : preferences.background_opacity >= 0 ? preferences.background_opacity : root.theme.opacity ?? root.presentation.opacity ?? 0.85
    border.color: root.theme.border ?? root.presentation.border ?? "#55ffffff"
    border.width: root.theme.highContrast === true ? 1
        : preferences.border_width >= 0 ? preferences.border_width : root.theme.borderWidth ?? root.presentation.borderWidth ?? 1

    TapHandler {
        acceptedButtons: Qt.RightButton
        gesturePolicy: TapHandler.WithinBounds
        onTapped: {
            const pointInParent = root.mapToItem(root.parent, point.position.x, point.position.y);
            const outsideBase = root.vertical
                ? pointInParent.y < 0 || pointInParent.y > root.parent.height
                : pointInParent.x < 0 || pointInParent.x > root.parent.width;
            if (outsideBase) root.contextRequested();
        }
    }
}
