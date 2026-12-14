"""Fetch one complete USD history from the first available exchange. No credentials or user data."""
import fcntl
from http.client import HTTPException
import json
import math
import os
from pathlib import Path
import re
import sys
import tempfile
import time
import urllib.request

ASSETS = json.loads((Path(__file__).resolve().parents[1] / "assets.json").read_text())
EXCHANGES = ("Coinbase", "Kraken", "Bitstamp")
KRAKEN_PAIRS = {"BTC": ("XBTUSD", "XXBTZUSD"), "ETH": ("ETHUSD", "XETHZUSD"), "SOL": ("SOLUSD", "SOLUSD")}
URL = "https://api.exchange.coinbase.com/products/{symbol}-USD/candles?granularity=300"
STATE = Path.home() / ".local/state"
THEME = STATE / "omarchy/current/theme.name"
CACHE = STATE / "coinpaper-live"


def snapshot(rows, now):
    if not isinstance(rows, list) or not 288 <= len(rows) <= 500:
        raise ValueError("incomplete candle history")
    candles = {}
    for row in rows:
        if not isinstance(row, list) or len(row) != 6 or not all(
            type(x) in (float, int) and math.isfinite(x) for x in row
        ):
            raise ValueError("invalid candle")
        start, low, high, opening, close, volume = row
        if (type(start) is not int or start % 300 or start > now or start in candles
                or not 0 < low <= min(opening, close) <= max(opening, close) <= high < 1e10
                or not 0 <= volume < 1e10):
            raise ValueError("invalid interval")
        candles[start] = row
    last = max(candles)
    if now - last > 900:
        raise ValueError("late response")
    ordered = [candles[t] for t in range(last - 287 * 300, last + 1, 300)]
    return {"end": min(now, last + 300), "bars": ordered}


def active():
    return THEME.read_text().strip() == "coinpaper-live"


def read_cache(target, symbol):
    """Ignore invalid, misfiled or future snapshots instead of pinning them."""
    try:
        data = json.loads(target.read_bytes())
        if not isinstance(data, dict) or data.get("symbol", "BTC") != symbol:
            return None
        if data.get("exchange", "Coinbase") not in EXCHANGES:
            return None
        end = data["end"]
        if type(end) is not int or end > time.time() + 60:
            return None
        bars = data["bars"]
        if not isinstance(bars, list) or len(bars) != 288:
            return None
        checked = snapshot(bars, end)
        if checked["bars"] != bars or checked["end"] != end:
            return None
        return data
    except (OSError, KeyError, ValueError, TypeError, OverflowError):
        return None


def publish(target, data):
    # A previous shell instance can still be finishing a request. Lock a
    # stable path, since replacing the cache file changes its inode.
    CACHE.mkdir(mode=0o700, parents=True, exist_ok=True)
    with (CACHE / ".publish.lock").open("a") as lock:
        fcntl.flock(lock, fcntl.LOCK_EX)
        cached = read_cache(target, data["symbol"])
        if cached and cached["end"] >= data["end"]:
            return cached
        with tempfile.NamedTemporaryFile(dir=CACHE, delete=False, mode="w") as f:
            try:
                json.dump(data, f, separators=(",", ":"), allow_nan=False)
                f.flush()
                os.replace(f.name, target)
            finally:
                Path(f.name).unlink(missing_ok=True)
        return data


def request_json(url, timeout=5):
    request = urllib.request.Request(url, headers={"User-Agent": "Coinpaper-Live/0.7.0"})
    with urllib.request.urlopen(request, timeout=timeout) as response:
        payload = response.read(262145)
    if len(payload) > 262144:
        raise ValueError("oversized response")
    return json.loads(payload)


def decimal(value):
    if not isinstance(value, str) or not re.fullmatch(r"[0-9]+(?:[.][0-9]+)?", value):
        raise ValueError("invalid decimal")
    return float(value)


def candles(exchange, symbol, now):
    if exchange == "Coinbase":
        # Explicit bounds avoid cached responses missing the current candle.
        return request_json(URL.format(symbol=symbol) + f"&start={now - 86700}&end={now}")
    if exchange == "Kraken":
        pair, key = KRAKEN_PAIRS[symbol]
        data = request_json(f"https://api.kraken.com/0/public/OHLC?pair={pair}&interval=5")
        if data["error"]:
            raise ValueError("Kraken returned an error")
        rows = data["result"][key]
        if not isinstance(rows, list) or not 288 <= len(rows) <= 721:
            raise ValueError("invalid Kraken history")
        return [[stamp, decimal(low), decimal(high), decimal(opening), decimal(close), decimal(volume)]
                for stamp, opening, high, low, close, _, volume, _ in rows[-288:]]
    if exchange == "Bitstamp":
        pair = symbol.lower() + "usd"
        data = request_json(f"https://www.bitstamp.net/api/v2/ohlc/{pair}/?step=300&limit=288", timeout=8)["data"]
        if data["pair"] != symbol + "/USD":
            raise ValueError("unexpected Bitstamp pair")
        return [[int(row["timestamp"]), *(decimal(row[k]) for k in ("low","high","open","close","volume"))]
                for row in data["ohlc"]]
    raise ValueError("unknown exchange")


def main(symbol="BTC"):
    if not re.fullmatch(r"[A-Z0-9]{2,10}", symbol) or symbol not in ASSETS:
        raise ValueError("unsupported symbol")
    target = CACHE / (symbol.lower() + ".json")
    # Never splice candles from different venues. Keep the last good cache
    # untouched until one venue supplies the entire validated window.
    for exchange in EXCHANGES:
        if not active():
            return
        now = int(time.time())
        try:
            data = snapshot(candles(exchange, symbol, now), now)
        except (OSError, HTTPException, ValueError, KeyError, TypeError, OverflowError, RecursionError):
            continue
        data.update(symbol=symbol, exchange=exchange)
        break
    else:
        raise ValueError("all exchanges unavailable")
    if not active():
        return
    data = publish(target, data)
    print(json.dumps(data, separators=(",", ":")))


if __name__ == "__main__":
    try:
        main(sys.argv[1] if len(sys.argv) > 1 else "BTC")
    except (OSError, ValueError, KeyError, OverflowError) as error:
        raise SystemExit("Coinpaper feed unavailable: " + type(error).__name__)
