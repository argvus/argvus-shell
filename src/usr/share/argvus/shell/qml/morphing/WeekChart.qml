pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Layouts

// Focus minutes of the last seven days; the last bar is today.
RowLayout {
    id: chart
    required property PanelStyle ui
    // [{ day, minutes, sessions }]
    required property var days
    property int plotHeight: 84
    readonly property int highest: Math.max(1, ...days.map(day => day.minutes))
    Layout.fillWidth: true
    spacing: 6
    uniformCellSizes: true

    Repeater {
        model: chart.days
        delegate: ColumnLayout {
            id: column
            required property var modelData
            required property int index
            readonly property bool today: index === chart.days.length - 1
            Layout.fillWidth: true
            spacing: 4
            Accessible.role: Accessible.StaticText
            Accessible.name: modelData.day + ": " + modelData.minutes + " min"

            Item {
                Layout.fillWidth: true
                implicitHeight: chart.plotHeight
                Rectangle {
                    id: bar
                    anchors.bottom: parent.bottom
                    anchors.horizontalCenter: parent.horizontalCenter
                    width: Math.min(24, parent.width)
                    // Leaves room for the value above the highest bar.
                    height: column.modelData.minutes > 0
                        ? Math.max(3, (chart.plotHeight - 18) * column.modelData.minutes / chart.highest) : 1
                    topLeftRadius: Math.min(4, chart.ui.radius, height)
                    topRightRadius: topLeftRadius
                    color: column.modelData.minutes === 0 ? chart.ui.track
                        : column.today || hover.hovered ? chart.ui.accent : Qt.alpha(chart.ui.accent, 0.55)
                }
                PanelLabel {
                    ui: chart.ui
                    anchors.bottom: bar.top
                    anchors.bottomMargin: 2
                    anchors.horizontalCenter: parent.horizontalCenter
                    visible: column.modelData.minutes > 0
                    text: String(column.modelData.minutes)
                    wrapMode: Text.NoWrap
                    font.pixelSize: chart.ui.smallSize - 1
                }
                HoverHandler { id: hover }
                PanelToolTip {
                    ui: chart.ui
                    visible: hover.hovered && column.modelData.minutes > 0
                    text: column.modelData.day + " · " + column.modelData.minutes + " min · " + column.modelData.sessions + "×"
                }
            }
            PanelLabel {
                ui: chart.ui
                muted: !column.today
                Layout.fillWidth: true
                horizontalAlignment: Text.AlignHCenter
                text: column.modelData.day
                wrapMode: Text.NoWrap
                elide: Text.ElideRight
                font.pixelSize: chart.ui.smallSize - 1
                font.weight: column.today ? Font.DemiBold : Font.Normal
            }
        }
    }
}
