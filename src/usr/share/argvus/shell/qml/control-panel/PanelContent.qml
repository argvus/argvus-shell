import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import Quickshell
import Quickshell.Wayland
import Quickshell.Io

FocusScope {
    id: root

    Keys.onEscapePressed: function(event) {
        event.accepted = true
        root.closeRequested()
    }

    property bool sidebarVisible: false
    property bool rightToLeft: false
    readonly property string cardsConfigScript: Theme.systemConfig + "/shell/sh/control-panel/cards-config.sh"
    property var cards: []
    property var allCards: []
    property bool bluetoothAvailable: false
    property bool brightnessAvailable: false
    property bool bluetoothCapabilityReady: false
    property bool brightnessCapabilityReady: false
    property bool hardwareCapabilitiesReady: false
    property bool cardsStatusReady: false
    readonly property bool cardsLoading: !cardsStatusReady
    // Keeps the shared Theme state fresh only while the sidebar is on screen.
    Binding { target: Theme; property: "active"; value: root.sidebarVisible }
    ListModel { id: cardsModel }
    property var cardDefinitions: ({
        "user": "UserCard.qml",
        "notifications": "NotificationCard.qml",
        "calendar": "CalendarCard.qml",
        "weather": "WeatherCard.qml",
        "volume": "VolumeCard.qml",
        "brightness": "BrightnessCard.qml",
        "network": "NetworkCard.qml",
        "bluetooth": "BluetoothCard.qml",
        "system": "SystemCard.qml",
        "appearance": "AppearanceCard.qml",
        "session": "SessionCard.qml",
        "display": "DisplayCard.qml",
        "power": "PowerCard.qml"
    })

    function cardCapabilityAvailable(id) {
        if (!hardwareCapabilitiesReady) return true
        if (id === "bluetooth") return bluetoothAvailable
        if (id === "brightness") return brightnessAvailable
        return true
    }

    function rebuildCards() {
        var enabledCards = []
        for (var index = 0; index < allCards.length; index++) {
            var card = allCards[index]
            if (!card || card.enabled !== true || cardDefinitions[card.id] === undefined)
                continue
            if (!cardCapabilityAvailable(card.id))
                continue
            enabledCards.push({ id: card.id, source: cardDefinitions[card.id] })
        }
        cards = enabledCards

        // Capability checks may finish after the cards are already visible.
        // Reconcile by ID so unchanged Loader delegates keep their instances.
        for (var targetIndex = 0; targetIndex < enabledCards.length; targetIndex++) {
            var targetCard = enabledCards[targetIndex]
            if (targetIndex < cardsModel.count && cardsModel.get(targetIndex).id === targetCard.id)
                continue

            var existingIndex = -1
            for (var currentIndex = targetIndex + 1; currentIndex < cardsModel.count; currentIndex++) {
                if (cardsModel.get(currentIndex).id === targetCard.id) {
                    existingIndex = currentIndex
                    break
                }
            }

            if (existingIndex >= 0)
                cardsModel.move(existingIndex, targetIndex, 1)
            else
                cardsModel.insert(targetIndex, targetCard)
        }

        while (cardsModel.count > enabledCards.length)
            cardsModel.remove(cardsModel.count - 1)
    }

    // The helper is the sole owner of defaults, persisted preferences, and
    // normalization for future cards added by package updates.
    function loadCards() {
        if (!cardsStatusProcess.running)
            cardsStatusProcess.running = true
    }

    function persistMove(card, sceneY) {
        previewMove(card, sceneY)
        var sourceIndex = -1
        var targetIndex = allCards.length
        for (var j = 0; j < allCards.length; j++) {
            if (allCards[j].id === card.cardId) {
                sourceIndex = j
                break
            }
        }
        var visibleSourceIndex = cards.findIndex(function(entry) { return entry.id === card.cardId })
        if (visibleSourceIndex >= 0 && visibleSourceIndex + 1 < cards.length) {
            var nextId = cards[visibleSourceIndex + 1].id
            for (var nextIndex = 0; nextIndex < allCards.length; nextIndex++) {
                if (allCards[nextIndex].id === nextId) {
                    targetIndex = nextIndex
                    break
                }
            }
        }
        if (sourceIndex >= 0 && sourceIndex < targetIndex)
            targetIndex -= 1
        if (sourceIndex < 0 || sourceIndex === targetIndex)
            return

        var nextAllCards = allCards.slice()
        var movedAll = nextAllCards.splice(sourceIndex, 1)[0]
        nextAllCards.splice(targetIndex, 0, movedAll)
        allCards = nextAllCards

        if (cardsMoveProcess.running)
            cardsMoveProcess.running = false
        cardsMoveProcess.command = ["sh", cardsConfigScript, "move", card.cardId, String(targetIndex)]
        cardsMoveProcess.running = true
    }

    // Reorder the in-memory model while the pointer crosses card centers. The
    // layout animation then acts as a live insertion preview instead of waiting
    // for release, which also makes the valid drop location unambiguous.
    function previewMove(card, sceneY) {
        var sourceIndex = cards.findIndex(function(entry) { return entry.id === card.cardId })
        if (sourceIndex < 0)
            return
        var targetIndex = cards.length
        for (var i = 0; i < cards.length; i++) {
            if (i === sourceIndex)
                continue
            var loader = cardsRepeater.itemAt(i)
            if (loader && loader.item && loader.item.mapToItem(null, 0, loader.item.height / 2).y > sceneY) {
                targetIndex = i
                if (sourceIndex < targetIndex)
                    targetIndex -= 1
                break
            }
        }
        if (sourceIndex === targetIndex)
            return
        var nextCards = cards.slice()
        var moved = nextCards.splice(sourceIndex, 1)[0]
        nextCards.splice(targetIndex, 0, moved)
        cards = nextCards
        cardsModel.move(sourceIndex, targetIndex, 1)
    }

    Process {
        id: cardsStatusProcess
        command: ["sh", root.cardsConfigScript, "status"]
        running: true
        stdout: StdioCollector {
            onStreamFinished: {
                root.cardsStatusReady = true
                try {
                    var parsed = JSON.parse(this.text)
                    // QML may expose JSON arrays as QJSValue objects rather
                    // than JavaScript Array instances. Check the indexed
                    // shape instead of using instanceof Array.
                    if (parsed && parsed.cards && typeof parsed.cards.length === "number") {
                        root.allCards = parsed.cards
                    } else {
                        root.allCards = []
                    }
                    root.rebuildCards()
                } catch (error) {
                    root.allCards = []
                    root.rebuildCards()
                    console.warn("Could not load Control Panel card preferences")
                }
            }
        }
    }

    Process {
        id: bluetoothCapabilityProcess
        command: ["bash", "-c", "argvus bluetoothctl status"]
        running: true
        stdout: StdioCollector {
            onStreamFinished: {
                var lines = this.text.trim().split("\n")
                root.bluetoothAvailable = lines.some(function(line) {
                    return line.trim() === "available=yes"
                })
                root.bluetoothCapabilityReady = true
                root.hardwareCapabilitiesReady = root.bluetoothCapabilityReady && root.brightnessCapabilityReady
                root.rebuildCards()
            }
        }
    }

    Process {
        id: brightnessCapabilityProcess
        command: ["bash", "-c", Theme.systemConfig + "/appearance/sh/brightness-switch.sh --status"]
        running: true
        stdout: StdioCollector {
            onStreamFinished: {
                var backend = this.text.trim()
                root.brightnessAvailable = backend === "brightnessctl" || backend === "ddcutil"
                root.brightnessCapabilityReady = true
                root.hardwareCapabilitiesReady = root.bluetoothCapabilityReady && root.brightnessCapabilityReady
                root.rebuildCards()
            }
        }
    }

    Process { id: cardsMoveProcess }

    signal closeRequested()
    property bool embedded: false
    readonly property int preferredWidth: Theme.sidebarWidth

    function focusContent() {
        const first = flick.nextItemInFocusChain(true)
        for (let item = first; item; item = item.parent) {
            if (item === flick && first !== flick) {
                first.forceActiveFocus(Qt.TabFocusReason)
                return
            }
        }
        flick.forceActiveFocus(Qt.TabFocusReason)
    }
    Accessible.role: Accessible.Pane
    onSidebarVisibleChanged: if (sidebarVisible) focusContent()

    Item {
        id: panel
        LayoutMirroring.enabled: root.rightToLeft
        LayoutMirroring.childrenInherit: true
        // Janela = caixa: x:0, ocupa tudo
        x: 0
        y: 0
        width: root.width
        height: root.height

        // Fundo do painel (atrás do conteúdo)
        Rectangle {
            anchors.fill: parent
            color: Theme.bgPanel
            radius: Theme.radius
            visible: !root.embedded
            z: 0
        }

        // Borda do painel (na frente do conteúdo — cobre o scroll nas bordas arredondadas)
        Rectangle {
            anchors.fill: parent
            color: "transparent"
            border.color: Theme.borderSubtle
            border.width: 1
            radius: Theme.radius
            visible: !root.embedded
            z: 2
        }

        // Flickable — mais confiável que ScrollView para calcular contentHeight
        Flickable {
            z: 1
            id: flick
            anchors {
                fill: parent
                rightMargin: 10   // espaço para a scrollbar
            }
            clip: true
            contentWidth: width
            contentHeight: contentCol.implicitHeight
            flickDeceleration: 3000
            maximumFlickVelocity: 2000
            boundsBehavior: Flickable.StopAtBounds
            focus: true
            activeFocusOnTab: false

            Keys.onEscapePressed: root.closeRequested()
            Keys.onUpPressed: {
                contentY = Math.max(0, contentY - 48)
            }
            Keys.onDownPressed: {
                contentY = Math.min(Math.max(0, contentHeight - height), contentY + 48)
            }

            ColumnLayout {
                id: contentCol
                width: flick.width
                spacing: 8

                Item { Layout.preferredHeight: 2 }

                Repeater {
                    id: cardsRepeater
                    model: cardsModel
                    delegate: Loader {
                        id: cardLoader
                        required property var modelData
                        source: modelData.source
                        Layout.fillWidth: true
                        Layout.leftMargin: 10
                        Layout.rightMargin: 10
                        Layout.preferredHeight: item ? item.implicitHeight : 0
                        Behavior on y {
                            NumberAnimation { duration: Theme.animNormal; easing.type: Easing.OutCubic }
                        }

                        onLoaded: {
                            item.cardId = modelData.id
                            item.reorderEnabled = true
                            item.pollingActive = Qt.binding(function() { return root.sidebarVisible })
                        }

                        Connections {
                            target: cardLoader.item
                            function onReorderDropped(card, sceneY) {
                                root.persistMove(card, sceneY)
                            }
                            function onReorderMoved(card, sceneY) {
                                root.previewMove(card, sceneY)
                            }
                        }
                    }
                }

                AboutCard {
                    pollingActive: root.sidebarVisible
                    reorderEnabled: false
                    Layout.fillWidth: true
                    Layout.leftMargin: 10
                    Layout.rightMargin: 10
                }

                Item { Layout.preferredHeight: 10 }
            }
        }

        // Scrollbar manual — track
        Rectangle {
            id: scrollTrack
            z: 1
            anchors {
                right: panel.right
                top: panel.top
                bottom: panel.bottom
                rightMargin: 3
                topMargin: 8
                bottomMargin: 8
            }
            width: 3
            radius: 2
            color: Theme.scrollbarBg
            visible: flick.contentHeight > flick.height

            // Thumb
            Rectangle {
                id: scrollThumb
                width: parent.width
                radius: 2

                height: Math.max(32,
                    scrollTrack.height * (flick.height / Math.max(flick.contentHeight, 1))
                )

                y: flick.contentHeight > flick.height
                    ? (scrollTrack.height - height)
                        * (flick.contentY / (flick.contentHeight - flick.height))
                    : 0

                color: thumbMa.pressed
                      ? Theme.scrollbarFg
                      : thumbMa.containsMouse
                          ? Qt.rgba(Theme.fgText.r, Theme.fgText.g, Theme.fgText.b, 0.75)
                          : Theme.scrollbarFg

                Behavior on color { ColorAnimation { duration: Theme.animFast } }

                MouseArea {
                    id: thumbMa
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.SizeVerCursor

                    property real startY: 0
                    property real startContentY: 0

                    onPressed: function(mouse) {
                        startY        = mouse.y + scrollThumb.y
                        startContentY = flick.contentY
                    }
                    onPositionChanged: function(mouse) {
                        if (!pressed) return
                        var delta = (mouse.y + scrollThumb.y) - startY
                        var ratio = delta / (scrollTrack.height - scrollThumb.height)
                        flick.contentY = Math.max(0,
                            Math.min(startContentY + ratio * (flick.contentHeight - flick.height),
                                     flick.contentHeight - flick.height))
                    }
                }
            }
        }

        Rectangle {
            id: cardsLoadingOverlay
            anchors.fill: parent
            color: Theme.bgPanel
            radius: Theme.radius
            visible: root.sidebarVisible && root.cardsLoading
            z: 3

            Column {
                anchors.centerIn: parent
                spacing: 12

                BusyIndicator {
                    anchors.horizontalCenter: parent.horizontalCenter
                    running: cardsLoadingOverlay.visible
                    implicitWidth: 42
                    implicitHeight: 42
                }

                Label {
                    anchors.horizontalCenter: parent.horizontalCenter
                    text: Strings.loadingCards
                    color: Theme.fgText
                    font.pixelSize: Theme.scaledFont(13)
                    font.family: Theme.fontFamily
                }
            }

            MouseArea {
                anchors.fill: parent
                enabled: cardsLoadingOverlay.visible
                onClicked: {}
            }
        }
    }
}
