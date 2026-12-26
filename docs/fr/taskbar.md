---
title: Barre des tâches
description: Utilisez la barre de tâches ARGVUS Quickshell.
---

Survolez les éléments de la barre pour afficher leurs détails dans une bulle. La date affiche les événements du jour, le cas échéant, et l’heure affiche les alarmes et le minuteur d’ARGVUS Clock. Les clics conservent leurs actions.

La barre des tâches et la télémétrie sont des surfaces indépendantes du processus Quickshell géré par `argvus-shell.service`. Utilisez `argvus-taskbar.service` et `argvus-widget-telemetry.service` pour contrôler chaque surface.

Elle communique les espaces de travail, l'état de la fenêtre focalisée, l'accès à l'horloge et au calendrier, le réseau, le Bluetooth, l'audio/média, les notifications, le stockage, l'enregistrement, les actions de maintien d'activité et d'alimentation/session. Les modules de statut exacts peuvent être affectés par les fournisseurs installés et le matériel.

L'icône la plus à gauche ouvre `argvus launcher`. Elle est désactivée par défaut. Lorsqu'elle est activée, elle suit le thème actif : la construction du thème l'affiche dans la couleur de surlignage du thème (`taskbar/menu.svg`, provenant du modèle `taskbar-menu` de ce package), tandis que les thèmes intégrés ARGVUS Dark/ARGVUS Light utilisent `menu-default-dark.svg`/`menu-default-light.svg` (les deux fournis par `argvus-branding`). Utilisez **Panneau de contrôle → Apparence → Barre des tâches → Icônes → Lancement** pour l'activer/désactiver ou pour choisir une image d'icône personnalisée, qui remplace l'icône du thème.

La barre des tâches n'est pas le Panneau de configuration. La barre communique l'état et le statut permanents du bureau ; le Panneau de configuration est une surface d'actions rapides extensible. Les popups de calendrier et de périphériques amovibles sont des applications/surfaces complémentaires, pas des barres des tâches séparées.

Cliquer sur **Mémoire** ou **CPU** ouvre `btop` à l'intérieur du panneau de surveillance ARGVUS thématique, avec un en-tête `ARGVUS` et un pied de page `Esc Close`. L'onglet Kitty en bas affiche l'indice localisé `Press q to close`. Appuyez sur `q` ou `Esc` pour fermer. Le module de température CPU ouvre la vue d'ensemble en direct `argvus sensors`, regroupée par puce. Le module de température GPU apparaît lorsqu'un GPU pris en charge et `btop` sont disponibles ; il montre la température GPU attribuable la plus élevée ou `N/A`, et cliquer dessus ouvre des panneaux btop uniquement GPU dans le même cadre thématique. btop prend en charge jusqu'à six boîtes GPU. Les métriques NVIDIA nécessitent son support GPU et NVML, les métriques AMD nécessitent ROCm SMI, et les métriques Intel nécessitent des interfaces sysfs lisibles. La température GPU n'est affichée que lorsque le système expose une lecture liée à cet appareil ; la température Intel n'est pas disponible depuis btop 1.4.7. Lorsque btop ne peut pas afficher une boîte GPU parce que le support ou un fournisseur manque, le panneau ARGVUS indique que les métriques sont indisponible. ARGVUS ne modifie pas les autorisations du système.

**Titres des fenêtres des moniteurs**

- `ARGVUS Memory Monitor`
- `ARGVUS Processor Monitor`
- `ARGVUS GPU Monitor`
- `ARGVUS Temperature Monitor`

## Position et espacement

La position par défaut est le bord supérieur en mode dock. Le Centre de contrôle expose la position de la barre des tâches et les marges de la barre des tâches/du shell sous **Apparence → Barre des tâches → Position** et **Espaces**, ainsi que le groupe d'utilitaires sous **Apparence → Barre des tâches → Icônes**. L'état de la disposition enregistre des marges indépendantes en haut, à gauche, à droite et en bas. Le mode collant définit par défaut la marge inférieure à `2` et maintient la barre proche du bord ; le mode Espacé utilise une marge de shell par défaut de `18` unités.

La marge de la barre des tâches, l'écart externe de la fenêtre et la géométrie du panneau sont liés mais distincts. Modifier l'un ne réécrit pas toutes les autres valeurs. Si une barre semble visuellement détachée des fenêtres, vérifiez ensemble le mode, les marges de la barre des tâches et l'espacement des fenêtres ; voir [Fenêtres et disposition](/docs/argvus-hyprland/windows-and-layout/).

