"""Exercise the QML recording source without an active desktop surface."""

from contextlib import ExitStack
import json
import os
from pathlib import Path
import shutil
import signal
import subprocess
import sys
import tempfile
import time
import unittest

from test_notifications_pilot import process

QML = Path(__file__).resolve().parents[1] / "src/usr/share/argvus/shell/qml"


@unittest.skipUnless(shutil.which("qs") and shutil.which("dbus-run-session"),
                     "requires Quickshell and dbus-run-session")
class RecordingSourceTest(unittest.TestCase):
    def test_fallback_and_stale_results(self):
        self.exercise(old_binary=False)

    def test_old_cli_keeps_legacy_cadence(self):
        self.exercise(old_binary=True)

    def exercise(self, old_binary):
        Path("/tmp/argvus").mkdir(exist_ok=True)
        with tempfile.TemporaryDirectory(dir="/tmp/argvus") as directory:
            root = Path(directory)
            runtime = root / "runtime"
            runtime.mkdir(mode=0o700)
            shutil.copyfile(QML / "taskbar/TaskbarRecordingSource.qml", root / "TaskbarRecordingSource.qml")
            mock = root / "mock.py"
            mock.write_text("""
import json, sys, time
from pathlib import Path

operation, directory = sys.argv[1:]
root = Path(directory)

def emit(state):
    print(json.dumps(dict(text=state, tooltip=state, **{'class': state})), flush=True)

with (root / operation).open('a') as log:
    print(time.monotonic(), file=log)

if operation == 'legacy':
    if (root / 'slow').exists():
        time.sleep(0.7)
    emit('stopped')
    raise SystemExit
if (root / 'old').exists():
    raise SystemExit(2)
emit('recording')
while not (root / 'fail').exists():
    time.sleep(0.01)
print('{"fallback":true}', flush=True)
while not (root / 'recover').exists():
    time.sleep(0.01)
emit('paused')
while True:
    time.sleep(1)
""")
            if old_binary:
                (root / "old").touch()
            else:
                (root / "slow").touch()
            config = root / "shell.qml"
            command = [sys.executable, str(mock)]
            config.write_text(f"""
import Quickshell
ShellRoot {{
    TaskbarRecordingSource {{
        command: {json.dumps(command + ["stream", directory])}
        fallbackCommand: {json.dumps(command + ["legacy", directory])}
        onStatusReceived: line => console.log("RECORDING_TEST " + JSON.parse(line).class)
    }}
}}
""")
            env = dict(os.environ, QT_QPA_PLATFORM="offscreen", XDG_RUNTIME_DIR=str(runtime),
                       XDG_CACHE_HOME=str(root / "cache"), XDG_CONFIG_HOME=str(root / "config"))
            bus = root / "bus.conf"
            bus.write_text(f"""<busconfig><type>session</type><listen>unix:path={root}/bus</listen>
<policy context="default"><allow send_destination="*"/><allow receive_sender="*"/><allow own="*"/></policy>
</busconfig>""")
            with (root / "output").open("w") as log:
                child = subprocess.Popen(
                    ["dbus-run-session", f"--config-file={bus}", "--", "qs", "-p", str(config), "--no-duplicate"],
                    env=env, stdout=log, stderr=subprocess.STDOUT, start_new_session=True,
                )
                try:
                    self.check(root, old_binary)
                finally:
                    os.killpg(child.pid, signal.SIGTERM)
                    child.wait(timeout=5)

    def check(self, root, old_binary):
        def contents(name):
            path = root / name
            return path.read_text() if path.exists() else ""

        def wait_for(condition):
            deadline = time.monotonic() + 8
            while time.monotonic() < deadline:
                if condition():
                    return
                time.sleep(0.02)
            self.fail(contents("output"))

        if old_binary:
            wait_for(lambda: len(contents("legacy").splitlines()) >= 3)
            calls = list(map(float, contents("legacy").splitlines()))
            self.assertTrue(all(0.8 <= b - a <= 1.2 for a, b in zip(calls, calls[1:])), calls)
            self.assertIn("RECORDING_TEST stopped", contents("output"))
        else:
            wait_for(lambda: "RECORDING_TEST recording" in contents("output"))
            time.sleep(1.1)
            self.assertEqual(contents("legacy"), "")
            (root / "fail").touch()
            wait_for(lambda: bool(contents("legacy")))
            (root / "recover").touch()
            wait_for(lambda: "RECORDING_TEST paused" in contents("output"))
            time.sleep(1.2)
            self.assertNotIn("RECORDING_TEST stopped", contents("output"))
            self.assertEqual(len(contents("legacy").splitlines()), 1)
        self.assertEqual(len(contents("stream").splitlines()), 1)


    @unittest.skipUnless(
        os.environ.get("ARGVUS_TEST_RECORDING_NESTED") == "1"
        and os.environ.get("WAYLAND_DISPLAY")
        and all(map(shutil.which, ("Hyprland", "hyprctl", "grim", "dbus-daemon"))),
        "requires an opt-in parent Wayland session and nested Hyprland tools",
    )
    def test_one_source_for_two_outputs(self):
        Path("/tmp/argvus").mkdir(exist_ok=True)
        with tempfile.TemporaryDirectory(dir="/tmp/argvus") as directory:
            self.check_outputs(Path(directory))

    def check_outputs(self, root):
        runtime = root / "argvus/bars"
        runtime.mkdir(parents=True)
        bin_dir = root / "bin"
        bin_dir.mkdir()
        program = bin_dir / "argvus"
        program.write_text("""#!/bin/sh
if [ "$*" = 'hypr-screenshot status --taskbar --follow' ]; then
    echo "$$" >>"$XDG_RUNTIME_DIR/streams"
    echo '{"text":"","tooltip":"Recording","class":"recording"}'
    while [ ! -f "$XDG_RUNTIME_DIR/pause" ]; do sleep 0.05; done
    echo '{"text":"","tooltip":"Paused","class":"paused"}'
    exec sleep infinity
fi
exit 1
""")
        program.chmod(0o755)
        env = dict(os.environ, HOME=str(root), XDG_RUNTIME_DIR=str(root),
                   XDG_CONFIG_HOME=str(root / "config"), XDG_CACHE_HOME=str(root / "cache"),
                   XDG_STATE_HOME=str(root / "state"), QT_QPA_PLATFORM="wayland",
                   QT_QPA_PLATFORMTHEME="", QT_QUICK_BACKEND="software",
                   WAYLAND_DISPLAY=str(Path(os.environ["XDG_RUNTIME_DIR"]) / os.environ["WAYLAND_DISPLAY"]),
                   DBUS_SESSION_BUS_ADDRESS=f"unix:path={root}/bus",
                   DBUS_SYSTEM_BUS_ADDRESS=f"unix:path={root}/nonexistent",
                   PATH=f"{bin_dir}:{os.environ['PATH']}")
        env.pop("HYPRLAND_INSTANCE_SIGNATURE", None)
        env.pop("DISPLAY", None)
        bus = root / "bus.conf"
        bus.write_text(f"""<busconfig><type>session</type><listen>unix:path={root}/bus</listen>
<policy context="default"><allow send_destination="*"/><allow receive_sender="*"/><allow own="*"/></policy>
</busconfig>""")
        hypr = root / "hyprland.lua"
        hypr.write_text('hl.monitor({ output = "", mode = "preferred", position = "auto", scale = 1 })\n')
        qml = root / "qml"
        shutil.copytree(QML, qml)
        taskbar = qml / "taskbar" / "Taskbar.qml"
        taskbar.write_text(taskbar.read_text().rstrip().removesuffix("}") + """
    IpcHandler {
        target: "recordingTest"
        function status(): string {
            return root.indicators.recording?.status ?? "";
        }
    }
}
""")
        qs = ["qs", "-p", str(qml / "shell.qml")]

        def call(*arguments):
            return subprocess.check_output(arguments, env=env, text=True, timeout=3,
                                           stderr=subprocess.DEVNULL)

        def wait_for(condition, description):
            deadline = time.monotonic() + 10
            while time.monotonic() < deadline:
                try:
                    value = condition()
                    if value:
                        return value
                except (OSError, ValueError, subprocess.SubprocessError):
                    pass
                time.sleep(0.05)
            logs = [path.read_text()[-3000:] for path in root.glob("*.log")]
            self.fail(f"{description}: {logs}")

        def scoped_outputs():
            layers = json.loads(call("hyprctl", "-j", "layers"))
            outputs = [
                name for name, screen in layers.items()
                if any(layer["namespace"] == "argvus-taskbar"
                       for band in screen["levels"].values() for layer in band)
            ]
            return outputs if len(outputs) == 2 else []

        def glyph(output, paused=False):
            ppm = subprocess.check_output(["grim", "-o", output, "-t", "ppm", "-"],
                                          env=env, timeout=3)
            _, dimensions, _, pixels = ppm.split(b"\n", 3)
            width = int(dimensions.split()[0])
            return tuple(
                index for y in range(48) for x in range(width // 2, width)
                if (pixels[index := (y * width + x) * 3] > 175
                    and (pixels[index + 1] > 175 and pixels[index + 2] < 90 if paused
                         else pixels[index + 1] < 90 and pixels[index + 2] > 175))
            )

        with ExitStack() as stack:
            stack.enter_context(process(["dbus-daemon", "--nofork", "--config-file", str(bus)],
                                        env, root / "bus.log"))
            wait_for(lambda: (root / "bus").is_socket(), "private bus not ready")
            stack.enter_context(process(["Hyprland", "-c", str(hypr)], env, root / "hyprland.log"))
            socket = wait_for(lambda: next(iter(root.glob("hypr/*/.socket.sock")), None),
                              "nested compositor not ready")
            env["HYPRLAND_INSTANCE_SIGNATURE"] = socket.parent.name
            env["WAYLAND_DISPLAY"] = wait_for(lambda: next((p.name for p in root.glob("wayland-*")
                                                          if p.is_socket()), None),
                                             "nested Wayland socket not ready")
            call("hyprctl", "output", "create", "headless")
            keys = ("launcher mode ai_agents notifications removable_devices bluetooth clipboard "
                    "audio_input audio_output keep_awake update_status power_profile keyboard_layout "
                    "battery memory cpu cpu_temperature gpu_temperature focus date audio_player tray "
                    "clock network")
            icons = {key + "_enabled": False for key in keys.split()}
            def publish(expanded=True, enabled=True):
                icons["recording_enabled"] = enabled
                snapshot = json.dumps({"taskbar": {
                    "position": "top", "height": 32, "danger": "#ff00ff", "paused": "#ffff00",
                    "background": "#102030", "animations": False, "utilityExpanded": expanded,
                    "icons": icons,
                }})
                update = runtime / ".presentation"
                update.write_text(snapshot)
                update.replace(runtime / "presentation.json")
                return snapshot

            publish()
            (runtime / "taskbar.active").write_text("enabled\n")
            stack.enter_context(process(qs, env, root / "shell.log"))
            outputs = wait_for(scoped_outputs, "taskbar not present on both outputs")
            wait_for(lambda: call(*qs, "ipc", "call", "recordingTest", "status").strip() == "recording",
                     "initial status missing")
            wait_for(lambda: all(glyph(output) for output in outputs), "recording glyph missing")
            (root / "pause").touch()
            wait_for(lambda: call(*qs, "ipc", "call", "recordingTest", "status").strip() == "paused",
                     "pause status missing")
            wait_for(lambda: all(glyph(output, paused=True) for output in outputs),
                     "pause did not render on both outputs")
            streams = (root / "streams").read_text().splitlines()
            self.assertEqual(len(streams), 1)
            collapsed = publish(expanded=False)
            wait_for(lambda: call(*qs, "ipc", "call", "bars", "hasPresentation", collapsed).strip() == "true",
                     "collapsed presentation did not apply")
            self.assertTrue(Path("/proc", streams[0]).exists())
            publish(enabled=False)
            wait_for(lambda: not Path("/proc", streams[0]).exists(), "stream survived indicator disable")
            publish()
            wait_for(lambda: len((root / "streams").read_text().splitlines()) == 2,
                     "indicator did not start a new stream")
            second = (root / "streams").read_text().splitlines()[-1]
            wait_for(lambda: all(glyph(output, paused=True) for output in outputs),
                     "re-enabled indicator did not render its current state")
            (runtime / "taskbar.active").write_text("disabled\n")
            wait_for(lambda: not Path("/proc", second).exists(), "stream survived surface unload")
