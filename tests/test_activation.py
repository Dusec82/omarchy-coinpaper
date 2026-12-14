from pathlib import Path
from tempfile import TemporaryDirectory
import unittest
from unittest.mock import patch

from scripts import activate


class ThemeTest(unittest.TestCase):
    def setUp(self):
        tmp = TemporaryDirectory()
        self.addCleanup(tmp.cleanup)
        home = Path(tmp.name)
        self.enterContext(patch.object(Path, 'home', return_value=home))
        self.run_theme = self.enterContext(patch.object(activate.subprocess, 'run'))
        self.theme = home / '.config/omarchy/themes/coinpaper-live'

    def test_initial_activation_and_user_changes(self):
        activate.activate()
        self.run_theme.assert_called_once_with(['omarchy', 'theme', 'set', 'coinpaper-live'], check=True)
        self.assertTrue((self.theme / 'backgrounds/00-coinpaper.png').is_file())
        colors = self.theme / 'colors.toml'
        self.assertTrue(colors.is_file())
        colors.write_text('custom palette')
        activate.activate()
        self.assertEqual(colors.read_text(), 'custom palette')

    def test_interrupted_copy_is_retryable(self):
        def partial(source, target):
            target.mkdir()
            (target / 'colors.toml').touch()
            raise OSError('incomplete copy')

        with patch.object(activate.shutil, 'copytree', side_effect=partial):
            with self.assertRaises(OSError):
                activate.activate()
        self.assertFalse(self.theme.exists())
        self.run_theme.assert_not_called()
        activate.activate()
        self.assertTrue((self.theme / 'colors.toml').is_file())

    def test_incomplete_user_theme_is_preserved(self):
        self.theme.mkdir(parents=True)
        with self.assertRaises(SystemExit):
            activate.activate()
        self.assertEqual(list(self.theme.iterdir()), [])
        self.run_theme.assert_not_called()
