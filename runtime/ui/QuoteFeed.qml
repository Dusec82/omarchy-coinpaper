import QtQuick
import Quickshell.Io
import "../core" as Core

// One stable worker per asset and period. Multiple screens can subscribe to it.
Core.FeedState {
    id: channel
    required property var backend
    required property string modelData
    symbol: modelData.split(":")[0]
    period: modelData.split(":")[1]
    assets: backend.assets
    refresh: backend.refresh
    readonly property bool needed: backend.initialized && backend.activeTheme
                                   && backend.usedKeys.includes(modelData)
    readonly property bool polling: needed && refresh
    property bool failed: false
    property bool clockSkew: false
    property int generation: 0
    property bool retryAllowed: false
    property bool reconnectPending: false

    Connections {
        target: channel.backend
        function onNetworkReadyChanged() {
            if (!channel.polling || !channel.backend.networkReady) return
            channel.retryAllowed = true
            // A request started offline may still be exiting. Never overlap it.
            if (feed.busy) channel.reconnectPending = true
            else channel.update()
        }
    }
    Timer {
        id: retry
        interval: 5000
        onTriggered: channel.update()
    }

    FileView {
        id: cache
        blockLoading: true
        printErrors: false
    }
    onNeededChanged: {
        failed = false
        clockSkew = false
        if (!needed) {
            cache.path = ""
            quote = null
            return
        }
        cache.path = backend.home + "/.local/state/coinpaper-live/" + symbol.toLowerCase()
                     + (period === "24H" ? "" : "-" + period.toLowerCase()) + ".json"
        restoreQuote(cache.text())
    }
    onPollingChanged: {
        generation++
        retry.stop()
        retryAllowed = polling
        reconnectPending = false
        failed = false
        clockSkew = false
        if (!polling) {
            if (feed.busy) feed.running = false
        } else Qt.callLater(update)
    }
    function update() {
        if (!polling || feed.busy) return
        retry.stop()
        reconnectPending = false
        feed.requestId = generation
        feed.command = ["timeout", "20s", "python3", "-B", backend.scripts + "quotes.py", symbol, period]
        feed.busy = true
        feed.running = true
    }
    Process {
        id: feed
        property int requestId: -1
        property bool busy: false
        stdout: StdioCollector { id: response; waitForEnd: true }
        onExited: code => {
            busy = false
            if (requestId !== channel.generation) {
                Qt.callLater(channel.update)
                return
            }
            if (!channel.polling) return
            channel.clockSkew = code === 3
            channel.failed = code !== 0 || !channel.accept(response.text)
            channel.backend.now = Date.now()
            if (channel.failed && channel.reconnectPending) {
                Qt.callLater(channel.update)
            } else {
                // One extra attempt while routes and DNS settle after startup or reconnect.
                if (channel.failed && channel.retryAllowed) retry.restart()
                channel.retryAllowed = false
            }
            channel.reconnectPending = false
        }
    }
}
