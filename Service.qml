import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import Quickshell.Hyprland
import qs.Commons
import "Market.js" as Market

Item {
    id: service
    property var shell: null
    readonly property string home: Quickshell.env("HOME")
    readonly property string directory: home + "/.config/omarchy/plugins/org.dusec.coinpaper/"
    readonly property string scripts: directory + "scripts/"
    property var assets: ({})
    readonly property var symbols: Object.keys(assets)
    property string symbol: "BTC"
    property int generation: 0
    readonly property var modes: ["Aurora", "Landscape", "Zen", "Terminal", "Blueprint"]
    property string mode: "Aurora"
    property bool animate: true
    property bool refresh: true
    property bool initialized: false
    property bool activeTheme: false
    property bool failed: false
    property bool activationFailed: false
    readonly property bool activating: activation.running
    readonly property bool polling: initialized && activeTheme && refresh
    // While fetching a new pair, keep the old scene intact with its original label.
    property var quote: null
    readonly property var selectedQuote: quote && quote.symbol === symbol ? quote : null
    property double now: Date.now()

    Translations { id: strings; directory: Qt.resolvedUrl("i18n") }
    FileView {
        id: prefs
        path: service.home + "/.config/omarchy/coinpaper-live.json"
        atomicWrites: true
        blockLoading: true
        printErrors: false
        onSaveFailed: console.warn("Coinpaper Live: settings could not be saved")
    }
    FileView {
        id: catalog
        path: service.directory + "assets.json"
        blockLoading: true
    }
    Component.onCompleted: {
        assets = Market.assets(catalog.text())
        try {
            const cfg = JSON.parse(prefs.text())
            if (symbols.indexOf(cfg.symbol) >= 0) symbol = cfg.symbol
            if (modes.indexOf(cfg.mode) >= 0) mode = cfg.mode
            animate = cfg.animate !== false
            refresh = cfg.refresh !== false
        } catch (_) {}
        initialized = true
        resetFeed()
    }
    function save() {
        prefs.setText(JSON.stringify({mode, symbol, animate, refresh}) + "\n")
    }
    function select(name) {
        if (modes.indexOf(name) < 0 || name === mode) return
        mode = name
        save()
    }
    function selectSymbol(name) {
        if (symbols.indexOf(name) < 0 || name === symbol) return
        symbol = name
        save()
    }
    function activate() {
        if (activating || activeTheme) return
        activationFailed = false
        activation.running = true
    }
    Process {
        id: activation
        command: ["python3", service.scripts + "activate.py"]
        onExited: code => service.activationFailed = code !== 0
    }

    FileView {
        id: theme
        path: service.home + "/.local/state/omarchy/current/theme.name"
        watchChanges: true
        onFileChanged: reload()
        onLoadFailed: service.activeTheme = false
        onLoaded: service.activeTheme = text().trim() === "coinpaper-live"
    }
    FileView {
        id: cache
        blockLoading: true
        printErrors: false
    }
    onActiveThemeChanged: if (initialized) resetFeed()
    onSymbolChanged: if (initialized) resetFeed()
    onRefreshChanged: if (initialized) resetFeed()

    function resetFeed() {
        generation++
        now = Date.now()
        failed = false
        if (feed.busy) feed.running = false
        if (!activeTheme) {
            cache.path = ""
            quote = null
            return
        }
        cache.path = home + "/.local/state/coinpaper-live/" + symbol.toLowerCase() + ".json"
        accept(cache.text())
        if (!refresh && !selectedQuote) quote = null
        Qt.callLater(update)
    }
    function accept(raw) {
        if (!activeTheme || symbols.indexOf(symbol) < 0) return false
        const next = Market.read(raw, Date.now()/1000, symbol, assets[symbol].decimals)
        if (!next) return false
        now = Date.now()
        if (!selectedQuote || next.end > selectedQuote.end) quote = next
        return true
    }
    function update() {
        if (!polling || feed.busy || symbols.indexOf(symbol) < 0) return
        feed.requestId = generation
        feed.command = ["timeout", "20s", "python3", scripts + "quotes.py", symbol]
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
            // A cancelled request can finish after several rapid selections.
            if (requestId !== service.generation) {
                Qt.callLater(service.update)
                return
            }
            if (!service.polling) return
            service.failed = code !== 0 || !service.accept(response.text)
            if (service.failed && !service.selectedQuote) service.quote = null
        }
    }
    Timer {
        interval: 60000
        running: service.activeTheme
        repeat: true
        onTriggered: {
            service.now = Date.now()
            service.update()
        }
    }
    Variants {
        model: service.activeTheme && service.quote ? Quickshell.screens : []
        PanelWindow {
            id: panel
            required property var modelData
            screen: modelData
            color: "transparent"
            anchors { top: true; bottom: true; left: true; right: true }
            exclusionMode: ExclusionMode.Ignore
            WlrLayershell.namespace: "coinpaper-live"
            WlrLayershell.layer: WlrLayer.Bottom
            WlrLayershell.keyboardFocus: WlrKeyboardFocus.None
            mask: Region {}
            readonly property var monitor: Hyprland.monitorFor(screen)
            readonly property var workspace: monitor ? monitor.activeWorkspace : null
            Stage {
                anchors.fill: parent
                quote: service.quote
                mode: service.mode
                now: service.now
                staleText: strings.t("stale")
                motion: service.animate && !Style.reduceMotion
                        && !(service.shell && service.shell.sessionLocked)
                        && !(panel.workspace && panel.workspace.hasFullscreen)
            }
        }
    }
}
