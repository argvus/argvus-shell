pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Layouts
import QtQuick.Shapes

// A ring filled clockwise with `progress`, around the time and a caption.
Item {
    id: ring
    required property PanelStyle ui
    required property real progress
    required property string time
    property string caption: ""
    property color ringColor: ui.accent
    readonly property int lineWidth: 12
    readonly property real innerWidth: width - 4 * lineWidth
    implicitWidth: 230
    implicitHeight: 230
    Layout.alignment: Qt.AlignHCenter
    Accessible.role: Accessible.ProgressBar
    Accessible.description: [time, caption].filter(Boolean).join(" · ")

    component Arc: ShapePath {
        id: arc
        property real sweep: 360
        fillColor: "transparent"
        strokeWidth: ring.lineWidth
        capStyle: ShapePath.RoundCap
        PathAngleArc {
            centerX: ring.width / 2
            centerY: ring.height / 2
            radiusX: ring.width / 2 - ring.lineWidth
            radiusY: radiusX
            startAngle: -90
            sweepAngle: arc.sweep
        }
    }

    Shape {
        anchors.fill: parent
        preferredRendererType: Shape.CurveRenderer
        Arc { strokeColor: Qt.alpha(ring.ringColor, 0.20) }
        Arc {
            sweep: 360 * Math.max(0, Math.min(1, ring.progress))
            strokeColor: sweep > 0 ? ring.ringColor : "transparent"
        }
    }

    ColumnLayout {
        anchors.centerIn: parent
        width: ring.innerWidth
        spacing: 2
        PanelLabel {
            ui: ring.ui
            Layout.fillWidth: true
            horizontalAlignment: Text.AlignHCenter
            text: ring.time
            wrapMode: Text.NoWrap
            fontSizeMode: Text.HorizontalFit
            minimumPixelSize: 20
            font.pixelSize: 48
            font.weight: Font.Light
        }
        PanelLabel {
            ui: ring.ui
            muted: true
            Layout.fillWidth: true
            visible: text !== ""
            horizontalAlignment: Text.AlignHCenter
            text: ring.caption
            maximumLineCount: 2
            elide: Text.ElideRight
        }
    }
}
