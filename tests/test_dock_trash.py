"""Dock trash and docklet windows, with a stand-in for GIO: no real trash is touched."""

import os
from pathlib import Path
import shutil
import subprocess

import pytest


DOCK = Path(__file__).resolve().parents[1] / "src/usr/share/argvus/shell/qml/dock"

GIO = """#!/bin/sh
printf '%s\\n' "$*" >>"$FIXTURE/gio.calls"
case "$1 $2" in
"info -a") printf 'uri: trash:///\\n  trash::item-count: %s\\n' "$(/usr/bin/cat "$FIXTURE/count")" ;;
"monitor trash:///") exec /usr/bin/tail -n 0 -f "$FIXTURE/events" ;;
"trash --empty") echo 0 >"$FIXTURE/count" ;;
esac
"""

# The window service stays connected; the fixture sets the snapshots itself.
ARGVUS = """#!/bin/sh
[ "$1 $2" = "windows watch" ] && exec /usr/bin/sleep 30
exit 0
"""

SHELL = """
import QtQuick
import Quickshell
import Quickshell.Io
import "./dock"

ShellRoot {
    id: shell
    property int step: 0
    property var trash: null
    function expect(condition: bool, code: int): void { if (!condition) Qt.exit(code) }
    function key(index: int): string { return dock.lastItems[index]?.key ?? "" }
    readonly property string home: Quickshell.env("FIXTURE") + "/"
    Dock { id: dock; presentation: ({}); configPath: shell.home + "dock.json" }
    Process { id: fill; command: ["/bin/sh", "-c", "echo 3 >" + shell.home + "count; echo changed >>" + shell.home + "events"] }
    Timer { interval: 9000; running: true; onTriggered: Qt.exit(20 + shell.step) }
    Timer {
        interval: 50
        running: true
        repeat: true
        onTriggered: {
            const icon = dock.lastItems.find(item => item.key === "docklet:trash")?.icon;
            if (step === 0 && icon?.endsWith("/icons/trash.svg")) {
                // One icon for each docklet and its window; the trash stays last.
                dock.snapshot = {floating: true, windows: ["argvus-clipboard-tui", "firefox"].map(id =>
                    ({address: id, app_id: id, initial_class: id}))};
                expect(dock.lastItems.map(item => item.key).join(",") === "firefox,docklet:clipboard,docklet:trash", 2);
                expect(dock.lastItems[1].windows.length === 1, 3);
                expect(dock.globalApps.get("docklet:clipboard").length === 1, 4);
                step = 1;
                settle.start();
            } else if (step === 2 && icon?.endsWith("/icons/trash-full.svg")) {
                step = 3;
                dock.launch("docklet:trash");
                dock.emptyTrashForTest();
            } else if (step === 3 && icon?.endsWith("/icons/trash.svg")) {
                step = 4;
                dock.preferences = {docklets: ["clipboard"]};
                expect(!dock.lastItems.some(item => item.key === "docklet:trash"), 5);
                dock.preferences = {docklets: []};
                expect(dock.lastItems.map(item => item.key).join(",") === "argvus-clipboard-tui,firefox", 6);
                finish.start();
            }
        }
    }
    // The monitor needs a moment before it can report a change.
    Timer { id: settle; interval: 500; onTriggered: { shell.step = 2; fill.running = true } }
    Timer { id: finish; interval: 500; onTriggered: { console.log("Dock trash fixture passed"); Qt.quit() } }
}
"""


@pytest.mark.parametrize("has_files", [True, False])
def test_trash_state_and_docklet_windows(tmp_path, has_files):
    qs = shutil.which("qs")
    if qs is None:
        pytest.skip("Quickshell is unavailable")
    shutil.copytree(DOCK, tmp_path / "dock")
    shutil.copytree(DOCK.parent / "control-panel", tmp_path / "control-panel")
    # Offscreen Qt has no PanelWindow backend. Keep the Dock controller.
    controller = tmp_path / "dock/Dock.qml"
    source = controller.read_text().split("\n    Variants {", 1)[0]
    controller.write_text(source + "\n    function emptyTrashForTest(): void { trash.empty() }\n}\n")
    (tmp_path / "dock.json").write_text('{"docklets":["trash","clipboard"]}')
    (tmp_path / "count").write_text("0\n")
    (tmp_path / "events").touch()
    (tmp_path / "shell.qml").write_text(SHELL)
    commands = {"gio": GIO, "argvus": ARGVUS, "sh": '#!/bin/sh\nexec /bin/sh "$@"\n'}
    if has_files:
        commands["argvus-files"] = '#!/bin/sh\necho "$*" >"$FIXTURE/files.calls"\n'
    (tmp_path / "bin").mkdir()
    for name, content in commands.items():
        path = tmp_path / "bin" / name
        path.write_text(content)
        path.chmod(0o755)
    (tmp_path / "runtime").mkdir(mode=0o700)
    env = dict(os.environ, QT_QPA_PLATFORM="offscreen", FIXTURE=str(tmp_path),
               XDG_RUNTIME_DIR=str(tmp_path / "runtime"), XDG_DATA_HOME=str(tmp_path / "data"),
               XDG_DATA_DIRS=str(tmp_path / "empty"), XDG_CONFIG_HOME=str(tmp_path / "config"),
               XDG_CACHE_HOME=str(tmp_path / "cache"), PATH=str(tmp_path / "bin"))
    result = subprocess.run([qs, "-p", str(tmp_path / "shell.qml")], env=env,
                            capture_output=True, text=True, timeout=15)
    output = result.stdout + result.stderr
    assert result.returncode == 0 and "Dock trash fixture passed" in output, output
    calls = (tmp_path / "gio.calls").read_text().splitlines()
    assert calls.count("trash --empty") == 1
    if has_files:
        assert (tmp_path / "files.calls").read_text() == "trash:///\n"
    assert ("open trash:///" in calls) is not has_files


def test_emptying_goes_through_the_prompt():
    dock = (DOCK / "Dock.qml").read_text()
    assert dock.count("trash.empty()") == 1
    assert "onAccepted: trash.empty()" in dock
    assert "cancel.forceActiveFocus()" in (DOCK / "DockTrashPrompt.qml").read_text().split("function open()", 1)[1].split("\n", 1)[0]
