"""Verify the taskbar fade keeps its layer surfaces mapped while hiding."""

import os
from pathlib import Path
import shutil
import subprocess

import pytest


QML = Path(__file__).resolve().parents[1] / "src/usr/share/argvus/shell/qml"


def test_taskbar_fade_delays_the_final_unmap(tmp_path):
    qs = shutil.which("qs")
    if qs is None:
        pytest.skip("Quickshell is unavailable")
    shutil.copytree(QML, tmp_path / "qml")
    # Offscreen Qt has no PanelWindow backend. Keep the visibility controller.
    controller = tmp_path / "qml/taskbar/Taskbar.qml"
    controller.write_text(controller.read_text().split("\n    property var layerOrigins", 1)[0] + "\n}\n")
    source = tmp_path / "shell.qml"
    source.write_text("""
import QtQuick
import Quickshell
import "./qml/taskbar"

ShellRoot {
    Taskbar {
        id: bar
        presentation: ({})
    }

    Timer {
        interval: 50
        running: true
        onTriggered: {
            if (!bar.displayed || !bar.mapped || bar.shelfOpacity !== 1) { Qt.exit(2); return; }
            bar.displayed = false;
            // The surfaces must stay mapped while the fade runs.
            if (!bar.mapped) { Qt.exit(3); return; }
            midFade.start();
        }
    }
    Timer {
        id: midFade
        interval: 50
        onTriggered: {
            if (!bar.mapped || bar.shelfOpacity !== 0) { Qt.exit(4); return; }
            // Re-showing before the fade ends must cancel the pending unmap.
            bar.displayed = true;
            if (!bar.mapped) { Qt.exit(5); return; }
            restored.start();
        }
    }
    Timer {
        id: restored
        interval: 250
        onTriggered: {
            if (!bar.mapped || bar.shelfOpacity !== 1) { Qt.exit(6); return; }
            bar.displayed = false;
            gone.start();
        }
    }
    Timer {
        id: gone
        interval: 250
        onTriggered: {
            if (bar.mapped || bar.shelfOpacity !== 0) { Qt.exit(7); return; }
            remap.start();
        }
    }
    Timer {
        id: remap
        interval: 250
        onTriggered: {
            // The unmap after a completed fade must be recoverable: showing the
            // taskbar again cannot depend on a delegate that no longer exists.
            if (bar.mapped) { Qt.exit(8); return; }
            bar.displayed = true;
            if (!bar.mapped) { Qt.exit(9); return; }
            shownAgain.start();
        }
    }
    Timer {
        id: shownAgain
        interval: 250
        onTriggered: {
            if (!bar.mapped || bar.shelfOpacity !== 1) { Qt.exit(10); return; }
            console.log("Taskbar fade fixture passed");
            Qt.quit();
        }
    }
}
""")
    runtime = tmp_path / "runtime"
    runtime.mkdir(mode=0o700)
    (tmp_path / "bin").mkdir()
    argvus = tmp_path / "bin/argvus"
    argvus.write_text("#!/bin/sh\nexit 0\n")
    argvus.chmod(0o755)
    env = dict(
        os.environ,
        QT_QPA_PLATFORM="offscreen",
        XDG_RUNTIME_DIR=str(runtime),
        XDG_DATA_HOME=str(tmp_path / "data"),
        XDG_DATA_DIRS=str(tmp_path / "empty"),
        XDG_CONFIG_HOME=str(tmp_path / "config"),
        XDG_CACHE_HOME=str(tmp_path / "cache"),
        PATH=str(tmp_path / "bin"),
    )
    result = subprocess.run(
        [qs, "-p", str(source)],
        env=env,
        capture_output=True,
        text=True,
        timeout=10,
    )
    assert result.returncode == 0 and "Taskbar fade fixture passed" in (
        result.stdout + result.stderr
    ), result.stdout + result.stderr
