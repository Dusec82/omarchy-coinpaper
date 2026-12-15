"""Check the latest stable Coinpaper release, independently of market data."""
import fcntl
import json
import os
from pathlib import Path
import re
import tempfile
import time
from urllib.error import HTTPError
from urllib.request import Request, urlopen

API = "https://api.github.com/repos/Dusec82/omarchy-coinpaper/releases/latest"
DAY = 86400
ROOT = Path(__file__).resolve().parents[1]


def version(tag):
    if isinstance(tag, str) and re.fullmatch(r"v?[0-9]{1,6}(?:\.[0-9]{1,6}){2}", tag):
        return tuple(map(int, tag.removeprefix("v").split(".")))
    return ()


def latest():
    request = Request(API, headers={"Accept": "application/vnd.github+json",
                                    "User-Agent": "Coinpaper-Live"})
    try:
        with urlopen(request, timeout=8) as response:
            data = json.loads(response.read(1024 * 1024))
    except HTTPError as error:
        if error.code == 404:
            return ""
        raise
    if not isinstance(data, dict) or not version(data.get("tag_name")):
        raise ValueError("Invalid release metadata")
    if data.get("draft") or data.get("prerelease"):
        return ""
    return data["tag_name"]


def save(path, checked, tag):
    with tempfile.NamedTemporaryFile("w", dir=path.parent, delete=False) as tmp:
        json.dump({"checked": checked, "tag": tag}, tmp)
    os.replace(tmp.name, path)


def check(directory, installed, now):
    directory.mkdir(mode=0o700, parents=True, exist_ok=True)
    path = directory / "releases.json"
    with (directory / "releases.lock").open("a") as lock:
        fcntl.flock(lock, fcntl.LOCK_EX)
        try:
            cache = json.loads(path.read_text())
        except (OSError, ValueError):
            cache = {}
        if not isinstance(cache, dict):
            cache = {}
        checked = cache.get("checked")
        tag = cache.get("tag") if version(cache.get("tag")) else ""
        if type(checked) is not int or not 0 <= now - checked < DAY:
            # Reserve the attempt before I/O, even if the shell restarts mid-request.
            checked = now
            save(path, checked, tag)
            try:
                tag = latest()
            except (OSError, ValueError):
                pass  # Keep the last known release while offline.
            else:
                save(path, checked, tag)
        return {"tag": tag if version(tag) > version(installed) else "",
                "next": (checked + DAY) * 1000}


if __name__ == "__main__":
    installed = json.loads((ROOT / "manifest.json").read_text())["version"]
    state = Path.home() / ".local/state/coinpaper-live"
    print(json.dumps(check(state, installed, int(time.time()))))
