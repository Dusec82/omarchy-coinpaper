import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Networking
import Quickshell.Wayland
import Quickshell.Hyprland
import qs.Commons
import "../core" as Core
import "../core/Market.js" as Market
import "Coverage.js" as Coverage

DisplayState {
    id: service
    property var shell: null
    readonly property string home: Quickshell.env("HOME")
    readonly property string directory: home + "/.config/omarchy/plugins/org.dusec.coinpaper/"
    readonly property string scripts: directory + "scripts/"
    readonly property string cityScript: directory + "runtime/core/scripts/cities.py"
    property double now: Date.now()
    // NetworkManager may finish connecting after the first quote request.
    // Use link state when Internet probing is disabled. Never gate normal polling.
    readonly property bool networkReady: Networking.canCheckConnectivity && Networking.connectivityCheckEnabled
        ? Networking.connectivity === NetworkConnectivity.Full
        : !!Networking.devices && Networking.devices.values.some(device => device && device.connected)

    // Refreshing Hyprland window geometry should not rebuild menu delegates.
    readonly property string topology: JSON.stringify(Quickshell.screens.map(screen => {
        const monitor = Hyprland.monitorFor(screen)
        const info = monitor && monitor.lastIpcObject || {}
        // A QScreen can arrive before Hyprland has supplied its identity.
        return {name:screen.name, pending:!screen.name || info.name !== screen.name
                    || typeof info.serial !== "string",
                model:info.model || screen.model || "",
                make:info.make || "", serial:info.serial || screen.serialNumber || ""}
    }))
    outputs: JSON.parse(topology)
    Timer {
        interval: 180
        running: service.outputs.some(output => output.pending)
        onTriggered: Hyprland.refreshMonitors()
    }
    onEdited: save()
    property var city: null
    property bool initialized: false
    property bool activeTheme: false
    property string installedVersion: ""
    property string releaseTag: ""
    FileView {
        id: releaseManifest
        path: service.directory + "manifest.json"
        blockLoading: true
    }
    // One schedule for all screens, independent of the wallpaper and price feeds.
    Timer {
        id: releaseTimer
        onTriggered: releaseCheck.running = true
    }
    Process {
        id: releaseCheck
        command: ["timeout", "15s", "python3", service.scripts + "releases.py"]
        stdout: StdioCollector { id: releaseData; waitForEnd: true }
        onExited: code => {
            const day = 86400000
            let delay = day
            if (code === 0) {
                try {
                    const result = JSON.parse(releaseData.text)
                    service.releaseTag = result.tag
                    if (Number.isFinite(result.next))
                        delay = Math.max(1000, Math.min(day, result.next - Date.now()))
                } catch (_) {}
            }
            releaseTimer.interval = delay
            releaseTimer.restart()
        }
    }
    property bool activationFailed: false
    readonly property bool activating: activation.running
    Translations { id: strings; directory: Qt.resolvedUrl("../../i18n") }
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
        path: service.directory + "runtime/core/assets.json"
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
            refresh = cfg.refresh !== false
            pauseCovered = cfg.pauseCovered !== false
        } catch (_) {}
        // Resolve a pre-0.6 selection once, without rewriting the user's settings.
        if (city && city.climate === undefined && Number.isSafeInteger(city.id)) {
            migration.place = city
            migration.command = ["python3", cityScript, "--climate", String(city.id)]
            migration.running = true
        }
        initialized = true
        releaseCheck.running = true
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
        prefs.setText(JSON.stringify(Object.assign({}, defaults, {city, refresh, quoteColor, pauseCovered, displays:overrides})) + "\n")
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
    property color gainColor: "#62d49a"
    FileView {
        path: service.home + "/.local/state/omarchy/current/theme/colors.toml"
        watchChanges: true
        onFileChanged: reload()
        onLoaded: {
            const green = text().match(/^\s*(?:green|color2)\s*=\s*["'](#[0-9a-f]{6})["']/mi)
            service.gainColor = green ? green[1] : "#62d49a"
        }
    }
    property var feeds: ({})
    Repeater {
        model: service.feedKeys
        delegate: QuoteFeed { backend: service }
        onItemAdded: (index, item) => {
            const next = Object.assign({}, service.feeds)
            next[item.modelData] = item
            service.feeds = next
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
            for (const key of service.usedKeys) {
                const channel = service.feeds[key]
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
            readonly property var channel: profile ? service.feeds[service.feedKey(profile)] : null
            Core.SceneSelection { id: selection; channel: panel.channel }
            visible: !!selection.shown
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
            Core.Stage {
                anchors.fill: parent
                quote: selection.shown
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
