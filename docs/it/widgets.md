---
title: Widget
description: Configura i widget opzionali di telemetria del sistema.
---
`argvus widget-telemetry` fornisce una superficie Quickshell ausiliaria opzionale per le informazioni di sistema. I suoi blocchi attuali sono **Sistema**, **CPU/GPU**, **Memoria**, **Archiviazione**, **Processi**, **Rete** e **Scorciatoie**. Il blocco Scorciatoie è memorizzato con la chiave `keys` nel file di stato.

Usa **Pannello di Controllo → Aspetto → Telemetria dei Widget** per abilitare la superficie e attivare o disattivare singoli blocchi. Disabilitare un blocco nasconde quel modulo di telemetria dal profilo Quickshell; non disinstalla un pacchetto né interrompe il resto della sessione. L'interruttore principale controlla la superficie di telemetria nel suo insieme.

La barra delle applicazioni e la telemetria sono superfici indipendenti del processo Quickshell gestito da `argvus-shell.service`. Usa `argvus-taskbar.service` e `argvus-widget-telemetry.service` per controllare ogni superficie.

`/effects/widget_telemetry_enabled` · `widget-telemetry-blocks`

Il controller supporta:

`argvus widget-telemetry toggle blocks set <block> <enabled|disabled>` · `argvus widget-telemetry toggle apply-state`

Il servizio è `argvus-widget-telemetry.service` ed è gestito da `argvus-session`. Non esiste un pulsante di reset separato per blocco nella pagina attuale: riattiva il blocco, oppure utilizza la gestione dello stato supportata dal provider, invece di modificare l'output generato da Quickshell.

## Trasparenza e sfocatura

Usa **Centro di Controllo → Aspetto → Telemetria Widget** per configurare l'interruttore principale, le sessioni di telemetria, Trasparenza e Sfocatura. Entrambi gli effetti hanno interruttori di attivazione indipendenti e valori `0–100%`. Usa `+` e `-` a passi del 5% e seleziona **[ Applica ]**; i valori vengono applicati solo dopo la conferma e sono salvati per il tema attivo.
Usa `↑/↓` per spostarti tra le righe di attivazione e valori. Premi `Tab` per **Azioni**, quindi attiva **[ Applica ]**.

Il modulo della temperatura GPU viene mostrato quando DRM/sysfs espone una GPU NVIDIA, AMD o Intel supportata e `btop` è installato. Il suo valore è la temperatura valida più alta che può essere attribuita a una delle GPU rilevate; quando nessun sensore è esposto, mostra `N/A`. Cliccando su di esso si aprono i pannelli GPU-only di btop in Kitty tramite `argvus tui-terminal` usando il profilo `taskbar-monitor`. Premere `q` o `Esc` per chiudere; la scheda inferiore localizzata dice `Press q to close`. btop 1.4.7 supporta fino a sei box GPU. Le metriche NVIDIA richiedono il supporto GPU di btop e NVML; AMD richiede il supporto GPU di btop e ROCm SMI; Intel richiede interfacce sysfs leggibili. Le temperature di NVIDIA nouveau, AMD e Intel appaiono solo quando è esposto un sensore hwmon collegato. ARGVUS non altera i permessi né aggiunge helper privilegiati. Il pacchetto della barra delle applicazioni dipende da btop; i fornitori del produttore restano opzionali.


L'icona opzionale degli agenti AI in gruppo/destra-2 apre il menu argvus-ai. Viene controllata ogni cinque secondi ed è nascosta quando l'assistente è assente o non ci sono agenti disponibili. Claude è offerto come installabile quando mise è presente. Selezionandolo si apre il terminale ARGVUS, lo installa nel profilo utente corrente se mancante, poi lo avvia con la sua directory binaria nel PATH del processo. Non viene utilizzato alcun hook di installazione del pacchetto. Ricaricare la barra per caricare la configurazione di sistema aggiornata; le copie dell'utente non vengono sovrascritte.

Il launcher AI utilizza nf-md-robot (U+F06A9) con Symbols Nerd Font Mono. Il proiettore di aspetto lo preserva in gruppo/destra-2 insieme al microfono e ai controlli audio.

## Selettore della modalità finestra

L'icona della finestra in `group/right-2`, dopo l'espansore dell'utilità, apre un popup GTK con **Finestre a Piastrelle (Predefinito)** e **Finestre Fluttuanti**. La preferenza corrente è contrassegnata. Seleziona un'opzione per applicarla immediatamente; Esc o cliccare all'esterno chiude il popup. L'icona riflette la modalità effettiva, con uno stile in sospeso/errore quando l'applicazione non ha completato. Il popup segue la posizione della barra delle applicazioni e il tema attuale.

