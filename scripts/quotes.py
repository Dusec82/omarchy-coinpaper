"""Omarchy theme and cache policy for the shared quote client."""
from http.client import HTTPException
import json
from pathlib import Path
import sys
import time

sys.path.insert(0, str(Path(__file__).resolve().parents[1]))
from runtime.core.scripts import quotes as core

STATE = Path.home() / ".local/state"
THEME = STATE / "omarchy/current/theme.name"
CACHE = STATE / "coinpaper-live"


def active():
    return THEME.read_text().strip() == "coinpaper-live"


def main(symbol="BTC", period="24H"):
    target = core.cache_path(CACHE, symbol, period)
    # Check the theme between attempts and again before committing a response.
    offsets = []
    for exchange in core.EXCHANGES:
        if not active():
            return
        now = int(time.time())
        try:
            cached = core.read_cache(target, symbol, period, now) if exchange == "Coinbase" else None
            rows = core.candles(exchange, symbol, now, period, cached, offsets)
            data = core.snapshot(rows, now, period, exchange)
        except (OSError, HTTPException, ValueError, IndexError, KeyError, TypeError, OverflowError, RecursionError):
            continue
        data.update(symbol=symbol, exchange=exchange, period=period)
        break
    else:
        # Match Core's clock evidence rule while retaining the per-venue theme gate.
        if (len(offsets) >= 2 and max(offsets) - min(offsets) <= 60
                and all(abs(delta) >= 300 for delta in offsets)):
            raise core.ClockSkewError("Check the system date and time")
        raise ValueError("all exchanges unavailable")
    if not active():
        return
    data = core.publish(target, data)
    print(json.dumps(data, separators=(",", ":")))


if __name__ == "__main__":
    try:
        main(*sys.argv[1:3])
    except core.ClockSkewError as error:
        print(f"Coinpaper: {error}", file=sys.stderr)
        sys.exit(core.CLOCK_EXIT)
    except (OSError, ValueError, KeyError, OverflowError) as error:
        raise SystemExit("Coinpaper feed unavailable: " + type(error).__name__)
