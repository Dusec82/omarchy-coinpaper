pragma ComponentBehavior: Bound
import QtQuick

Item {
    id: stage
    property var quote: null
    property string mode: "Aurora"
    property var city: null
    property bool motion: true
    property bool suspended: false
    property bool economy: false
    property bool resuming: false
    property double sceneTime: 0
    readonly property bool animate: motion && !suspended && !resuming
    property double now: Date.now()
    property string staleText: "STALE DATA"
    property bool ready: false
    property var front: first
    readonly property string displayed: front.name
    readonly property string displayedSymbol: front.snapshot ? front.snapshot.symbol : ""
    readonly property bool changing: fade.running
    readonly property int loaded: Number(first.active) + Number(second.active)

    // Only the incoming scene needs an offscreen texture. Keep the outgoing
    // scene opaque so that the desktop never shows through the blend.
    component Slot: Loader {
        id: slot
        property string name: ""
        // A fading scene keeps its own instrument, price and chart together.
        property var snapshot: null
        active: false
        anchors.fill: parent
        sourceComponent: name === "Aurora" ? lights : chart
        Component {
            id: lights
            Aurora {
                quote: slot.snapshot
                now: stage.sceneTime
                motion: stage.animate
                economy: stage.economy
                staleText: stage.staleText
            }
        }
        Component {
            id: chart
            Chart {
                mode: slot.name
                city: stage.city
                quote: slot.snapshot
                now: stage.sceneTime
                motion: stage.animate
                economy: stage.economy
                staleText: stage.staleText
            }
        }
    }
    Slot { id: first }
    Slot { id: second }
    Text {
        objectName: "exchangeLabel"
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.bottom: parent.bottom
        anchors.bottomMargin: Math.round(stage.height*.021)
        z: 2
        text: stage.front.snapshot ? stage.front.snapshot.exchange : ""
        textFormat: Text.PlainText
        font.family: "Adwaita Sans"
        readonly property int labelSize: Math.max(10, Math.round(Math.min(stage.width,stage.height)*.012))
        font.pixelSize: labelSize
        font.letterSpacing: labelSize*.1
        color: stage.displayed === "Zen" ? "#eadaba" : "#dae6ed"
        opacity: .31
    }
    NumberAnimation {
        id: fade
        property: "opacity"
        from: 0; to: 1
        duration: stage.economy ? 450 : 820
        easing.type: Easing.InOutSine
        onFinished: stage.finish(target)
    }
    function finish(incoming) {
        front.active = false
        front.snapshot = null
        front = incoming
        front.layer.enabled = false
        front.z = 0
        front.opacity = 1
        if (mode !== displayed || quote !== front.snapshot) Qt.callLater(syncScene)
    }
    function syncScene() {
        if (!ready || suspended || changing || !quote) return
        if (displayed === mode && displayedSymbol === quote.symbol
                && front.snapshot.exchange === quote.exchange) {
            front.snapshot = quote
            return
        }
        const slot = front === first ? second : first
        slot.name = mode
        slot.snapshot = quote
        slot.z = 1
        slot.active = true
        if (animate && front.active) {
            slot.layer.enabled = true
            fade.target = slot
            fade.start()
        } else finish(slot)
    }
    Component.onCompleted: { sceneTime = now; ready = true; syncScene() }
    onNowChanged: if (!suspended) sceneTime = now
    onSuspendedChanged: {
        if (!ready || suspended) return
        // Apply only the latest data. Never replay hidden market movements.
        resuming = true
        sceneTime = now
        syncScene()
        Qt.callLater(() => resuming = false)
    }
    onModeChanged: syncScene()
    onQuoteChanged: syncScene()
    onAnimateChanged: if (!animate && changing) fade.complete()
}