L'impostazione è condivisa con **Centro di Controllo → Desktop & Input → Hyprland → Finestre → Modalità**. Fluttuante influenza tutte le finestre delle applicazioni attraverso monitor e spazi di lavoro. Tornare a Piastrelle preserva le finestre che erano originariamente fluttuanti. La selezione persiste tra i login.

`argvus window-mode-menu` · `argvus window-mode-menu --status`

## Pulsanti delle finestre e barra delle applicazioni

La modalità flottante aggiunge una barra del titolo ARGVUS con **Minimizza**, **Massimizza / Ripristina** e **Chiudi** alle finestre delle applicazioni normali. Fare doppio clic sulla barra del titolo alterna la massimizzazione. La decorazione aggiuntiva è nascosta in Tile e a schermo intero. Le applicazioni che disegnano i propri controlli possono visualizzare entrambe le barre; i controlli ARGVUS uniformi sono intenzionali.

In modalità flottante, il Dock ARGVUS raggruppa le applicazioni e mostra gli elementi fissati nello Shell condiviso. Configura posizione e visibilità nel Centro di controllo. Trascina un’icona per riordinarla: le altre icone si spostano per fare spazio durante il trascinamento. L’ordine degli elementi fissati viene salvato. Anche le applicazioni aperte non fissate possono essere riordinate tra loro, ma quest’ordine vale solo per la sessione. **Serratura** nel menu del Dock impedisce il riordino.

L’icona della modalità finestre è nascosta per impostazione predefinita; attivala in Control Center → Appearance → Taskbar → Icons → Optional modules.

La minimizzazione utilizza lo spazio di lavoro riservato `special:argvus-minimized`. Non utilizzare manualmente quello spazio di lavoro. Il processo `argvus windows service` registra l'identità, lo spazio di lavoro/monitor originale, la geometria, lo stato a schermo intero/massimizzazione e lo stato di ancoraggio in un registro runtime specifico per l'istanza del compositore sotto `$XDG_RUNTIME_DIR/argvus`. I record sopravvivono a un riavvio del servizio o a un ricaricamento della configurazione, ma non attraversano le sessioni del compositore. La chiusura di una finestra rimuove il suo record. Se un monitor scompare, il ripristino utilizza un output disponibile. Una barra di ripristino mancante o guasta impedisce nuove minimizzazioni; un ripristino fallito mantiene il record e la barra di ripristino.

La sessione possiede `argvus-windows.service` e `argvus-window-bar.service`. Quest'ultimo ospita il Dock, che in Tile viene mostrato solo quando **Mostra in Tile Windows** è attivo. Il plugin hyprbars è incluso da `argvus-hyprland`, costruito per l'ABI Hyprland 0.57.0 su x86_64; non è compilato nella directory home dell'utente. Ricompila il plugin con un aggiornamento dell'ABI del compositore.Comandi: `argvus windows list --json`, `watch --json`, `position top|bottom`, `restore-all` e `minimize|restore|activate|maximize|close ADDRESS`. Gli indirizzi delle finestre provengono dalla lista. `position top --persist` memorizza/proietta la preferenza senza riavviare la barra principale. I dettagli di configurazione e degli errori di runtime vengono scritti sul giornale; i fallimenti delle azioni visibili mostrano anche una notifica tradotta.

In **Spaced + Floating**, le finestre rispettano i margini esterni e le aree riservate da entrambe le barre. I confini includono il bordo e il titolo, che si trova all'interno dello stesso bordo della finestra. Il massimizzare tramite ARGVUS controlla riempie quest'area con margini; il ripristino recupera la geometria precedente, anche dopo il riavvio di un servizio. Lo schermo intero utilizza ancora l'intero output. Le finestre flottanti possono sovrapporsi; gli spazi interni del tiling non le separano.

La sezione dei processi si aggiorna ogni secondo e mostra i cinque processi con la somma più alta delle percentuali di CPU recente e memoria residente.

`Super + Backspace` nasconde e mostra la barra delle applicazioni con una dissolvenza e, quando il Dock ARGVUS è disponibile nella modalità corrente, il Dock. Il Dock è sempre disponibile in Floating Windows; in Tile Windows lo è solo quando **Mostra in Tile Windows** è attivo.

