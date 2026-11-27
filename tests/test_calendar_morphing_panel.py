"""Check the Calendar header and thin borders stay consistent."""

from pathlib import Path
import unittest


PANEL = Path(__file__).resolve().parents[1] / "src/usr/share/argvus/taskbar/quickshell/CalendarMorphingPanel.qml"


class CalendarMorphingPanelTests(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.source = PANEL.read_text()

    def test_brand_header_has_no_calendar_glyph(self):
        header_start = self.source.index("Layout.bottomMargin: 4")
        header_end = self.source.index(
            "Rectangle { Layout.fillWidth: true; implicitHeight: 1", header_start
        )
        header = self.source[header_start:header_end]

        self.assertIn('text: "ARGVUS"', header)
        self.assertIn('text: "Calendar"', header)
        self.assertNotIn(r'"\uf073"', header)

    def test_today_and_day_cells_use_thin_borders(self):
        self.assertIn("property bool thinBorder: false", self.source)
        self.assertIn("border.width: control.thinBorder ? 1", self.source)
        self.assertIn('text: root.label("Today"); primary: true; thinBorder: true', self.source)
        self.assertIn("checkable: true\n                                    thinBorder: true", self.source)


if __name__ == "__main__":
    unittest.main()
