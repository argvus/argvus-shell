---
title: Widgets
description: Optionale System-Telemetrie-Widgets konfigurieren.
---
`argvus widget-telemetry` bietet eine optionale Hilfsfläche für die Quickshell zur Systeminformation. Die aktuellen Blöcke sind **System**, **CPU/GPU**, **Speicher**, **Speicherplatz**, **Prozesse**, **Netzwerk** und **Verknüpfungen**. Der Block Verknüpfungen wird mit dem Schlüssel `keys` in der Statusdatei gespeichert.

Verwenden Sie **Systemsteuerung → Erscheinungsbild → Widget-Telemetrie**, um die Fläche zu aktivieren und einzelne Blöcke ein- oder auszuschalten. Wenn ein Block deaktiviert wird, wird dieses Telemetriemodul im Quickshell-Profil ausgeblendet; es wird kein Paket deinstalliert und der Rest der Sitzung läuft weiter. Der Hauptschalter steuert die Telemetriefläche insgesamt.

Taskleiste und Telemetrie sind unabhängige Oberflächen im Quickshell-Prozess von `argvus-shell.service`. Die Dienste `argvus-taskbar.service` und `argvus-widget-telemetry.service` steuern die einzelnen Oberflächen.

`/effects/widget_telemetry_enabled` · `widget-telemetry-blocks`

Der Controller unterstützt:

`argvus widget-telemetry toggle blocks set <block> <enabled|disabled>` · `argvus widget-telemetry toggle apply-state`

Der Dienst ist `argvus-widget-telemetry.service` und wird von `argvus-session` verwaltet. Es gibt keinen separaten Reset-Button pro Block auf der aktuellen Seite: Den Block erneut aktivieren oder die vom Anbieter unterstützte Zustandsverwaltung verwenden, anstatt die generierte Quickshell-Ausgabe zu bearbeiten.

## Transparenz und Unschärfe

Verwenden Sie **Systemsteuerung → Darstellung → Widget-Telemetrie**, um den Hauptschalter, Telemetriesitzungen, Transparenz und Unschärfe zu konfigurieren. Beide Effekte haben unabhängige Aktivierungsschalter und `0–100%`-Werte. Verwenden Sie `+` und `-` in 5%-Schritten und wählen Sie **[ Übernehmen ]**; die Werte werden erst nach der Bestätigung angewendet und für das aktive Thema gespeichert.  
Verwenden Sie `↑/↓`, um zwischen den Aktivierungs- und Wertreihen zu wechseln. Drücken Sie `Tab` für **Aktionen**, und aktivieren Sie dann **[ Übernehmen ]**.

Das GPU-Temperaturmodul wird angezeigt, wenn DRM/sysfs eine unterstützte NVIDIA-, AMD- oder Intel-GPU freigibt und `btop` installiert ist. Sein Wert ist die höchste gültige Temperatur, die einer der erkannten GPUs zugeordnet werden kann; wenn kein Sensor freigegeben wird, zeigt es `N/A` an. Ein Klick darauf öffnet die GPU-Only-btop-Panels in Kitty über `argvus tui-terminal` unter Verwendung des `taskbar-monitor`-Profils. Drücken Sie `q` oder `Esc`, um zu schließen; die lokalisierte untere Registerkarte zeigt `Press q to close`. btop 1.4.7 unterstützt bis zu sechs GPU-Felder. NVIDIA-Metriken erfordern btop-GPU-Unterstützung und NVML; AMD erfordert btop-GPU-Unterstützung und ROCm SMI; Intel erfordert lesbare sysfs-Schnittstellen. NVIDIA nouveau-, AMD- und Intel-Temperaturen werden nur angezeigt, wenn ein verknüpfter hwmon-Sensor freigegeben ist. ARGVUS ändert keine Berechtigungen und fügt keine privilegierten Hilfsprogramme hinzu. Das Taskleistenpaket hängt von btop ab; Anbieter des Herstellers bleiben optional.


