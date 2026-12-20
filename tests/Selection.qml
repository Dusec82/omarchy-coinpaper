import QtQuick
import "../runtime/shell"
import "../runtime/core" as Core

// Simulate a feed unsubscribing synchronously, as QuoteFeed does on a switch.
DisplayState {
    id: screens
    assets: ({BTC:{}, ETH:{}})
    outputs: [{name:"panel"}]
    component Feed: QtObject {
        required property string key
        readonly property bool polling: screens.refresh && screens.usedKeys.includes(key)
        property bool failed: false
        property var selectedQuote: null
        onPollingChanged: selectedQuote = polling ? {name:key} : null
    }
    Feed { id: btc; key: "BTC:24H" }
    Feed { id: eth; key: "ETH:24H" }
    Feed { id: week; key: "BTC:7D" }
    readonly property var feeds: ({"BTC:24H":btc, "ETH:24H":eth, "BTC:7D":week})
    readonly property var profile: display("panel")
    Core.SceneSelection {
        id: selection
        channel: screens.profile ? screens.feeds[screens.feedKey(screens.profile)] : null
    }
    readonly property string scene: selection.shown ? selection.shown.name : ""
    property int hides: 0
    onSceneChanged: if (!scene) hides++
    function coldSwitch() {
        configure("panel", "period", "7D")
        week.selectedQuote = null
    }
    function fail() { week.failed = true }
}
