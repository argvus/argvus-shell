"""Keep the Clock summary cards read-only and their top navigation available."""

import os
from pathlib import Path
import unittest


PANEL = Path(os.environ.get(
    "ARGVUS_CLOCK_QML",
    Path(__file__).resolve().parents[1]
    / "src/usr/share/argvus/shell/qml/morphing/ClockMorphingPanel.qml",
))


class ClockMorphingPanelTests(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.source = PANEL.read_text()

    def test_clock_hover_uses_short_delay_even_after_another_tooltip(self):
        host = PANEL.with_name("MorphingTooltipHost.qml").read_text()
        self.assertIn('interval: root.candidate?.styleKey === "clock" ? 60 : 120', host)
        self.assertIn('if (opening && !["clock", "projects"].includes(button.styleKey))', host)

    def test_clock_client_attempts_connection_before_waiting_for_retry(self):
        client = PANEL.with_name("MorphingClient.qml").read_text()
        startup = client.split("Component.onCompleted: {", 1)[1].split("}", 1)[0]
        self.assertIn("socket.connected = true", startup)
        self.assertNotIn("retry.start()", startup)
        self.assertIn("onError:", client)
        self.assertIn("retry.start()", client)

    def test_clock_handshake_recovers_when_connection_closes_before_first_state(self):
        client = PANEL.with_name("MorphingClient.qml").read_text()
        self.assertIn('root.command === "clock" && root.waiting', client)
        retry = client.split("function retryClockHandshake(): void {", 1)[1].split("}", 1)[0]
        for operation in ("responseTimeout.stop()", "waiting = false", "retry.start()",
                          "socket.connected = false", "Quickshell.execDetached"):
            self.assertIn(operation, retry)
        self.assertIn('reply.error === "unavailable"', client)

    def test_clock_session_is_launched_again_when_the_first_launch_is_lost(self):
        client = PANEL.with_name("MorphingClient.qml").read_text()
        relaunch = client.split("id: relaunch", 1)[1].split("}", 1)[0]
        self.assertIn('running: root.command === "clock" && !root.ready && !root.waiting && !root.finished',
                      relaunch)
        self.assertIn('"--morphing-session"', relaunch)

    def test_clock_hover_does_not_race_with_a_tooltip_process(self):
        taskbar = PANEL.parent.parent / "taskbar"
        self.assertNotIn('"--tooltip"', (taskbar / "TaskbarTooltipQueries.qml").read_text())
        self.assertNotIn("tooltipQueries.clock", (taskbar / "Taskbar.qml").read_text())

    def test_panel_changes_never_leave_keyboard_focus_on_a_bar_button(self):
        host = PANEL.with_name("MorphingTooltipHost.qml").read_text()
        self.assertNotIn("target.forceActiveFocus", host)
        for name in ("showContent", "closePanel"):
            body = host.split(f"function {name}(", 1)[1].split("\n    }", 1)[0]
            self.assertIn("releaseButtonFocus()", body)

    def test_hover_does_not_launch_gtk_when_clock_fails(self):
        taskbar = PANEL.parent.parent / "taskbar/Taskbar.qml"
        source = taskbar.read_text()
        for signal in ("onLoadFailed", "onBackendFailed"):
            handler = source.split(signal + ":", 1)[1].split("}", 1)[0]
            self.assertIn('kind !== "clock" || takePanelFocus', handler)
            self.assertIn("bar.fallback()", handler)

    def test_summary_cards_keep_content_without_navigation_buttons(self):
        overview_start = self.source.index(
            'GridLayout {\n                visible: root.page === "clock"'
        )
        overview_end = self.source.index(
            '\n            ClockCard {\n                visible: root.page === "world"', overview_start
        )
        overview = self.source[overview_start:overview_end]
        summary_start = overview.index("Layout.fillWidth: !root.wideLayout")
        summaries = overview[summary_start:]

        self.assertIn("root.snapshot.cities", summaries)
        self.assertIn("root.timer.remaining", summaries)
        self.assertIn("root.stopwatchText", summaries)
        self.assertNotIn("ClockButton {", summaries)

        timer_card = summaries.split(
            'ClockCard {\n                        SectionTitle { glyph: root.pageIcons.timer;', 1
        )[1].split("\n                    ClockCard {", 1)[0]
        self.assertIn("ProgressBar {", timer_card)
        self.assertIn("Layout.preferredHeight: 4", timer_card)
        self.assertIn("value: 1 - (root.timer.progress ?? 0)", timer_card)
        self.assertIn('Accessible.name: root.label("timer.progress")', timer_card)

    def test_top_tabs_still_navigate_to_all_clock_pages(self):
        self.assertIn(
            'readonly property var pages: ["clock", "world", "stopwatch", "timer", "alarms", "settings"]',
            self.source,
        )
        self.assertIn("model: root.pages", self.source)
        self.assertIn("onClicked: root.showPage(modelData)", self.source)


if __name__ == "__main__":
    unittest.main()
