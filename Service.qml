import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Services.UPower
import Quickshell.Wayland
import Quickshell.Hyprland
import qs.Commons
import "Market.js" as Market
import "Coverage.js" as Coverage

FeedState {
    id: service
    property var shell: null
    batteryPower: UPower.onBattery
    readonly property string home: Quickshell.env("HOME")
    readonly property string directory: home + "/.config/omarchy/plugins/org.dusec.coinpaper/"
    readonly property string scripts: directory + "scripts/"
    property int generation: 0
    readonly property var modes: ["Aurora", "Landscape", "Zen", "Terminal", "Blueprint"]
    property string mode: "Aurora"
    property var city: null
    property bool initialized: false
    property bool activeTheme: false
    property bool failed: false
    property bool activationFailed: false
    readonly property bool activating: activation.running
    readonly property bool polling: initialized && activeTheme && refresh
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
            const place = cfg.city
            if (place && typeof place.name === "string" && place.name.length
                    && Number.isFinite(place.lat) && Math.abs(place.lat) <= 90
                    && Number.isFinite(place.lon) && Math.abs(place.lon) <= 180) city = place
            if (symbols.indexOf(cfg.symbol) >= 0) symbol = cfg.symbol
            if (modes.indexOf(cfg.mode) >= 0) mode = cfg.mode
            animate = cfg.animate !== false
            refresh = cfg.refresh !== false
            if (profiles.indexOf(cfg.powerProfile) >= 0) powerProfile = cfg.powerProfile
            pauseCovered = cfg.pauseCovered !== false
        } catch (_) {}
        // Resolve a pre-0.6 selection once, without rewriting the user's settings.
        if (city && city.climate === undefined && Number.isSafeInteger(city.id)) {
            migration.place = city
            migration.command = ["python3", scripts + "cities.py", "--climate", String(city.id)]
            migration.running = true
        }
        initialized = true
        resetFeed()
    }
    Process {
        id: migration
        property var place
        stdout: StdioCollector { id: climateCode; waitForEnd: true }
        onExited: code => {
            if (code === 0 && service.city === place)
                service.city = Object.assign({}, place, { climate: climateCode.text.trim() })
        }
    }
    function save() {
        prefs.setText(JSON.stringify({mode, city, symbol, animate, refresh, powerProfile, pauseCovered}) + "\n")
    }
    function selectProfile(name) {
        if (profiles.indexOf(name) < 0 || name === powerProfile) return
        powerProfile = name
        save()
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
    onActiveThemeChanged: {
        if (initialized) resetFeed()
        if (activeTheme && pauseCovered) geometryRefresh.restart()
    }
    onPauseCoveredChanged: if (activeTheme && pauseCovered) geometryRefresh.restart()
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
        restoreQuote(cache.text())
        Qt.callLater(update)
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
            // Pure resizes may have no dedicated Hyprland event. Reconcile
            // geometry on the existing minute tick, even with quotes paused.
            if (service.pauseCovered) geometryRefresh.restart()
            service.update()
        }
    }
    // Coalesce bursts of window events. Read geometry through Quickshell's
    // shared IPC model rather than spawning a process on each screen.
    Connections {
        target: Hyprland
        enabled: service.activeTheme && service.pauseCovered
        function onRawEvent(event) {
            switch (event.name) {
            case "fullscreen": case "openwindow": case "closewindow":
            case "movewindowv2": case "changefloatingmode": case "workspacev2":
            case "activespecialv2": case "activewindowv2": case "monitoraddedv2":
            case "monitorremoved": case "configreloaded": case "pin":
                geometryRefresh.restart()
            }
        }
    }
    Timer {
        id: geometryRefresh
        interval: 180
        onTriggered: {
            Hyprland.refreshMonitors()
            Hyprland.refreshToplevels()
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
            readonly property bool covered: service.pauseCovered && !!monitor &&
                Coverage.covered(screen,monitor,Hyprland.toplevels.values)
            Stage {
                anchors.fill: parent
                quote: service.quote
                mode: service.mode
                city: service.city
                now: service.now
                staleText: strings.t("stale")
                motion: service.motionAllowed && !Style.reduceMotion
                suspended: service.sessionLocked || panel.covered
                economy: service.economy
            }
        }
    }
}
