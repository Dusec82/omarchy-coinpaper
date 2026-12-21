"""Let Omarchy display the fetched changes and ask for confirmation."""
import subprocess
import sys


def main(dismiss):
    if not (sys.stdin.isatty() and sys.stdout.isatty()):
        return 1
    try:
        result = subprocess.run(["omarchy", "plugin", "update", "org.dusec.coinpaper"])
        if result.returncode == 0:
            return 0
        status = result.returncode
    except OSError as error:
        print(error, file=sys.stderr)
        status = 1
    # Keep the terminal open so the updater's error remains readable.
    print(dismiss, flush=True)
    sys.stdin.readline()
    return status


if __name__ == "__main__":
    # Cached 0.9.3/0.9.4 menus pass three extra labels before the error message.
    sys.exit(main(sys.argv[-1]))
