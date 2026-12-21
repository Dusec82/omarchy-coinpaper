"""Offline checks for an ordinary clone with the bundled runtime."""
import json
import re
from pathlib import Path
import unittest

from tools import delivery

ROOT = Path(__file__).resolve().parents[1]


class DeliveryTests(unittest.TestCase):
    def test_pinned_runtime(self):
        names = delivery.check()
        for filename in ('LICENSE', 'data/NOTICE.md', 'data/SunCalc-LICENSE.txt',
                         'data/cities.db', 'Stage.qml', 'aurora.frag.qsb', 'curtains.frag.qsb'):
            self.assertIn(filename, names)

    def test_hot_update_entry_points(self):
        # Quickshell can reuse compiled QML from earlier releases even after destroying its instances.
        entries = json.loads((ROOT / "manifest.json").read_text())["entryPoints"]
        for kind, old in (("service", "Service.qml"), ("barWidget", "BarWidget.qml")):
            with self.subTest(kind=kind):
                path = (ROOT / entries[kind]).resolve()
                self.assertTrue(path.is_file())
                self.assertNotEqual(path, ROOT / old)
                self.assertNotEqual(path, ROOT / "shell" / old)
                self.assertNotEqual(path, ROOT / "runtime/shell" / old)
                self.assertEqual(path.parent.parent, delivery.CORE.parent)
                self.assertTrue(path.is_relative_to(ROOT))

    def test_menu_resources(self):
        entries = json.loads((ROOT / "manifest.json").read_text())["entryPoints"]
        for kind in ("barWidget", "service"):
            entry = ROOT / entries[kind]
            qml = entry.read_text()
            directory = re.search(r'directory:\s*Qt\.resolvedUrl\("([^"]+)"\)', qml)
            self.assertIsNotNone(directory, kind)
            for lang in ("en", "ru"):
                catalog = entry.parent / directory[1] / (lang + ".json")
                strings = json.loads(catalog.read_text())
                keys = set(re.findall(r'strings\.t\("([^"]+)"', qml))
                if kind == "barWidget":
                    keys.update(("motion", "quoteColor", "off", "symbol", "full", "covered", "refresh"))
                for key in keys:
                    self.assertTrue(strings[key].strip(), (lang, key))
            if kind == "barWidget":
                preview = re.search(r'Qt\.resolvedUrl\("([^"]+)"\s*\+\s*row.modelData\s*\+\s*".png"\)', qml)
                self.assertIsNotNone(preview)
                for scene in ("Aurora", "Landscape", "Zen", "Terminal", "Blueprint"):
                    image = entry.parent / preview[1] / (scene + ".png")
                    self.assertTrue(image.read_bytes().startswith(b"\x89PNG\r\n\x1a\n"), scene)

    def test_plugin_identity_and_version(self):
        manifest = json.loads((ROOT/'manifest.json').read_text())
        self.assertEqual(manifest['id'], 'org.dusec.coinpaper')
        version = manifest['version']
        self.assertRegex(version, '^' + delivery.VERSION + '$')
        self.assertIn('**'+version+'**', (ROOT/'README.md').read_text())
        tag, _ = delivery.pinned()
        self.assertIn('"Coinpaper-Core/'+tag[1:]+'"', (ROOT/'runtime/core/scripts/quotes.py').read_text())