Le contrôle de la position de la barre des tâches sélectionne actuellement **Haut** ou **Bas**. Les quatre marges indépendantes contrôlent la distance de la barre par rapport à chaque bord de l'écran. Le groupe d'utilitaires peut utiliser le comportement **Automatique** ou **Toujours étendu**. La disponibilité des modules dépend encore du fournisseur et du matériel installés, donc un indicateur Bluetooth, de luminosité ou de stockage manquant n'est pas créé en changeant l'espacement de la barre.

**Hauteur** définit la hauteur de la barre à 24 (par défaut), 28, 32 ou 36 pixels. **Bordure** active ou désactive la bordure de la barre des tâches et définit son épaisseur à 1, 2 ou 3 pixels. L'épaisseur s'applique à la fenêtre de la barre des tâches, aux groupes `right-0`, `right-1`, `focus` et `right-2`, et à la bordure du lecteur MPRIS. L’espace de travail actif s’affiche en couleurs inversées sur un fond rectangulaire. Les infobulles reprennent les couleurs et la police du thème actif. Avec la bordure désactivée, ces bordures sont écrites comme `0px`. Les deux sont des brouillons dans **Centre de Contrôle → Apparence → Barre des tâches** jusqu'à ce que **[ Appliquer ]** soit sélectionné.

**Centre de contrôle → Apparence → Barre des tâches → Icônes → Modules optionnels** contrôle la visibilité des modules d'état et d'action optionnels. Les espaces de travail, le titre de la fenêtre active, les Paramètres et l'Alimentation restent disponibles. **Présentation des espaces de travail** sélectionne les étiquettes des espaces de travail (par défaut) ou les icônes d'application. Les lecteurs MPRIS affichent les détails du morceau dans leurs info-bulles ; le lecteur n'utilise plus un clignotement de couleur continu.

## Transparence et flou

Utilisez **Centre de contrôle → Apparence → Barre des tâches** pour configurer les Icônes utilitaires, la Transparence et le Flou. La transparence et le flou disposent chacun d'un interrupteur d'activation et d'une valeur `0–100%`. Changez les valeurs avec `+` et `-` par paliers de 5 % ; les modifications sont provisoires jusqu'à ce que **[ Appliquer ]** soit sélectionné. Les nouveaux thèmes ont par défaut les deux effets activés à `50%`.
Utilisez `↑/↓` pour naviguer entre les lignes d'activation et de valeur. Appuyez sur `Tab` pour **Actions**, puis activez **[ Appliquer ]**.

## Configuration et remplacements

`argvus config`: `/layout/taskbar`, `/taskbar`, `/fonts/targets/taskbar`.

`$XDG_RUNTIME_DIR/argvus/bars/presentation.json` ← `argvus sessionctl bars-presentation`.

## Windows et panneaux

La barre des tâches est une surface de shell aux côtés du Panneau de configuration et du widget de télémétrie optionnel. Hyprland organise les fenêtres selon l'état de disposition actif, tandis que ces surfaces ont leurs propres ancres et marges. `SUPER + SHIFT + Space` bascule la fenêtre focalisée entre les dispositions en mosaïque et flottantes.

## Horloge et Focus

Le module de temps (`clock#time`) ouvre ou masque le popup ARGVUS Clock et transmet ses coordonnées de clic racine afin qu'il puisse s'aligner avec la barre des tâches et l'écran cliqués. L'indicateur de focus possède son propre groupe `focus` entre le groupe réseau/performance (`right-1`) et la date/heure (`right-0`). Il exécute `argvus focus status --taskbar --follow` sans charger GTK : lorsqu'il est inactif, il affiche l'icône du minuteur, et pendant une phase de focus ou de pause, il ajoute le `MM:SS` restant ; sa couleur identifie la phase et l'état en pause. Le survol de l’indicateur ouvre le panneau Focus Morphing intégré. Il se ferme cinq secondes après que le pointeur a quitté l’indicateur et le panneau ; un clic sur l’indicateur permet toujours de l’ouvrir ou de le fermer. Les deux popups se ferment également avec **Échap** ou un clic à l'extérieur.

## Rechargement

Le service principal est `argvus-taskbar.service`. Lorsqu'un changement de configuration documenté nécessite un rechargement manuel, utilisez le contrôleur de session :

