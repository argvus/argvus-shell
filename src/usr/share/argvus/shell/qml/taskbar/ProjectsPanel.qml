pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Controls

FocusScope {
    id: root
    property var entries: []
    property var panelTheme: ({})
    property string initialPage: ""
    property int panelCapacity: 360
    readonly property int preferredWidth: 420
    readonly property int preferredHeight: Math.min(panelCapacity, Math.ceil(list.contentHeight) + 18)
    readonly property bool backendReady: true
    signal projectSelected(string name)
    signal closeRequested()

    function focusContent(): void {
        const focused = entries.findIndex(project => project.live?.focused);
        list.currentIndex = focused < 0 ? 0 : focused;
        list.forceActiveFocus();
    }

    Keys.onEscapePressed: closeRequested()

    ListView {
        id: list
        anchors.fill: parent
        anchors.margins: 6
        clip: true
        model: root.entries
        boundsBehavior: Flickable.StopAtBounds
        keyNavigationEnabled: true
        ScrollBar.vertical: ScrollBar {}
        Keys.onReturnPressed: if (root.entries[currentIndex]) root.projectSelected(root.entries[currentIndex].name)
        Keys.onEnterPressed: if (root.entries[currentIndex]) root.projectSelected(root.entries[currentIndex].name)

        delegate: ItemDelegate {
            id: row
            required property var modelData
            required property int index
            width: list.width
            highlighted: modelData.live?.focused === true || (list.activeFocus && index === list.currentIndex)
            Accessible.name: modelData.label
            Accessible.description: [modelData.output, modelData.details].filter(Boolean).join("\n")
            onClicked: root.projectSelected(modelData.name)

            contentItem: Column {
                spacing: 3
                Text {
                    width: parent.width
                    text: [row.modelData.label, row.modelData.output].filter(Boolean).join(" · ")
                    textFormat: Text.PlainText
                    elide: Text.ElideRight
                    font.bold: true
                    font.family: root.panelTheme.fontFamily ?? "IBM Plex Mono"
                    font.pixelSize: root.panelTheme.fontSize ?? 13
                    color: root.panelTheme.foreground ?? "white"
                }
                Text {
                    width: parent.width
                    visible: text !== ""
                    text: row.modelData.details
                    textFormat: Text.PlainText
                    wrapMode: Text.WrapAnywhere
                    font.family: root.panelTheme.fontFamily ?? "IBM Plex Mono"
                    font.pixelSize: Math.max(11, (root.panelTheme.fontSize ?? 13) - 1)
                    color: root.panelTheme.foreground ?? "white"
                }
            }
        }
    }
}
