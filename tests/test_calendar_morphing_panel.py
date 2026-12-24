"""Check the Calendar header, days and agenda stay consistent."""

from pathlib import Path
import unittest


PANEL = Path(__file__).resolve().parents[1] / "src/usr/share/argvus/shell/qml/morphing/CalendarMorphingPanel.qml"


class CalendarMorphingPanelTests(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.source = PANEL.read_text()

    def test_brand_header_has_no_calendar_glyph(self):
        header = self.source.split("PanelHeader {", 1)[1].split("}", 1)[0]
        self.assertIn('title: "Calendar"', header)
        self.assertNotIn("glyph", header)
        self.assertIn('text: "ARGVUS"', PANEL.with_name("PanelHeader.qml").read_text())

    def test_today_is_the_primary_action_and_days_mark_the_selection(self):
        self.assertIn('primary: true; glyph: "\\uf05b"; text: root.label("Today")', self.source)
        day = self.source.split("id: dayButton", 1)[1].split("contentItem:", 1)[0]
        self.assertIn("selected: modelData.selected", day)
        self.assertIn("highlighted: modelData.current", day)

    def test_events_and_their_add_action_share_a_card(self):
        card = self.source.split("title: root.snapshot.agenda", 1)[1].split("PanelCard {", 1)[0]
        self.assertIn('root.label("Events")', card)
        self.assertIn("root.snapshot.events ?? []", card)
        self.assertIn('root.label("AddEvent")', card)
        self.assertIn("root.snapshot.can_add === true", card)

    def test_import_and_export_labels_are_not_repeated(self):
        self.assertNotIn('" ICS"', self.source)


if __name__ == "__main__":
    unittest.main()
