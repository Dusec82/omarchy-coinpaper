import io
import json
from pathlib import Path
from tempfile import TemporaryDirectory
import unittest
from unittest.mock import patch
from urllib.error import HTTPError

from scripts import releases


class ReleaseTests(unittest.TestCase):
    def setUp(self):
        directory = TemporaryDirectory()
        self.addCleanup(directory.cleanup)
        self.directory = Path(directory.name)
        mock = patch.object(releases, "urlopen")
        self.request = mock.start()
        self.addCleanup(mock.stop)
        self.reply("v0.10.0")

    def reply(self, tag, **extra):
        data = json.dumps(dict(tag_name=tag, **extra)).encode()
        self.request.return_value = io.BytesIO(data)

    def check(self, now=100000, installed="0.9.0"):
        return releases.check(self.directory, installed, now)

    def test_numeric_comparison_and_restart_after_upgrade(self):
        self.assertEqual(self.check(), {"tag": "v0.10.0", "next": 186400000})
        for version in ("0.10.0", "1.0.0"):
            self.assertEqual(self.check(186399, version)["tag"], "")
        self.request.assert_called_once()
        self.reply("1.2.0")
        self.assertEqual(self.check(186400)["tag"], "1.2.0")
        self.assertEqual(self.request.call_count, 2)

    def test_invalid_or_unpublished(self):
        for i, (tag, flags) in enumerate([
                ("v1.0.0-rc.1", {}), ("v1.0.0", {"draft": True}),
                ("1.0.0", {"prerelease": True}), ("v1.0.0/../../", {}), (None, {})]):
            self.reply(tag, **flags)
            self.assertEqual(self.check(100000 + i * releases.DAY)["tag"], "")

    def test_offline_keeps_previous_tag_and_rate_limit(self):
        self.check()
        self.request.side_effect = TimeoutError()
        self.assertEqual(self.check(186400)["tag"], "v0.10.0")
        self.assertEqual(self.check(186401)["tag"], "v0.10.0")
        self.assertEqual(self.request.call_count, 2)

    def test_no_release(self):
        self.request.side_effect = HTTPError(releases.API, 404, "Not Found", {}, None)
        self.assertEqual(self.check()["tag"], "")
        self.assertEqual(self.check()["tag"], "")
        self.request.assert_called_once()

    def test_corrupt_cache_and_clock_rollback(self):
        (self.directory / "releases.json").write_text("{")
        self.assertEqual(self.check()["tag"], "v0.10.0")
        self.reply("v1.0.0")
        self.assertEqual(self.check(99000)["tag"], "v1.0.0")
