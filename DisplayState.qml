import QtQuick

// A connector targets a live output. Persist by device identity when possible.
Item {
    property var outputs: []
    property var assets: ({})
    readonly property var symbols: Object.keys(assets)
    readonly property var modes: ["Aurora", "Landscape", "Zen", "Terminal", "Blueprint"]
    readonly property var profiles: ["auto", "normal", "eco"]
    property string powerProfile: "auto"
    property bool batteryPower: false
    property bool pauseCovered: true
    readonly property bool economy: powerProfile === "auto" ? batteryPower : powerProfile === "eco"
    property bool sessionLocked: false
    property bool refresh: true
    property var defaults: ({symbol:"BTC", mode:"Aurora", animate:true})
    property var overrides: ({})
    signal edited()

    function valid(field, value) {
        if (field === "symbol") return symbols.includes(value)
        if (field === "mode") return modes.includes(value)
        return field === "animate" && typeof value === "boolean"
    }
    function clean(raw) {
        const result = {}
        for (const field of ["symbol", "mode", "animate"])
            if (raw && valid(field, raw[field])) result[field] = raw[field]
        return result
    }
    function restoreDisplays(cfg) {
        defaults = Object.assign({symbol:"BTC", mode:"Aurora", animate:true}, clean(cfg))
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
    readonly property var displays: outputs.map(output => {
        const key = keyFor(output)
        return Object.assign({key, name:output.name, model:output.model}, defaults, overrides[key] || {})
    })
    readonly property var usedSymbols: symbols.filter(symbol => displays.some(d => d.symbol === symbol))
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
