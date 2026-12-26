---
title: Taskleiste
description: Verwenden Sie die ARGVUS Quickshell-Taskleiste.
---

Zeige auf Elemente der Leiste, um Details in einer Infoblase zu sehen. Das Datum zeigt heutige Termine, sofern vorhanden. Die Uhr zeigt Alarme und den Timer von ARGVUS Clock. Klicks behalten ihre Funktionen.

Taskleiste und Telemetrie sind unabhängige Oberflächen im Quickshell-Prozess von `argvus-shell.service`. Die Dienste `argvus-taskbar.service` und `argvus-widget-telemetry.service` steuern die einzelnen Oberflächen.

Sie kommuniziert Arbeitsbereiche, Fokus-Fenster-Status, Uhr- und Kalenderzugriff, Netzwerk, Bluetooth, Audio/Medien, Benachrichtigungen, Speicher, Aufnahme, Aktiv-bleiben- und Strom-/Sitzungsaktionen. Die genauen Statusmodule können durch installierte Anbieter und Hardware beeinflusst werden.

Das linke Symbol öffnet `argvus launcher`. Es ist standardmäßig deaktiviert. Wenn es aktiviert ist, folgt es dem aktiven Thema: Der Theme-Build rendert es in der Highlight-Farbe des Themas (`taskbar/menu.svg`, aus der `taskbar-menu`-Vorlage dieses Pakets), während die integrierten ARGVUS Dark/ARGVUS Light-Themen `menu-default-dark.svg`/`menu-default-light.svg` verwenden (beide bereitgestellt von `argvus-branding`). Verwenden Sie **Systemsteuerung → Erscheinungsbild → Taskleiste → Symbole → Launcher**, um es zu aktivieren/deaktivieren oder ein benutzerdefiniertes Symbolbild auszuwählen, das das Themensymbol überschreibt.

Die Taskleiste ist nicht die Systemsteuerung. Die Leiste kommuniziert den persistenten Desktop-Zustand und -Status; die Systemsteuerung ist eine erweiterbare Oberfläche für Schnellaktionen. Kalender- und Wechseldatenträger-Popups sind Begleit-Anwendungen/-Oberflächen, keine separaten Taskleisten.

Wenn man auf **Speicher** oder **CPU** klickt, öffnet sich `btop` im thematischen ARGVUS-Monitor-Panel, mit einem `ARGVUS`-Kopfzeilenbereich und einem `Esc Close`-Fußbereich. Der untere Kitty-Tab zeigt den lokalisierten `Press q to close`-Hinweis. Drücken Sie `q` oder `Esc`, um zu schließen. Das CPU-Temperaturmodul öffnet die Live-`argvus sensors`-Übersicht, gruppiert nach Chip. Das GPU-Temperaturmodul erscheint, wenn eine unterstützte GPU und `btop` verfügbar sind; es zeigt die höchste zuordenbare GPU-Temperatur oder `N/A` an, und ein Klick darauf öffnet GPU-only-Btop-Panels im selben thematischen Rahmen. Btop unterstützt bis zu sechs GPU-Felder. NVIDIA-Metriken benötigen deren GPU-Unterstützung und NVML, AMD-Metriken benötigen ROCm SMI, und Intel-Metriken benötigen lesbare sysfs-Schnittstellen. Die GPU-Temperatur wird nur angezeigt, wenn das System eine ablesbare Messung zu diesem Gerät bereitstellt; die Intel-Temperatur ist von btop 1.4.7 nicht verfügbar. Wenn btop ein GPU-Feld nicht darstellen kann, weil Unterstützung oder ein Anbieter fehlt, meldet das ARGVUS-Panel, dass Metriken nicht verfügbar sind. nicht verfügbar. ARGVUS ändert keine Systemberechtigungen.

**Fenstertitel der Monitore**

- `ARGVUS Memory Monitor`
- `ARGVUS Processor Monitor`
- `ARGVUS GPU Monitor`
- `ARGVUS Temperature Monitor`

## Position und Abstand

