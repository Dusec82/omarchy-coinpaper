import QtQuick
import ".."
import "../Market.js" as Market
import "../Sky.js" as Sky

Stage {
    id: preview
    width: 1536
    height: 864
    property string inputRows
    onInputRowsChanged: quote = Market.read(inputRows,Date.now()/1000)
    readonly property var clock: Sky.position(now, width/height)
    readonly property real sunX: clock.x
    readonly property real sunY: clock.y
    readonly property real sunlight: clock.visible
    readonly property real slideProgress: displayed === "Landscape" && front.item ? front.item.t : -1
    readonly property color marker: displayed === "Landscape" && front.item
                                    ? front.item.beaconColors.line : "transparent"
    readonly property bool valid: !!quote
    readonly property bool stale: !!front.item && front.item.stale
}
