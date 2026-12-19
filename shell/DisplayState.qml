import QtQuick

// A connector targets a live output. Persist by device identity when possible.
Item {
    id: stateRoot
    property var outputs: []
    // Wait for IPC metadata before subscribing to a new output's default feed.
    // Backends without complete metadata still get a connector-based profile.
    property var fallbackPorts: []
    onOutputsChanged: {
        const pending = outputs.filter(o => o.pending).map(o => o.name)
        fallbackPorts = fallbackPorts.filter(name => pending.includes(name))
        fallbackTimer.running = pending.some(name => !fallbackPorts.includes(name))
    }
    Timer {
        id: fallbackTimer
        interval: 1500
        onTriggered: stateRoot.fallbackPorts = stateRoot.outputs.filter(o => o.pending).map(o => o.name)
    }
    property var assets: ({})
    readonly property var symbols: Object.keys(assets)
    readonly property var modes: ["Aurora", "Landscape", "Zen", "Terminal", "Blueprint"]
    readonly property var periods: ["1H", "24H", "7D", "30D"]
    readonly property var colorModes: ["off", "symbol", "full"]
    property string quoteColor: "full"
    property bool pauseCovered: true
    property bool sessionLocked: false
    property bool refresh: true
    property var defaults: ({symbol:"BTC", period:"24H", mode:"Aurora", animate:true})
    property var overrides: ({})
    signal edited()

    function valid(field, value) {
        if (field === "symbol") return symbols.includes(value)
        if (field === "period") return periods.includes(value)
        if (field === "mode") return modes.includes(value)
        return field === "animate" && typeof value === "boolean"
    }
    function clean(raw) {
        const result = {}
        for (const field of ["symbol", "period", "mode", "animate"])
            if (raw && valid(field, raw[field])) result[field] = raw[field]
        return result
    }
    function restoreDisplays(cfg) {
        quoteColor = colorModes.includes(cfg.quoteColor) ? cfg.quoteColor : "full"
        defaults = Object.assign({symbol:"BTC", period:"24H", mode:"Aurora", animate:true}, clean(cfg))
        const saved = {}
        for (const key of Object.keys(cfg.displays || {}))
            if (key.startsWith("device:") || key.startsWith("port:"))
                saved[key] = clean(cfg.displays[key])
        overrides = saved
    }
    function keyFor(output) {
        const serial = (output.serial || "").trim()
        if (serial && !/^(0+|unknown|none|n\/a)$/i.test(serial))
            return "device:" + JSON.stringify([output.make,output.model,serial])
        return "port:" + JSON.stringify([output.make,output.model,output.name])
    }
    readonly property var displays: outputs.filter(o => !o.pending || fallbackPorts.includes(o.name)).map(output => {
        const key = keyFor(output)
        return Object.assign({key, name:output.name, model:output.model}, defaults, overrides[key] || {})
    })
    function feedKey(d) { return d.symbol + ":" + d.period }
    readonly property var feedKeys: {
        const keys = []
        for (const symbol of symbols)
            for (const period of periods) keys.push(symbol + ":" + period)
        return keys
    }
    readonly property var usedKeys: feedKeys.filter(key => displays.some(d => feedKey(d) === key))
    function display(name) {
        return displays.find(d => d.name === name)
    }
    function configure(name, field, value) {
        if (!valid(field,value)) return
        const targets = displays.filter(d => name === "*" || d.name === name)
        if (!targets.length) return
        const next = Object.assign({}, overrides)
        for (const target of targets) {
            const item = Object.assign({}, next[target.key] || {})
            item[field] = value
            next[target.key] = item
        }
        overrides = next
        edited()
    }
}