Die Standardposition ist die obere Kante im Dock-Modus. Das Kontrollzentrum zeigt die Taskleistenposition und Taskleisten-/Shell-Ränder unter **Erscheinungsbild → Taskleiste → Position** und **Abstände** sowie die Dienstprogrammgruppe unter **Erscheinungsbild → Taskleiste → Symbole** an. Der Layoutzustand speichert unabhängige obere, linke, rechte und untere Ränder. Im Sticky-Modus wird der untere Rand standardmäßig auf `2` gesetzt und die Leiste nahe an der Kante gehalten; der Spaced-Modus verwendet einen Standard-Shell-Rand von `18`-Einheiten.

Taskleistenrand, äußerer Fensterabstand und Panelgeometrie sind verwandt, aber unterschiedlich. Eine Änderung eines Wertes ändert nicht automatisch alle anderen Werte. Wenn eine Leiste visuell von Fenstern getrennt erscheint, überprüfen Sie den Modus, die Taskleistenränder und den Fensterabstand zusammen; siehe [Windows und Layout](/docs/argvus-hyprland/windows-and-layout/).

Die Steuerung der Taskleistenposition wählt derzeit **Oben** oder **Unten**. Die vier unabhängigen Ränder steuern, wie weit die Leiste von jedem Bildschimrand entfernt sitzt. Die Dienstprogrammgruppe kann das Verhalten **Automatisch** oder **Immer erweitert** verwenden. Die Verfügbarkeit von Modulen hängt weiterhin vom installierten Anbieter und der Hardware ab, daher wird ein fehlender Bluetooth-, Helligkeits- oder Speicheranzeiger nicht durch Ändern des Leistenabstands erstellt.

**Höhe** legt die Leistenhöhe auf 24 (Standard), 28, 32 oder 36 Pixel fest. **Rahmen** schaltet den Taskleistenrahmen ein oder aus und legt seine Dicke auf 1, 2 oder 3 Pixel fest. Die Dicke gilt für das Taskleistenfenster, die Gruppen `right-0`, `right-1`, `focus` und `right-2` sowie für den Rand des MPRIS-Players. Der aktive Arbeitsbereich erscheint in invertierten Farben auf einer rechteckigen Fläche. Tooltips übernehmen dessen Farben und Schrift. Bei ausgeschaltetem Rahmen werden diese Rahmen als `0px` geschrieben. Beide sind Entwürfe in **Systemsteuerung → Erscheinungsbild → Taskleiste**, bis **[ Anwenden ]** ausgewählt wird.

**Systemsteuerung → Erscheinungsbild → Taskleiste → Symbole → Optionale Module** steuert die Sichtbarkeit optionaler Status- und Aktionsmodule. Arbeitsbereiche, der Titel des fokussierten Fensters, Einstellungen und Energie bleiben verfügbar. **Arbeitsbereichspräsentation** wählt Arbeitsbereichsbezeichnungen (Standard) oder Anwendungs-Symbole. MPRIS-Player zeigen Titeldetails in ihren Tooltips an; der Player verwendet keinen kontinuierlichen Farbverlauf mehr.

## Transparenz und Unschärfe

Verwenden Sie **Systemsteuerung → Erscheinungsbild → Taskleiste**, um Dienstprogramm-Symbole, Transparenz und Unschärfe zu konfigurieren. Transparenz und Unschärfe verfügen jeweils über einen Aktivierungsschalter und einen `0–100%`-Wert. Ändern Sie Werte mit `+` und `-` in Schritten von 5 %; Änderungen sind Entwürfe, bis **[ Anwenden ]** ausgewählt wird. Neue Designs aktivieren standardmäßig beide Effekte mit `50%`.
Verwenden Sie `↑/↓`, um zwischen der Aktivierungs- und der Wertezeile zu wechseln. Drücken Sie `Tab` für **Aktionen** und aktivieren Sie dann **[ Anwenden ]**.

## Konfiguration und Überschreibungen

`argvus config`: `/layout/taskbar`, `/taskbar`, `/fonts/targets/taskbar`.

`$XDG_RUNTIME_DIR/argvus/bars/presentation.json` ← `argvus sessionctl bars-presentation`.

## Windows und Bedienfelder

