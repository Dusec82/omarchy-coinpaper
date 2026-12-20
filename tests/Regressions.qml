import QtQuick
import "../runtime/shell"
import "../runtime/core" as Core
import "../runtime/core/Seasons.js" as Seasons
import "../runtime/core/Market.js" as Market
import "../runtime/core/Draft.js" as Draft
import "../runtime/shell/Coverage.js" as Coverage

Core.FeedState {
    id: feed
    DisplayState {
        id: screens
        assets: feed.assets
    }
    readonly property bool motionAllowed: screens.defaults.animate && !screens.sessionLocked
    property string inputAssets
    assets: inputAssets ? Market.assets(inputAssets) : ({})
    property string cached
    onSymbolChanged: restoreQuote(cached)
    QtObject { id: panel; property bool sessionLocked: true }

    LockRelay { id: relay; bar: panel; service: null }
    function check(ok, name) {
        if (!ok) throw new Error(name)
    }
    function sample(asset, offset) {
        const start = 1710000000 + offset
        const bars = []
        for (let i=0; i<288; ++i) {
            const price = i===1 || i===31 ? 5 : i===2 || i===32 ? 1 : 3
            bars.push([start+300*i, 1, 5, 3, price, 8])
        }
        return JSON.stringify({symbol:asset, end:start+86400, bars})
    }
    function checkCoverage() {
        const screen = {x:-1600, y:0, width:1600, height:900}
        const monitor = {activeWorkspace:{id:5}, lastIpcObject:{reserved:[0,24,0,0]}}
        function windowAt(x,width,extra={}) {
            return {workspace:{id:5},lastIpcObject:Object.assign({
                mapped:true, visible:true, at:[x,24], size:[width,876]},extra)}
        }
        const left=windowAt(-1600,800), right=windowAt(-800,800)
        const full=windowAt(-1600,1600)
        check(Coverage.covered(screen,monitor,[full]), "maximized below bar")
        check(Coverage.covered(screen,monitor,[left,right]), "tiled coverage")
        check(!Coverage.covered(screen,monitor,[left,left]), "overlap is not coverage")
        check(!Coverage.covered(screen,monitor,[left,windowAt(-796,796)]), "gap")
        check(!Coverage.covered(screen,monitor,[windowAt(0,1600)]), "other monitor")
        for (const extra of [{hidden:true},{visible:false},{mapped:false},{opacity:.8},
                             {opaque:false},{at:null},{size:[0,0]}])
            check(!Coverage.covered(screen,monitor,[windowAt(-1600,1600,extra)]), "excluded window")
        full.workspace={id:-10,name:"special:scratch"}
        check(!Coverage.covered(screen,monitor,[full]), "inactive workspace")
        monitor.lastIpcObject.specialWorkspace={name:"special:scratch"}
        check(Coverage.covered(screen,monitor,[full]), "visible special workspace")
    }
    function checkSeasons() {
        const jan=Date.UTC(2024,0,20)/86400000
        const july=jan+182
        function sample(day,lat,climate) {
            return Seasons.season(day,{lat,climate})
        }
        check(Seasons.season(jan,null)===null,"no city uses classic palette")
        check(sample(jan,55,"Dfb").frost>.95,"snowy winter")
        check(sample(july,55,"Dfb").grass>.95,"green summer")
        check(sample(jan,51,"Cfb").frost<.15,"mild winter")
        check(sample(jan,-34,"Cfa").grass>sample(july,-34,"Cfa").grass,"southern summer")
        check(sample(jan,69,"Dfc").frost>sample(july,69,"Dfc").frost,"subarctic")
        for (let d=jan;d<jan+366;d++) {
            check(sample(d,25,"BWh").frost===0,"hot desert")
            check(sample(d,1,"Af").grass>.8,"evergreen tropics")
            const a=sample(d,55,"Dfb"), b=sample(d+1,55,"Dfb")
            for (const key of Object.keys(a))
                check(Math.abs(a[key]-b[key])<.06,"smooth daily transition "+key)
        }
    }
    function checkDisplays() {
        const panel = {name:"eDP-1",make:"A",model:"Internal",serial:""}
        const tv = {name:"HDMI-A-1",make:"B",model:"TV",serial:"123"}
        screens.restoreDisplays({symbol:"BTC",mode:"Landscape",animate:true})
        screens.outputs = [panel,tv]
        check(screens.usedKeys.join()==="BTC:24H","one subscription for two displays")
        screens.configure(tv.name,"period","7D")
        check(screens.usedKeys.join()==="BTC:24H,BTC:7D","independent ranges")
        screens.configure("*","period","1H")
        check(screens.usedKeys.join()==="BTC:1H","shared hourly feed")
        screens.configure("*","period","24H")
        screens.configure(tv.name,"symbol","SOL")
        screens.configure(tv.name,"mode","Aurora")
        screens.configure(panel.name,"animate",false)
        check(screens.usedKeys.join()==="BTC:24H,SOL:24H","second feed")
        const saved = JSON.parse(JSON.stringify(screens.overrides))
        screens.outputs = [panel]
        check(screens.usedKeys.join()==="BTC:24H","last subscriber disconnected")
        screens.configure("*","symbol","ETH")
        screens.outputs = [panel,{name:"DP-4",make:"",model:"TV",serial:"",pending:true}]
        check(!screens.display("DP-4") && screens.usedKeys.join()==="ETH:24H",
              "no default scene or feed while waiting for monitor identity")
        screens.outputs = [Object.assign({},tv,{name:"DP-4"}),panel]
        check(screens.display("DP-4").symbol==="SOL","restore by serial on another port")
        check(screens.display(panel.name).symbol==="ETH","only connected screens edited")
        screens.restoreDisplays({mode:"Landscape",displays:saved})
        check(screens.display("DP-4").mode==="Aurora" && !screens.display(panel.name).animate,"reload")
        screens.configure("*","mode","Zen")
        check(screens.displays.every(d=>d.mode==="Zen") && screens.usedKeys.length===2,"apply one field")
        screens.outputs = [panel,Object.assign({},panel,{name:"DP-2"})]
        screens.configure("DP-2","symbol","SOL")
        screens.configure(panel.name,"symbol","INVALID")
        check(screens.display(panel.name).symbol==="BTC","identical models without serial")
        screens.outputs = []
        check(screens.usedKeys.length===0,"sleep")
        screens.outputs = [panel]
        check(screens.usedKeys.join()==="BTC:24H","wake")
    }
    function run(): bool {
        checkDisplays()
        checkSeasons()
        checkCoverage()
        screens.restoreDisplays({powerProfile:"eco",mode:"Landscape",animate:true})
        check(screens.display("eDP-1").animate && screens.display("eDP-1").mode==="Landscape",
              "legacy settings preserve per-screen motion and mode")
        refresh = false
        check(barLabel==="₿ —", "BTC placeholder")
        accept(sample("BTC",0))
        check(barLabel==="₿ $3", "BTC whole dollars")
        cached = sample("SOL",900)
        symbol = "SOL"
        check(selectedQuote && selectedQuote.symbol==="SOL", "initial cache")
        check(barLabel==="◎ $3.00", "SOL price")
        cached = sample("ETH",0)
        symbol = "ETH"
        check(selectedQuote && selectedQuote.symbol==="ETH", "older cache from another pair")
        check(barLabel==="Ξ $3.00", "ETH price")
        cached = sample("SOL",0)
        symbol = "SOL"
        check(selectedQuote && selectedQuote.symbol==="SOL", "equal timestamp across assets")
        const keep = quote
        accept(sample("SOL",-300))
        check(quote===keep, "older response for same pair")
        cached = ""
        symbol = "BTC"
        check(!quote, "missing cache while paused")
        refresh = true
        cached = sample("SOL",900)
        symbol = "SOL"
        cached = sample("ETH",0)
        symbol = "ETH"
        check(quote && quote.symbol==="ETH", "cached fallback before online fetch")

        cached = ""
        symbol = "SOL"
        check(quote.symbol==="ETH" && barLabel==="◎ —", "no cross-pair price while loading")
        cached = sample("ETH",0)
        symbol = "ETH"

        relay.service = screens
        check(!motionAllowed, "already locked")
        panel.sessionLocked = false
        check(motionAllowed, "unlock")
        panel.sessionLocked = true
        check(!motionAllowed && screens.defaults.animate, "lock keeps preference")
        screens.defaults = Object.assign({},screens.defaults,{animate:false})
        panel.sessionLocked = false
        check(!motionAllowed, "manual pause survives unlock")

        const a = quote, b = Market.read(sample("ETH",300), Date.now()/1000, "ETH")
        const c = Market.read(sample("ETH",900), Date.now()/1000, "ETH")
        check(a.candles.length===96 && b.candles.length===97 && c.candles.length===96, "fixtures")
        for (const pair of [[a,b],[b,c]]) {
            const old = pair[0].candles, next = pair[1].candles
            const offset = (next[0][0]-old[0][0])/900
            for (const t of [0,.5,1]) {
                const f = Draft.candleFrame(old,next,t,100,1700)
                const i = f.bars.findIndex(bar => bar[0]===next[47][0])
                const from = (47.5+offset)*1700/old.length, to = 47.5*1700/next.length
                check(Math.abs(f.positions[i]-(100+from*(1-t)+to*t))<.0001, "candle drift")
                check(Math.abs(f.dx-1700*((1-t)/old.length+t/next.length))<.0001, "candle width")
                if (t===0) check(f.opacity[old.length-1]===1, "outgoing candle")
                if (t===1) check(f.bars.length===next.length, "settled candles")
            }
        }
        const v = {quote:b, t:1}
        for (const high of [true,false]) {
            const i = high ? 2 : 3
            const mark = Draft.blueprintMarker(v,b.points,high)
            check(mark===b.points[i], "first tied extreme")
            const stamp = b.end-b.span+mark[0]*b.span
            check(stamp===(high ? b.highAt : b.lowAt), "marker time")
        }
        v.pairs = Market.tween(a,b)
        v.t = .5
        const mark = Draft.blueprintMarker(v,v.pairs,true)
        check(Math.abs(mark[2]-b.points[b.hi][0])<.000001, "marker during interpolation")
        return true
    }
}
