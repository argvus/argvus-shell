"""Cover the taskbar presentation projection for layout modes."""

import json
import os
from pathlib import Path
import shutil
import subprocess
import tempfile
import unittest


SCRIPT = Path(__file__).resolve().parents[1] / "src/usr/share/argvus/panels/sh/shared/bars-presentation.sh"


class BarsPresentationTests(unittest.TestCase):
    def test_spaced_mode_projects_taskbar_geometry_and_panel_theme(self):
        Path("/tmp/argvus").mkdir(exist_ok=True)
        with tempfile.TemporaryDirectory(dir="/tmp/argvus") as directory:
            root = Path(directory)
            runtime = root / "runtime"
            (runtime / "argvus/bars").mkdir(parents=True)
            binary_directory = root / "bin"
            binary_directory.mkdir()
            argvus = binary_directory / "argvus"
            argvus.write_text(
                "#!/bin/sh\ncat \"$ARGVUS_TEST_SETTINGS\"\n"
            )
            argvus.chmod(0o755)

            settings = {
                "layout": {
                    "variant": "spaced",
                    "window": {"rounded": True, "rounding": 4},
                    "taskbar": {
                        "position": "top",
                        "margin_top": 18,
                        "margin_right": 18,
                        "margin_bottom": 18,
                        "margin_left": 18,
                    },
                },
                "appearance": {"theme": "argvus-dark"},
                "taskbar": {"shape": {"height": 24}},
                "effects": {},
                "fonts": {"targets": {"apps": {"family": "Inter", "size": 14}}},
            }
            theme = root / "data/generated/theme/current"
            for consumer, stylesheet in {
                "time": "@define-color time_break #5fb38a;\n@define-color time_fg #e8e8e8;\n",
                "taskbar-calendar": "@define-color argvus_accent #66a4cc;\n",
            }.items():
                (theme / consumer).mkdir(parents=True)
                (theme / consumer / "theme.css").write_text(stylesheet)
            settings_path = root / "settings.json"
            settings_path.write_text(json.dumps(settings))
            env = dict(
                os.environ,
                ARGVUS_TEST_SETTINGS=str(settings_path),
                ARGVUS_DATA_HOME=str(root / "data"),
                XDG_RUNTIME_DIR=str(runtime),
                PATH=f"{binary_directory}:{os.environ['PATH']}",
            )

            subprocess.run([str(SCRIPT)], env=env, check=True, capture_output=True, text=True)
            presentation = json.loads((runtime / "argvus/bars/presentation.json").read_text())

            self.assertEqual(presentation["taskbar"]["applicationFontFamily"], "Inter")
            self.assertEqual(presentation["taskbar"]["applicationFontSize"], 14)
            self.assertEqual(presentation["taskbar"]["time"]["shortBreak"], "#5fb38a")
            self.assertEqual(presentation["taskbar"]["time"]["foreground"], "#e8e8e8")
            self.assertEqual(presentation["taskbar"]["calendar"]["focus"], "#66a4cc")
            self.assertEqual(
                {key: presentation["taskbar"][key] for key in (
                    "marginTop", "marginRight", "marginBottom", "marginLeft", "radius", "elementRadius"
                )},
                {
                    "marginTop": 18,
                    "marginRight": 18,
                    "marginBottom": 18,
                    "marginLeft": 18,
                    "radius": 4,
                    "elementRadius": 4,
                },
            )

            settings["layout"]["variant"] = "sticky"
            settings_path.write_text(json.dumps(settings))
            subprocess.run([str(SCRIPT)], env=env, check=True, capture_output=True, text=True)
            presentation = json.loads((runtime / "argvus/bars/presentation.json").read_text())
            self.assertEqual(presentation["taskbar"]["radius"], 0)
            self.assertEqual(presentation["taskbar"]["elementRadius"], 4)

            settings["layout"]["window"]["rounded"] = False
            settings_path.write_text(json.dumps(settings))
            subprocess.run([str(SCRIPT)], env=env, check=True, capture_output=True, text=True)
            presentation = json.loads((runtime / "argvus/bars/presentation.json").read_text())
            self.assertEqual(presentation["taskbar"]["elementRadius"], 0)


if __name__ == "__main__":
    unittest.main()
