pragma ComponentBehavior: Bound
import QtQuick
import Quickshell
import Quickshell.Io

Scope {
    id: root
    property string locale: "en-US"
    property var catalogs: ({})
    readonly property string catalogRoot: Quickshell.env("ARGVUS_I18N_DIR") || "/usr/share/argvus/i18n"
    readonly property var center: ({
        audio: "audio", input: "input", output: "output", volume: "control_panel_card_volume",
        muted: "muted", yes: "yes", no: "no", workspace: "workspaces", launcher: "launcher",
        expander: "utilities", sidebar: "control_panel", battery: "taskbar_battery",
        power_profile: "taskbar_power_profile", keyboard_layout: "keyboard_layout",
        memory: "taskbar_memory_usage", cpu: "taskbar_cpu_usage",
        cpu_temperature: "taskbar_cpu_temperature", gpu_temperature: "taskbar_gpu_temperature",
        update_status: "updates", mode: "window_mode", bluetooth: "bluetooth",
        notifications: "notifications", removable_devices: "taskbar_removable_devices",
        recording: "taskbar_recording", focus: "taskbar_focus_icon", keep_awake: "keep_awake",
        network: "network", clipboard: "taskbar_clipboard", ai_agents: "taskbar_ai_agents",
        password_generator: "taskbar_password_generator"
    })

    readonly property var values: {
        const entries = Object.entries(center).map(([id, key]) => [id, "control-center", "control_center." + key])
            .concat(["lock", "suspend", "logout", "reboot", "shutdown"].map(key => [key, "power", "menu." + key]))
            .concat(["performance", "balanced", "power_saver"].map(key => [key, "control-panel", "power.profile." + key]));
        const labels = {};
        for (const [id, domain, key] of entries)
            labels[id] = catalogs[locale + "/" + domain]?.[key] ?? catalogs["en-US/" + domain]?.[key] ?? "";
        return labels;
    }

    // Reads the interface language again; the catalogs of a new language load
    // when the locale changes.
    function reload(): void {
        localeQuery.running = false;
        Qt.callLater(() => localeQuery.running = true);
    }

    Process {
        id: localeQuery
        command: ["argvus", "i18n", "locale"]
        running: true
        stdout: StdioCollector {
            onStreamFinished: if (text.trim()) root.locale = text.trim()
        }
    }

    Instantiator {
        model: ["control-center", "control-panel", "power"]
        delegate: Scope {
            id: domain
            required property string modelData

            function update(language: string, contents: string): void {
                try {
                    const key = language + "/" + modelData;
                    root.catalogs = Object.assign({}, root.catalogs, { [key]: JSON.parse(contents) });
                } catch (_) {
                    // Missing or malformed translations fall back to the canonical catalog.
                }
            }

            FileView {
                id: fallback
                path: root.catalogRoot + "/en-US/" + domain.modelData + ".json"
                printErrors: false
                onLoaded: domain.update("en-US", fallback.text())
            }

            FileView {
                id: localized
                path: root.locale === "en-US" ? "" : root.catalogRoot + "/" + root.locale + "/" + domain.modelData + ".json"
                printErrors: false
                onLoaded: domain.update(root.locale, localized.text())
            }
        }
    }
}
