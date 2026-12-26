"""Verify the taskbar reads the state from a class name and from a class list."""

import os
from pathlib import Path
import shutil
import subprocess

import pytest


QML = Path(__file__).resolve().parents[1] / "src/usr/share/argvus/shell/qml"


def test_indicator_takes_the_last_class_of_a_list(tmp_path):
    qs = shutil.which("qs")
    if qs is None:
        pytest.skip("Quickshell is unavailable")
    shutil.copytree(QML, tmp_path / "qml")
    source = tmp_path / "shell.qml"
    source.write_text("""
import QtQuick
import Quickshell
import "./qml/taskbar"

ShellRoot {
    TaskbarIndicator {
        id: indicator
        spec: ({ id: "focus", json: true })
    }

    Timer {
        interval: 50
        running: true
        onTriggered: {
            const cases = [
                [["focus"], "focus"],
                [["short-break"], "short-break"],
                [["focus", "paused"], "paused"],
                [["idle"], "idle"],
                [[], ""],
                [[1], ""],
                ["recording", "recording"],
                [undefined, ""]
            ];
            for (const [value, expected] of cases) {
                indicator.consume(JSON.stringify({ text: "x", class: value }));
                if (indicator.status !== expected) {
                    console.log("class", JSON.stringify(value), "gave", indicator.status);
                    Qt.exit(2);
                    return;
                }
            }
            console.log("Indicator status fixture passed");
            Qt.quit();
        }
    }
}
""")
    runtime = tmp_path / "runtime"
    runtime.mkdir(mode=0o700)
    env = dict(
        os.environ,
        QT_QPA_PLATFORM="offscreen",
        XDG_RUNTIME_DIR=str(runtime),
        XDG_DATA_HOME=str(tmp_path / "data"),
        XDG_CONFIG_HOME=str(tmp_path / "config"),
        XDG_CACHE_HOME=str(tmp_path / "cache"),
    )
    result = subprocess.run(
        [qs, "-p", str(source)], env=env, capture_output=True, text=True, timeout=10
    )
    output = result.stdout + result.stderr
    assert result.returncode == 0 and "Indicator status fixture passed" in output, output
