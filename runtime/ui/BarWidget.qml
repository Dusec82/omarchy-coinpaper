pragma ComponentBehavior: Bound
import QtQuick
import Quickshell
import qs.Ui
import qs.Commons
import qs.Commons as Commons
import "../core/Market.js" as Market

BarWidget {
    id: root
    moduleName: "org.dusec.coinpaper"
    implicitWidth: button.implicitWidth
    implicitHeight: button.implicitHeight
    readonly property var live: bar && bar.shell ? bar.shell.serviceFor(moduleName) : null
    LockRelay { bar: root.bar; service: root.live }
    readonly property bool applied: !!live && live.activeTheme
    readonly property string updateTag: live ? live.releaseTag : ""
    readonly property string updateLabel: updateTag ? strings.t("available").arg(updateTag) : ""
    readonly property var displays: live ? live.displays : []
    readonly property var localDisplay: live && card.popupScreen ? live.display(card.popupScreen.name) : null
    readonly property var localFeed: localDisplay ? live.feeds[live.feedKey(localDisplay)] : null
    property string selection: ""
    readonly property bool allDisplays: displays.length > 1 && selection === "*"
    readonly property var targetDisplay: live && selection && !allDisplays ? live.display(selection) || localDisplay : localDisplay
    readonly property string destination: allDisplays ? "*" : targetDisplay ? targetDisplay.name : ""
    function displayTitle(output) {
        if (/^(eDP|LVDS|DSI)-/.test(output.name)) return strings.t("internal")
        return output.model || output.name
    }
    function common(field) {
        if (!targetDisplay) return undefined
        const value = targetDisplay[field]
        return allDisplays && !displays.every(d => d[field] === value) ? undefined : value
    }
    readonly property string asset: common("symbol") || ""
    readonly property string scene: common("mode") || ""
    readonly property var motionSetting: common("animate")
    readonly property string period: common("period") || ""
    readonly property var targetFeed: live && asset && period ? live.feeds[live.feedKey(targetDisplay)] : null
    readonly property var localQuote: localFeed ? localFeed.selectedQuote : null
    readonly property string tintMode: live ? live.quoteColor : "off"
    readonly property color trendColor: {
        if (!applied || !localQuote || feedStatus || !localQuote.change || tintMode === "off")
            return button.foreground
        return localQuote.change > 0 ? live.gainColor : Commons.Color.urgent
    }
    function status(channel) {
        if (!applied || !channel) return ""
        if (!live.refresh) return strings.t(channel.selectedQuote ? "paused" : "empty")
        if (channel.failed) return strings.t("offline")
        if (!channel.selectedQuote) return strings.t("loading") + " " + channel.symbol + "/USD…"
        const age = live.now - channel.selectedQuote.end*1000
        return age < -60000 || age >= 900000 ? strings.t("stale") : ""
    }
    readonly property string feedStatus: status(localFeed)
    readonly property string targetStatus: status(targetFeed)
    onOpenedChanged: if (opened) selection = ""
    onDisplaysChanged: if (selection && (displays.length < 2 || (selection !== "*" &&
            !displays.some(d => d.name === selection)))) selection = ""
    readonly property color ink: Commons.Color.popups.text
    readonly property color highlight: Commons.Color.accent
    property bool opened: false
    function close() { opened = false }
    function toggle() { opened = !opened }
    function open() { opened = true }
    Translations { id: strings; directory: Qt.resolvedUrl("../../i18n") }

    WidgetButton {
        id: button
        anchors.fill: parent
        bar: root.bar
        text: root.localFeed ? root.localFeed.barLabel : "…"
        textRotation: vertical ? (bar.position === "left" ? -90 : 90) : 0
        labelVisible: false
        fixedWidth: vertical ? -1 : Math.ceil(quoteRow.implicitWidth + scaledHorizontalMargin*2)
        fixedHeight: vertical ? Math.ceil(quoteRow.implicitWidth + scaledVerticalPadding*2) : -1
        FontMetrics { id: metrics; font: glyph.font }
        Row {
            id: quoteRow
            anchors.centerIn: parent
            anchors.verticalCenterOffset: button.vertical ? 0
                : (metrics.descent - metrics.ascent + metrics.tightBoundingRect("0").height) / 2
            rotation: button.textRotation
            scale: button.pressScale
            Text {
                id: glyph
                text: button.text.split(" ")[0]
                font.family: button.fontFamily
                font.pixelSize: button.fontSize
                renderType: Text.NativeRendering
                color: root.trendColor
                Behavior on color { ColorAnimation { duration: Style.duration(350) } }
            }
            Text {
                text: button.text.slice(glyph.text.length)
                font: glyph.font
                renderType: Text.NativeRendering
                color: root.tintMode === "full" ? root.trendColor : button.foreground
                Behavior on color { ColorAnimation { duration: Style.duration(350) } }
            }
        }
        dimmed: !root.applied || root.feedStatus.length > 0
        tooltipText: "Coinpaper Live" + (root.localDisplay ? " · " + root.localDisplay.symbol + " · " + root.localDisplay.mode + " · " + root.localDisplay.period : "")
                     + (root.updateLabel ? "\n" + root.updateLabel : "")
                     + (root.feedStatus ? "\n" + root.feedStatus : "")
                     + (root.applied ? "\n" + strings.t("next") : "")
        onPressed: mouseButton => {
            if (mouseButton === Qt.RightButton && root.applied) {
                const s = root.live
                const d = root.localDisplay
                if (d) s.configure(d.name,"mode",s.modes[(s.modes.indexOf(d.mode)+1) % s.modes.length])
            } else root.toggle()
        }
    }
    Rectangle {
        visible: root.updateTag.length > 0
        anchors { right: parent.right; top: parent.top; margins: Style.space(1) }
        width: Style.space(5)
        height: width
        radius: width / 2
        color: root.highlight
    }
    component Caption: Text {
        color: root.ink
        font.family: Style.font.family
        font.pixelSize: Style.font.body
        textFormat: Text.PlainText
        elide: Text.ElideRight
    }
    component ReleaseButton: Rectangle {
        id: action
        required property string title
        signal clicked()
        width: (menu.width - Style.space(4)) / 2
        height: Style.space(32)
        radius: Style.space(6)
        color: Qt.alpha(root.highlight, pointer.containsMouse ? .27 : .14)
        Caption {
            anchors.centerIn: parent
            text: action.title
            color: root.highlight
        }
        MouseArea {
            id: pointer
            anchors.fill: parent
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            onClicked: action.clicked()
        }
    }
    component Choices: Row {
        id: choices
        required property var values
        required property string selected
        property bool translated: false
        signal picked(string value)
        width: menu.width
        spacing: Style.space(4)
        Repeater {
            model: choices.values
            Rectangle {
                id: choice
                required property string modelData
                readonly property bool chosen: choices.selected === modelData
                width: (choices.width - choices.spacing * (choices.values.length-1)) / choices.values.length
                height: Style.space(30)
                radius: Style.space(6)
                color: chosen ? Qt.alpha(root.highlight,.19) : Qt.alpha(root.ink, hit.containsMouse ? .12 : .05)
                border.color: chosen ? Qt.alpha(root.highlight,.5) : "transparent"
                Caption {
                    anchors.centerIn: parent
                    width: parent.width - Style.space(4)
                    horizontalAlignment: Text.AlignHCenter
                    text: choices.translated ? strings.t(choice.modelData) : choice.modelData
                    color: choice.chosen ? root.highlight : root.ink
                }
                MouseArea {
                    id: hit
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: choices.picked(choice.modelData)
                }
            }
        }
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
                Item {
                    width: menu.width
                    height: heading.implicitHeight
                    Caption {
                        id: heading
                        text: "Coinpaper Live"
                        font.bold: true
                        font.pixelSize: Style.space(17)
                        leftPadding: Style.space(8)
                    }
                    Caption {
                        anchors { right: parent.right; rightMargin: Style.space(8); baseline: heading.baseline }
                        text: root.live ? "v" + root.live.installedVersion : ""
                        color: Qt.alpha(root.ink, .65)
                    }
                }
                Caption {
                    visible: root.updateTag.length > 0
                    text: root.updateLabel
                    leftPadding: Style.space(8)
                    color: root.highlight
                }
                Row {
                    visible: root.updateTag.length > 0
                    spacing: Style.space(4)
                    ReleaseButton {
                        title: strings.t("notes")
                        onClicked: {
                            Qt.openUrlExternally("https://github.com/Dusec82/omarchy-coinpaper/releases/tag/" + root.updateTag)
                            root.close()
                        }
                    }
                    ReleaseButton {
                        title: strings.t("update")
                        onClicked: {
                            if (!root.live || !root.updateTag) return
                            Quickshell.execDetached([
                                "omarchy", "launch", "tui", "--title=Coinpaper Live",
                                "python3", "-I", "-B", root.live.scripts + "update.py",
                                strings.t("confirmUpdate"), strings.t("update"),
                                strings.t("cancelUpdate"), strings.t("updateFailed")
                            ])
                            root.close()
                        }
                    }
                }
                Flow {
                    width: menu.width
                    visible: root.displays.length > 1
                    spacing: Style.space(4)
                    Repeater {
                        model: root.displays.length > 1 ? root.displays.map(d => d.name).concat(["*"]) : []
                        Rectangle {
                            id: screenTab
                            required property string modelData
                            readonly property bool chosen: root.destination === modelData
                            width: Math.min(menu.width, title.implicitWidth + Style.space(20))
                            height: Style.space(30)
                            radius: Style.space(6)
                            color: chosen ? Qt.alpha(root.highlight,.19)
                                          : Qt.alpha(root.ink, tapScreen.containsMouse ? .12 : .05)
                            border.color: chosen ? Qt.alpha(root.highlight,.5) : "transparent"
                            Caption {
                                id: title
                                anchors.centerIn: parent
                                width: parent.width - Style.space(14)
                                horizontalAlignment: Text.AlignHCenter
                                text: screenTab.modelData === "*" ? strings.t("all") : screenTab.modelData
                                color: screenTab.chosen ? root.highlight : root.ink
                            }
                            MouseArea {
                                id: tapScreen
                                anchors.fill: parent
                                hoverEnabled: true
                                cursorShape: Qt.PointingHandCursor
                                onClicked: root.selection = screenTab.modelData
                            }
                        }
                    }
                }
                Caption {
                    width: menu.width
                    leftPadding: Style.space(8)
                    visible: root.displays.length > 1
                    color: Qt.alpha(root.ink,.75)
                    text: root.allDisplays ? strings.t("allHint") : root.targetDisplay
                        ? root.displayTitle(root.targetDisplay) + " · " + root.scene : ""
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
                            readonly property bool chosen: root.asset === modelData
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
                                onClicked: root.live.configure(root.destination,"symbol",tab.modelData)
                            }
                        }
                    }
                }
                Choices {
                    values: root.live ? root.live.periods : []
                    selected: root.period
                    onPicked: value => root.live.configure(root.destination, "period", value)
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
                        const q = root.targetFeed && root.targetFeed.selectedQuote
                        if (root.allDisplays && !root.asset) return strings.t("mixedAssets")
                        if (root.allDisplays && !root.period) return strings.t("mixedPeriods").arg(root.asset)
                        if (!q) return root.targetStatus
                        return q.symbol + "/USD   $" + Market.money(q.price,q) + "   "
                            + (q.change >= 0 ? "+" : "") + q.change.toFixed(2) + "%"
                    }
                }
                Caption {
                    width: menu.width
                    leftPadding: Style.space(8)
                    color: Qt.alpha(root.ink,.78)
                    visible: text.length > 0
                    text: root.targetFeed && root.applied && root.targetFeed.selectedQuote ? root.targetStatus : ""
                }
                Repeater {
                    model: root.live ? root.live.modes : []
                    Rectangle {
                        id: row
                        required property string modelData
                        readonly property bool chosen: root.scene === modelData
                        width: menu.width
                        height: Style.space(52)
                        radius: Style.space(7)
                        color: chosen ? Qt.alpha(root.highlight,.15)
                                : hit.containsMouse ? Qt.alpha(root.ink,.08) : "transparent"
                        Image {
                            anchors { left: parent.left; leftMargin: Style.space(8); verticalCenter: parent.verticalCenter }
                            width: Style.space(68)
                            height: Style.space(38)
                            source: Qt.resolvedUrl("../../previews/" + row.modelData + ".png")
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
                                root.live.configure(root.destination,"mode",row.modelData)
                                if (root.applied) root.close()
                            }
                        }
                    }
                }
                Option {
                    title: strings.t("motion") + (root.motionSetting === undefined ? " · " + strings.t("mixed") : "")
                    checked: root.motionSetting === true
                    onClicked: if (root.live) root.live.configure(root.destination,"animate",!checked)
                }
                Caption {
                    width: menu.width
                    leftPadding: Style.space(8)
                    visible: root.displays.length > 1
                    color: Qt.alpha(root.ink,.7)
                    text: strings.t("global")
                }
                Rectangle { width: menu.width; height: 1; color: Qt.alpha(root.ink,.12) }
                Rectangle {
                    visible: root.scene === "Landscape"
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
                    text: strings.t("quoteColor")
                    leftPadding: Style.space(8)
                    topPadding: Style.space(4)
                }
                Choices {
                    translated: true
                    values: root.live ? root.live.colorModes : []
                    selected: root.tintMode
                    onPicked: value => {
                        root.live.quoteColor = value
                        root.live.save()
                    }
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