Das optionale AI-Agenten-Symbol in Gruppe/rechts-2 öffnet das argvus-ai-Menü. Es wird alle fünf Sekunden überprüft und ausgeblendet, wenn der Helfer nicht vorhanden ist oder keine Agenten verfügbar sind. Claude wird als installierbar angeboten, wenn mise vorhanden ist. Durch die Auswahl wird das ARGVUS-Terminal geöffnet, es wird im aktuellen Benutzerprofil installiert, falls es fehlt, und dann mit seinem Binärverzeichnis im Prozess-PATH gestartet. Es wird kein Paketinstallations-Hook verwendet. Lade die Leiste neu, um die aktualisierte Systemkonfiguration zu laden; Benutzerkopien werden nicht überschrieben.

Der AI-Launcher verwendet nf-md-robot (U+F06A9) mit Symbols Nerd Font Mono. Der Appearance Projector bewahrt es in Gruppe/rechts-2 neben dem Mikrofon- und Audio-Steuerungen. 

## Fenster-Modus-Wähler

Das Fenster-Symbol in `group/right-2` öffnet nach dem Dienstprogramm-Erweiterer ein GTK-Popup mit **Kacheln-Fenster (Standard)** und **Schwebende Fenster**. Die aktuelle Präferenz ist markiert. Wählen Sie eine Option aus, um sie sofort anzuwenden; Escape oder ein Klick außerhalb schließt das Popup. Das Symbol zeigt den effektiven Modus an, mit einem ausstehenden/Fehler-Stil, wenn die Anwendung nicht abgeschlossen ist. Das Popup folgt der Taskleistenposition und dem aktuellen Thema.

Die Einstellung wird mit **Control Center → Desktop & Eingabe → Hyprland → Fenster → Modus** geteilt. Schwebende Fenster betreffen alle Anwendungsfenster über Monitore und Arbeitsbereiche hinweg. Die Rückkehr zu Kacheln behält Fenster bei, die ursprünglich schwebend waren. Die Auswahl bleibt zwischen den Anmeldungen erhalten.

`argvus window-mode-menu` · `argvus window-mode-menu --status`

## Fensterknöpfe und Anwendungsleiste

Der Floating-Modus fügt normalen Anwendungsfenstern eine ARGVUS-Titelleiste mit **Minimieren**, **Maximieren / Wiederherstellen** und **Schließen** hinzu. Doppelklick auf die Titelleiste wechselt die Maximierung. Die zusätzliche Dekoration wird im Kachel- und Vollbildmodus ausgeblendet. Anwendungen, die ihre eigenen Steuerungen zeichnen, können beide Leisten anzeigen; einheitliche ARGVUS-Steuerungen sind beabsichtigt.

Das ARGVUS Dock gruppiert Anwendungen und zeigt angeheftete Einträge im gemeinsamen Shell-Prozess. Im Floating-Modus wird es immer angezeigt. Im Tile-Modus wird es nur angezeigt, wenn **In Tile Windows anzeigen** aktiviert ist. Position, Sichtbarkeit und diese Option lassen sich im Control Center unter Desktop-Stil → Dock einstellen. Ziehen Sie ein Symbol, um es neu anzuordnen: Die anderen Symbole weichen beim Ziehen aus. Die Reihenfolge angehefteter Einträge wird gespeichert. Geöffnete Anwendungen, die nicht angeheftet sind, lassen sich ebenfalls untereinander neu anordnen; diese Reihenfolge gilt nur für die Sitzung. **Sperren** im Dock-Menü verhindert das Neuanordnen.

Das Fenstermodus-Symbol ist standardmäßig ausgeblendet und kann unter Control Center → Appearance → Taskbar → Icons → Optional modules aktiviert werden.

Die Minimierung verwendet den reservierten Arbeitsbereich `special:argvus-minimized`. Verwenden Sie diesen Arbeitsbereich nicht manuell. Der Prozess `argvus windows service` zeichnet Identität, ursprünglichen Arbeitsbereich/Monitor, Geometrie, Vollbild/Maximierung und Pinnstatus in einem compositorspezifischen Runtime-Registry unter `$XDG_RUNTIME_DIR/argvus` auf. Die Aufzeichnungen überleben einen Dienstneustart oder ein Konfigurations-Reload, überschreiten jedoch keine Compositor-Sitzungen. Das Schließen eines Fensters entfernt dessen Eintrag. Wenn ein Monitor verschwindet, erfolgt die Wiederherstellung über einen verfügbaren Ausgang. Eine fehlende oder ausgefallene Wiederherstellungsleiste verhindert neue Minimierungen; eine fehlgeschlagene Wiederherstellung behält den Eintrag und die Wiederherstellungsleiste bei.

