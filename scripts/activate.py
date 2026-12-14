"""Install the bundled palette on first explicit activation only."""
from pathlib import Path
import shutil
import subprocess
from tempfile import TemporaryDirectory


def activate():
    theme = Path.home() / ".config/omarchy/themes/coinpaper-live"
    if not theme.exists() and not theme.is_symlink():
        theme.parent.mkdir(parents=True, exist_ok=True)
        # Expose only a complete theme. An interrupted copy must be retryable.
        with TemporaryDirectory(dir=theme.parent, prefix=".coinpaper-") as work:
            staged = Path(work) / theme.name
            shutil.copytree(Path(__file__).resolve().parents[1] / "theme", staged)
            if not theme.exists() and not theme.is_symlink():
                staged.rename(theme)
    if not (theme / "colors.toml").is_file():
        raise SystemExit("Incomplete coinpaper-live theme")
    subprocess.run(["omarchy", "theme", "set", "coinpaper-live"], check=True)


if __name__ == "__main__":
    activate()
