import json
from pathlib import Path
import subprocess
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
        return update.main(labels["confirmUpdate"], labels["update"],
                           labels["cancelUpdate"], labels["updateFailed"])

    def test_cancel_or_interrupt_never_updates(self):
        for code in (1, 130):
            with self.subTest(code=code):
                self.command.reset_mock()
                self.command.return_value.returncode = code
                self.prompt()
                self.command.assert_called_once()
                command = self.command.call_args.args[0]
                self.assertEqual(command[:2], ["gum", "confirm"])
                self.assertIn("--default=false", command)

    def test_only_coinpaper_after_confirmation(self):
        self.command.return_value.returncode = 0
        self.assertEqual(self.prompt("ru"), 0)
        self.assertEqual(self.command.call_count, 2)
        self.assertEqual(self.command.call_args_list[0].args[0][:2], ["gum", "confirm"])
        self.command.assert_called_with(["omarchy", "plugin", "update", "org.dusec.coinpaper", "--yes"])

    def test_noninteractive(self):
        self.stdin.isatty.return_value = False
        self.assertNotEqual(self.prompt(), 0)
        self.command.assert_not_called()

    def test_error_stays_visible(self):
        self.command.side_effect = [subprocess.CompletedProcess([], code) for code in (0, 3)]
        self.assertEqual(self.prompt(), 3)
        self.stdin.readline.assert_called_once()
