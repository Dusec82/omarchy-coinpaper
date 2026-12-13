"""One bounded public BTC/USD candle request. No credentials or user data."""
import json
import math
import os
from pathlib import Path
import tempfile
import time
import urllib.request

URL = "https://api.exchange.coinbase.com/products/BTC-USD/candles?granularity=300"
STATE = Path.home() / ".local/state"
THEME = STATE / "omarchy/current/theme.name"
TARGET = STATE / "coinpaper-live/btc.json"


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


def main():
    if not active():
        return
    # Bound the window explicitly. The unbounded endpoint can serve a
    # five-minute-old cached response without the in-progress candle.
    now = int(time.time())
    url = URL + f"&start={now - 86700}&end={now}"
    request = urllib.request.Request(url, headers={"User-Agent": "Coinpaper-Live/0.1"})
    with urllib.request.urlopen(request, timeout=10) as response:
        payload = response.read(262145)
    if len(payload) > 262144:
        raise ValueError("oversized response")
    data = snapshot(json.loads(payload), now)
    if not active():
        return
    TARGET.parent.mkdir(mode=0o700, parents=True, exist_ok=True)
    with tempfile.NamedTemporaryFile(dir=TARGET.parent, delete=False, mode="w") as f:
        json.dump(data, f, separators=(",", ":"), allow_nan=False)
    os.replace(f.name, TARGET)
    print(json.dumps(data, separators=(",", ":")))


if __name__ == "__main__":
    try:
        main()
    except (OSError, ValueError, KeyError, OverflowError) as error:
        raise SystemExit("Coinpaper feed unavailable: " + type(error).__name__)
