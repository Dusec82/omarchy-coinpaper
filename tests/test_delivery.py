"""Offline checks for an ordinary clone before runtime migration."""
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

    def test_plugin_identity_and_version(self):
        manifest = json.loads((ROOT/'manifest.json').read_text())
        self.assertEqual(manifest['id'], 'org.dusec.coinpaper')
        version = manifest['version']
        self.assertRegex(version, '^' + delivery.VERSION + '$')
        self.assertIn('**'+version+'**', (ROOT/'README.md').read_text())
        self.assertIn('"Coinpaper-Live/'+version+'"', (ROOT/'scripts/quotes.py').read_text())
