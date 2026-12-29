from pathlib import Path
import unittest


ROOT = Path(__file__).resolve().parents[1]
DOCK = ROOT / "src/usr/share/argvus/shell/qml/dock"


class DockNamePopupTests(unittest.TestCase):
    def test_popup_is_a_quickshell_popup_window_anchored_to_the_icon(self):
        popup = (DOCK / "DockNamePopup.qml").read_text()
        self.assertIn("import Quickshell", popup)
        self.assertIn("PopupWindow {", popup)
        self.assertIn("anchor.item: root.anchorItem", popup)
        self.assertNotIn("popupType: Popup.Window", popup)

    def test_icons_of_a_dock_share_one_popup(self):
        dock = (DOCK / "Dock.qml").read_text()
        self.assertEqual(dock.count("DockNamePopup {"), 1)
        self.assertLess(dock.index("DockNamePopup {"), dock.index("id: appRepeater"))
        self.assertIn("dock.hoverItem(item, hovered)", dock)


if __name__ == "__main__":
    unittest.main()
