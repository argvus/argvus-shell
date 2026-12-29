import QtQuick
import Quickshell
import "DockNamePopup.js" as Geometry

// A label anchored to the hovered Dock icon. It must be a real popup window:
// a Rectangle inside the Dock's layer surface is clipped as soon as the label
// extends beyond the surface, and Qt Quick Controls' Popup.Window cannot create
// an xdg_popup on a layer shell surface.
PopupWindow {
    id: root
    required property string appName
    required property int windowCount
    required property string edge
    required property bool atLeft
    required property bool atTop
    required property real screenWidth
    required property color popupColor
    required property color foregroundColor
    required property color borderColor
    required property real cornerRadius
    required property string fontFamily
    required property int fontSize
    required property Item anchorItem
    // Icon area at rest, in the coordinates of anchorItem. It does not follow
    // the magnification, so the popup surface only moves between icons.
    required property rect iconArea

    readonly property var placement: Geometry.placement(root.vertical, root.atLeft, root.atTop, root.gap,
        root.iconArea.width, root.iconArea.height, root.implicitWidth, root.implicitHeight)
    readonly property string labelText: root.appName +
        (root.windowCount > 1 ? " (" + root.windowCount + ")" : "")
    readonly property bool vertical: root.edge === "left" || root.edge === "right"
    readonly property real gap: 6

    grabFocus: false

    anchor.item: root.anchorItem
    anchor.rect.x: root.iconArea.x + root.placement.x
    anchor.rect.y: root.iconArea.y + root.placement.y

    implicitWidth: Math.min(nameText.implicitWidth + 16, Math.max(1, root.screenWidth - 16))
    implicitHeight: nameText.implicitHeight + 10

    Rectangle {
        anchors.fill: parent
        radius: root.cornerRadius
        color: root.popupColor
        border.color: root.borderColor
    }

    Text {
        id: nameText
        anchors.centerIn: parent
        width: Math.min(implicitWidth, root.screenWidth - 32)
        text: root.labelText
        color: root.foregroundColor
        font.family: root.fontFamily
        font.pixelSize: root.fontSize
        elide: Text.ElideRight
        horizontalAlignment: Text.AlignHCenter
        verticalAlignment: Text.AlignVCenter
    }
}
