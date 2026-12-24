"""Keep the look of the Focus, Clock and Calendar panels in shared components."""

from pathlib import Path
import re
import unittest


MORPHING = Path(__file__).resolve().parents[1] / "src/usr/share/argvus/shell/qml/morphing"
PANELS = [MORPHING / f"{name}MorphingPanel.qml" for name in ("Focus", "Clock", "Calendar")]
COMPONENTS = sorted(MORPHING.glob("Panel*.qml")) + [
    MORPHING / "ProgressRing.qml",
    MORPHING / "WeekChart.qml",
]


class TimePanelsTests(unittest.TestCase):
    def test_panels_only_use_the_shared_controls(self):
        plain = re.compile(
            r"^\s*(?:component \w+: |delegate: |contentItem: )?"
            r"(Button|CheckBox|Switch|SpinBox|TextField|ComboBox|ProgressBar) \{", re.M)
        for panel in PANELS:
            with self.subTest(panel.name):
                self.assertEqual(plain.findall(panel.read_text()), [])

    def test_colors_are_defined_only_by_the_shared_style(self):
        color = re.compile(r'"#[0-9A-Fa-f]{3,8}"|Qt\.rgba\(')
        for source in PANELS + COMPONENTS:
            if source.name == "PanelStyle.qml":
                continue
            with self.subTest(source.name):
                self.assertEqual(color.findall(source.read_text()), [])

    def test_no_component_reads_the_theme_directly(self):
        for source in PANELS + COMPONENTS:
            if source.name == "PanelStyle.qml":
                continue
            with self.subTest(source.name):
                self.assertNotRegex(source.read_text(), r"panelTheme\.")

    def test_every_button_keeps_a_one_pixel_border(self):
        button = (MORPHING / "PanelButton.qml").read_text()
        self.assertEqual(set(re.findall(r"border\.width: (.+)", button)), {"1"})
        border = button.split("border.color:", 1)[1].split("Behavior", 1)[0]
        self.assertNotIn("transparent", border)
        for panel in PANELS:
            with self.subTest(panel.name):
                self.assertNotRegex(panel.read_text(), r"\bbackground:")

    def test_new_data_is_optional_for_an_older_backend(self):
        focus, clock, calendar = (panel.read_text() for panel in PANELS)
        self.assertIn("hasStatistics: snapshot.week !== undefined", focus)
        self.assertIn("visible: !!root.snapshot.extend", focus)
        self.assertIn("visible: root.timerActive && !!root.timer.extend", clock)
        self.assertIn("modelData.event_count ?? (modelData.has_event ? 1 : 0)", calendar)
        self.assertIn("visible: !!root.snapshot.upcoming?.length", calendar)

    def test_destructive_actions_ask_first_with_the_focus_on_cancel(self):
        confirm = (MORPHING / "PanelConfirm.qml").read_text()
        self.assertIn("cancel.forceActiveFocus", confirm)
        focus, _, calendar = (panel.read_text() for panel in PANELS)
        self.assertIn("clearConfirmation.focusCancel()", focus)
        self.assertIn("deleteConfirmation.focusCancel()", calendar)
        self.assertEqual(calendar.count('connection.send("delete")'), 1)
        self.assertIn('onConfirmed: connection.send("delete")', calendar)


if __name__ == "__main__":
    unittest.main()
