"""Offline checks for an ordinary clone with the bundled runtime."""
import json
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
        # Quickshell can reuse compiled QML from 0.9.1 and 0.9.2 even after destroying its instances.
        entries = json.loads((ROOT / "manifest.json").read_text())["entryPoints"]
        for kind, old in (("service", "Service.qml"), ("barWidget", "BarWidget.qml")):
            with self.subTest(kind=kind):
                path = (ROOT / entries[kind]).resolve()
                self.assertTrue(path.is_file())
                self.assertNotEqual(path, ROOT / old)
                self.assertNotEqual(path, ROOT / "shell" / old)
                self.assertEqual(path.parent.parent, delivery.CORE.parent)
                self.assertTrue(path.is_relative_to(ROOT))

    def test_plugin_identity_and_version(self):
        manifest = json.loads((ROOT/'manifest.json').read_text())
        self.assertEqual(manifest['id'], 'org.dusec.coinpaper')
        version = manifest['version']
        self.assertRegex(version, '^' + delivery.VERSION + '$')
        self.assertIn('**'+version+'**', (ROOT/'README.md').read_text())
        tag, _ = delivery.pinned()
        self.assertIn('"Coinpaper-Core/'+tag[1:]+'"', (ROOT/'runtime/core/scripts/quotes.py').read_text())
