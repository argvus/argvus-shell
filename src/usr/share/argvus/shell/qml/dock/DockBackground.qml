import QtQuick
import QtQuick.Effects

Rectangle {
    id: root
    required property var presentation
    required property var theme
    property var preferences: ({})
    property bool vertical: false
    radius: root.presentation.layoutVariant === "sticky" || !root.presentation.radius ? 0 : (root.theme.radius ?? root.presentation.radius)
    layer.enabled: (root.preferences.shadow ?? root.theme.shadow ?? false) && opacity > 0
    layer.effect: MultiEffect {
        shadowEnabled: true
        shadowOpacity: 0.28
        shadowBlur: 0.3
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
    opacity: preferences.background_opacity >= 0 ? preferences.background_opacity : root.theme.opacity ?? root.presentation.opacity ?? 0.85
    border.color: root.theme.border ?? root.presentation.border ?? "#55ffffff"
    border.width: preferences.border_width >= 0 ? preferences.border_width : root.theme.borderWidth ?? root.presentation.borderWidth ?? 1
}
