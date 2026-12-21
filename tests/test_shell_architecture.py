from pathlib import Path
import tomllib
import unittest


ROOT = Path(__file__).resolve().parents[1]
QML = ROOT / "src/usr/share/argvus/shell/qml"


class ShellArchitectureTests(unittest.TestCase):
    def test_shared_host_composes_each_surface_module(self):
        shell = (QML / "shell.qml").read_text()
        for module in ("taskbar", "telemetry", "dock", "control-panel"):
            self.assertIn(f'import "./{module}"', shell)

    def test_control_panel_exists_only_inside_the_taskbar(self):
        shell = (QML / "shell.qml").read_text()
        for standalone in ("control-panel.active", "SidebarWindow", "standaloneControlPanel"):
            self.assertNotIn(standalone, shell)
        self.assertNotIn("SidebarWindow", (QML / "control-panel/qmldir").read_text())
        taskbar = (QML / "taskbar/Taskbar.qml").read_text()
        self.assertIn("visible: root.controlPanelEnabled", taskbar)

    def test_control_panel_morphing_source_is_internal(self):
        host = (QML / "morphing/MorphingTooltipHost.qml").read_text()
        self.assertIn('Qt.resolvedUrl("../control-panel/EmbeddedPanel.qml")', host)
        self.assertNotIn("ARGVUS_CONTROL_PANEL_QML", host)
        self.assertTrue((QML / "control-panel/EmbeddedPanel.qml").is_file())

    def test_module_boundaries_have_no_nested_git_repository(self):
        for module in ("taskbar", "telemetry", "control-panel", "dock", "morphing", "shared"):
            path = QML / module
            self.assertTrue(path.is_dir())
            self.assertTrue(any(path.iterdir()), module)
            self.assertFalse((path / ".git").exists(), module)

    def test_shared_control_panel_locale_provider_is_declared(self):
        qmldir = (QML / "control-panel/qmldir").read_text()
        self.assertIn("LocaleProvider    1.0 LocaleProvider.qml", qmldir)
        self.assertTrue((QML / "control-panel/LocaleProvider.qml").is_file())

    def test_calendar_opens_as_a_morphing_panel_without_preview_mode(self):
        taskbar = (QML / "taskbar/Taskbar.qml").read_text()
        self.assertIn('"taskbar-calendar"].includes(kind)', taskbar)
        self.assertIn('providerId === "date"', taskbar)
        self.assertNotIn('providerId === "date") && (providerId === "focus" || root.morphingPreview)', taskbar)
        self.assertIn("calendarHoverEnabled: true", taskbar)

    def test_taskbar_resolves_all_morphing_adapters_from_the_morphing_module(self):
        taskbar = (QML / "taskbar/Taskbar.qml").read_text()
        for adapter in ("Focus", "Clock", "Calendar"):
            self.assertIn(f"../morphing/{adapter}MorphingPanel.qml", taskbar)
            self.assertTrue((QML / f"morphing/{adapter}MorphingPanel.qml").is_file())

    def test_theme_consumer_templates_exist_in_the_unified_tree(self):
        consumers = ROOT / "src/usr/share/argvus/theme/consumers.d"
        for path in consumers.glob("*.toml"):
            with path.open("rb") as source:
                template = tomllib.load(source)["template"]
            self.assertTrue((ROOT / "src/usr/share/argvus" / template).is_file(), path.name)


if __name__ == "__main__":
    unittest.main()
