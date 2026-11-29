"""Opt-in test of the shared bars in a nested Hyprland session."""

import json
import os
from pathlib import Path
import shutil
import subprocess
import tempfile
import time
import unittest


SHELL = Path(__file__).resolve().parents[1] / "src/usr/share/argvus/shell/qml"
SURFACES = ("taskbar", "widget-telemetry", "dock")


@unittest.skipUnless(
    os.environ.get("ARGVUS_TEST_SHARED_BARS") == "1"
    and os.environ.get("WAYLAND_DISPLAY")
    and all(shutil.which(command) for command in ("Hyprland", "qs", "hyprctl", "dbus-daemon", "grim")),
    "requires ARGVUS_TEST_SHARED_BARS=1 and a parent Wayland session",
)
class SharedShellTest(unittest.TestCase):
    def test_one_process_and_independent_surface_lifecycles(self):
        Path("/tmp/argvus").mkdir(exist_ok=True)
        with tempfile.TemporaryDirectory(dir="/tmp/argvus") as directory:
            self.check_shell(Path(directory))

    @unittest.skipUnless(
        os.environ.get("ARGVUS_TEST_MORPHING_BIN") and shutil.which("wtype"),
        "requires ARGVUS_TEST_MORPHING_BIN and wtype",
    )
    def test_morphing_frontends(self):
        Path("/tmp/argvus").mkdir(exist_ok=True)
        with tempfile.TemporaryDirectory(dir="/tmp/argvus") as directory:
            self.check_shell(Path(directory), self.check_morphing)

    def test_dock_repositions_after_canonical_preferences_change(self):
        Path("/tmp/argvus").mkdir(exist_ok=True)
        with tempfile.TemporaryDirectory(dir="/tmp/argvus") as directory:
            self.check_shell(Path(directory), self.check_dock_position)

    def check_dock_position(self, root, runtime, env):
        settings = root / "config/argvus/config"
        settings.mkdir(parents=True)
        preferences = settings / "dock.json"

        data = root / "data"
        applications = data / "applications"
        applications.mkdir(parents=True)
        svg = data / "dock-motion.svg"
        svg.write_text('<svg xmlns="http://www.w3.org/2000/svg" width="64" height="64"><rect width="64" height="64" fill="#ff00a3"/></svg>')
        launched = root / "dock-launched"
        for name in ("First", "Second"):
            (applications / f"org.example.{name}.desktop").write_text(
                f"[Desktop Entry]\nType=Application\nName={name}\nIcon={svg}\nExec=/usr/bin/touch {launched}\n"
            )
        env = dict(env, XDG_DATA_HOME=str(data))

        def position(edge, policy="always_visible", theme="native"):
            pending = settings / ".dock.json"
            pending.write_text(json.dumps({"position": edge, "visibility": policy, "theme": theme, "icon_size": 48, "pins": ["org.example.First", "org.example.Second"],
                                           "magnification_strength": 1.5, "magnification_radius": 5,
                                           "animation_duration": 80, "activation_size": 16}))
            pending.replace(preferences)

        def layer_y():
            raw = subprocess.check_output(["hyprctl", "-j", "layers"], env=env, text=True, timeout=2)
            return next((layer["y"] for screen in json.loads(raw).values()
                         for level in screen["levels"].values() for layer in level
                         if layer["namespace"] == "argvus-dock"), None)

        position("top")
        (runtime / "window-bar.active").write_text("enabled\n")
        config = ["qs", "-p", str(SHELL)]
        with (root / "shell.log").open("w") as log:
            shell = subprocess.Popen(config, env=env, stdout=log, stderr=log)
            try:
                self.wait_for(lambda: layer_y() == 0)
                def reserved():
                    raw = subprocess.check_output(["hyprctl", "-j", "monitors"], env=env, text=True, timeout=2)
                    return json.loads(raw)[0]["reserved"]

                self.wait_for(lambda: reserved() == [0, 68, 0, 0])
                def pixels():
                    ppm = subprocess.check_output(["grim", "-s", "1", "-t", "ppm", "-"], env=env, timeout=3)
                    return ppm.split(b"\n", 3)[-1].count(b"\xff\x00\xa3")

                def color_at(x, y):
                    ppm = subprocess.check_output(["grim", "-s", "1", "-t", "ppm", "-"], env=env, timeout=3)
                    image = ppm.split(b"\n", 3)[-1]
                    offset = (y * width + x) * 3
                    return tuple(image[offset:offset + 3])

                def magenta_bounds():
                    ppm = subprocess.check_output(["grim", "-s", "1", "-t", "ppm", "-"], env=env, timeout=3)
                    image = ppm.split(b"\n", 3)[-1]
                    xs = []
                    for y in range(height):
                        row = image[y * width * 3:(y + 1) * width * 3]
                        offset = row.find(b"\xff\x00\xa3")
                        while offset >= 0:
                            xs.append(offset // 3)
                            offset = row.find(b"\xff\x00\xa3", offset + 3)
                    return min(xs), max(xs)

                def move(x, y):
                    subprocess.run(["hyprctl", "dispatch", f"hl.dsp.cursor.move({{x={x},y={y}}})"],
                                   env=env, check=True, capture_output=True, timeout=2)

                output = json.loads(subprocess.check_output(["hyprctl", "-j", "monitors"], env=env))[0]
                width = round(output["width"] / output["scale"])
                height = round(output["height"] / output["scale"])
                paths = [
                    ("top", (width // 2, 150), (width // 2, 50), [0, 68, 0, 0]),
                    ("bottom", (width // 2, height - 150), (width // 2, height - 50), [0, 0, 0, 68]),
                    ("left", (150, height // 2), (50, height // 2), [68, 0, 0, 0]),
                    ("right", (width - 150, height // 2), (width - 50, height // 2), [0, 0, 68, 0]),
                ]
                for edge, outside, midpoint, expected in paths:
                    move(*outside)
                    position(edge)
                    self.wait_for(lambda: reserved() == expected)
                    self.wait_for(lambda: 4000 <= pixels() <= 4800)
                    normal = pixels()
                    move(*midpoint)
                    self.wait_for(lambda: pixels() > normal * 1.6)
                    time.sleep(0.12)  # Allow the configured 80 ms transition to finish.
                    stable = pixels()
                    evidence = os.environ.get("ARGVUS_DOCK_MOTION_CAPTURE")
                    if evidence:
                        subprocess.run(["grim", str(Path(evidence) / f"dock-{edge}.png")], check=True, env=env)
                    time.sleep(0.12)
                    self.assertAlmostEqual(pixels(), stable, delta=stable * 0.03)
                    self.assertEqual(reserved(), expected)
                    # Move into the enlarged content beyond the normal 68 px depth.
                    inner_x = midpoint[0] + (24 if edge == "left" else -24 if edge == "right" else 0)
                    inner_y = midpoint[1] + (24 if edge == "top" else -24 if edge == "bottom" else 0)
                    move(inner_x, inner_y)
                    time.sleep(0.12)
                    self.assertAlmostEqual(pixels(), stable, delta=stable * 0.03)
                    move(*outside)
                    self.wait_for(lambda: abs(pixels() - normal) <= normal * 0.05)
                subprocess.run(config + ["ipc", "call", "dock", "focus"], check=True, env=env, timeout=2)
                if shutil.which("wtype"):
                    def leftmost_icon_pixel():
                        ppm = subprocess.check_output(["grim", "-s", "1", "-t", "ppm", "-"], env=env, timeout=3)
                        image = ppm.split(b"\n", 3)[-1]
                        return min(
                            (x for x in range(width - 104, width)
                             if any(image[(y * width + x) * 3:(y * width + x + 1) * 3] == b"\xff\x00\xa3"
                                    for y in range(height // 2 - 70, height // 2 + 70))),
                            default=width,
                        )

                    resting_edge = leftmost_icon_pixel()
                    subprocess.run(["wtype", "-k", "Return"], check=True, env=env, timeout=3)
                    self.wait_for(lambda: leftmost_icon_pixel() < resting_edge - 3)
                    self.wait_for(launched.exists)
                    self.wait_for(lambda: leftmost_icon_pixel() == resting_edge)
                    self.assertEqual(reserved(), [0, 0, 68, 0])
                subprocess.run(config + ["ipc", "call", "dock", "settings"], check=True, env=env, timeout=2)
                def settings_open():
                    raw = subprocess.check_output(["hyprctl", "-j", "clients"], env=env, text=True, timeout=2)
                    return any(client["title"] == "ARGVUS Dock Settings" for client in json.loads(raw))
                self.wait_for(settings_open)
                capture = os.environ.get("ARGVUS_DOCK_CAPTURE")
                if capture:
                    subprocess.run(["grim", capture], check=True, env=env)
                position("top")
                self.wait_for(lambda: layer_y() == 0)
                position("bottom")
                self.wait_for(lambda: (y := layer_y()) is not None and y > 0)
                for edge, expected in [("bottom", [0, 0, 0, 68]), ("left", [68, 0, 0, 0]), ("right", [0, 0, 68, 0])]:
                    position(edge)
                    self.wait_for(lambda: reserved() == expected)
                position("bottom")
                self.wait_for(lambda: reserved() == [0, 0, 0, 68])
                move(width // 2, height // 2)
                self.wait_for(lambda: 4000 <= pixels() <= 4800)
                for theme, expected_shelf in (("argvus-dark", (35, 39, 45)), ("argvus-light", (220, 225, 231))):
                    position("bottom", theme=theme)
                    self.wait_for(lambda: 4000 <= pixels() <= 4800)
                    self.wait_for(lambda: max(abs(a - b) for a, b in zip(color_at(width // 2, height - 10), expected_shelf)) < 24)
                    self.assertEqual(reserved(), [0, 0, 0, 68])
                    move(width // 2, height - 40)
                    self.wait_for(lambda: pixels() > 4800)
                    self.wait_for(lambda: all(max(abs(a - b) for a, b in zip(color_at(x, height - 10), expected_shelf)) < 24
                                              for x in magenta_bounds()))
                    shelf_capture = os.environ.get("ARGVUS_DOCK_SHELF_CAPTURE")
                    if shelf_capture:
                        subprocess.run(["grim", str(Path(shelf_capture) / f"{theme}.png")], env=env, check=True)
                    move(width // 2, height // 2)
                    self.wait_for(lambda: 4000 <= pixels() <= 4800)
                    position("bottom")
                    self.wait_for(lambda: 4000 <= pixels() <= 4800)
                (runtime / "presentation.json").write_text(json.dumps({
                    "dock": {"layoutVariant": "spaced", "radius": 8, "marginBottom": 8}
                }))
                self.wait_for(lambda: reserved() == [0, 0, 0, 76])
                for theme, expected_shelf in (("argvus-dark", (35, 39, 45)), ("argvus-light", (220, 225, 231))):
                    position("bottom", theme=theme)
                    self.wait_for(lambda: 4000 <= pixels() <= 4800)
                    self.wait_for(lambda: max(abs(a - b) for a, b in zip(color_at(width // 2, height - 10), expected_shelf)) < 24)
                    self.assertEqual(reserved(), [0, 0, 0, 76])
                    move(width // 2, height - 40)
                    self.wait_for(lambda: pixels() > 4800)
                    self.wait_for(lambda: all(max(abs(a - b) for a, b in zip(color_at(x, height - 10), expected_shelf)) < 24
                                              for x in magenta_bounds()))
                    if shelf_capture:
                        subprocess.run(["grim", str(Path(shelf_capture) / f"{theme}-spaced.png")], env=env, check=True)
                    move(width // 2, height // 2)
                    self.wait_for(lambda: 4000 <= pixels() <= 4800)
                    position("bottom")
                    self.wait_for(lambda: 4000 <= pixels() <= 4800)
                for policy in ["auto_hide", "intelligent_hide"]:
                    position("right", policy)
                    self.wait_for(lambda: reserved() == [0, 0, 0, 0])
            except (AssertionError, subprocess.SubprocessError) as error:
                self.fail(f"{error}\n{(root / 'shell.log').read_text()}")
            finally:
                self.stop(shell)

    @unittest.skipUnless(shutil.which("wtype"), "requires wtype")
    def test_remote_app_activation_uses_existing_window_or_declared_action(self):
        Path("/tmp/argvus").mkdir(exist_ok=True)
        with tempfile.TemporaryDirectory(dir="/tmp/argvus") as directory:
            self.check_shell(Path(directory), self.check_remote_app_activation)

    def check_remote_app_activation(self, root, runtime, env):
        settings = root / "config/argvus/config"
        settings.mkdir(parents=True)
        preferences = settings / "dock.json"
        document = {"pins": ["org.example.Editor"], "all_workspaces": False}
        preferences.write_text(json.dumps(document))
        (runtime / "window-bar.active").write_text("enabled\n")
        applications = root / "data/applications"
        applications.mkdir(parents=True)
        launched = root / "dock-launched"
        new_window = root / "dock-new-window"
        (applications / "org.example.Editor.desktop").write_text(
            f"[Desktop Entry]\nType=Application\nName=Editor\nExec=/usr/bin/touch {launched}\n"
            f"Actions=new-window;\n\n[Desktop Action new-window]\nName=New Window\nExec=/usr/bin/touch {new_window}\n"
        )
        env = dict(env, XDG_DATA_HOME=str(applications.parent))
        config = ["qs", "-p", str(SHELL)]
        addressed = root / "dock-activation"
        incoming = root / "dock-snapshot"
        with (root / "shell.log").open("w+") as log:
            shell = subprocess.Popen(config, env=env, stdout=log, stderr=log)
            def enter():
                subprocess.run(config + ["ipc", "call", "dock", "focus"], check=True, env=env, timeout=5)
                subprocess.run(["wtype", "-s", "200", "-k", "Return"], check=True, env=env, timeout=5)

            try:
                self.wait_for(lambda: b"argvus-dock" in subprocess.check_output(
                    ["hyprctl", "-j", "layers"], env=env, timeout=3))
                for minimized, expected in [(False, "activate"), (True, "restore")]:
                    addressed.unlink(missing_ok=True)
                    snapshot = {"floating": True, "windows": [], "global_windows": [{
                        "address": "0x123", "initial_class": "org.example.Editor",
                        "app_id": "org.example.Editor", "workspace": "2",
                        "output": "fixture-output", "current_workspace": False,
                        "minimized": minimized,
                    }]}
                    pending = incoming.with_suffix(".pending")
                    pending.write_text(json.dumps(snapshot) + "\n")
                    pending.replace(incoming)
                    self.wait_for(lambda: not incoming.exists())
                    enter()
                    self.wait_for(lambda: addressed.exists() and addressed.read_text().strip() == expected)
                    self.assertFalse(launched.exists(), "Remote window must bypass DesktopEntry.execute()")
                document["cross_workspace_activation"] = "new_window"
                preferences.write_text(json.dumps(document))
                enter()
                self.wait_for(new_window.exists)
                self.assertFalse(launched.exists(), "New Window must run the declared desktop action")
            except (AssertionError, subprocess.SubprocessError) as error:
                log.seek(0)
                self.fail(f"{error}\n{log.read()}")
            finally:
                self.stop(shell)

    @unittest.skipUnless(shutil.which("foot") and shutil.which("firefox"), "requires Foot and Firefox")
    def test_real_clients_respect_shared_edge(self):
        with tempfile.TemporaryDirectory(dir="/tmp/argvus") as directory:
            self.check_shell(Path(directory), self.check_real_clients)

    def check_real_clients(self, root, runtime, env):
        def query(kind):
            return json.loads(subprocess.check_output(["hyprctl", "-j", kind], env=env, timeout=3))

        settings = root / "config/argvus/config"
        settings.mkdir(parents=True)
        (settings / "dock.json").write_text(json.dumps({"position": "top", "icon_size": 48, "pins": ["org.example.Pinned"]}))
        (runtime / "taskbar.active").write_text("enabled\n")
        profile = root / "firefox-profile"
        profile.mkdir()
        isolated = dict(env, HOME=str(root), XDG_DATA_HOME=str(root / "data"), MOZ_ENABLE_WAYLAND="1")
        with (root / "client-check.log").open("w") as log:
            shell = subprocess.Popen(["qs", "-p", str(SHELL)], env=isolated, stdout=log, stderr=log)
            processes = []
            try:
                self.wait_for(lambda: query("monitors")[0]["reserved"][1] > 0)
                taskbar = query("monitors")[0]["reserved"][1]
                (runtime / "window-bar.active").write_text("enabled\n")
                self.wait_for(lambda: query("monitors")[0]["reserved"][1] == taskbar + 68)
                for cmd, identity in [(["foot", "--app-id=argvus-dock-test"], "argvus-dock-test"),
                                      (["firefox", "--no-remote", "--profile", str(profile), "about:blank"], "firefox")]:
                    process = subprocess.Popen(cmd, env=isolated, stdout=log, stderr=log)
                    processes.append(process)
                    def client():
                        return next((w for w in query("clients") if identity in w["class"].lower() and w["mapped"]), None)
                    self.wait_for(client)
                    self.assertGreaterEqual(client()["at"][1], taskbar + 68)
                    target = client()["address"]
                    for mode in ["maximized", "fullscreen"]:
                        expression = "hl.dispatch(hl.dsp.window.fullscreen({mode='%s',action='set',window='address:%s'}))" % (mode, target)
                        subprocess.run(["hyprctl", "eval", expression], check=True, env=isolated, stdout=log)
                        self.wait_for(lambda: client()["fullscreen"] == (1 if mode == "maximized" else 2))
                        if mode == "maximized":
                            self.assertGreaterEqual(client()["at"][1], taskbar + 68)
                        else:
                            self.assertEqual(client()["at"][1], 0)
                    self.stop(process)
            finally:
                for process in processes:
                    if process.poll() is None:
                        self.stop(process)
                self.stop(shell)

    def check_shell(self, root, check=None):
        parent = Path(os.environ["XDG_RUNTIME_DIR"]) / os.environ["WAYLAND_DISPLAY"]
        runtime = root / "argvus/bars"
        runtime.mkdir(parents=True)
        config = root / "hyprland.lua"
        scale = float(os.environ.get("ARGVUS_TEST_OUTPUT_SCALE", "1"))
        config.write_text(
            f'hl.monitor({{ output = "", mode = "preferred", position = "auto", scale = {scale} }})\n'
            'hl.config({ animations = { enabled = false } })\n'
        )
        stub = root / "argvus-cli"
        stub.write_text(
            r"""#!/bin/sh
case "$1 $2 $3 $4" in
"windows watch --json ")
    echo '{"floating":true,"position":"top","windows":[],"global_windows":[]}'
    while :; do
        if [ -f "$XDG_RUNTIME_DIR/dock-snapshot" ]; then
            cat "$XDG_RUNTIME_DIR/dock-snapshot"
            rm "$XDG_RUNTIME_DIR/dock-snapshot"
        fi
        sleep 0.1
    done
    ;;
"windows activate "*|"windows restore "*)
    printf '%s\n' "$2" > "$XDG_RUNTIME_DIR/dock-activation"
    ;;
"windows ready  ") touch "$XDG_RUNTIME_DIR/floating-ready" ;;
"widget-telemetry toggle visible ") echo system ;;
"networkctl taskbar --follow ")
    while [ ! -e "$XDG_RUNTIME_DIR/send-network-status" ]; do sleep 0.1; done
    printf '%s\n' '{"text":"󰖩 Network connected","tooltip":"Network connected\nFixture address"}'
    exec sleep 60
    ;;
"widget-telemetry block header system") echo Header ;;
"widget-telemetry block system ")
    touch "$XDG_RUNTIME_DIR/telemetry-collected"
    echo '{"text":"data"}'
    ;;
esac
"""
        )
        stub.chmod(0o755)
        binary_directory = root / "bin"
        binary_directory.mkdir()
        (binary_directory / "argvus").symlink_to(stub)
        env = dict(
            os.environ,
            WAYLAND_DISPLAY=str(parent),
            XDG_RUNTIME_DIR=str(root),
            XDG_CACHE_HOME=str(root / "cache"),
            XDG_CONFIG_HOME=str(root / "config"),
            ARGVUS_CONFIG_HOME=str(root / "config"),
            ARGVUS_SYSTEM_CONFIG=str(SHELL.parents[1]),
            QT_QPA_PLATFORM="wayland",
            QT_QUICK_BACKEND="software",
            QT_QPA_PLATFORMTHEME="generic",
            GTK_A11Y="none",
            PATH=f"{binary_directory}:{os.environ['PATH']}",
        )
        env.pop("HYPRLAND_INSTANCE_SIGNATURE", None)

        with (root / "hyprland.log").open("w") as compositor_log:
            compositor = subprocess.Popen(
                ["Hyprland", "-c", str(config)], env=env,
                stdout=compositor_log, stderr=compositor_log,
            )
            try:
                self.wait_for(lambda: (
                    any(path.is_socket() for path in root.glob("wayland-*"))
                    and any(root.glob("hypr/*/.socket.sock"))
                ))
                env["WAYLAND_DISPLAY"] = next(path.name for path in root.glob("wayland-*") if path.is_socket())
                env["HYPRLAND_INSTANCE_SIGNATURE"] = next(root.glob("hypr/*/.socket.sock")).parent.name
                (check or self.check_surfaces)(root, runtime, env)
            finally:
                self.stop(compositor)

    def check_surfaces(self, root, runtime, env):
        def layers():
            raw = subprocess.check_output(["hyprctl", "-j", "layers"], env=env, text=True, timeout=2, stderr=subprocess.DEVNULL)
            return {
                layer["namespace"]: layer["pid"]
                for screen in json.loads(raw).values()
                for level in screen["levels"].values()
                for layer in level
            }

        def activate(name):
            pending = runtime / ".pending"
            pending.write_text("enabled\n")
            pending.replace(runtime / f"{name}.active")

        config = ["qs", "-p", str(SHELL)]
        with (root / "shell.log").open("w") as log:
            shell = subprocess.Popen(config, env=env, stdout=log, stderr=log)
            try:
                activate("taskbar")
                activate("window-bar")
                activate("control-panel")
                self.wait_for(lambda: all("argvus-" + name in layers() for name in ("taskbar", "dock")))
                self.wait_for(lambda: "argvus-control-panel" in layers())
                self.assertNotIn("argvus-widget-telemetry", layers())
                if os.environ.get("ARGVUS_TEST_SKIP_INDICATOR_CAPTURE") != "1":
                    self.check_indicators(root, runtime, env, config)
                activate("widget-telemetry")
                self.wait_for(lambda: all("argvus-" + name in layers() for name in SURFACES))
                self.assertEqual({layers()["argvus-" + name] for name in SURFACES}, {shell.pid})
                self.wait_for(lambda: (root / "telemetry-collected").exists())
                self.wait_for(lambda: (root / "floating-ready").exists())
                (runtime / "widget-telemetry.active").unlink()
                self.wait_for(lambda: "argvus-widget-telemetry" not in layers())
                (runtime / "control-panel.active").unlink()
                self.wait_for(lambda: "argvus-control-panel" not in layers())
                self.assertEqual(layers()["argvus-taskbar"], shell.pid)
                subprocess.run(config + ["ipc", "call", "taskbar", "toggle"], env=env, check=True)
                self.wait_for(lambda: "argvus-taskbar" not in layers())
                self.assertEqual(layers()["argvus-dock"], shell.pid)
            except (AssertionError, subprocess.SubprocessError) as error:
                self.fail(f"{error}\n{(root / 'shell.log').read_text()}")
            finally:
                self.stop(shell)

    def check_morphing(self, root, runtime, env):
        commands = Path(env["ARGVUS_TEST_MORPHING_BIN"])
        wrapper = root / "bin" / "argvus"
        wrapper.unlink()
        wrapper.write_text(
            r"""#!/bin/sh
case "$1 $2" in
  "focus status") printf '%s\n' '{"text":"Focus","status":"focus"}'; exec sleep 60 ;;
esac
if [ "$1" = clock ] && [ -e "$XDG_RUNTIME_DIR/old-clock" ]; then
  shift
  exec /usr/lib/argvus/commands/clock "$@"
fi
if [ -n "${ARGVUS_TEST_MORPHING_DISPATCHER:-}" ]; then
  exec "$ARGVUS_TEST_MORPHING_DISPATCHER" "$@"
fi
case "$1" in
  focus|clock|taskbar-calendar)
    name="$1"; shift
    exec "$ARGVUS_TEST_MORPHING_BIN/argvus-$name" "$@"
    ;;
esac
"""
        )
        wrapper.chmod(0o755)
        for name in ("focus", "clock", "taskbar-calendar"):
            self.assertTrue((commands / f"argvus-{name}").is_file())
        (runtime / "taskbar.active").write_text("enabled\n")
        (runtime / "presentation.json").write_text(json.dumps({
            "taskbar": {"height": 28, "position": "bottom", "animations": False}
        }))
        calendar_state = root / "state/argvus/taskbar/calendar"
        calendar_state.mkdir(parents=True)
        (calendar_state / "events-enabled").write_text("true\n")
        env.update(
            ARGVUS_MORPHING_PREVIEW="1",
            ARGVUS_SYSTEM_CONFIG=str(SHELL.parents[1]),
            GTK_A11Y="none",
            XDG_DATA_DIRS="/usr/local/share:/usr/share",
            XDG_DATA_HOME=str(root / "data"),
            XDG_STATE_HOME=str(root / "state"),
            QT_QUICK_CONTROLS_STYLE="Basic",
        )
        daemon = subprocess.Popen(
            ["dbus-daemon", "--session", "--nofork", "--print-address"],
            stdout=subprocess.PIPE, stderr=subprocess.DEVNULL, text=True, env=env,
        )
        env["DBUS_SESSION_BUS_ADDRESS"] = daemon.stdout.readline().strip()
        config = ["qs", "-p", str(SHELL)]

        def ipc(*command):
            return subprocess.check_output(
                config + ["ipc", "call", *command], env=env, text=True, timeout=3,
                stderr=subprocess.DEVNULL,
            ).strip()

        def current():
            return json.loads(ipc("morphing", "current"))

        def present(kind, action="show", **options):
            request = json.dumps({"version": 1, "kind": kind, "action": action, **options})
            return ipc("morphing", "present", request)

        with (root / "morphing.log").open("w") as log:
            shell = subprocess.Popen(config, env=env, stdout=log, stderr=log)
            try:
                self.wait_for(lambda: ipc("bars", "active", "taskbar") == "true")
                self.assertEqual(ipc("morphing", "present", '{"version":2}'), "incompatible")
                for kind in ("clock", "focus", "taskbar-calendar"):
                    self.assertEqual(present(kind), "accepted")
                    self.wait_for(lambda: current().get("kind") == kind and current().get("ready"))
                    layers = subprocess.check_output(["hyprctl", "-j", "layers"], env=env, text=True)
                    self.assertNotIn(f'"namespace": "argvus-{kind}"', layers)
                    if kind == "focus":
                        subprocess.run(["wtype", "-k", "space"], env=env, check=True, timeout=2)
                        focus_status = root / "argvus/focus/status.json"
                        self.wait_for(lambda: focus_status.exists() and json.loads(
                            focus_status.read_text()
                        )["state"] == "running")
                self.assertEqual(json.loads(focus_status.read_text())["state"], "running")
                subprocess.run(
                    ["gapplication", "action", "sh.argvus.Focus", "cancel"],
                    env=env, check=True, timeout=3,
                )
                subprocess.run(["wtype", "-k", "n"], env=env, check=True, timeout=2)
                self.wait_for(lambda: current().get("page") == "editor")
                subprocess.run(["wtype", "-k", "Escape"], env=env, check=True, timeout=2)
                self.wait_for(lambda: current().get("page") == "calendar")
                subprocess.run(["wtype", "-k", "Escape"], env=env, check=True, timeout=2)
                self.wait_for(lambda: current() == {})

                def hypr(*arguments):
                    return subprocess.check_output(["hyprctl", *arguments], env=env, text=True, timeout=3)

                self.assertEqual(hypr("output", "create", "headless", "TEST-MORPH").strip(), "ok")
                self.assertEqual(hypr(
                    "eval",
                    'hl.monitor({output="TEST-MORPH", mode="1280x720", position="-1024x0", scale=1.25})',
                ).strip(), "ok")
                self.wait_for(lambda: any(
                    monitor["name"] == "TEST-MORPH" and monitor["x"] < 0 and monitor["scale"] == 1.25
                    for monitor in json.loads(hypr("-j", "monitors"))
                ))
                self.wait_for(lambda: present("clock", page="timer", anchor={"x": -15, "y": 100}) == "accepted")
                self.wait_for(lambda: current().get("ready") and current().get("screen") == "TEST-MORPH")
                self.assertEqual(hypr("output", "remove", "TEST-MORPH").strip(), "ok")
                self.wait_for(lambda: current() == {})

                settings = json.dumps({"taskbar": {"height": 26, "position": "top", "animations": False}})
                (runtime / "presentation.json").write_text(settings)
                self.wait_for(lambda: ipc("bars", "hasPresentation", settings) == "true")
                subprocess.run(["argvus", "clock", "--page", "timer"], env=env, check=True, timeout=3)
                self.wait_for(lambda: current().get("page") == "timer" and current().get("ready"))
                subprocess.run(["wtype", "-M", "ctrl", "-k", "2", "-m", "ctrl"], env=env, check=True, timeout=2)
                self.wait_for(lambda: current().get("page") == "world")
                subprocess.run(["argvus", "clock", "--page", "timer"], env=env, check=True, timeout=3)
                self.wait_for(lambda: current().get("page") == "timer")
                self.assertEqual(present("clock", action="toggle"), "accepted")
                self.wait_for(lambda: current() == {})
                self.assertEqual(present("clock", anchor={"x": -12345, "y": -12345}), "unavailable")
                ipc("sidebar", "open")
                self.wait_for(lambda: current().get("kind") == "sidebar" and current().get("ready"))
                ipc("sidebar", "close")
                self.wait_for(lambda: current() == {})
                if Path("/usr/lib/argvus/commands/clock").exists():
                    (root / "old-clock").touch()
                    # The older build only understands the public GTK command.
                    self.assertEqual(present("clock", page="world"), "accepted")
                    self.wait_for(lambda: (
                        current() == {} and '"namespace": "argvus-clock"' in hypr("-j", "layers")
                    ))
                    subprocess.run(
                        ["gapplication", "action", "sh.argvus.Clock", "close"],
                        env=env, check=True, timeout=3,
                    )
                self.assertNotIn("TypeError", (root / "morphing.log").read_text())
            except (AssertionError, subprocess.SubprocessError) as error:
                self.fail(f"{error}\n{(root / 'morphing.log').read_text()}")
            finally:
                self.stop(shell)
                self.stop(daemon)
                daemon.stdout.close()
                document_mount = root / "doc"
                if document_mount.is_mount():
                    subprocess.run(["fusermount3", "-u", str(document_mount)], check=True, timeout=3)

    def check_indicators(self, root, runtime, env, config):
        def publish(**settings):
            snapshot = json.dumps({"taskbar": {
                "height": 32,
                "foreground": "#ff00ff",
                "background": "#000000",
                "utilityBackground": "#101010",
                "systemBackground": "#202020",
                "animations": False,
                "icons": icons,
                **settings,
            }})
            pending = runtime / ".presentation"
            pending.write_text(snapshot)
            pending.replace(runtime / "presentation.json")
            self.wait_for(lambda: subprocess.check_output(
                config + ["ipc", "call", "bars", "hasPresentation", snapshot],
                env=env, text=True, timeout=2, stderr=subprocess.DEVNULL,
            ).strip() == "true")

        def screenshot():
            result = subprocess.check_output(["grim", "-t", "ppm", "-"], env=env, timeout=3)
            _, dimensions, _, pixels = result.split(b"\n", 3)
            width, height = map(int, dimensions.split())
            return width, height, pixels

        def indicator_pixels():
            width, _, pixels = screenshot()
            visible = memoryview(pixels)
            return sum(
                visible[index] > 180 and visible[index + 1] < 80 and visible[index + 2] > 180
                for row in range(32)
                for index in range((row * width + 80) * 3, (row * width + width - 60) * 3, 3)
            )

        disabled = (
            "launcher mode ai_agents notifications removable_devices recording bluetooth "
            "audio_input audio_output keep_awake update_status power_profile keyboard_layout "
            "battery memory cpu cpu_temperature gpu_temperature focus date audio_player tray"
        )
        icons = {name + "_enabled": False for name in disabled.split()}
        icons.update(clock_enabled=True, network_enabled=False, clipboard_enabled=False)
        publish(utilityExpanded=False, height=28)
        self.wait_for(lambda: indicator_pixels() > 20)
        width, _, pixels = screenshot()

        def active_workspace_at(x, y):
            index = (y * width + x) * 3
            red, green, blue = pixels[index:index + 3]
            return red > 180 and green < 80 and blue > 180

        self.assertTrue(all(active_workspace_at(x, y) for x in range(6, 30) for y in (4, 23)))
        self.assertFalse(any(active_workspace_at(x, y) for x, y in ((5, 4), (30, 4), (6, 3), (6, 24))))

        # The selected workspace must draw its number over the solid highlight.
        ink = sum(not active_workspace_at(x, y) for x in range(10, 26) for y in range(7, 21))
        self.assertGreater(ink, 5)

        def clock_group_at(row):
            index = (row * width + width - 76) * 3
            return pixels[index:index + 3] == b"\x10\x10\x10"

        self.assertTrue(all(clock_group_at(row) for row in (4, 23)))
        self.assertFalse(any(clock_group_at(row) for row in (2, 25)))

        publish(utilityExpanded=False, height=24)
        width, _, pixels = screenshot()
        self.assertGreater(sum(not active_workspace_at(x, y) for x in range(10, 26)
                               for y in range(7, 18)), 5)

        icons.update(clock_enabled=False, network_enabled=True)
        publish(utilityExpanded=False)
        self.wait_for(lambda: indicator_pixels() == 0)
        (root / "send-network-status").touch()
        self.wait_for(lambda: indicator_pixels() > 20)

        def cursor(x, y):
            subprocess.run(
                ["hyprctl", "dispatch", f"hl.dsp.cursor.move({{x={x},y={y}}})"],
                env=env, check=True, timeout=2, capture_output=True,
            )

        def tooltip_surface(color, bottom=False):
            width, height, pixels = screenshot()
            start, end = (height - 120, height - 36) if bottom else (32, 120)
            return pixels[start * width * 3:end * width * 3].count(color) > 30

        publish(utilityExpanded=False, accent="#123456", background="#00ff00")
        width, _, pixels = screenshot()
        xs = [
            x for y in range(32) for x in range(80, width - 60)
            if (pixels[(y * width + x) * 3] > 180
                and pixels[(y * width + x) * 3 + 1] < 80
                and pixels[(y * width + x) * 3 + 2] > 180)
        ]
        cursor((min(xs) + max(xs)) // 2, 16)
        self.wait_for(lambda: tooltip_surface(b"\x00\xff\x00"))
        publish(utilityExpanded=False, accent="#123456", background="#00ffff")
        self.wait_for(lambda: tooltip_surface(b"\x00\xff\xff"))
        cursor(width // 2, 160)
        self.wait_for(lambda: not tooltip_surface(b"\x00\xff\xff"))

        publish(utilityExpanded=False, position="bottom", height=36, accent="#123456", background="#00ff00")
        width, height, _ = screenshot()
        cursor((min(xs) + max(xs)) // 2, height - 18)
        self.wait_for(lambda: tooltip_surface(b"\x00\xff\x00", bottom=True))
        cursor(width // 2, height - 160)

        icons.update(network_enabled=False, clipboard_enabled=True)
        publish(utilityExpanded=False)
        self.wait_for(lambda: indicator_pixels() == 0)
        publish(utilityExpanded=True)
        self.wait_for(lambda: indicator_pixels() > 4)

        for workspace in ("2", "3", "1"):
            subprocess.run(
                ["hyprctl", "dispatch", f'hl.dsp.focus({{ workspace = "{workspace}" }})'],
                env=env, check=True, timeout=2, capture_output=True,
            )
        errors = (root / "shell.log").read_text()
        self.assertNotIn("TypeError", errors)

    @staticmethod
    def stop(process):
        process.terminate()
        try:
            process.wait(timeout=5)
        except subprocess.TimeoutExpired:
            process.kill()
            process.wait(timeout=5)

    def wait_for(self, predicate):
        deadline = time.monotonic() + 15
        last_error = None
        while time.monotonic() < deadline:
            try:
                if predicate():
                    return
            except (subprocess.SubprocessError, json.JSONDecodeError) as error:
                last_error = error
            time.sleep(0.1)
        self.fail(f"Timed out waiting for the nested session. Last command error: {last_error}")
