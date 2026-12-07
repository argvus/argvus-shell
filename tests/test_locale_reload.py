"""A language change reaches the taskbar indicators and the telemetry at once."""

import os
from pathlib import Path
import shutil
import signal
import subprocess
import tempfile
import time
import unittest

QML = Path(__file__).resolve().parents[1] / "src/usr/share/argvus/shell/qml"

# Stands in for `argvus`: prints the language of the `lang` file and logs each
# call. Streams keep running, as the real `--follow` commands do.
MOCK = """#!/usr/bin/env python3
import json, os, sys, time
from pathlib import Path

root = Path(os.environ["LOCALE_TEST_ROOT"])
arguments = sys.argv[1:]
language = (root / "lang").read_text().strip()
with (root / "calls").open("a") as log:
    print(" ".join(arguments), file=log)
if arguments[:3] == ["widget-telemetry", "block", "header"]:
    print("Header-" + language)
    raise SystemExit
if arguments[:2] == ["widget-telemetry", "block"]:
    print(json.dumps({"text": "Content-" + language}))
    raise SystemExit
print(json.dumps({"text": language, "tooltip": language, "class": "ok"}), flush=True)
if arguments[0] in ("stream", "notifications"):
    while True:
        time.sleep(1)
"""

SHELL = """
import QtQuick
import Quickshell
import Quickshell.Io

ShellRoot {
    TaskbarIndicator {
        id: stream
        spec: ({ id: "network", command: ["argvus", "stream"], json: true, stream: true })
        onLabelChanged: console.log("LOCALE_TEST network [" + label + "]")
    }
    TaskbarIndicator {
        id: polled
        spec: ({ id: "bluetooth", command: ["argvus", "poll"], json: true, interval: 3600 })
        onLabelChanged: console.log("LOCALE_TEST bluetooth [" + label + "]")
    }
    TaskbarIndicator {
        id: disabled
        enabled: false
        spec: ({ id: "off", command: ["argvus", "off"], json: true, interval: 3600 })
    }
    TaskbarIndicator {
        id: notifications
        spec: ({ id: "notifications", command: ["argvus", "notifications"], json: true, stream: true,
                 fallbackCommand: ["argvus", "legacy"] })
        onLabelChanged: console.log("LOCALE_TEST notifications [" + label + "]")
    }
    TelemetryData {
        id: telemetry
        block: "cpu"
        interval: 3600
        onHeadingChanged: console.log("LOCALE_TEST heading [" + heading + "]")
        onContentChanged: console.log("LOCALE_TEST content [" + content + "]")
    }
    FileView {
        path: Quickshell.env("LOCALE_TEST_ROOT") + "/trigger"
        watchChanges: true
        onFileChanged: {
            for (const indicator of [stream, polled, disabled, notifications])
                indicator.reloadLocale();
            telemetry.refresh();
        }
    }
}
"""


@unittest.skipUnless(shutil.which("qs") and shutil.which("dbus-run-session"),
                     "requires Quickshell and dbus-run-session")
class LocaleReloadTest(unittest.TestCase):
    def test_language_change_reruns_every_text_source_at_once(self):
        Path("/tmp/argvus").mkdir(exist_ok=True)
        with tempfile.TemporaryDirectory(dir="/tmp/argvus") as directory:
            root = Path(directory)
            runtime = root / "runtime"
            runtime.mkdir(mode=0o700)
            for name in ("TaskbarIndicator", "TaskbarNotificationSource", "TaskbarRecordingSource"):
                shutil.copyfile(QML / f"taskbar/{name}.qml", root / f"{name}.qml")
            shutil.copyfile(QML / "telemetry/TelemetryData.qml", root / "TelemetryData.qml")
            bin_dir = root / "bin"
            bin_dir.mkdir()
            (bin_dir / "argvus").write_text(MOCK)
            (bin_dir / "argvus").chmod(0o755)
            (root / "lang").write_text("en\n")
            (root / "trigger").write_text("")
            (root / "shell.qml").write_text(SHELL)
            env = dict(os.environ, QT_QPA_PLATFORM="offscreen", XDG_RUNTIME_DIR=str(runtime),
                       XDG_CACHE_HOME=str(root / "cache"), XDG_CONFIG_HOME=str(root / "config"),
                       LOCALE_TEST_ROOT=str(root), PATH=f"{bin_dir}:{os.environ['PATH']}")
            bus = root / "bus.conf"
            bus.write_text(f"""<busconfig><type>session</type><listen>unix:path={root}/bus</listen>
<policy context="default"><allow send_destination="*"/><allow receive_sender="*"/><allow own="*"/></policy>
</busconfig>""")
            with (root / "output").open("w") as log:
                child = subprocess.Popen(
                    ["dbus-run-session", f"--config-file={bus}", "--",
                     "qs", "-p", str(root / "shell.qml"), "--no-duplicate"],
                    env=env, stdout=log, stderr=subprocess.STDOUT, start_new_session=True,
                )
                try:
                    self.check(root)
                finally:
                    os.killpg(child.pid, signal.SIGTERM)
                    child.wait(timeout=5)

    def check(self, root):
        def contents(name):
            path = root / name
            return path.read_text() if path.exists() else ""

        def wait_for(condition, seconds):
            deadline = time.monotonic() + seconds
            while time.monotonic() < deadline:
                if condition():
                    return
                time.sleep(0.02)
            self.fail(contents("output"))

        expected = ("network [{}]", "bluetooth [{}]", "notifications [{}]",
                    "heading [Header-{}]", "content [Content-{}]")

        def shown(language):
            output = contents("output")
            return all(f"LOCALE_TEST {line.format(language)}" in output for line in expected)

        wait_for(lambda: shown("en"), 8)
        (root / "lang").write_text("pt\n")
        (root / "trigger").write_text("reload\n")
        # Well below the 1.5 s reconnect delay and the 3600 s intervals.
        wait_for(lambda: shown("pt"), 1.0)

        output = contents("output")
        for name in ("network", "notifications"):
            self.assertNotIn(f"LOCALE_TEST {name} []", output)
        calls = contents("calls").splitlines()
        self.assertEqual(calls.count("stream"), 2, calls)
        self.assertEqual(calls.count("notifications"), 2, calls)
        self.assertEqual(calls.count("poll"), 2, calls)
        self.assertNotIn("legacy", calls)
        self.assertNotIn("off", calls)


if __name__ == "__main__":
    unittest.main()
