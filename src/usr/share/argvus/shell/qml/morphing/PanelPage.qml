import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

// The scrollable column every time panel puts its content in.
ScrollView {
    id: page
    required property PanelStyle ui
    default property alias fields: column.data
    readonly property int preferredHeight: Math.ceil(column.implicitHeight) + 56
    anchors.fill: parent
    anchors.margins: 20
    contentWidth: availableWidth
    clip: true
    font.family: ui.fontFamily
    font.pixelSize: ui.fontSize

    function scrollToTop(): void {
        const viewport = contentItem as Flickable
        if (viewport)
            viewport.contentY = 0
    }

    ColumnLayout {
        id: column
        width: page.availableWidth
        spacing: 14
    }
}
