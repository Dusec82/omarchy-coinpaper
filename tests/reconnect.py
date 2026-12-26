"""Exercise QuoteFeed with simulated network signals and process exits."""
import shutil
import tempfile
from pathlib import Path

from PySide6.QtCore import QUrl
from PySide6.QtGui import QGuiApplication
from PySide6.QtQml import QQmlComponent, QQmlEngine
from PySide6.QtTest import QTest

app = QGuiApplication([])
engine = QQmlEngine()
root = Path(__file__).resolve().parents[1] / "runtime"
with tempfile.TemporaryDirectory() as tmp:
    folder = Path(tmp)
    adapter = folder / "shell"
    adapter.mkdir()
    shutil.copy(root / "ui/QuoteFeed.qml", adapter)
    (folder / "core").mkdir()
    for name in ("Market.js", "FeedState.qml"):
        shutil.copy(root / "core" / name, folder / "core")
    engine.addImportPath(tmp)
    io = folder / "Quickshell/Io"
    io.mkdir(parents=True)
    types = {
        "FileView": 'property string path; property bool blockLoading; property bool printErrors; function text() { return "" }',
        "StdioCollector": 'property bool waitForEnd; property string text: ""',
        "Process": """property var command
            property QtObject stdout
            property bool running
            signal exited(int code)
            onRunningChanged: if (running) channel.backend.requests++
            Component.onCompleted: channel.backend.worker = this""",
    }
    (io / "qmldir").write_text("module Quickshell.Io\n" + "".join(
        f"{name} 1.0 {name}.qml\n" for name in types))
    for name, body in types.items():
        (io / (name + ".qml")).write_text("import QtQuick\nQtObject { " + body + " }")
    component = QQmlComponent(engine)
    component.setData(b"""import QtQuick
QuoteFeed {
    modelData: "BTC:24H"
    backend: QtObject {
        property bool networkReady: false
        property int requests: 0
        property var worker
        property var assets: ({BTC:{decimals:0}})
        property bool refresh: true
        property bool initialized: true
        property bool activeTheme: true
        property var usedKeys: ["BTC:24H"]
        property string home
        property string scripts
        property double now
    }
    function skew() { backend.worker.running = false; backend.worker.exited(3) }
    function fail() { backend.worker.running = false; backend.worker.exited(1) }
}""", QUrl.fromLocalFile(str(adapter / "Harness.qml")))
    feed = component.create()
    assert feed, component.errors()
    backend = feed.property("backend")

    def expect(count, delay=20):
        QTest.qWait(delay)
        assert backend.property("requests") == count, (count, backend.property("requests"))

    expect(1)
    feed.skew()
    assert feed.property("failed") and feed.property("clockSkew")
    backend.setProperty("networkReady", True)
    expect(2)
    backend.setProperty("networkReady", False)
    backend.setProperty("networkReady", True)
    expect(2)  # No parallel requests.
    feed.fail()
    expect(3)
    assert feed.property("failed") and not feed.property("clockSkew")
    feed.fail()
    expect(4, 5600)
    feed.fail()
    expect(4, 5600)  # No endless fast retries.
    for key in ("refresh", "activeTheme"):
        backend.setProperty(key, False)
        backend.setProperty("networkReady", False)
        backend.setProperty("networkReady", True)
        expect(4)
        if key == "refresh":
            backend.setProperty("activeTheme", False)
            backend.setProperty("refresh", True)
    print("Reconnect checks passed")
