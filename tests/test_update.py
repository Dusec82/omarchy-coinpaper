import json
from pathlib import Path
import unittest
from unittest.mock import patch

from scripts import update


class UpdateTests(unittest.TestCase):
    def setUp(self):
        self.stdin = self.enterContext(patch("sys.stdin"))
        self.stdout = self.enterContext(patch("sys.stdout"))
        self.command = self.enterContext(patch("subprocess.run"))
        self.stdin.isatty.return_value = self.stdout.isatty.return_value = True

    def prompt(self, locale="en"):
        catalog = Path(__file__).resolve().parents[1] / "i18n" / (locale + ".json")
        labels = json.loads(catalog.read_text())
        return update.main(labels["updateFailed"])

    def test_only_stock_interactive_update_for_coinpaper(self):
        for locale in ("en", "ru"):
            with self.subTest(locale=locale):
                self.command.reset_mock()
                self.command.return_value.returncode = 0
                self.assertEqual(self.prompt(locale), 0)
                self.command.assert_called_once_with(
                    ["omarchy", "plugin", "update", "org.dusec.coinpaper"]
                )
                self.stdin.readline.assert_not_called()

    def test_noninteractive(self):
        self.stdin.isatty.return_value = False
        self.assertNotEqual(self.prompt(), 0)
        self.command.assert_not_called()

    def test_error_stays_visible(self):
        self.command.return_value.returncode = 3
        self.assertEqual(self.prompt(), 3)
        self.stdin.readline.assert_called_once()
