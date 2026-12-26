from email.utils import formatdate
import io
import json
from pathlib import Path
from tempfile import TemporaryDirectory
import unittest
from unittest.mock import patch

from runtime.core.scripts import quotes as core
from scripts import quotes


class FeedTest(unittest.TestCase):
    def setUp(self):
        self.start = 1_800_000_000
        self.now = self.start + 287*300 + 57
        self.rows = [[self.start+300*i, 1, 5, 2, 4, 8] for i in range(288)]
        self.payload = json.dumps(self.rows).encode()

    @patch("runtime.core.scripts.quotes.urllib.request.urlopen")
    def test_clock_hint_matches_core(self, fetch):
        with TemporaryDirectory() as tmp, patch.object(quotes, "CACHE", Path(tmp)), \
                patch.object(quotes, "active", return_value=True), \
                patch.object(quotes.time, "time", return_value=self.now):
            for offsets in [(300, 360, None), (-600, -601, -602), (299, 300, None),
                            (300, 361, None), (600, 600, 0), (600, None, None)]:
                def responses():
                    for offset in offsets:
                        if offset is None:
                            yield TimeoutError()
                        else:
                            stream = io.BytesIO(b"{}")
                            stream.headers = {"Date": formatdate(self.now + offset, usegmt=True)}
                            yield stream

                with self.subTest(offsets=offsets):
                    fetch.side_effect = responses()
                    with self.assertRaises(ValueError) as reference:
                        core.refresh(tmp)
                    fetch.side_effect = responses()
                    with self.assertRaises(ValueError) as result:
                        quotes.main()
                    self.assertIs(type(result.exception), type(reference.exception))
                    self.assertFalse((quotes.CACHE/"btc.json").exists())

    def test_partial(self):
        data = core.snapshot(self.rows[::-1], self.now)
        self.assertEqual(data["bars"], self.rows)
        self.assertEqual(data["end"], self.now)
        completed = core.snapshot(self.rows, self.now+300)
        self.assertEqual(completed["end"], self.start+86400)

    def test_rejects_bad_data(self):
        for index, value in [(0, self.start+300), (0, self.start+10),
                             (1, -3), (2, 0), (3, None), (4, 8),
                             (4, float("inf")), (5, -1), (5, False)]:
            row = self.rows[0][:]
            row[index] = value
            with self.assertRaises(ValueError):
                core.snapshot([row]+self.rows[1:], self.now)
        for data in [[], self.rows[:-1], self.rows*2, "wrong"]:
            with self.assertRaises(ValueError):
                core.snapshot(data, self.now)
        with self.assertRaises(ValueError):
            core.snapshot(self.rows, self.now+1000)

    @patch("runtime.core.scripts.quotes.urllib.request.urlopen")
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

    @patch("runtime.core.scripts.quotes.urllib.request.urlopen")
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

    @patch("runtime.core.scripts.quotes.urllib.request.urlopen")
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

    @patch("runtime.core.scripts.quotes.urllib.request.urlopen")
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
            valid = core.snapshot(self.rows, self.now)
            fresh = dict(valid, symbol="BTC")
            for bad in [None, dict(valid, symbol="ETH"), dict(valid, end=self.now+100),
                        dict(valid, bars=self.rows[::-1]), dict(valid, bars=[])]:
                target.write_text(json.dumps(bad))
                core.publish(target, fresh)
                self.assertEqual(json.loads(target.read_text()), fresh)
            target.write_text(json.dumps(valid))
            self.assertEqual(core.publish(target, dict(fresh, end=self.now-1)), valid)

    def test_failover_and_recovery(self):
        kraken = {"error": [], "result": {"XXBTZUSD": [
            [t, "2", "5", "1", "3", "2.5", "9", 10] for t, *_ in self.rows]}}
        bitstamp = {"data": {"pair": "BTC/USD", "ohlc": [
            dict(timestamp=str(t), low="1", high="5", open="2", close="4.5", volume="6")
            for t, *_ in self.rows]}}
        with TemporaryDirectory() as tmp, patch.object(quotes, "CACHE", Path(tmp)), \
                patch.object(quotes, "active", return_value=True), \
                patch("scripts.quotes.time.time") as clock, \
                patch("runtime.core.scripts.quotes.request_json") as fetch, \
                patch("sys.stdout", new_callable=io.StringIO) as out:
            target = quotes.CACHE / "btc.json"
            for tick, (responses, name, close, volume) in enumerate([
                ([TimeoutError(), kraken], "Kraken", 3, 9),
                ([self.rows[:-1], {"error": ["busy"]}, bitstamp], "Bitstamp", 4.5, 6),
                ([self.rows], "Coinbase", 4, 8),
            ]):
                clock.return_value = self.now + tick * 60
                fetch.reset_mock()
                fetch.side_effect = responses
                quotes.main()
                self.assertEqual(fetch.call_count, len(responses))
                data = json.loads(target.read_text())
                self.assertEqual(data, json.loads(out.getvalue().splitlines()[-1]))
                self.assertEqual(data["exchange"], name)
                self.assertEqual(data["bars"], [[r[0], 1, 5, 2, close, volume] for r in self.rows])
            original = target.read_bytes()
            fetch.side_effect = [OSError(), kraken["result"], {"data": {"pair": "ETH/USD"}}]
            with self.assertRaises(ValueError):
                quotes.main()
            self.assertEqual(target.read_bytes(), original)

    def test_theme_change_stops_retries(self):
        with patch.object(quotes, "active", side_effect=[True, False]), \
                patch.object(core, "request_json", side_effect=TimeoutError()) as fetch:
            quotes.main()
            self.assertEqual(fetch.call_count, 1)

    def test_windows_and_independent_caches(self):
        with TemporaryDirectory() as tmp, patch.object(quotes, "CACHE", Path(tmp)), \
                patch.object(quotes, "active", return_value=True), \
                patch("scripts.quotes.time.time", return_value=self.now), \
                patch("runtime.core.scripts.quotes.request_json") as fetch, \
                patch("sys.stdout", new_callable=io.StringIO):
            for period, (step, count) in core.WINDOWS.items():
                last = self.now // step * step
                rows = [[last-i*step, 1, 5, 2, 4, 8] for i in range(count)]
                fetch.return_value = rows
                quotes.main("BTC", period)
                self.assertIn(f"granularity={step}&", fetch.call_args.args[0])
                suffix = "" if period == "24H" else "-" + period.lower()
                path = quotes.CACHE / f"btc{suffix}.json"
                self.assertEqual(core.read_cache(path, "BTC", period)["bars"], rows[::-1])
                self.assertIsNone(core.read_cache(path, "BTC", "bad"))
                with self.assertRaises(ValueError):
                    core.snapshot(rows[:-1], self.now, period)
            self.assertEqual(len(list(quotes.CACHE.glob("*.json"))), 4)
            with self.assertRaises(ValueError):
                quotes.main("BTC", "1M")

    def test_incremental_refresh_replaces_partial_bucket(self):
        cached = core.snapshot(self.rows, self.now)
        latest = self.rows[-1][0]
        recent = [[latest,1,6,2,6,10], [latest+300,2,7,6,3,5]]
        with patch.object(core, "request_json", return_value=recent) as fetch:
            now = self.now + 300
            rows = core.candles("Coinbase", "BTC", now, "24H", cached)
            self.assertIn(f"start={latest}&", fetch.call_args.args[0])
            self.assertEqual(core.snapshot(rows, now)["bars"], self.rows[1:-1]+recent)
            cached["exchange"] = "Kraken"
            fetch.return_value = self.rows
            self.assertEqual(core.candles("Coinbase", "BTC", now, "24H", cached), self.rows)

    def test_kraken_month(self):
        step, count = core.window("30D", "Kraken")
        self.assertEqual((step, count), (14400, 180))
        last = self.now // step * step
        rows = [[last-i*step, 1, 5, 2, 4, 8] for i in range(count)]
        self.assertEqual(core.snapshot(rows, self.now, "30D", "Kraken")["bars"], rows[::-1])
        with self.assertRaises(ValueError):
            core.snapshot(rows, self.now, "30D", "Coinbase")
