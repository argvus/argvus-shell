import QtQuick
import Quickshell
import Quickshell.Io
import org.argvus.i18n 1.0

Item {
    id: root
    visible: false
    property string selectedLocale: "en-US"
    property string domain: "control-panel"
    readonly property string catalogRoot: Quickshell.env("ARGVUS_I18N_DIR") || "/usr/share/argvus/i18n"
    function lookup(key: string): string {
        return I18n.catalogs[selectedLocale + "/" + domain]?.[key]
            ?? I18n.catalogs["en-US/" + domain]?.[key] ?? ""
    }

    function reload(): void {
        localeProcess.running = false
        Qt.callLater(() => localeProcess.running = true)
    }

    function loadCatalog(localeName: string, contents: string): void {
        if (!contents || contents.trim() === "")
            return
        try {
            const next = Object.assign({}, I18n.catalogs)
            next[localeName + "/" + domain] = JSON.parse(contents)
            I18n.catalogs = next
            I18n.locale = selectedLocale
        } catch (error) {
            console.warn("Cannot load Control Panel translations:", error)
        }
    }

    Process {
        id: localeProcess
        command: ["argvus", "i18n", "locale"]
        running: true
        stdout: StdioCollector {
            onStreamFinished: {
                root.selectedLocale = this.text.trim() || "en-US"
                I18n.locale = root.selectedLocale
                selectedCatalog.reload()
                fallbackCatalog.reload()
            }
        }
    }

    FileView {
        id: selectedCatalog
        path: root.catalogRoot + "/" + root.selectedLocale + "/" + root.domain + ".json"
        onTextChanged: root.loadCatalog(root.selectedLocale, text())
    }

    FileView {
        id: fallbackCatalog
        path: root.catalogRoot + "/en-US/" + root.domain + ".json"
        onTextChanged: root.loadCatalog("en-US", text())
    }
}