```sh
argvus sessionctl restart taskbar
```
Les pop-ups du calendrier et du stockage amovible utilisent le contrat de coordonnées racine immuable fourni par la build ARGVUS de Quickshell pour identifier le moniteur. Le calendrier suit la surface réelle horizontale de la barre des tâches : il s'ouvre 4 pixels en dessous d'une barre supérieure ou 4 pixels au-dessus d'une barre inférieure, quel que soit l'endroit dans le module de date où il a été cliqué ; le module de date ouvre le calendrier. Ne modifiez pas la configuration d'exécution générée pour effectuer des changements permanents ; utilisez le Centre de Contrôle ou le chemin de remplacement documenté.

Les utilitaires se replient en un expanseur en mode survol et révèlent les commandes activées à l'entrée du pointeur. La visibilité de la barre système contrôle les icônes des applications en arrière-plan ; un plateau vide n’a aucune icône visible. La présentation des icônes des espaces de travail affiche les icônes des applications pour les fenêtres ouvertes à côté des étiquettes des espaces de travail.

## Espaces de travail du projet

Open project workspaces appear in the workspace row. The active project shows its friendly label, path and shortcut in the tooltip. Inactive project workspaces stay hidden; the suitcase icon continues to list open projects across monitors.

`$XDG_RUNTIME_DIR/argvus/project-workspaces.json` · `argvus projects`

Le module **État des mises à jour** a son propre groupe entre Utilitaires et réseau/performance et affiche le nombre de mises à jour de paquets disponibles. Il vérifie les dépôts officiels au démarrage et toutes les heures à l'aide de `checkupdates` (depuis `pacman-contrib`), sans mettre à jour les paquets. **Vérifier AUR** est désactivé par défaut ; lorsqu'il est activé, il vérifie avec `paru` ou `yay`. Au démarrage, le module affiche le dernier résultat connu, enregistré dans `$XDG_CACHE_HOME/argvus/taskbar/update-status/` (normalement `~/.cache/argvus/taskbar/update-status/`), au lieu d'un `0?` rouge tant que le réseau n'est pas prêt ; les paquets mis à jour ou supprimés depuis ne sont pas comptés. Chaque vérification réussie met à jour ce résultat enregistré. Si une vérification échoue et qu'un résultat enregistré existe, le nombre garde sa couleur normale, l'infobulle affiche l'échec à côté de cette source, et une nouvelle vérification est lancée après 30 secondes. L'infobulle sépare les sources et signale les échecs. Un `?` rouge signifie que le total est incomplet ; il n'apparaît que si une source a échoué sans résultat enregistré, ou si **Vérifier AUR** est activé alors que ni `paru` ni `yay` n'est installé. Cliquez sur le module pour ouvrir les mises à jour officielles dans Paquets. Configurez les deux options sous **Icônes → Modules optionnels** et appliquez l'ébauche de la barre des tâches. Le module est activé par défaut.

Après une opération de paquets dans le Control Center (y compris les mises à niveau officielles et AUR), la barre des tâches vérifie automatiquement les mises à jour restantes sans redémarrer. Cette vérification suit aussi les échecs, car certains paquets peuvent déjà avoir changé. La vérification horaire reste active et détecte les opérations effectuées hors du Control Center.

### Navigation par écran

Suivant/précédent parcourt uniquement les espaces existants de l’écran actif : numériques, puis nommés et projets par nom natif, en boucle. Le défilement sur la barre utilise l’écran sous le pointeur. Les espaces spéciaux sont exclus et suspendent le cycle lorsqu’ils sont ouverts. Les raccourcis numériques conservent les identifiants globaux. Les affectations restent dans `/displays/workspaces`.

`argvus config workspace-cycle next|previous [--monitor focused|cursor]`

**Power → ARGVUS Lifecycle** (`argvus-lifecycle`)

Le Presse-papiers est activé par défaut et s’ouvre depuis le groupe des utilitaires de la barre des tâches. Pour arrêter la capture de texte et d’images, décochez cette option dans Control Center → Appearance → Taskbar → Icons → Optional modules, puis sélectionnez Apply. L’icône disparaît et l’historique reste inaccessible jusqu’à la réactivation. Les entrées enregistrées sont conservées.

La lecture dans le navigateur apparaît uniquement si le lecteur indique Spotify comme source. Les infobulles ont un fond sans bordure. Un clic droit sur le lecteur active sa fenêtre, y compris sur un autre espace de travail ; si aucune fenêtre ne correspond au lecteur, l'action précédente est exécutée.

Si la vérification échoue, la barre réessaie après 30 secondes.

