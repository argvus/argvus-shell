"""Exercise the same matching logic used by the Quickshell taskbar."""

import json
from pathlib import Path
import shutil
import subprocess
import unittest


MATCHER = (Path(__file__).resolve().parents[1]
           / "src/usr/share/argvus/panels/qml/taskbar/MediaWindow.js")


@unittest.skipUnless(shutil.which("node"), "requires node")
class MediaWindowTest(unittest.TestCase):
    def test_focus_switches_keep_unrelated_window_titles(self):
        script = """
const fs = require('fs');
const vm = require('vm');
const context = {};
vm.runInNewContext(fs.readFileSync(process.argv[1], 'utf8'), context);
const focusedWindows = [
    ['spotify', 'Spotify'],
    ['terminal', 'Terminal on workspace 1'],
    ['firefox', 'Browser on workspace 2'],
    ['spotify', 'Spotify'],
];
process.stdout.write(JSON.stringify(focusedWindows.map(([app, title]) =>
    context.matches(app, title, 'spotify', '', 'Song') ? '' : title)));
"""
        result = subprocess.check_output(["node", "-e", script, str(MATCHER)], text=True)
        self.assertEqual(json.loads(result), [
            "", "Terminal on workspace 1", "Browser on workspace 2", ""
        ])

    def test_player_and_focused_window_correspondence(self):
        cases = [
            ("spotify", "Song", "spotify", "", "Song", True),
            ("com.spotify.Client", "Spotify", "spotify", "", "Song", True),
            ("audacious", "Song", "audacious", "", "Song", True),
            ("org.example.Music", "Song", "org.mpris.MediaPlayer2.music.instance1", "org.example.Music", "Song", True),
            ("firefox", "Song - Spotify - Mozilla Firefox", "firefox.instance1", "", "Song", True),
            ("google-chrome", "Song - Spotify", "chrome.instance1", "", "Song", True),
            ("google-chrome", "Song - Spotify", "chromium.instance1", "", "Song", True),
            ("firefox", "Other page - Mozilla Firefox", "firefox.instance1", "", "Song", False),
            ("firefox", "Song", "firefox.instance1", "", "", False),
            ("chromium", "Song", "firefox.instance1", "", "Song", False),
            ("firefox", "Song", "spotify", "", "Song", False),
            ("terminal", "Song", "audacious", "", "Song", False),
            ("", "Song", "spotify", "", "Song", False),
        ]
        script = """
const fs = require('fs');
const vm = require('vm');
const context = {};
vm.runInNewContext(fs.readFileSync(process.argv[1], 'utf8'), context);
const cases = JSON.parse(process.argv[2]);
process.stdout.write(JSON.stringify(cases.map(c => context.matches(...c.slice(0, 5)))));
"""
        result = subprocess.check_output(
            ["node", "-e", script, str(MATCHER), json.dumps(cases)], text=True
        )
        self.assertEqual(json.loads(result), [case[5] for case in cases])


if __name__ == "__main__":
    unittest.main()
