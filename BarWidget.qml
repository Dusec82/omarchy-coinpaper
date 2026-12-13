pragma ComponentBehavior: Bound
import QtQuick
import qs.Ui
import qs.Commons
import qs.Commons as Commons
import "Market.js" as Market

BarWidget {
    id: root
    moduleName: "org.dusec.coinpaper"
    implicitWidth: button.implicitWidth
    implicitHeight: button.implicitHeight
    readonly property var live: bar && bar.shell ? bar.shell.serviceFor(moduleName) : null
    readonly property bool applied: !!live && live.activeTheme
    readonly property color ink: Commons.Color.popups.text
    readonly property color highlight: Commons.Color.accent
    property bool opened: false
    function close() { opened = false }
    function toggle() { opened = !opened }
    function open() { opened = true }
    Translations { id: strings; directory: Qt.resolvedUrl("i18n") }

    WidgetButton {
        id: button
        anchors.fill: parent
        bar: root.bar
        text: "󰸉"
        dimmed: !root.applied
        tooltipText: "Coinpaper Live" + (root.live ? " · " + root.live.mode : "")
                     + (root.applied ? "\n" + strings.t("next") : "")
        onPressed: mouseButton => {
            if (mouseButton === Qt.RightButton && root.applied) {
                const s = root.live
                s.select(s.modes[(s.modes.indexOf(s.mode)+1) % s.modes.length])
            } else root.toggle()
        }
    }
    component Caption: Text {
        color: root.ink
        font.family: Style.font.family
        font.pixelSize: Style.font.body
        textFormat: Text.PlainText
        elide: Text.ElideRight
    }
    component Option: Rectangle {
        id: option
        required property string title
        required property bool checked
        signal clicked()
        width: menu.width
        height: Style.space(32)
        radius: Style.space(6)
        color: tap.containsMouse ? Qt.alpha(root.ink, .08) : "transparent"
        Caption {
            anchors { left: parent.left; leftMargin: Style.space(9); verticalCenter: parent.verticalCenter }
            width: parent.width - Style.space(60)
            text: option.title
        }
        Rectangle {
            anchors { right: parent.right; rightMargin: Style.space(10); verticalCenter: parent.verticalCenter }
            height: Style.space(16)
            width: Style.space(30)
            radius: height / 2
            color: option.checked ? root.highlight : Qt.alpha(root.ink,.26)
            Rectangle {
                height: parent.height - Style.space(4)
                width: height
                radius: height / 2
                anchors.verticalCenter: parent.verticalCenter
                x: option.checked ? parent.width - width - Style.space(2) : Style.space(2)
                color: Commons.Color.popups.background
            }
        }
        MouseArea {
            id: tap
            anchors.fill: parent
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            onClicked: option.clicked()
        }
    }
    PopupCard {
        id: card
        anchorItem: button
        bar: root.bar
        owner: root
        open: root.opened
        contentWidth: card.fittedContentWidth(Style.space(306))
        contentHeight: card.fittedContentHeight(menu.implicitHeight)
        Flickable {
            anchors.fill: parent
            contentHeight: menu.implicitHeight
            clip: true
            boundsBehavior: Flickable.StopAtBounds
            Column {
                id: menu
                width: parent.width
                spacing: Style.space(4)
                Caption {
                    text: "Coinpaper Live"
                    font.bold: true
                    font.pixelSize: Style.space(17)
                    leftPadding: Style.space(8)
                }
                Caption {
                    width: parent.width
                    leftPadding: Style.space(8)
                    bottomPadding: Style.space(6)
                    color: root.highlight
                    visible: root.applied || !!root.live && root.live.activationFailed
                    text: {
                        const s = root.live
                        if (!s) return ""
                        if (!root.applied) return strings.t("error")
                        if (!s.refresh) return strings.t("paused")
                        if (s.failed) return strings.t("offline")
                        if (!s.quote) return strings.t("loading")
                        if (s.now - s.quote.end*1000 >= 900000) return strings.t("stale")
                        return "BTC/USD   $" + Market.money(s.quote.price) + "   "
                            + (s.quote.change >= 0 ? "+" : "") + s.quote.change.toFixed(2) + "%"
                    }
                }
                Repeater {
                    model: root.live ? root.live.modes : []
                    Rectangle {
                        id: row
                        required property string modelData
                        readonly property bool chosen: !!root.live && root.live.mode === modelData
                        width: menu.width
                        height: Style.space(52)
                        radius: Style.space(7)
                        color: chosen ? Qt.alpha(root.highlight,.15)
                                : hit.containsMouse ? Qt.alpha(root.ink,.08) : "transparent"
                        Image {
                            anchors { left: parent.left; leftMargin: Style.space(8); verticalCenter: parent.verticalCenter }
                            width: Style.space(68)
                            height: Style.space(38)
                            source: Qt.resolvedUrl("previews/" + row.modelData + ".png")
                            fillMode: Image.PreserveAspectCrop
                            mipmap: true
                        }
                        Caption {
                            anchors.verticalCenter: parent.verticalCenter
                            x: Style.space(90)
                            text: row.modelData
                            font.bold: row.chosen
                        }
                        Caption {
                            anchors { right: parent.right; rightMargin: Style.space(14); verticalCenter: parent.verticalCenter }
                            text: "✓"
                            visible: row.chosen
                            color: root.highlight
                        }
                        MouseArea {
                            id: hit
                            anchors.fill: parent
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            onClicked: {
                                root.live.select(row.modelData)
                                if (root.applied) root.close()
                            }
                        }
                    }
                }
                Rectangle { width: menu.width; height: 1; color: Qt.alpha(root.ink,.12) }
                Option {
                    title: strings.t("motion")
                    checked: !!root.live && root.live.animate
                    onClicked: if (root.live) { root.live.animate = !checked; root.live.save() }
                }
                Option {
                    title: strings.t("refresh")
                    checked: !!root.live && root.live.refresh
                    onClicked: if (root.live) { root.live.refresh = !checked; root.live.save() }
                }
                Rectangle {
                    visible: !root.applied && !!root.live
                    width: menu.width
                    height: Style.space(38)
                    radius: Style.space(6)
                    color: Qt.alpha(root.highlight, apply.containsMouse ? .27 : .16)
                    Caption {
                        anchors.centerIn: parent
                        text: root.live && root.live.activating ? "…" : strings.t("activate")
                        color: root.highlight
                    }
                    MouseArea {
                        id: apply
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: { root.close(); root.live.activate() }
                    }
                }
            }
        }
    }
}
