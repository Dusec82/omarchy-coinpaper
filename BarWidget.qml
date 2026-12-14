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
    LockRelay { bar: root.bar; service: root.live }
    readonly property bool applied: !!live && live.activeTheme
    readonly property string feedStatus: {
        const s = live
        if (!s || !s.activeTheme) return ""
        if (!s.refresh) return strings.t(s.selectedQuote ? "paused" : "empty")
        if (s.failed) return strings.t("offline")
        if (!s.selectedQuote) return strings.t("loading") + " " + s.symbol + "/USD…"
        return s.now - s.selectedQuote.end*1000 >= 900000 ? strings.t("stale") : ""
    }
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
        text: root.live ? root.live.barLabel : "…"
        textRotation: vertical ? (bar.position === "left" ? -90 : 90) : 0
        fixedHeight: vertical ? Math.ceil(labelWidth + scaledVerticalPadding*2) : -1
        dimmed: !root.applied || root.feedStatus.length > 0
        tooltipText: "Coinpaper Live" + (root.live ? " · " + root.live.symbol + " · " + root.live.mode : "")
                     + (root.feedStatus ? "\n" + root.feedStatus : "")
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
    CityPicker {
        id: cities
        anchorItem: button
        bar: root.bar
        live: root.live
        translations: strings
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
                Row {
                    id: assets
                    width: menu.width
                    spacing: Style.space(4)
                    Repeater {
                        id: tabs
                        model: root.live ? root.live.symbols : []
                        Rectangle {
                            id: tab
                            required property string modelData
                            readonly property bool chosen: !!root.live && root.live.symbol === modelData
                            width: (assets.width - assets.spacing*(tabs.count-1)) / Math.max(1,tabs.count)
                            height: Style.space(34)
                            radius: Style.space(6)
                            color: chosen ? Qt.alpha(root.highlight,.19)
                                          : Qt.alpha(root.ink, selectTab.containsMouse ? .12 : .05)
                            border.color: chosen ? Qt.alpha(root.highlight,.56) : "transparent"
                            Row {
                                anchors.centerIn: parent
                                spacing: Style.space(6)
                                Caption {
                                    text: root.live ? root.live.assets[tab.modelData].glyph || "" : ""
                                    font.family: "Adwaita Sans"
                                    font.weight: Font.Bold
                                    font.pixelSize: Style.space(16)
                                    color: tab.chosen ? root.highlight : Qt.alpha(root.ink,.75)
                                    anchors.verticalCenter: parent.verticalCenter
                                }
                                Caption {
                                    text: tab.modelData
                                    font.bold: tab.chosen
                                    color: tab.chosen ? root.highlight : root.ink
                                    anchors.verticalCenter: parent.verticalCenter
                                }
                            }
                            MouseArea {
                                id: selectTab
                                anchors.fill: parent
                                hoverEnabled: true
                                cursorShape: Qt.PointingHandCursor
                                onClicked: root.live.selectSymbol(tab.modelData)
                            }
                        }
                    }
                }
                Caption {
                    width: parent.width
                    leftPadding: Style.space(8)
                    topPadding: Style.space(3)
                    bottomPadding: Style.space(4)
                    color: root.highlight
                    visible: root.applied || !!root.live && root.live.activationFailed
                    text: {
                        const s = root.live
                        if (!s) return ""
                        if (!root.applied) return strings.t("error")
                        const q = s.selectedQuote
                        if (!q) return root.feedStatus
                        return q.symbol + "/USD   $" + Market.money(q.price,q) + "   "
                            + (q.change >= 0 ? "+" : "") + q.change.toFixed(2) + "%"
                    }
                }
                Caption {
                    width: menu.width
                    leftPadding: Style.space(8)
                    color: Qt.alpha(root.ink,.78)
                    visible: text.length > 0
                    text: root.live && root.applied && root.live.selectedQuote ? root.feedStatus : ""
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
                Rectangle {
                    visible: !!root.live && root.live.mode === "Landscape"
                    width: menu.width
                    height: Style.space(36)
                    radius: Style.space(6)
                    color: Qt.alpha(root.highlight, cityHit.containsMouse ? .24 : .11)
                    Caption {
                        anchors.verticalCenter: parent.verticalCenter
                        x: Style.space(9)
                        width: parent.width - Style.space(36)
                        color: root.highlight
                        text: root.live && root.live.city
                            ? strings.t("city") + " · " + root.live.city.name + ", " + root.live.city.country
                            : strings.t("selectCity")
                    }
                    Caption {
                        anchors { right: parent.right; rightMargin: Style.space(10); verticalCenter: parent.verticalCenter }
                        text: "›"
                    }
                    MouseArea {
                        id: cityHit
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: {
                            root.close()
                            Qt.callLater(cities.showPicker)
                        }
                    }
                }
                Caption {
                    width: menu.width
                    leftPadding: Style.space(8)
                    topPadding: Style.space(4)
                    text: strings.t("power") + (root.live && root.live.powerProfile === "auto"
                        ? " · " + strings.t(root.live.economy ? "eco" : "normal") : "")
                    color: Qt.alpha(root.ink,.78)
                }
                Row {
                    width: menu.width
                    spacing: Style.space(4)
                    Repeater {
                        id: profiles
                        model: root.live ? root.live.profiles : []
                        Rectangle {
                            id: profile
                            required property string modelData
                            readonly property bool chosen: !!root.live && root.live.powerProfile === modelData
                            width: (menu.width-2*Style.space(4))/3
                            height: Style.space(30)
                            radius: Style.space(6)
                            color: chosen ? Qt.alpha(root.highlight,.19)
                                          : Qt.alpha(root.ink, selectPower.containsMouse ? .12 : .05)
                            border.color: chosen ? Qt.alpha(root.highlight,.56) : "transparent"
                            Caption {
                                anchors.centerIn: parent
                                text: strings.t(profile.modelData)
                                font.bold: profile.chosen
                                color: profile.chosen ? root.highlight : root.ink
                            }
                            MouseArea {
                                id: selectPower
                                anchors.fill: parent
                                hoverEnabled: true
                                cursorShape: Qt.PointingHandCursor
                                onClicked: if (root.live) root.live.selectProfile(profile.modelData)
                            }
                        }
                    }
                }
                Option {
                    title: strings.t("motion")
                    checked: !!root.live && root.live.animate
                    onClicked: if (root.live) { root.live.animate = !checked; root.live.save() }
                }
                Option {
                    title: strings.t("covered")
                    checked: !!root.live && root.live.pauseCovered
                    onClicked: if (root.live) { root.live.pauseCovered = !checked; root.live.save() }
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
