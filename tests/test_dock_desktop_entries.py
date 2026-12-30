"""Exercise the Dock against Quickshell's Desktop Entries in isolated XDG roots."""

import os
from pathlib import Path
import shutil
import subprocess

import pytest


DOCK = Path(__file__).resolve().parents[1] / "src/usr/share/argvus/shell/qml/dock"


def test_dock_desktop_entries(tmp_path):
    qs = shutil.which("qs")
    if qs is None:
        pytest.skip("Quickshell is unavailable")
    shutil.copytree(DOCK, tmp_path / "dock")
    shutil.copytree(DOCK.parent / "control-panel", tmp_path / "control-panel")
    # Offscreen Qt has no PanelWindow backend. Keep the actual Dock controller.
    controller = tmp_path / "dock/Dock.qml"
    controller.write_text(controller.read_text().split("\n    Variants {", 1)[0] + "\n}\n")
    apps = tmp_path / "data/applications"
    apps.mkdir(parents=True)
    marker = tmp_path / "launched"
    for app_id, startup in (
        ("org.example.Editor", "EditorFixture"),
        ("org.example.EditorExtra", "EditorFixtureExtra"),
        ("org.example.One", "AmbiguousFixture"),
        ("org.example.Two", "AmbiguousFixture"),
        ("org.argvus.Backup", "org.argvus.Backup"),
        ("argvus-weather", ""),
    ):
        (apps / f"{app_id}.desktop").write_text(
            f"[Desktop Entry]\nType=Application\nName={app_id}\nIcon={app_id}\n"
            f"StartupWMClass={startup}\nExec=/usr/bin/touch {marker}\n"
        )

    runtime = tmp_path / "runtime"
    runtime.mkdir(mode=0o700)
    config = tmp_path / "dock.json"
    config.write_text('{"pins":["org.example.EditorExtra","org.example.Editor","org.example.Removed"]}')
    source = tmp_path / "shell.qml"
    source.write_text("""
import QtQuick
import Quickshell
import Quickshell.Io
import "./dock"

ShellRoot {
    property bool removing: false
    Process {
        id: removeEntry
        command: ["/usr/bin/rm", Qt.resolvedUrl("data/applications/org.example.Editor.desktop").toString().slice(7)]
    }
    Dock { id: dock; presentation: ({}); configPath: Qt.resolvedUrl("dock.json").toString().slice(7) }
    Timer {
        interval: 20
        running: true
        repeat: true
        onTriggered: {
            if (dock.pins.length !== 3) return;
            if (removing) {
                if (DesktopEntries.byId("org.example.Editor")) return;
                // A removed application leaves the Dock but keeps its pin.
                if (dock.applicationCount !== 1 || dock.pins[1] !== "org.example.Editor") {
                    Qt.exit(4);
                    return;
                }
                dock.launch("org.example.Editor");
                console.log("Dock fixture passed");
                Qt.quit();
                return;
            }
            const editor = dock.desktopEntry("EditorFixture");
            const other = dock.desktopEntry("EditorFixtureExtra");
            if (editor?.id !== "org.example.Editor" || other?.id !== "org.example.EditorExtra"
                || dock.desktopEntry("AmbiguousFixture") || dock.desktopEntry("org.example.Removed")
                || dock.pins.join(",") !== "org.example.EditorExtra,org.example.Editor,org.example.Removed") {
                Qt.exit(2);
                return;
            }
            // Terminal windows of ARGVUS applications use classes no entry declares.
            for (const [window, id] of [["argvus-backup-tui", "org.argvus.Backup"], ["argvus-weather-tui", "argvus-weather"]]) {
                const entry = dock.desktopEntry(window);
                if (entry?.id !== id || entry.icon !== id) {
                    Qt.exit(5);
                    return;
                }
            }
            dock.snapshot = {windows: [{address: "0x1", app_id: "ChangedClass",
                initial_class: "EditorFixture"}]};
            if (dock.applicationCount !== 2 || dock.runningOrder.join(",") !== "desktop:org.example.Editor") {
                Qt.exit(3);
                return;
            }
            dock.launch("org.example.Editor");
            dock.snapshot = {};
            removing = true;
            removeEntry.running = true;
        }
    }
}
""")
    env = dict(os.environ, QT_QPA_PLATFORM="offscreen", XDG_RUNTIME_DIR=str(runtime),
               XDG_DATA_HOME=str(tmp_path / "data"), XDG_DATA_DIRS=str(tmp_path / "empty"),
               XDG_CONFIG_HOME=str(tmp_path / "config"), XDG_CACHE_HOME=str(tmp_path / "cache"),
               PATH=str(tmp_path / "bin"))
    # Let the Dock's window watcher exit harmlessly in the fixture.
    (tmp_path / "bin").mkdir()
    argvus = tmp_path / "bin/argvus"
    argvus.write_text("#!/bin/sh\nexit 0\n")
    argvus.chmod(0o755)
    entry = apps / "org.example.Editor.desktop"
    original = entry.read_text()
    for _ in range(2):
        entry.write_text(original)
        result = subprocess.run([qs, "-p", str(source)], env=env, capture_output=True,
                                text=True, timeout=10)
        assert result.returncode == 0 and "Dock fixture passed" in result.stdout + result.stderr, result.stdout + result.stderr
    assert marker.exists()
