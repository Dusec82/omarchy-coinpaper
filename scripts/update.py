"""Ask once in the terminal before running Omarchy's updater for Coinpaper."""
import subprocess
import sys


def main(question, accept, cancel, dismiss):
    if not (sys.stdin.isatty() and sys.stdout.isatty()):
        return 1
    try:
        answer = subprocess.run([
            "gum", "confirm", "--default=false", "--timeout=0s",
            "--affirmative", accept, "--negative", cancel, question,
        ])
        if answer.returncode == 1:
            return 0
        if answer.returncode:
            return answer.returncode
        # Omarchy's interactive mode would print the diff and ask a second time.
        result = subprocess.run(["omarchy", "plugin", "update", "org.dusec.coinpaper", "--yes"])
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
    sys.exit(main(*sys.argv[1:]))