Die Sitzung besitzt `argvus-windows.service` und `argvus-window-bar.service`. Letzteres hostet das Dock, das in Tile nur angezeigt wird, wenn **In Tile Windows anzeigen** aktiviert ist. Das Hyprbars-Plugin wird von `argvus-hyprland` bereitgestellt, gebaut für die Hyprland 0.57.0 ABI auf x86_64; es wird nicht im Home-Verzeichnis des Benutzers kompiliert. Bauen Sie das Plugin bei einem Compositor-ABI-Update neu.Befehle: `argvus windows list --json`, `watch --json`, `position top|bottom`, `restore-all` und `minimize|restore|activate|maximize|close ADDRESS`. Die Fensteradressen stammen aus der Liste. `position top --persist` speichert/projektiert die Voreinstellung, ohne die Hauptleiste neu zu starten. Konfigurations- und Laufzeitfehlerdetails werden im Journal geschrieben; sichtbare Aktionsfehler zeigen ebenfalls eine übersetzte Benachrichtigung an.

In **Spaced + Floating** respektieren Fenster äußere Abstände und die von beiden Leisten reservierten Bereiche. Die Begrenzungen beinhalten Rahmen und Titel, der innerhalb desselben Fensterrahmens sitzt. Maximieren über ARGVUS-Steuerungen füllt diesen Bereich mit Rand; Wiederherstellen stellt die vorherige Geometrie wieder her, einschließlich nach einem Dienstneustart. Der Vollbildmodus nutzt weiterhin den gesamten Ausgang. Schwebende Fenster können sich überlappen; Kachel-Innenabstände trennen sie nicht.

Die Prozessliste wird jede Sekunde aktualisiert und zeigt die fünf Prozesse mit der höchsten Summe aus aktueller CPU-Auslastung und residentem Speicheranteil.

`Super + Backspace` blendet die Taskleiste mit einem Fade und, sofern das ARGVUS Dock im aktuellen Modus verfügbar ist, auch das Dock ein oder aus. Im Floating-Modus ist das Dock immer verfügbar; im Tile-Modus nur, wenn **In Tile Windows anzeigen** aktiviert ist.

**ARGVUS Dock** · **Super+Alt+D** · Dock anzeigen und fokussieren

Wenn das ARGVUS Dock verfügbar ist, zeigt **Super+Alt+D** es an und überträgt den Tastaturfokus. Der Wechsel in den Floating-Modus zeigt ein Dock wieder an, das im Tile-Modus mit **Super+Backspace** ausgeblendet wurde. Die Sichtbarkeitsregeln gelten in beiden Modi; Immer sichtbar reserviert in beiden Modi Platz. Minimieren und Wiederherstellen bleiben Funktionen des Floating-Modus.

Bewegen Sie den Mauszeiger über ein Anwendungssymbol, um den Namen zu sehen. Beim Klicken zum Öffnen oder Anzeigen der Anwendung springt das Symbol.

### ARGVUS Dock Settings

Ein Rechtsklick auf den Dock-Hintergrund öffnet die Einstellungen. Wählen Sie Bildschirmkante, Ausrichtung und Thema. Immer sichtbar reserviert die normale Symbolgröße einschließlich Innen- und Außenabstand. Die Vergrößerung nutzt einen zusätzlichen Bereich. Automatisches Ausblenden und Überlappungsregeln reservieren keinen Platz. Beim Zurücksetzen bleiben angeheftete Anwendungen und ihre Reihenfolge erhalten.

Der erste Eintrag der Sichtbarkeitsgruppe im Reiter Verhalten ist **In Tile Windows anzeigen** (`/dock/tile_mode`, standardmäßig aus). Dieselbe Einstellung setzt `argvus config set /dock/tile_mode true`; sie wird zur Laufzeit angewendet und durch Zurücksetzen der Standardwerte sowie `argvus config dock-reset` deaktiviert.

