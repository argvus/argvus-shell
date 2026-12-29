"""Reorder Dock items while the configuration is being saved."""

import json
import os
from pathlib import Path
import shutil
import subprocess

import pytest


DOCK = Path(__file__).resolve().parents[1] / "src/usr/share/argvus/shell/qml/dock"

# Stands in for `argvus config set /dock/pins VALUE`; the other calls end at once.
ARGVUS = """#!/bin/sh
[ "$1 $2" = "config set" ] || exit 0
/usr/bin/sleep 0.2
printf '%s\\n' "$4" >>"$FIXTURE/saves"
[ -e "$FIXTURE/fail" ] && exit 1
printf '{"pins":%s}' "$4" >"$FIXTURE/dock.json"
"""

SHELL = """
import QtQuick
import Quickshell
import "./dock"

ShellRoot {
    property int step: 0
    readonly property string order: dock.pins.join(",")
    Dock { id: dock; presentation: ({}); configPath: Qt.resolvedUrl("dock.json").toString().slice(7) }
    function expect(condition: bool, code: int): void { if (!condition) Qt.exit(code) }
    Timer { interval: 8000; running: true; onTriggered: Qt.exit(9) }
    Timer {
        id: settled
        interval: 1000
        onTriggered: {
            console.log("Final order", order);
            Qt.quit();
        }
    }
    Timer {
        interval: 20
        running: step === 0
        repeat: true
        onTriggered: {
            if (dock.pins.length !== 3) return;
            step = 1;
            // The new order is visible at once, also while a save is running.
            dock.reorder({pinned: true, desktopId: "a"}, {desktopId: "c"});
            expect(order === "b,c,a", 2);
            dock.reorder({pinned: true, desktopId: "a"}, {desktopId: "b"});
            dock.reorder({pinned: true, desktopId: "c"}, {desktopId: "a"});
            expect(order === "c,a,b", 3);

            // Running applications change place without being pinned.
            dock.snapshot = {windows: ["x", "y", "z"].map(id => ({address: id, app_id: id}))};
            dock.reorder({pinned: false, appKey: "z"}, {appKey: "x"});
            expect(dock.runningOrder.join(",") === "z,x,y", 4);
            dock.snapshot = {windows: ["x", "y", "z", "w"].map(id => ({address: id, app_id: id}))};
            expect(dock.runningOrder.join(",") === "z,x,y,w", 5);
            expect(dock.pins.length === 3, 6);

            dock.preferences = {lock_items: true};
            dock.reorder({pinned: false, appKey: "w"}, {appKey: "z"});
            dock.reorder({pinned: true, desktopId: "b"}, {desktopId: "c"});
            expect(dock.runningOrder.join(",") === "z,x,y,w" && order === "c,a,b", 7);
            settled.start();
        }
    }
}
"""


@pytest.mark.parametrize("fails, final", [(False, "c,a,b"), (True, "a,b,c")])
def test_reorder_is_immediate_and_saves_the_latest_order(tmp_path, fails, final):
    qs = shutil.which("qs")
    if qs is None:
        pytest.skip("Quickshell is unavailable")
    shutil.copytree(DOCK, tmp_path / "dock")
    shutil.copytree(DOCK.parent / "control-panel", tmp_path / "control-panel")
    # Offscreen Qt has no PanelWindow backend. Keep the Dock controller.
    controller = tmp_path / "dock/Dock.qml"
    controller.write_text(controller.read_text().split("\n    Variants {", 1)[0] + "\n}\n")
    (tmp_path / "dock.json").write_text('{"pins":["a","b","c"]}')
    (tmp_path / "shell.qml").write_text(SHELL)
    if fails:
        (tmp_path / "fail").touch()
    (tmp_path / "bin").mkdir()
    argvus = tmp_path / "bin/argvus"
    argvus.write_text(ARGVUS)
    argvus.chmod(0o755)
    (tmp_path / "runtime").mkdir(mode=0o700)
    env = dict(os.environ, QT_QPA_PLATFORM="offscreen", FIXTURE=str(tmp_path),
               XDG_RUNTIME_DIR=str(tmp_path / "runtime"), XDG_DATA_HOME=str(tmp_path / "data"),
               XDG_DATA_DIRS=str(tmp_path / "empty"), XDG_CONFIG_HOME=str(tmp_path / "config"),
               XDG_CACHE_HOME=str(tmp_path / "cache"), PATH=str(tmp_path / "bin"))
    result = subprocess.run([qs, "-p", str(tmp_path / "shell.qml")], env=env,
                            capture_output=True, text=True, timeout=15)
    output = result.stdout + result.stderr
    assert result.returncode == 0 and f"Final order {final}" in output, output
    # The middle order was replaced before its turn to be saved.
    saves = [json.loads(line) for line in (tmp_path / "saves").read_text().splitlines()]
    assert saves == [["b", "c", "a"], ["c", "a", "b"]]