Die Taskleiste ist eine Shell-Oberfläche neben der Systemsteuerung und dem optionalen Telemetrie-Widget. Hyprland ordnet Fenster entsprechend dem aktiven Layoutzustand an, während diese Oberflächen eigene Anker und Ränder haben. `SUPER + SHIFT + Space` wechselt das fokussierte Fenster zwischen gekachelten und schwebenden Layouts.

## Uhr und Fokus

Das Zeitmodul (`clock#time`) öffnet oder versteckt das ARGVUS-Uhr-Popup und übergibt seine root-Klick-Koordinaten, damit es sich mit der angeklickten Taskleiste und dem Monitor ausrichten kann. Der Fokus-Indikator hat seine eigene `focus`-Gruppe zwischen der Netzwerk-/Leistungsgruppe (`right-1`) und Datum/Uhrzeit (`right-0`). Es läuft `argvus focus status --taskbar --follow` ohne GTK zu laden: Während der Leerlaufzeit wird das Timer-Symbol angezeigt, und während einer Fokus- oder Pausenphase fügt es die verbleibende `MM:SS` hinzu; seine Farbe kennzeichnet die Phase und den pausierten Zustand. Wenn der Mauszeiger auf dem Indikator steht, öffnet sich das eingebettete Focus-Morphing-Panel. Es schließt fünf Sekunden, nachdem der Zeiger sowohl den Indikator als auch das Panel verlassen hat; ein Klick auf den Indikator schaltet es weiterhin um. Beide Popups schließen auch mit **Esc** oder einem Klick außerhalb.

## Neu Laden

Der Hauptdienst ist `argvus-taskbar.service`. Wenn eine dokumentierte Konfigurationsänderung ein manuelles Neuladen erfordert, verwenden Sie den Sitzungskontroller:

```sh
argvus sessionctl restart taskbar
```
Kalender- und Wechselspeicher-Popups verwenden den unveränderlichen Root-Koordinaten-Vertrag, der vom ARGVUS Quickshell-Build bereitgestellt wird, um den Monitor zu identifizieren. Der Kalender folgt der tatsächlichen horizontalen Taskleisten-Oberfläche: Er öffnet sich 4 Pixel unter einer oberen Leiste oder 4 Pixel über einer unteren Leiste, unabhängig davon, wo innerhalb des Datumsmoduls geklickt wurde; das Datumsmodul öffnet den Kalender. Bearbeiten Sie die generierte Laufzeitkonfiguration nicht, um dauerhafte Änderungen vorzunehmen; verwenden Sie das Control Center oder den dokumentierten Pfad].

Dienstprogramme reduzieren sich im Hover-Modus zu einem Expander und zeigen aktivierte Steuerungen beim Betreten mit dem Zeiger an. Die Sichtbarkeit der Systemleiste steuert Hintergrundanwendungs-Symbole; eine leere Leiste hat keine sichtbaren Symbole. Die Präsentation der Arbeitsbereichssymbole zeigt Anwendungs-Symbole für offene Fenster neben den Arbeitsbereichsbezeichnungen an.

## Projektarbeitsbereiche

Open project workspaces appear in the workspace row. The active project shows its friendly label, path and shortcut in the tooltip. Inactive project workspaces stay hidden; the suitcase icon continues to list open projects across monitors.

`$XDG_RUNTIME_DIR/argvus/project-workspaces.json` · `argvus projects`