```sh
argvus config dock-theme import harbor.json
argvus config set /dock/theme user-harbor
argvus config dock-theme list
argvus config dock-theme remove user-harbor
argvus config dock-reset
```

Bei einer neuen Installation sind diese Anwendungen standardmäßig im Dock angeheftet:

- ARGVUS Launcher
- ARGVUS Files
- Kitty
- Firefox
- ARGVUS Calculator
- ARGVUS Wallpapers
- ARGVUS Focus
- ARGVUS Weather
- ARGVUS Theme Selector
- ARGVUS Layout Mode
- ARGVUS Disk Usage Analyzer
- ARGVUS System Monitor
- ARGVUS Control Center
- ARGVUS Backup

Eine angeheftete Anwendung, die nicht installiert ist, bleibt ausgeblendet, behält ihren Platz und erscheint, sobald sie installiert wird. Diese Standardwerte gelten für neue Installationen und neue Profile; eine bestehende Dock-Konfiguration wird nicht verändert.

Die Docklets Devices, Clipboard und Papierkorb sind standardmäßig aktiviert, in dieser Reihenfolge nach den Anwendungen. Das Standard-Dock-Theme ist **ARGVUS Dark**, mit aktivierter Vergrößerung und Startanimation.

`harbor.json`

```json
{
  "version": 1,
  "id": "user-harbor",
  "name": "Harbor",
  "top": "#486579",
  "bottom": "#172933",
  "border": "#829ca8",
  "indicator": "#e3d094",
  "opacity": 0.92,
  "borderWidth": 1
}
```

#### Startanimation

- Sprunganimation · `true`
- Sprunghöhe · `12` px (4–32)
- Sprungdauer · `450` ms (150–800)

Wählen Sie **ARGVUS Dark** oder **ARGVUS Light** unter Dock-Einstellungen → Erscheinungsbild. Die durchgehende Leiste liegt unter den Symbolen und wächst bei der Vergrößerung mit der Symbolreihe. Die Symbole bleiben im Vordergrund vollständig sichtbar; die Anzeigen liegen auf der Leiste.

The Dock uses the ARGVUS Clipboard and ARGVUS Removable Devices icons for the **Clipboard** and **Devices** docklets, selecting the light or dark variant from the active appearance.

Ein Docklet und das Fenster, das es öffnet, teilen sich ein Symbol. Wenn **Clipboard**, **Devices** oder Projects als Docklet aktiviert ist, fügt sein Fenster dem Dock kein zweites Symbol hinzu. Das Docklet zeigt die Markierung für ein geöffnetes Fenster: Ein Klick aktiviert das Fenster, oder minimiert es, wenn es bereits das fokussierte Fenster ist. Ist das Fenster nicht geöffnet, öffnet ein Klick auf das Docklet es.

Das Docklet **Papierkorb** ist standardmäßig aktiviert; du kannst es unter Dock-Einstellungen → Dock-Zubehör deaktivieren. Sein Symbol zeigt, ob der Papierkorb leer oder voll ist, und zählt auch den Papierkorb anderer Datenträger mit. Es ist immer das letzte Element des Docks, am rechten Ende bzw. unten bei einem vertikalen Dock, unabhängig von Position und Reihenfolge der Docklets; deshalb hat es keine Schaltfläche zum Verschieben nach oben. Ein Klick öffnet den Papierkorb in ARGVUS Files oder im Standarddateimanager, wenn `argvus-files` nicht installiert ist. Mit der rechten Maustaste erhältst du **Öffnen**, **Papierkorb leeren** (deaktiviert, wenn er leer ist) und **Dock-Einstellungen**. Das Leeren fragt immer nach einer Bestätigung, wobei **Abbrechen** den Fokus hat, und löscht die Objekte endgültig. Optionale Pakete: `gvfs` (Status des Papierkorbs) und `argvus-files` (Papierkorb öffnen).

Klicken Sie im Control Panel mit der rechten Maustaste auf die Benachrichtigungszusammenfassung, um Zusammenfassung und Textkörper in getrennten Zeilen in die Zwischenablage zu kopieren. Ohne Textkörper wird nur die Zusammenfassung kopiert. Ein Linksklick klappt die Benachrichtigung weiterhin auf oder zu.