**ARGVUS Dock** · **Super+Alt+D** · Mostra il Dock e sposta il focus

Quando il Dock ARGVUS è disponibile, **Super+Alt+D** lo mostra e trasferisce il focus della tastiera. Passare a Floating Windows mostra di nuovo un Dock nascosto con **Super+Backspace** in Tile. Le politiche di visibilità si applicano in entrambe le modalità; Sempre visibile riserva spazio in entrambe. Minimizzare e ripristinare restano funzioni di Floating Windows.

Passa il puntatore su un’icona per vedere il nome dell’applicazione. Quando fai clic per aprire o mostrare un’applicazione, l’icona rimbalza.

### ARGVUS Dock Settings

Fare clic destro sullo sfondo del Dock per aprire le impostazioni. Scegliere bordo, allineamento e tema. Sempre visibile riserva la dimensione normale delle icone con spaziatura interna e margine esterno. Lo zoom usa un’area aggiuntiva. Le modalità di scomparsa automatica e sovrapposizione non riservano spazio. Il ripristino conserva le applicazioni fissate e il loro ordine.

Il primo elemento del gruppo di visibilità nella scheda Comportamento è **Mostra in Tile Windows** (`/dock/tile_mode`, disattivato per impostazione predefinita). La stessa preferenza si imposta con `argvus config set /dock/tile_mode true`, si applica a runtime e viene disattivata da Ripristina valori predefiniti e da `argvus config dock-reset`.

```sh
argvus config dock-theme import harbor.json
argvus config set /dock/theme user-harbor
argvus config dock-theme list
argvus config dock-theme remove user-harbor
argvus config dock-reset
```

In una nuova installazione, queste applicazioni sono fissate al Dock per impostazione predefinita:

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

Un'applicazione fissata ma non installata resta nascosta, mantiene la sua posizione e compare quando viene installata. Questi valori predefiniti si applicano alle nuove installazioni e ai nuovi profili; una configurazione del Dock esistente non viene modificata.

I docklet Devices, Clipboard e Cestino sono abilitati per impostazione predefinita, in quest'ordine, dopo le applicazioni. Il tema predefinito del Dock è **ARGVUS Dark**, con ingrandimento e animazione di avvio attivi.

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

#### Animazione di avvio

- Animazione di rimbalzo · `true`
- Altezza del rimbalzo · `12` px (4–32)
- Durata del rimbalzo · `450` ms (150–800)

Scegli **ARGVUS Dark** o **ARGVUS Light** in Impostazioni Dock → Aspetto. La base continua resta dietro le icone e si allarga seguendo la fila durante l’ingrandimento, così le icone laterali restano sulla base. Le icone rimangono interamente visibili in primo piano. Gli indicatori si trovano sopra la base.

The Dock uses the ARGVUS Clipboard and ARGVUS Removable Devices icons for the **Clipboard** and **Devices** docklets, selecting the light or dark variant from the active appearance.

Un docklet e la finestra che apre condividono un'unica icona. Quando **Clipboard**, **Devices** o Projects è abilitato come docklet, la sua finestra non aggiunge una seconda icona al Dock: il docklet mostra l'indicatore di finestra aperta e un clic su di esso attiva la finestra, oppure la riduce a icona se è già la finestra in primo piano. Se la finestra non è aperta, un clic sul docklet la apre.

Il docklet **Cestino** è abilitato per impostazione predefinita; puoi disattivarlo in Impostazioni Dock → Accessori del Dock. La sua icona indica se il cestino è vuoto o pieno, contando anche il cestino degli altri dischi. È sempre l'ultimo elemento del Dock, all'estremità destra o in basso in un Dock verticale, indipendentemente dalla posizione o dall'ordine dei docklet, quindi non ha un pulsante per spostarlo verso l'alto. Un clic apre il cestino in ARGVUS Files o nel gestore di file predefinito se `argvus-files` non è installato. Il clic destro offre **Apri**, **Svuota il cestino** (disattivato se è vuoto) e **Impostazioni Dock**. Lo svuotamento chiede sempre conferma, con **Annulla** selezionato, ed elimina definitivamente gli elementi. Pacchetti opzionali: `gvfs` (stato del cestino) e `argvus-files` (apertura del cestino).

Nel Control Panel, fai clic con il tasto destro sul riepilogo di una notifica per copiare riepilogo e corpo negli appunti su righe separate. Se il corpo è assente, viene copiato solo il riepilogo. Il clic sinistro continua a espandere o comprimere la notifica.
