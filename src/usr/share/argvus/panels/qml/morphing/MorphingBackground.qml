pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Shapes

Shape {
    id: root
    required property real barHeight
    required property bool flipped
    required property real center
    required property real span
    required property real depth
    required property real neck
    required property real corner
    required property real stroke
    required property color borderColor
    required property color fillColor
    property color panelFillColor: "transparent"

    readonly property real inset: stroke / 2
    readonly property real edge: Math.max(inset, barHeight - inset)
    readonly property real outerRadius: Math.max(0, Math.min(corner, (edge - inset) / 2, width / 2 - inset))
    readonly property real joinRadius: Math.max(0, Math.min(neck, depth / 2, span / 4))
    readonly property real baseRadius: Math.max(0, Math.min(corner, depth / 2, span / 4))
    readonly property real leftEdge: Math.max(inset + outerRadius + joinRadius, center - span / 2)
    readonly property real rightEdge: Math.max(leftEdge, Math.min(width - inset - outerRadius - joinRadius, center + span / 2))
    readonly property real base: edge + depth

    function screenY(value: real): real {
        return flipped ? height - value : value;
    }

    preferredRendererType: Shape.CurveRenderer

    LinearGradient {
        id: panelGradient
        x1: 0
        x2: 0
        y1: root.screenY(root.edge)
        y2: root.screenY(root.edge + 13)
        GradientStop { position: 0; color: root.fillColor }
        GradientStop { position: 1; color: root.panelFillColor }
    }

    ShapePath {
        fillGradient: root.panelFillColor.a > 0 ? panelGradient : null
        fillColor: root.fillColor
        strokeColor: root.borderColor
        strokeWidth: root.stroke > 0 ? root.stroke : -1
        joinStyle: ShapePath.MiterJoin
        startX: root.inset + root.outerRadius
        startY: root.screenY(root.inset)

        PathLine { x: root.width - root.inset - root.outerRadius; y: root.screenY(root.inset) }
        PathQuad { x: root.width - root.inset; y: root.screenY(root.inset + root.outerRadius); controlX: x; controlY: root.screenY(root.inset) }
        PathLine { x: root.width - root.inset; y: root.screenY(root.edge - root.outerRadius) }
        PathQuad { x: root.width - root.inset - root.outerRadius; y: root.screenY(root.edge); controlX: root.width - root.inset; controlY: y }

        // Follow the perimeter from right to left. The reversed corner
        // direction at each shoulder makes the junction concave.
        PathLine { x: root.rightEdge + root.joinRadius; y: root.screenY(root.edge) }
        PathQuad { x: root.rightEdge; y: root.screenY(root.edge + root.joinRadius); controlX: x; controlY: root.screenY(root.edge) }
        PathLine { x: root.rightEdge; y: root.screenY(root.base - root.baseRadius) }
        PathQuad { x: root.rightEdge - root.baseRadius; y: root.screenY(root.base); controlX: root.rightEdge; controlY: y }
        PathLine { x: root.leftEdge + root.baseRadius; y: root.screenY(root.base) }
        PathQuad { x: root.leftEdge; y: root.screenY(root.base - root.baseRadius); controlX: x; controlY: root.screenY(root.base) }
        PathLine { x: root.leftEdge; y: root.screenY(root.edge + root.joinRadius) }
        PathQuad { x: root.leftEdge - root.joinRadius; y: root.screenY(root.edge); controlX: root.leftEdge; controlY: y }

        PathLine { x: root.inset + root.outerRadius; y: root.screenY(root.edge) }
        PathQuad { x: root.inset; y: root.screenY(root.edge - root.outerRadius); controlX: x; controlY: root.screenY(root.edge) }
        PathLine { x: root.inset; y: root.screenY(root.inset + root.outerRadius) }
        PathQuad { x: root.inset + root.outerRadius; y: root.screenY(root.inset); controlX: root.inset; controlY: y }
    }
}
