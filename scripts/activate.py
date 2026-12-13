"""Install the bundled palette on first explicit activation only."""
from pathlib import Path
import shutil
import subprocess

theme = Path.home() / ".config/omarchy/themes/coinpaper-live"
if not theme.exists():
    shutil.copytree(Path(__file__).resolve().parents[1] / "theme", theme)
elif not (theme / "colors.toml").is_file():
    raise SystemExit("Incomplete coinpaper-live theme")
subprocess.run(["omarchy", "theme", "set", "coinpaper-live"], check=True)