Das **Update-Status**-Modul hat eine eigene Gruppe zwischen Dienstprogrammen und Netzwerk/Leistung und zeigt die Anzahl verfügbarer Paketaktualisierungen an. Es überprüft die offiziellen Repositories beim Start und stündlich mit `checkupdates` (von `pacman-contrib`), ohne Pakete zu aktualisieren. **AUR überprüfen** ist standardmäßig deaktiviert; wenn aktiviert, wird mit `paru` oder `yay` geprüft. Beim Start zeigt das Modul das zuletzt bekannte, gespeicherte Ergebnis in `$XDG_CACHE_HOME/argvus/taskbar/update-status/` (normalerweise `~/.cache/argvus/taskbar/update-status/`) an, statt eines roten `0?`, solange das Netzwerk nicht bereit ist; seitdem aktualisierte oder entfernte Pakete werden dabei nicht mitgezählt. Jede erfolgreiche Prüfung aktualisiert das gespeicherte Ergebnis. Schlägt eine Prüfung fehl und ist ein gespeichertes Ergebnis vorhanden, behält die Anzahl ihre normale Farbe, der Tooltip zeigt den Fehler neben dieser Quelle, und nach 30 Sekunden läuft eine neue Prüfung. Der Tooltip trennt die Quellen und meldet Fehler. Ein rotes `?` bedeutet, dass die Gesamtsumme unvollständig ist; es erscheint nur, wenn eine Quelle fehlgeschlagen ist und kein gespeichertes Ergebnis hat, oder wenn **AUR überprüfen** aktiv ist und weder `paru` noch `yay` installiert ist. Klicken Sie auf das Modul, um die offiziellen Updates in Paketen zu öffnen. Konfigurieren Sie beide Optionen unter **Symbole → Optionale Module** und wenden Sie den Taskleisten-Entwurf an. Das Modul ist standardmäßig aktiviert.

Nach Paketoperationen im Control Center (einschließlich offizieller und AUR-Upgrades) prüft die Taskleiste die verbleibenden Aktualisierungen automatisch ohne Neustart. Dies geschieht auch nach Fehlern, da einige Pakete bereits geändert sein können. Die stündliche Prüfung bleibt aktiv und erkennt Operationen außerhalb des Control Centers.

### Arbeitsbereichswechsel pro Monitor

Vorwärts/rückwärts durchläuft nur vorhandene Arbeitsbereiche des fokussierten Monitors: zuerst numerische, dann benannte und Projekte nach nativem Namen, mit Umlauf. Scrollen auf der Taskleiste verwendet den Monitor unter dem Zeiger. Spezielle Arbeitsbereiche sind ausgeschlossen und unterbrechen den Wechsel, solange sie geöffnet sind. Ziffernkürzel behalten globale IDs. Zuordnungen bleiben in `/displays/workspaces`.

`argvus config workspace-cycle next|previous [--monitor focused|cursor]`

**Power → ARGVUS Lifecycle** (`argvus-lifecycle`)

Die Zwischenablage ist standardmäßig aktiv und lässt sich über die Dienstprogrammgruppe der Taskleiste öffnen. Um keine Texte und Bilder mehr zu erfassen, deaktivieren Sie die Option unter Control Center → Appearance → Taskbar → Icons → Optional modules und wählen Sie Apply. Das Symbol verschwindet und der Verlauf ist bis zur erneuten Aktivierung gesperrt. Gespeicherte Einträge bleiben erhalten.

Browsermedien erscheinen nur, wenn der Player Spotify als Quelle angibt. Tooltips haben einen rahmenlosen Hintergrund. Ein Rechtsklick auf den Player aktiviert sein Fenster, auch auf einem anderen Arbeitsbereich; passt kein Fenster zum Player, wird die bisherige Aktion ausgeführt.

Schlägt die Prüfung fehl, versucht es die Leiste nach 30 Sekunden erneut.

Ein Klick auf das Symbol der Zwischenablage oder der KI-Agenten öffnet das jeweilige Fenster. Ein erneuter Klick auf dasselbe Symbol schließt es.

Gehört das fokussierte Fenster zu einem angezeigten Player, wird sein Titel ausgeblendet, um Dopplungen zu vermeiden. Im Browser geschieht dies nur, wenn der Titel den aktuellen Track bezeichnet.

Ein Linksklick auf ein Taskleistensymbol aktiviert die Anwendung und fokussiert ihr passendes Fenster, auch auf einem anderen Arbeitsbereich. Ein Rechtsklick öffnet das verfügbare Anwendungsmenü; Mittelklick und Mausrad behalten ihre Aktionen.

Die Benachrichtigungsanzeige verfolgt den Nicht-stören-Modus von Dunst mit `argvus notifications taskbar --follow`. Ist die ereignisbasierte Überwachung nicht verfügbar, fragt die Taskleiste den Status alle zwei Sekunden mit dem bisherigen Befehl ab.