Cliquez sur l’icône du presse-papiers ou des agents IA pour ouvrir son panneau. Cliquez de nouveau sur la même icône pour le fermer.

Lorsque la fenêtre active appartient à un lecteur affiché dans la barre, son titre est masqué pour éviter les doublons. Dans le navigateur, il est masqué uniquement s’il identifie la piste en cours.

Un clic gauche sur une icône de la zone de notification active l’application et sa fenêtre correspondante, même sur un autre espace de travail. Le clic droit ouvre son menu s’il est disponible ; le clic central et la molette conservent leurs actions.

L’indicateur de notifications suit le mode Ne pas déranger de Dunst avec `argvus notifications taskbar --follow`. Si la surveillance par événements est indisponible, la barre des tâches interroge la commande d’état existante toutes les deux secondes.

L’indicateur d’enregistrement reçoit son état via `argvus capture video status --taskbar --follow`, une ligne JSON à chaque changement. Si le suivi par événements est indisponible, la barre des tâches exécute `argvus capture video status` chaque seconde. Son info-bulle indique aussi quand le microphone est enregistré. Voir [ARGVUS Capture](/docs/components/argvus-capture/).

Le bouton Control Panel de la barre, le raccourci et la commande IPC ouvrent le panneau Morphing interactif dans le processus de la barre ; Échap ou un clic à l'extérieur le ferme.

## Aperçu dans la barre des tâches

Focus et Clock sont intégrés à la barre des tâches par défaut. Survolez l’heure pour ouvrir Clock. Les panneaux suivent le thème de la barre et les préférences de l’application. Les commandes sans coordonnées ciblent l’écran actif. En cas d’échec de la connexion, la fenêtre GTK prend le relais. Survoler la date ouvre le calendrier intégré ; un clic sur la date l’affiche ou le masque. Le panneau se ferme cinq secondes après que le pointeur a quitté le bouton et le panneau. Les trois panneaux partagent les mêmes boutons, cartes et champs, et chaque bouton a une bordure. Les couleurs et les angles suivent le thème actif : angles droits en mode Sticky, sauf si le réglage global d’arrondi du Control Center les arrondit, et angles arrondis en mode Spaced. Pour l’horloge, la fenêtre GTK de secours ne s’ouvre qu’après un clic ou une commande d’ouverture.

Le calendrier intégré propose une grille mensuelle compacte, un agenda latéral sur les écrans larges et des raccourcis avec icônes. Les paramètres restent ouverts pendant trois secondes à leur ouverture et tant que la liste des langues est affichée.

Lorsqu’une fenêtre est réduite en mode Floating Windows, son espace de travail d’origine reste accessible depuis un bouton de la barre des tâches sur son moniteur d’origine.

## Générateur de mots de passe

Utilitaires · Agents IA · `argvus password-generator` · `Super + Shift + P`

Control Center → Apparence → Barre des tâches → Icônes → Modules optionnels → Générateur de mots de passe · `/taskbar/icons/password_generator_enabled` = `true`

Les icônes des applications de l’espace de travail utilisent l’icône enregistrée lorsque la fenêtre correspond à son entrée de bureau.

### Outils d’accessibilité

`argvus-assistive-tools` · Lecteur d’écran (Orca) · Reconnaissance vocale (Whisper)

Utilisez `Tab` et `Shift+Tab` pour passer d’une commande à l’autre et `Esc` pour fermer le panneau.

## ARGVUS Wellness

Utilitaires · `argvus wellness` · Clic droit : `argvus wellness pause --toggle`

Control Center → Apparence → Barre des tâches → Icônes → Modules optionnels → ARGVUS Wellness · `/taskbar/icons/wellness_enabled` = `false`

L’icône est désactivée par défaut et n’apparaît que si le paquet optionnel `argvus-wellness` est installé. Sa couleur suit les rappels : la couleur normale pendant leur fonctionnement, la couleur d’accent lorsqu’un rappel est affiché, la couleur de pause pendant la pause et une couleur atténuée lorsque le service est arrêté. L’info-bulle affiche le prochain rappel et son heure, le rappel affiché (ou l’état de pause ou d’arrêt) et l’eau du jour. Le clic gauche ouvre ARGVUS Wellness. Le clic droit met en pause ou reprend les rappels, et démarre le service s’il est arrêté. La barre des tâches lit l’état avec `argvus wellness status --taskbar --follow` ; cette lecture ne démarre jamais le service.
