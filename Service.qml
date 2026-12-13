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
    readonly property string scripts: home + "/.config/omarchy/plugins/org.dusec.coinpaper/scripts/"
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
    property var quote: null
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
    Component.onCompleted: {
        try {
            const cfg = JSON.parse(prefs.text())
            if (modes.indexOf(cfg.mode) >= 0) mode = cfg.mode
            animate = cfg.animate !== false
            refresh = cfg.refresh !== false
        } catch (_) {}
        initialized = true
    }
    function save() {
        prefs.setText(JSON.stringify({mode, animate, refresh}) + "\n")
    }
    function select(name) {
        if (modes.indexOf(name) < 0 || name === mode) return
        mode = name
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
    onActiveThemeChanged: {
        now = Date.now()
        failed = false
        if (!activeTheme) quote = null
    }
    FileView {
        id: cache
        path: service.activeTheme ? service.home + "/.local/state/coinpaper-live/btc.json" : ""
        printErrors: false
        onLoaded: if (service.activeTheme) service.accept(text())
    }
    function accept(raw) {
        const next = Market.read(raw, Date.now()/1000)
        if (!next || !activeTheme) return false
        now = Date.now()
        if (!quote || next.end > quote.end) quote = next
        return true
    }
    function update() {
        if (polling && !feed.running) feed.running = true
    }
    onPollingChanged: {
        if (polling) update()
        else feed.running = false
    }
    Process {
        id: feed
        command: ["timeout", "20s", "python3", service.scripts + "quotes.py"]
        stdout: StdioCollector { id: response; waitForEnd: true }
        onExited: code => {
            if (service.polling) service.failed = code !== 0 || !service.accept(response.text)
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
