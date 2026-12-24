import QtQuick
import QtQuick.Layouts

// A labelled number: beside the label in settings, below it when `stacked`.
GridLayout {
    id: field
    required property PanelStyle ui
    required property string title
    required property int current
    required property int maximum
    property int minimum: 0
    property bool stacked: false
    signal edited(int number)
    Layout.fillWidth: !stacked
    columns: stacked ? 1 : 2
    columnSpacing: 12
    rowSpacing: 6

    PanelLabel {
        ui: field.ui
        Layout.fillWidth: true
        text: field.title
        muted: field.stacked
    }
    PanelSpinBox {
        ui: field.ui
        Accessible.name: field.title
        from: field.minimum
        to: field.maximum
        value: field.current
        onValueModified: field.edited(value)
    }
}
