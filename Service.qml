import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import Quickshell.Hyprland
import qs.Commons
import "Market.js" as Market
import "Coverage.js" as Coverage

DisplayState {
    id: service
    property var shell: null
    readonly property string home: Quickshell.env("HOME")
    readonly property string directory: home + "/.config/omarchy/plugins/org.dusec.coinpaper/"
    readonly property string scripts: directory + "scripts/"
    property double now: Date.now()
    // Refreshing Hyprland window geometry should not rebuild menu delegates.
    readonly property string topology: JSON.stringify(Quickshell.screens.map(screen => {
        const monitor = Hyprland.monitorFor(screen)
        const info = monitor && monitor.lastIpcObject || {}
        return {name:screen.name, model:info.model || screen.model || "",
                make:info.make || "", serial:info.serial || screen.serialNumber || ""}
    }))
    outputs: JSON.parse(topology)
    onEdited: save()
    property var city: null
    property bool initialized: false
    property bool activeTheme: false
    property bool checkUpdates: true
    readonly property bool checksEnabled: initialized && activeTheme && checkUpdates
    property string installedVersion: ""
    property string releaseTag: ""
    property double nextCheck: 0
    FileView {
        id: releaseManifest
        path: service.directory + "manifest.json"
        blockLoading: true
    }
    function checkRelease() {
        const time = Date.now()
        if (!checksEnabled || releaseCheck.running ||
                (time < nextCheck && nextCheck - time <= 86400000)) return
        nextCheck = time + 86400000
        releaseCheck.running = true
    }
    onChecksEnabledChanged: {
        if (checksEnabled) checkRelease()
        else if (releaseCheck.running) {
            releaseCheck.running = false
            nextCheck = 0
        }
    }
    Process {
        id: releaseCheck
        command: ["timeout", "15s", "python3", service.scripts + "releases.py"]
        stdout: StdioCollector { id: releaseData; waitForEnd: true }
        onExited: code => {
            if (code !== 0) return
            try {
                const result = JSON.parse(releaseData.text)
                service.releaseTag = result.tag
                service.nextCheck = result.next
            } catch (_) {}
        }
    }
    property bool activationFailed: false
    readonly property bool activating: activation.running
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
        installedVersion = JSON.parse(releaseManifest.text()).version
        assets = Market.assets(catalog.text())
        try {
            const cfg = JSON.parse(prefs.text())
            const place = cfg.city
            if (place && typeof place.name === "string" && place.name.length
                    && Number.isFinite(place.lat) && Math.abs(place.lat) <= 90
                    && Number.isFinite(place.lon) && Math.abs(place.lon) <= 180) city = place
            restoreDisplays(cfg)
            checkUpdates = cfg.checkUpdates !== false
            refresh = cfg.refresh !== false
            pauseCovered = cfg.pauseCovered !== false
        } catch (_) {}
        // Resolve a pre-0.6 selection once, without rewriting the user's settings.
        if (city && city.climate === undefined && Number.isSafeInteger(city.id)) {
            migration.place = city
            migration.command = ["python3", scripts + "cities.py", "--climate", String(city.id)]
            migration.running = true
        }
        initialized = true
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
        prefs.setText(JSON.stringify(Object.assign({}, defaults, {city, refresh, checkUpdates, pauseCovered, displays:overrides})) + "\n")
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
    onActiveThemeChanged: {
        now = Date.now()
        if (activeTheme && pauseCovered) geometryRefresh.restart()
    }
    onPauseCoveredChanged: if (activeTheme && pauseCovered) geometryRefresh.restart()
    property var feeds: ({})
    Repeater {
        model: service.symbols
        delegate: QuoteFeed { backend: service }
        onItemAdded: (index, item) => {
            const next = Object.assign({}, service.feeds)
            next[item.symbol] = item
            service.feeds = next
        }
    }
    Timer {
        interval: 60000
        running: service.activeTheme
        repeat: true
        onTriggered: {
            service.now = Date.now()
            service.checkRelease()
            // Pure resizes may have no dedicated Hyprland event. Reconcile
            // geometry on the existing minute tick, even with quotes paused.
            if (service.pauseCovered) geometryRefresh.restart()
            for (const symbol of service.usedSymbols) {
                const channel = service.feeds[symbol]
                if (channel) channel.update()
            }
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
        model: service.initialized && service.activeTheme ? Quickshell.screens : []
        PanelWindow {
            id: panel
            required property var modelData
            screen: modelData
            readonly property var profile: service.display(modelData.name)
            readonly property var channel: profile ? service.feeds[profile.symbol] : null
            readonly property var current: channel ? channel.selectedQuote : null
            // Preserve the last correctly labelled scene during a cold fetch.
            property var previous: null
            onCurrentChanged: if (current) previous = current
            readonly property var shown: current || (channel && channel.polling && !channel.failed ? previous : null)
            visible: !!shown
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
                quote: panel.shown
                mode: panel.profile ? panel.profile.mode : "Aurora"
                city: service.city
                now: service.now
                staleText: strings.t("stale")
                motion: !!panel.profile && panel.profile.animate && !service.sessionLocked && !Style.reduceMotion
                suspended: service.sessionLocked || panel.covered
            }
        }
    }
}
