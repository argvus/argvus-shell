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

    def test_dock_attaches_popup_to_each_icon(self):
        dock = (DOCK / "Dock.qml").read_text()
        self.assertIn("DockNamePopup {", dock)
        self.assertIn("anchorItem: item", dock)
        self.assertIn("visible: hover.hovered && dock.openPopups === 0", dock)


if __name__ == "__main__":
    unittest.main()
