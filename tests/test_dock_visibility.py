"""Verify Dock availability and visibility in Floating and Tile Windows."""

import os
from pathlib import Path
import shutil
import subprocess

import pytest


DOCK = Path(__file__).resolve().parents[1] / "src/usr/share/argvus/shell/qml/dock"


def test_dock_visibility_follows_window_mode_and_preference(tmp_path):
    qs = shutil.which("qs")
    if qs is None:
        pytest.skip("Quickshell is unavailable")
    shutil.copytree(DOCK, tmp_path / "dock")
    shutil.copytree(DOCK.parent / "control-panel", tmp_path / "control-panel")
    # Offscreen Qt has no PanelWindow backend. Keep the Dock controller.
    controller = tmp_path / "dock/Dock.qml"
    controller.write_text(controller.read_text().split("\n    Variants {", 1)[0] + "\n}\n")
    (tmp_path / "dock.json").write_text("{}")
    source = tmp_path / "shell.qml"
    source.write_text("""
import QtQuick
import Quickshell
import "./dock"

ShellRoot {
    Dock { id: dock; presentation: ({}); configPath: Qt.resolvedUrl("dock.json").toString().slice(7) }

    Timer {
        interval: 50
        running: true
        onTriggered: {
            if (!dock.displayed) { Qt.exit(2); return; }
            dock.toggleVisibility();
            if (!dock.displayed) { Qt.exit(3); return; }
            dock.snapshot = { floating: true };
            dock.toggleVisibility();
            if (dock.displayed) { Qt.exit(4); return; }
            dock.toggleVisibility();
            if (!dock.displayed) { Qt.exit(5); return; }
            dock.snapshot = {};
            if (!dock.displayed) { Qt.exit(6); return; }
            dock.snapshot = { floating: true };
            if (!dock.displayed) { Qt.exit(7); return; }
            // Tile Windows: off by default, opt-in through the preference.
            dock.snapshot = { floating: false };
            if (dock.available) { Qt.exit(8); return; }
            dock.preferences = { tile_mode: true };
            if (!dock.available) { Qt.exit(9); return; }
            dock.toggleVisibility();
            if (dock.displayed) { Qt.exit(10); return; }
            // A new window snapshot must not reveal a Dock the user hid.
            dock.snapshot = { floating: false, windows: [] };
            if (dock.displayed) { Qt.exit(11); return; }
            // Floating Windows always presents it, whatever the preference.
            dock.snapshot = { floating: true };
            if (!dock.displayed) { Qt.exit(12); return; }
            dock.preferences = { tile_mode: false };
            if (!dock.available) { Qt.exit(13); return; }
            console.log("Dock visibility fixture passed");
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
    assert result.returncode == 0 and "Dock visibility fixture passed" in (
        result.stdout + result.stderr
    ), result.stdout + result.stderr
