import QtQml

QtObject {
    required property real iconSize
    property real bounceHeight: 0
    property real padding: 10
    required property real margin
    required property real strength
    required property bool reserve
    readonly property int normalDepth: Math.ceil(iconSize + 2 * padding)
    readonly property int reservation: reserve ? Math.ceil(margin + normalDepth) : 0
    readonly property int surfaceDepth: Math.ceil(margin + normalDepth + bounceHeight + iconSize * (Math.max(1, Math.min(1.8, strength)) - 1))
}
