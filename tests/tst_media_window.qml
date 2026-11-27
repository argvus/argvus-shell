import QtQuick
import QtTest
import "../src/usr/share/argvus/panels/qml/taskbar/MediaWindow.js" as MediaWindow

TestCase {
    name: "MediaWindow"

    function test_focused_window_title() {
        compare(MediaWindow.displayTitle("Terminal", "", false), "Terminal");
        compare(MediaWindow.displayTitle("Spotify", "", true), "");
        compare(MediaWindow.displayTitle("Terminal", "resize", false), "[ resize ] Terminal");
        compare(MediaWindow.displayTitle("Spotify", "resize", true), "[ resize ]");
        compare(MediaWindow.displayTitle("", "", false), "");
    }

    function test_focus_changes() {
        const windows = [["spotify", "Spotify"], ["kitty", "Terminal"],
                         ["firefox", "Other workspace"], ["spotify", "Spotify"]];
        const expected = ["", "Terminal", "Other workspace", ""];
        for (let i = 0; i < windows.length; ++i) {
            const focused = windows[i];
            const isPlayer = MediaWindow.matches(focused[0], focused[1], "spotify", "", "Song");
            compare(MediaWindow.displayTitle(focused[1], "", isPlayer), expected[i]);
        }
    }
}
