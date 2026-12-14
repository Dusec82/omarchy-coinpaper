import os
from pathlib import Path
import subprocess
from tempfile import TemporaryDirectory
import unittest


class InstallTest(unittest.TestCase):
    def setUp(self):
        tmp = TemporaryDirectory()
        self.addCleanup(tmp.cleanup)
        self.home = Path(tmp.name)
        self.base = self.home / ".config/omarchy"
        self.base.mkdir(parents=True)
        self.dest = self.base / "plugins/org.dusec.coinpaper"
        (self.base / "shell.json").write_text('{"keep":true}')
        self.stub("omarchy", """
case "$2" in
    validate)
        test -f "$3/FeedState.qml"
        test -f "$3/scripts/quotes.py"
        if [[ "$3" != . && "$FAIL" == race ]]; then
            mkdir "$DEST"
            touch "$DEST/other"
        fi ;;
    list)
        if [[ "$FAIL" == missing ]]; then echo '[]'; else echo '[{"id":"org.dusec.coinpaper"}]'; fi ;;
    enable) test "$FAIL" != enable ;;
    *) exit 99 ;;
esac
""")
        self.stub("omarchy-shell", """
test "$*" = "shell rescanPlugins"
if [[ -d "$DEST" ]]; then
    case "$FAIL" in
        rescan) exit 1 ;;
        interrupt) kill -TERM "$PPID" ;;
        replace) mv "$DEST" "$HOME/moved"; mkdir "$DEST"; touch "$DEST/other"; exit 1 ;;
    esac
fi
""")
        self.stub("sleep", "exit 0")
        self.stub("cp", """
if [[ "$FAIL" == copy && "$1" == -r ]]; then exit 1; fi
exec /usr/bin/cp "$@"
""")

    def stub(self, name, body):
        path = self.home / name
        path.write_text("#!/bin/bash\nset -eu\n" + body)
        path.chmod(0o700)

    def install(self, fail=""):
        env = dict(HOME=str(self.home), PATH=f"{self.home}:/usr/bin", FAIL=fail, DEST=str(self.dest))
        run = subprocess.run(["./install.sh"], cwd=Path(__file__).resolve().parents[1],
                             env=env, capture_output=True, timeout=10)
        self.assertEqual(run.returncode == 0, not fail, run.stderr)
        self.assertFalse(list(self.dest.parent.glob(".coinpaper-install.*")))
        self.assertEqual((self.base / "shell.json").read_text(), '{"keep":true}')

    def test_retry_after_failure(self):
        for fail in ("copy", "rescan", "missing", "interrupt", "enable"):
            with self.subTest(fail=fail):
                self.install(fail)
                self.assertFalse(self.dest.exists())
        self.install()
        self.assertTrue((self.dest / "Service.qml").is_file())
        for file in ("scripts/quotes.py", "DisplayState.qml", "QuoteFeed.qml", "FeedState.qml"):
            self.assertTrue((self.dest / file).is_file(), file)
        self.install("existing")
        self.assertTrue((self.dest / "Service.qml").is_file())

    def test_competing_installation(self):
        self.install("race")
        self.assertEqual(list(self.dest.iterdir()), [self.dest / "other"])

    def test_replaced_directory(self):
        self.install("replace")
        self.assertEqual(list(self.dest.iterdir()), [self.dest / "other"])
