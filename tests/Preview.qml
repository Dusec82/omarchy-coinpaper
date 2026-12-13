import QtQuick
import ".."
import "../Market.js" as Market

Stage {
    id: preview
    width: 1536
    height: 864
    property string inputRows
    onInputRowsChanged: quote = Market.read(inputRows,Date.now()/1000)
    readonly property bool valid: !!quote
    readonly property bool stale: !!front.item && front.item.stale
}
