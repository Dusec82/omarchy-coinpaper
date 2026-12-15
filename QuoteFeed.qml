import QtQuick
import Quickshell.Io

// One stable worker per asset and period. Multiple screens can subscribe to it.
FeedState {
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
    property int generation: 0

    FileView {
        id: cache
        blockLoading: true
        printErrors: false
    }
    onNeededChanged: {
        failed = false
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
        failed = false
        if (!polling) {
            if (feed.busy) feed.running = false
        } else Qt.callLater(update)
    }
    function update() {
        if (!polling || feed.busy) return
        feed.requestId = generation
        feed.command = ["timeout", "20s", "python3", backend.scripts + "quotes.py", symbol, period]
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
            channel.failed = code !== 0 || !channel.accept(response.text)
            channel.backend.now = Date.now()
        }
    }
}
