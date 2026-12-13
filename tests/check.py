import json
import random
import sys
import time
from pathlib import Path
from PySide6.QtCore import QUrl, Qt, qInstallMessageHandler
from PySide6.QtGui import QGuiApplication
from PySide6.QtQuick import QQuickView
from PySide6.QtTest import QTest

sys.path.insert(0,str(Path(__file__).resolve().parents[1]))
from scripts.quotes import snapshot

def fixture(trend):
    rng = random.Random(147)
    end = int(time.time()) // 300 * 300 - 300
    price = 48000
    rows = []
    for i in range(288):
        close = price + trend + rng.gauss(0, 76)
        rows.append([end-(287-i)*300, min(price,close)-rng.random()*60,
                     max(price,close)+rng.random()*60,price,close,rng.random()**3*40+2])
        price = close
    return json.dumps(snapshot(rows[::-1], end+300))

app = QGuiApplication([])
w = QQuickView()
w.setSource(QUrl.fromLocalFile(str(Path(__file__).with_name('Preview.qml').resolve())))
root = w.rootObject()
assert root, w.errors()
errors=[]
def record(level, context, message):
    print(message)
    errors.append(message)
qInstallMessageHandler(record)
out = Path(sys.argv[1])
out.mkdir(parents=True,exist_ok=True)
def grab(name):
    QTest.qWait(170)
    image = w.grabWindow()
    assert image.save(str(out/(name+'.png')))
    image.scaledToWidth(600,Qt.SmoothTransformation).save(str(out/(name+'-small.png')))
    image.scaled(272,153,Qt.IgnoreAspectRatio,Qt.SmoothTransformation).save(str(out/(name+'-tile.png')))
    assert root.property('loaded') == 1
    print(name,root.property('displayed'))
    return image

root.setProperty("inputRows",'{"bars":"bad"}')
assert not root.property("valid")
root.setProperty("motion",False)
root.setProperty("inputRows",fixture(8))
assert root.property("valid")
w.show()
QTest.qWait(350)
modes=["Aurora","Landscape","Zen","Terminal","Blueprint"]
for direction,trend in [("",8),("-down",-10)]:
    root.setProperty("inputRows",fixture(trend))
    for mode in modes:
        root.setProperty("mode",mode)
        assert root.property('displayed') == mode
        grab(mode+direction)

root.setProperty("motion",True)
root.setProperty("inputRows",fixture(4))
QTest.qWait(260)
root.setProperty("mode","Zen")
QTest.qWait(220)
assert root.property('changing') and root.property('loaded') == 2
root.setProperty("mode","Landscape")
root.setProperty("mode","Aurora")
QTest.qWait(1910)
assert root.property("displayed") == "Aurora"
grab("back")
root.setProperty("mode","Terminal")
QTest.qWait(170)
root.setProperty("motion",False)
QTest.qWait(110)
assert root.property('displayed') == 'Terminal'
root.setProperty('now',(time.time()+901)*1000)
w.setResizeMode(QQuickView.SizeRootObjectToView)
for size in [(700,1150),(2000,760)]:
    w.resize(*size)
    for mode in modes:
        root.setProperty('mode',mode)
        grab(mode+str(size[0]))
        assert root.property('stale')
assert not errors, errors[:2]
w.close()
print('OK')