Die Aufnahmeanzeige erhält ihren Status über `argvus capture video status --taskbar --follow`, eine JSON-Zeile bei jeder Änderung. Ist die Ereignisüberwachung nicht verfügbar, führt die Taskleiste `argvus capture video status` jede Sekunde aus. Ihr Tooltip zeigt außerdem an, wenn das Mikrofon aufgenommen wird. Siehe [ARGVUS Capture](/docs/components/argvus-capture/).

Die Control-Panel-Schaltfläche der Taskbar, die Tastenkombination und der IPC-Befehl öffnen das interaktive Morphing-Panel im Taskbar-Prozess; Esc oder ein Klick außerhalb schließt es.

## Taskbar-Vorschau

Focus und Clock sind standardmäßig in die Taskbar integriert. Bewege den Mauszeiger über die Uhrzeit, um Clock zu öffnen. Die integrierten Ansichten übernehmen das Theme und die Anwendungseinstellungen. Befehle ohne Koordinaten verwenden den fokussierten Monitor. Schlägt die Verbindung fehl, öffnet sich das GTK-Fenster. Über dem Datum öffnet sich der eingebettete Kalender; ein Klick auf das Datum schaltet ihn um. Es schließt fünf Sekunden, nachdem der Zeiger sowohl die Schaltfläche als auch das Panel verlassen hat. Die drei Panels teilen sich dieselben Schaltflächen, Karten und Felder, und jede Schaltfläche hat einen Rahmen. Farben und Ecken folgen dem aktiven Theme: Im Sticky-Modus sind die Ecken eckig, außer die globale Eckenrundung im Control Center ist aktiv; im Spaced-Modus sind sie abgerundet. Beim Clock steht GTK als Ausweichlösung nur nach einem Klick oder einem Öffnungsbefehl zur Verfügung.

Der integrierte Kalender bietet ein kompaktes Monatsraster, eine seitliche Agenda auf breiten Bildschirmen und Symbole für Kalenderaktionen. Die Einstellungen bleiben beim Wechsel drei Sekunden lang und bei geöffneter Sprachauswahl geöffnet.

Wenn ein Fenster im Modus „Floating Windows“ minimiert wird, bleibt sein ursprünglicher Arbeitsbereich als Schaltfläche in der Taskleiste des ursprünglichen Monitors verfügbar.

## Passwortgenerator

Dienstprogramme · KI-Agenten · `argvus password-generator` · `Super + Shift + P`

Control Center → Erscheinungsbild → Taskleiste → Symbole → Optionale Module → Passwortgenerator · `/taskbar/icons/password_generator_enabled` = `true`

Anwendungssymbole im Arbeitsbereich verwenden das registrierte Symbol, wenn das Fenster einem Desktop-Eintrag zugeordnet ist.

### Bedienungshilfen

`argvus-assistive-tools` · Bildschirmleser (Orca) · Spracherkennung (Whisper)

Mit `Tab` und `Shift+Tab` zwischen den Steuerelementen wechseln und mit `Esc` das Panel schließen.

## ARGVUS Wellness

Dienstprogramme · `argvus wellness` · Rechtsklick: `argvus wellness pause --toggle`

Control Center → Erscheinungsbild → Taskleiste → Symbole → Optionale Module → ARGVUS Wellness · `/taskbar/icons/wellness_enabled` = `false`

Das Symbol ist standardmäßig ausgeblendet und erscheint nur, wenn das optionale Paket `argvus-wellness` installiert ist. Seine Farbe richtet sich nach den Erinnerungen: normal, solange sie laufen, Akzentfarbe, während eine Erinnerung auf dem Bildschirm steht, die Pausenfarbe bei Pause und eine gedämpfte Farbe, wenn der Dienst gestoppt ist. Der Tooltip zeigt die nächste Erinnerung mit Uhrzeit, die Erinnerung auf dem Bildschirm (oder dass Erinnerungen pausiert oder gestoppt sind) und das Wasser von heute. Linksklick öffnet ARGVUS Wellness. Rechtsklick pausiert oder setzt die Erinnerungen fort und startet den Dienst, wenn er gestoppt ist. Die Taskleiste liest den Status mit `argvus wellness status --taskbar --follow`; das Lesen des Status startet den Dienst nicht.
