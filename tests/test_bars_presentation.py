"""Cover the taskbar presentation projection for layout modes."""

import json
import os
from pathlib import Path
import shutil
import subprocess
import tempfile
import unittest


SCRIPT = Path(__file__).resolve().parents[1] / "src/usr/share/argvus/taskbar/sh/bars-presentation.sh"


class BarsPresentationTests(unittest.TestCase):
    def test_spaced_mode_projects_taskbar_margins_and_rounding(self):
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
                "fonts": {"targets": {}},
            }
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

            self.assertEqual(
                {key: presentation["taskbar"][key] for key in (
                    "marginTop", "marginRight", "marginBottom", "marginLeft", "radius"
                )},
                {
                    "marginTop": 18,
                    "marginRight": 18,
                    "marginBottom": 18,
                    "marginLeft": 18,
                    "radius": 4,
                },
            )


if __name__ == "__main__":
    unittest.main()
