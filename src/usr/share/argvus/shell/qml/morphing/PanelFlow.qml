import QtQuick
import QtQuick.Layouts

// A centered row of controls that wraps when it does not fit.
Flow {
    readonly property real naturalWidth: {
        const items = visibleChildren.filter(item => item.width > 0)
        return items.reduce((total, item) => total + item.width, spacing * Math.max(0, items.length - 1))
    }
    Layout.alignment: Qt.AlignHCenter
    Layout.preferredWidth: Math.ceil(naturalWidth)
    Layout.maximumWidth: parent?.width ?? naturalWidth
    spacing: 6
}
