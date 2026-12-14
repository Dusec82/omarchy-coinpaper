pragma ComponentBehavior: Bound
import QtQuick
import Quickshell.Io
import qs.Ui
import qs.Commons
import qs.Commons as Commons

KeyboardPanel {
    id: picker
    required property var live
    required property var translations
    readonly property color ink: Commons.Color.popups.text
    readonly property color accent: Commons.Color.accent
    contentWidth: fittedContentWidth(Style.space(380))
    contentHeight: fittedContentHeight(Style.space(410))
    focusTarget: input

    function choose(place) {
        if (live) {
            live.city = place
            live.save()
        }
        close()
    }
    function showPicker() {
        input.clear()
        open = true
    }

    component Label: Text {
        color: picker.ink
        font.family: Style.font.family
        font.pixelSize: Style.font.body
        textFormat: Text.PlainText
        elide: Text.ElideRight
    }
    Item {
        Timer {
            id: debounce
            interval: 180
            onTriggered: {
                if (!picker.open || !picker.live || !input.query) return
                if (lookup.running) { restart(); return }
                lookup.query = input.query
                lookup.command = ["python3", picker.live.scripts + "cities.py", lookup.query]
                lookup.running = true
            }
        }
        Process {
            id: lookup
            property string query
            stdout: StdioCollector { id: output; waitForEnd: true }
            onExited: code => {
                if (!picker.open || query !== input.query) return
                try {
                    if (code !== 0) throw new Error("lookup")
                    results.model = JSON.parse(output.text)
                    results.currentIndex = results.count ? 0 : -1
                    status.text = results.count ? "" : picker.translations.t("noCity")
                } catch (e) {
                    status.text = picker.translations.t("cityError")
                }
            }
        }
        anchors.fill: parent
        Label {
            width: parent.width - Style.space(36)
            text: "Landscape · " + picker.translations.t("city")
            font.bold: true
        }
        Label {
            anchors.right: parent.right
            text: "✕"
            MouseArea {
                anchors.fill: parent
                anchors.margins: -Style.space(7)
                cursorShape: Qt.PointingHandCursor
                onClicked: picker.close()
            }
        }
        Rectangle {
            id: field
            y: Style.space(32)
            width: parent.width
            height: Style.space(40)
            radius: Style.space(7)
            color: Qt.alpha(picker.ink,.06)
            border.color: Qt.alpha(picker.accent,.7)
            TextInput {
                id: input
                anchors { fill: parent; margins: Style.space(9) }
                verticalAlignment: TextInput.AlignVCenter
                clip: true
                color: picker.ink
                font.family: Style.font.family
                font.pixelSize: Style.font.body
                maximumLength: 100
                readonly property string query: text.trim()
                onQueryChanged: {
                    results.model = []
                    status.text = query ? "…" : ""
                    debounce.restart()
                }
                Keys.onEscapePressed: picker.close()
                Keys.onDownPressed: results.incrementCurrentIndex()
                Keys.onUpPressed: results.decrementCurrentIndex()
                onAccepted: if (results.currentItem) picker.choose(results.currentItem.modelData)
                Label {
                    anchors.verticalCenter: parent.verticalCenter
                    width: parent.width
                    visible: !input.text && !input.preeditText
                    opacity: .6
                    text: picker.translations.t("cityHint")
                }
            }
        }
        Label {
            id: status
            anchors.centerIn: results
            width: parent.width
            horizontalAlignment: Text.AlignHCenter
            opacity: .7
        }
        Label {
            anchors.centerIn: results
            width: parent.width
            horizontalAlignment: Text.AlignHCenter
            visible: !input.query
            opacity: .75
            text: picker.live && picker.live.city
                ? picker.live.city.name + " · " + picker.live.city.timezone
                : picker.translations.t("localCycle")
        }
        ListView {
            id: results
            anchors { top: field.bottom; bottom: reset.top; topMargin: Style.space(8) }
            width: parent.width
            clip: true
            delegate: Rectangle {
                id: row
                required property var modelData
                width: results.width
                height: Style.space(48)
                radius: Style.space(6)
                color: ListView.isCurrentItem ? Qt.alpha(picker.accent,.18)
                    : hit.containsMouse ? Qt.alpha(picker.ink,.08) : "transparent"
                Column {
                    anchors.verticalCenter: parent.verticalCenter
                    x: Style.space(9)
                    width: parent.width - 2*x
                    Label {
                        width: parent.width
                        text: row.modelData.name + " · " + row.modelData.country
                        font.bold: true
                    }
                    Label {
                        width: parent.width
                        text: [row.modelData.region, row.modelData.timezone].filter(Boolean).join(" · ")
                        opacity: .72
                    }
                }
                MouseArea {
                    id: hit
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: picker.choose(row.modelData)
                }
            }
        }
        Label {
            id: reset
            anchors.bottom: parent.bottom
            width: parent.width
            height: Style.space(36)
            verticalAlignment: Text.AlignVCenter
            horizontalAlignment: Text.AlignHCenter
            color: picker.accent
            visible: !!picker.live && !!picker.live.city
            text: picker.translations.t("resetCity")
            MouseArea {
                anchors.fill: parent
                cursorShape: Qt.PointingHandCursor
                onClicked: picker.choose(null)
            }
        }
    }
}
