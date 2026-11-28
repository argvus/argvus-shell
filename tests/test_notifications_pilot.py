"""Opt-in pilot smoke test with its own Wayland compositor, bus and Dunst."""

from contextlib import ExitStack, contextmanager
import json
import os
from pathlib import Path
import shutil
import signal
import subprocess
import tempfile
import time
import unittest


QML = Path(__file__).resolve().parents[1] / "src/usr/share/argvus/shell/qml"
PILOT_BINARY = os.environ.get("ARGVUS_TEST_NOTIFICATIONS_BINARY")
COMMANDS = ("Hyprland", "hyprctl", "qs", "grim", "dbus-daemon", "dunst", "dunstctl", "notify-send")


@contextmanager
def process(arguments, env, log):
    with log.open("w") as output:
        child = subprocess.Popen(arguments, env=env, stdout=output, stderr=output,
                                 start_new_session=True)
        try:
            yield child
        finally:
            if child.poll() is None:
                child.terminate()
                try:
                    child.wait(timeout=3)
                except subprocess.TimeoutExpired:
                    os.killpg(child.pid, signal.SIGKILL)
                    child.wait(timeout=3)


@unittest.skipUnless(
    PILOT_BINARY and os.environ.get("WAYLAND_DISPLAY") and all(map(shutil.which, COMMANDS)),
    "requires ARGVUS_TEST_NOTIFICATIONS_BINARY, installed Dunst and a parent Wayland session",
)
class NotificationsPilotTest(unittest.TestCase):
    def wait_for(self, condition, description):
        deadline = time.monotonic() + 12
        while time.monotonic() < deadline:
            try:
                value = condition()
                if value:
                    return value
            except (OSError, subprocess.SubprocessError, ValueError):
                pass
            time.sleep(0.05)
        self.fail(description)

    def test_two_outputs_and_dunst_recovery(self):
        Path("/tmp/argvus").mkdir(exist_ok=True)
        # Hyprland's instance socket must fit inside sockaddr_un.sun_path.
        with tempfile.TemporaryDirectory(dir="/tmp/argvus") as temp:
            self.check_pilot(Path(temp))

    def check_pilot(self, root):
        parent = Path(os.environ["XDG_RUNTIME_DIR"]) / os.environ["WAYLAND_DISPLAY"]
        runtime = root / "argvus/bars"
        runtime.mkdir(parents=True)
        bin_dir = root / "bin"
        bin_dir.mkdir()
        (bin_dir / "argvus").write_text(r"""#!/bin/sh
case "$1 $2 $3" in
    "notifications taskbar --follow")
        printf '%s\n' "$$" >>"$XDG_RUNTIME_DIR/streams"
        if [ -f "$XDG_RUNTIME_DIR/old-cli" ]; then exit 2; fi
        ;;
    "notifications status ")
        printf '%s\n' "$$" >>"$XDG_RUNTIME_DIR/polls"
        if [ -f "$XDG_RUNTIME_DIR/slow-poll" ]; then
            sleep 1
            printf '%s\n' dnd=true
            exit 0
        fi
        ;;
esac
exec "$ARGVUS_TEST_NOTIFICATIONS_BINARY" "$@"
""")
        (bin_dir / "argvus").chmod(0o755)
        env = dict(os.environ, WAYLAND_DISPLAY=str(parent), XDG_RUNTIME_DIR=str(root),
                   HOME=str(root), XDG_CONFIG_HOME=str(root / "config"),
                   ARGVUS_CONFIG_HOME=str(root / "config"), XDG_CACHE_HOME=str(root / "cache"),
                   XDG_STATE_HOME=str(root / "state"), QT_QPA_PLATFORM="wayland",
                   QT_QPA_PLATFORMTHEME="", QT_QUICK_BACKEND="software",
                   DBUS_SESSION_BUS_ADDRESS=f"unix:path={root}/bus",
                   DBUS_SYSTEM_BUS_ADDRESS=f"unix:path={root}/no-system-bus",
                   PATH=f"{bin_dir}:{os.environ['PATH']}")
        env.pop("HYPRLAND_INSTANCE_SIGNATURE", None)
        env.pop("ARGVUS_COMMANDS_DIR", None)
        env.pop("DISPLAY", None)

        def call(*args):
            return subprocess.check_output(args, env=env, text=True, timeout=4, stderr=subprocess.PIPE)

        bus = root / "dbus.conf"
        bus.write_text(f"""<busconfig><type>session</type><listen>unix:path={root}/bus</listen>
<policy context="default"><allow send_destination="*"/><allow receive_sender="*"/><allow own="*"/></policy>
</busconfig>""")
        hypr = root / "hyprland.lua"
        hypr.write_text(
            'hl.monitor({ output = "", mode = "preferred", position = "auto", scale = 1 })\n'
            'hl.config({ animations = { enabled = false } })\n'
        )
        dunst_config = root / "dunstrc"
        dunst_config.write_text("[global]\nforce_xwayland = false\nhistory_length = 20\n")
        qml = root / "qml"
        shutil.copytree(QML, qml)
        taskbar = qml / "taskbar" / "Taskbar.qml"
        taskbar.write_text(taskbar.read_text().rstrip().removesuffix("}") + """
    IpcHandler {
        target: "notificationPilot"
        function status(): string {
            return root.indicators.notifications?.status ?? "";
        }
    }
}
""")
        qs = ["qs", "-p", str(qml / "shell.qml")]

        def indicator_status():
            return call(*qs, "ipc", "call", "notificationPilot", "status").strip()

        def with_dunst():
            return process(["dunst", "-config", str(dunst_config)], env, root / "dunst.log")

        def publish(enabled=True, expanded=True, rounded=False):
            keys = ("launcher mode ai_agents removable_devices recording bluetooth clipboard "
                    "audio_input audio_output keep_awake update_status power_profile keyboard_layout "
                    "battery memory cpu cpu_temperature gpu_temperature focus date audio_player tray "
                    "clock network")
            icons = {key + "_enabled": False for key in keys.split()}
            icons["notifications_enabled"] = enabled
            snapshot = json.dumps({"taskbar": {
                "position": "top", "height": 32, "foreground": "#ff00ff", "background": "#102030",
                "animations": False, "utilityExpanded": expanded, "radius": 8 if rounded else 0,
                "marginTop": 4 if rounded else 0, "icons": icons,
            }})
            next_file = runtime / ".presentation"
            next_file.write_text(snapshot)
            next_file.replace(runtime / "presentation.json")
            self.wait_for(lambda: call(*qs, "ipc", "call", "bars", "hasPresentation", snapshot)
                          .strip() == "true", "notification presentation did not apply")

        def count(name):
            path = root / name
            return len(path.read_text().splitlines()) if path.exists() else 0

        def stream_pid():
            return int((root / "streams").read_text().splitlines()[-1])

        def alive(pid):
            return Path(f"/proc/{pid}").exists()

        def layers():
            return json.loads(call("hyprctl", "-j", "layers"))

        def panel_outputs():
            return [
                name for name, screen in layers().items()
                if any(layer["namespace"] == "argvus-taskbar"
                       for band in screen["levels"].values() for layer in band)
            ]

        def top_pixels(output):
            ppm = subprocess.check_output(["grim", "-o", output, "-t", "ppm", "-"],
                                          env=env, timeout=3)
            _, dimensions, _, pixels = ppm.split(b"\n", 3)
            width = int(dimensions.split()[0])
            # Compare foreground ink in the indicator area. Backgrounds and
            # window titles can change when the nested host surface gains focus.
            return tuple(
                index for y in range(48) for x in range(width // 2, width)
                if (pixels[index := (y * width + x) * 3] > 175
                    and pixels[index + 1] < 90 and pixels[index + 2] > 175)
            )

        with ExitStack() as stack:
            stack.enter_context(process(["dbus-daemon", "--nofork", "--config-file", str(bus)],
                                        env, root / "bus.log"))
            self.wait_for(lambda: (root / "bus").is_socket(), "private bus did not start")
            compositor = stack.enter_context(
                process(["Hyprland", "-c", str(hypr)], env, root / "hyprland.log")
            )
            def compositor_ready():
                if compositor.poll() is not None:
                    self.fail((root / "hyprland.log").read_text())
                return (any(path.is_socket() for path in root.glob("wayland-*"))
                        and any(root.glob("hypr/*/.socket.sock")))
            self.wait_for(compositor_ready, "nested compositor did not start")
            env["WAYLAND_DISPLAY"] = next(path.name for path in root.glob("wayland-*") if path.is_socket())
            env["HYPRLAND_INSTANCE_SIGNATURE"] = next(root.glob("hypr/*/.socket.sock")).parent.name
            call("hyprctl", "output", "create", "headless")

            with with_dunst() as dunst:
                self.wait_for(lambda: call("dunstctl", "is-paused").strip() == "false",
                              "private Dunst did not acquire its bus name")
                stack.enter_context(process(qs, env, root / "shell.log"))
                # Start the surface only after publishing the icon selection.
                publish()
                (runtime / "taskbar.active").write_text("enabled\n")
                outputs = self.wait_for(lambda: panel_outputs() if len(panel_outputs()) >= 2 else [],
                                        "taskbar did not appear on both outputs")
                self.wait_for(lambda: count("streams") == 1, "notification stream did not start")
                pid = stream_pid()

                # A pair of visual transitions proves the actual Dunst signals
                # and excludes the initial placeholder from the comparison.
                call("dunstctl", "set-paused", "true")
                self.wait_for(lambda: indicator_status() == "dnd", "Dunst D-Bus signal was missed")
                self.wait_for(lambda: all(top_pixels(name) for name in outputs), "paused glyph absent")
                paused = {name: top_pixels(name) for name in outputs}
                dunst.send_signal(signal.SIGUSR2)
                self.wait_for(lambda: indicator_status() == "enabled", "Dunst SIGUSR2 was missed")
                self.wait_for(lambda: all(top_pixels(name) != paused[name] for name in outputs),
                              "Dunst SIGUSR2 did not update both indicators")
                enabled = {name: top_pixels(name) for name in outputs}
                dunst.send_signal(signal.SIGUSR1)
                self.wait_for(lambda: indicator_status() == "dnd", "Dunst SIGUSR1 was missed")
                self.wait_for(lambda: all(top_pixels(name) == paused[name] for name in outputs),
                              "Dunst SIGUSR1 did not restore both paused glyphs")
                self.assertNotEqual(paused, enabled)

                call("argvus", "notifications", "dnd", "toggle")
                self.wait_for(lambda: indicator_status() == "enabled", "DND toggle was missed")
                self.wait_for(lambda: all(top_pixels(name) == enabled[name] for name in outputs),
                              "the existing toggle did not update both indicators")
                call("notify-send", "ARGVUS test notification")
                call("dunstctl", "close-all")
                self.assertIn("ARGVUS test notification", call("dunstctl", "history"))
                publish(expanded=False, rounded=True)
                self.assertTrue(alive(pid))
                call(*qs, "ipc", "call", "taskbar", "toggle")
                self.wait_for(lambda: not panel_outputs(), "taskbar did not temporarily hide")
                call("dunstctl", "set-paused", "true")
                self.assertTrue(alive(pid))
                call(*qs, "ipc", "call", "taskbar", "toggle")
                publish(rounded=True)
                call("dunstctl", "reload", str(dunst_config))
                self.wait_for(lambda: indicator_status() == "enabled", "Dunst reload did not update the indicator")
                self.assertEqual(count("streams"), 1)
                time.sleep(2.15)
                self.assertEqual(count("polls"), 0)

            self.wait_for(lambda: count("polls") >= 2, "fallback did not poll after owner loss")
            (root / "slow-poll").touch()
            before = count("polls")
            self.wait_for(lambda: count("polls") > before, "fallback did not start an in-flight poll")
            with with_dunst():
                self.wait_for(lambda: call("dunstctl", "is-paused").strip() == "false",
                              "private Dunst did not recover")
                call("argvus", "notifications", "dnd", "restore")
                polls = count("polls")
                time.sleep(2.15)
                self.assertEqual(count("polls"), polls, "fallback polled after Dunst recovered")
                self.assertEqual(indicator_status(), "enabled",
                                 "an old fallback response replaced the recovered snapshot")
                (root / "slow-poll").unlink()
                publish(enabled=False)
                self.wait_for(lambda: not alive(pid), "disabled indicator left its stream running")
                (root / "old-cli").touch()
                publish()
                self.wait_for(lambda: count("polls") >= polls + 2, "old dispatcher did not fall back")
                self.assertEqual(count("streams"), 2, "old dispatcher was retried")
                (root / "old-cli").unlink()
                (qml / "shell.qml").write_text((qml / "shell.qml").read_text() + "\n")
                self.wait_for(lambda: count("streams") == 3, "reload did not create a new stream")
                pid = stream_pid()
                (runtime / "taskbar.active").unlink()
                self.wait_for(lambda: not alive(pid), "unloaded surface left its stream running")

            self.assertNotIn("TypeError", (root / "shell.log").read_text())
