import io
import json
from pathlib import Path
from tempfile import TemporaryDirectory
import unittest
from unittest.mock import patch

from scripts import quotes


class FeedTest(unittest.TestCase):
    def setUp(self):
        self.start = 1_800_000_000
        self.now = self.start + 287*300 + 57
        self.rows = [[self.start+300*i, 1, 5, 2, 4, 8] for i in range(288)]
        self.payload = json.dumps(self.rows).encode()

    def test_partial(self):
        data = quotes.snapshot(self.rows[::-1], self.now)
        self.assertEqual(data["bars"], self.rows)
        self.assertEqual(data["end"], self.now)
        completed = quotes.snapshot(self.rows, self.now+300)
        self.assertEqual(completed["end"], self.start+86400)

    def test_rejects_bad_data(self):
        for index, value in [(0, self.start+300), (0, self.start+10),
                             (1, -3), (2, 0), (3, None), (4, 8),
                             (4, float("inf")), (5, -1), (5, False)]:
            row = self.rows[0][:]
            row[index] = value
            with self.assertRaises(ValueError):
                quotes.snapshot([row]+self.rows[1:], self.now)
        for data in [[], self.rows[:-1], self.rows*2, "wrong"]:
            with self.assertRaises(ValueError):
                quotes.snapshot(data, self.now)
        with self.assertRaises(ValueError):
            quotes.snapshot(self.rows, self.now+1000)

    @patch("scripts.quotes.urllib.request.urlopen")
    def test_theme_gate(self, fetch):
        with patch.object(quotes,"active",return_value=False):
            quotes.main()
        fetch.assert_not_called()
        fetch.return_value = io.BytesIO(self.payload)
        with TemporaryDirectory() as tmp, patch.object(quotes,"CACHE",Path(tmp)/"cache"), \
                patch.object(quotes,"active",side_effect=[True,False]), \
                patch("scripts.quotes.time.time",return_value=self.now):
            quotes.main()
            self.assertFalse((quotes.CACHE/"btc.json").exists())

    @patch("scripts.quotes.urllib.request.urlopen")
    def test_atomic_cache_and_offline(self, fetch):
        with TemporaryDirectory() as tmp, patch.object(quotes,"CACHE",Path(tmp)/"cache"), \
                patch.object(quotes,"active",return_value=True), \
                patch("scripts.quotes.time.time",return_value=self.now), \
                patch("sys.stdout",new_callable=io.StringIO) as stdout:
            fetch.return_value=io.BytesIO(self.payload)
            quotes.main()
            data=(quotes.CACHE/"btc.json").read_text()
            self.assertEqual(json.loads(data),json.loads(stdout.getvalue()))
            self.assertEqual((quotes.CACHE/"btc.json").stat().st_mode & 0o777, 0o600)
            for raw in [b"{}", b"[]"*150000, b"{"]:
                fetch.return_value=io.BytesIO(raw)
                with self.assertRaises(ValueError):
                    quotes.main()
                self.assertEqual((quotes.CACHE/"btc.json").read_text(), data)

    @patch("scripts.quotes.urllib.request.urlopen")
    def test_isolated_pairs(self, fetch):
        with TemporaryDirectory() as tmp, patch.object(quotes,"CACHE",Path(tmp)), \
                patch.object(quotes,"active",return_value=True), \
                patch("scripts.quotes.time.time",return_value=self.now), \
                patch("sys.stdout",new_callable=io.StringIO):
            for bad in ["", "btc", "../BTC", "DOGE", "ETH-USD"]:
                with self.assertRaises(ValueError):
                    quotes.main(bad)
            fetch.assert_not_called()
            for symbol in ["BTC", "ETH", "SOL"]:
                fetch.return_value = io.BytesIO(self.payload)
                quotes.main(symbol)
                req = fetch.call_args.args[0]
                self.assertIn(f"/products/{symbol}-USD/candles?", req.full_url)
            self.assertEqual(fetch.call_count,3)
            for symbol in ["BTC", "ETH", "SOL"]:
                path = quotes.CACHE / (symbol.lower()+".json")
                self.assertEqual(json.loads(path.read_text())["symbol"],symbol)

    @patch("scripts.quotes.urllib.request.urlopen")
    def test_delayed_response_keeps_newer_snapshot(self, fetch):
        previous = [[self.start-300, 1, 5, 2, 4, 8]] + self.rows[:-1]
        with TemporaryDirectory() as tmp, patch.object(quotes, "CACHE", Path(tmp)), \
                patch.object(quotes, "active", return_value=True), \
                patch("scripts.quotes.time.time", side_effect=[self.now, self.now+60, self.now+60]), \
                patch("sys.stdout", new_callable=io.StringIO) as stdout:
            fetch.side_effect = [io.BytesIO(self.payload), io.BytesIO(json.dumps(previous).encode())]
            quotes.main("ETH")
            target = quotes.CACHE / "eth.json"
            original = target.read_bytes()
            quotes.main("ETH")
            self.assertEqual(target.read_bytes(), original)
            first, second = stdout.getvalue().splitlines()
            self.assertEqual(json.loads(second), json.loads(first))
            self.assertEqual(json.loads(second)["end"], self.now)

    def test_invalid_cache_cannot_block_recovery(self):
        with TemporaryDirectory() as tmp, patch.object(quotes, "CACHE", Path(tmp)), \
                patch("scripts.quotes.time.time", return_value=self.now):
            target = quotes.CACHE / "btc.json"
            valid = quotes.snapshot(self.rows, self.now)
            fresh = dict(valid, symbol="BTC")
            for bad in [None, dict(valid, symbol="ETH"), dict(valid, end=self.now+100),
                        dict(valid, bars=self.rows[::-1]), dict(valid, bars=[])]:
                target.write_text(json.dumps(bad))
                quotes.publish(target, fresh)
                self.assertEqual(json.loads(target.read_text()), fresh)
            target.write_text(json.dumps(valid))
            self.assertEqual(quotes.publish(target, dict(fresh, end=self.now-1)), valid)
