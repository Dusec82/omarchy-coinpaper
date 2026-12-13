pragma ComponentBehavior: Bound
import QtQuick

Item {
    id: stage
    property var quote: null
    property string mode: "Aurora"
    property bool motion: true
    property double now: Date.now()
    property string staleText: "STALE DATA"
    property bool ready: false
    property var front: first
    readonly property string displayed: front.name
    readonly property bool changing: fade.running
    readonly property int loaded: Number(first.active) + Number(second.active)

    // Only the incoming scene needs an offscreen texture. Keep the outgoing
    // scene opaque so that the desktop never shows through the blend.
    component Slot: Loader {
        id: slot
        property string name: ""
        active: false
        anchors.fill: parent
        sourceComponent: name === "Aurora" ? lights : chart
        Component {
            id: lights
            Aurora {
                quote: stage.quote
                now: stage.now
                motion: stage.motion
                staleText: stage.staleText
            }
        }
        Component {
            id: chart
            Chart {
                mode: slot.name
                quote: stage.quote
                now: stage.now
                motion: stage.motion
                staleText: stage.staleText
            }
        }
    }
    Slot { id: first }
    Slot { id: second }
    NumberAnimation {
        id: fade
        property: "opacity"
        from: 0; to: 1
        duration: 820
        easing.type: Easing.InOutSine
        onFinished: stage.finish(target)
    }
    function finish(incoming) {
        front.active = false
        front = incoming
        front.layer.enabled = false
        front.z = 0
        front.opacity = 1
        if (mode !== displayed) Qt.callLater(switchToMode)
    }
    function switchToMode() {
        if (!ready || changing || displayed === mode) return
        const slot = front === first ? second : first
        slot.name = mode
        slot.z = 1
        slot.active = true
        if (motion && front.active) {
            slot.layer.enabled = true
            fade.target = slot
            fade.start()
        } else finish(slot)
    }
    Component.onCompleted: { ready = true; switchToMode() }
    onModeChanged: switchToMode()
    onMotionChanged: if (!motion && changing) fade.complete()
}
