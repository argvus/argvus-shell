---
title: Widgets
description: Configurer des widgets de télémétrie système optionnels.
---
`argvus widget-telemetry` fournit une surface Quickshell auxiliaire optionnelle pour les informations système. Ses blocs actuels sont **Système**, **CPU/GPU**, **Mémoire**, **Stockage**, **Processus**, **Réseau** et **Raccourcis**. Le bloc Raccourcis est stocké avec la clé `keys` dans le fichier d'état.

Utilisez **Centre de contrôle → Apparence → Télémétrie des widgets** pour activer la surface et activer ou désactiver les blocs individuellement. La désactivation d'un bloc masque ce module de télémétrie dans le profil Quickshell ; cela n’a pas pour effet de désinstaller un paquet ou d’arrêter le reste de la session. L'interrupteur principal contrôle la surface de télémétrie dans son ensemble.

La barre des tâches et la télémétrie sont des surfaces indépendantes du processus Quickshell géré par `argvus-shell.service`. Utilisez `argvus-taskbar.service` et `argvus-widget-telemetry.service` pour contrôler chaque surface.

`/effects/widget_telemetry_enabled` · `widget-telemetry-blocks`

Le contrôleur prend en charge :

`argvus widget-telemetry toggle blocks set <block> <enabled|disabled>` · `argvus widget-telemetry toggle apply-state`

Le service est `argvus-widget-telemetry.service` et est géré par `argvus-session`. Il n'y a pas de bouton de réinitialisation séparé par bloc dans la page actuelle : activez de nouveau le bloc, ou utilisez la gestion d'état prise en charge par le fournisseur, au lieu de modifier la sortie Quickshell générée.

## Transparence et flou

Utilisez **Centre de contrôle → Apparence → Télémétrie des widgets** pour configurer l'interrupteur principal, les sessions de télémétrie, la transparence et le flou. Les deux effets disposent d'interrupteurs d'activation indépendants et de valeurs `0–100%`. Utilisez `+` et `-` par étapes de 5 % et sélectionnez **[ Appliquer ]** ; les valeurs ne sont appliquées qu'après confirmation et sont enregistrées pour le thème actif. Utilisez `↑/↓` pour passer entre les lignes d'activation et de valeur. Appuyez sur `Tab` pour **Actions**, puis activez **[ Appliquer ]**.

Le module de température GPU est affiché lorsque DRM/sysfs expose un GPU NVIDIA, AMD ou Intel pris en charge et que `btop` est installé. Sa valeur est la température valide la plus élevée pouvant être attribuée à l'un des GPU détectés ; lorsqu'aucun capteur n'est exposé, il affiche `N/A`. En cliquant dessus, il ouvre les panneaux btop uniquement pour GPU dans Kitty via `argvus tui-terminal` en utilisant le profil `taskbar-monitor`. Appuyez sur `q` ou `Esc` pour fermer ; l'onglet inférieur localisé affiche `Press q to close`. btop 1.4.7 prend en charge jusqu'à six boîtes GPU. Les métriques NVIDIA nécessitent le support GPU de btop et NVML ; AMD nécessite le support GPU de btop et ROCm SMI ; Intel nécessite des interfaces sysfs lisibles. Les températures NVIDIA nouveau, AMD et Intel apparaissent uniquement lorsqu'un capteur hwmon lié est exposé. ARGVUS ne modifie pas les permissions et n'ajoute pas d'aides privilégiés. Le paquet de la barre des tâches dépend de btop ; les fournisseurs du fabricant restent optionnels.


L'icône optionnelle des agents IA dans group/right-2 ouvre le menu argvus-ai. Elle est vérifiée toutes les cinq secondes et cachée lorsque l'assistant est absent ou qu'aucun agent n'est disponible. Claude est proposé comme installable lorsque mise est présent. La sélectionner ouvre le terminal ARGVUS, l'installe dans le profil utilisateur actuel si manquant, puis le lance avec son répertoire binaire dans le PATH du processus. Aucun hook d'installation de package n'est utilisé. Rechargez la barre pour charger la configuration système mise à jour ; les copies utilisateurs ne sont pas écrasées.

Le lanceur IA utilise nf-md-robot (U+F06A9) avec Symbols Nerd Font Mono. Le projecteur d'apparence le conserve dans group/right-2 aux côtés du microphone et des contrôles audio.

## Sélecteur de mode fenêtre

L'icône de la fenêtre dans `group/right-2`, après l'extension de l'utilitaire, ouvre une fenêtre contextuelle GTK avec **Fenêtres en Mosaïque (Par défaut)** et **Fenêtres Flottantes**. La préférence actuelle est indiquée. Sélectionnez une option pour l'appliquer immédiatement ; Échap ou un clic à l'extérieur ferme la fenêtre contextuelle. L'icône reflète le mode effectif, avec un style en attente/erreur lorsque l'application n'a pas terminé. La fenêtre contextuelle suit la position de la barre des tâches et le thème actuel.

Le réglage est partagé avec **Centre de Contrôle → Bureau & Entrée → Hyprland → Fenêtres → Mode**. Flotter affecte toutes les fenêtres des applications sur tous les moniteurs et espaces de travail. Revenir à Mosaïque préserve les fenêtres qui étaient à l'origine flottantes. La sélection persiste entre les connexions.

`argvus window-mode-menu` · `argvus window-mode-menu --status`

## Boutons de fenêtre et barre des applications

Le mode flottant ajoute une barre de titre ARGVUS avec **Réduire**, **Agrandir / Restaurer** et **Fermer** aux fenêtres d'application normales. Un double-clic sur la barre de titre bascule la maximisation. La décoration supplémentaire est masquée en mode Tuile et plein écran. Les applications qui dessinent leurs propres contrôles peuvent afficher les deux barres ; des contrôles ARGVUS uniformes sont intentionnels.

En mode flottant, le Dock ARGVUS groupe les applications et affiche les éléments épinglés dans le Shell partagé. Réglez sa position et sa visibilité dans le Centre de contrôle. Faites glisser une icône pour la réordonner : les autres icônes se décalent pendant le glissement. L’ordre des éléments épinglés est enregistré. Les applications ouvertes non épinglées peuvent aussi être réordonnées entre elles, mais cet ordre ne vaut que pour la session. **Verrouillage** dans le menu du Dock empêche le réordonnancement.

L’icône du mode de fenêtres est masquée par défaut ; activez-la dans Control Center → Appearance → Taskbar → Icons → Optional modules.

La minimisation utilise l’espace de travail réservé `special:argvus-minimized`. N’utilisez pas cet espace de travail manuellement. Le processus `argvus windows service` enregistre l’identité, l’espace de travail/moniteur d’origine, la géométrie, l’état plein écran/maximisé et l’état d’épinglage dans un registre d’exécution spécifique à l’instance du compositeur sous `$XDG_RUNTIME_DIR/argvus`. Les enregistrements survivent à un redémarrage du service ou à un rechargement de configuration, mais ne traversent pas les sessions de compositeur. La fermeture d’une fenêtre supprime son enregistrement. Si un moniteur disparaît, la restauration utilise une sortie disponible. Une barre de récupération manquante ou défaillante empêche de nouvelles minimisations ; une restauration échouée conserve l’enregistrement et la barre de récupération.

La session possède `argvus-windows.service` et `argvus-window-bar.service`. Ce dernier héberge le Dock, qui en mode Tile n’est affiché que lorsque **Afficher dans Tile Windows** est activé. Le plugin hyprbars est fourni par `argvus-hyprland`, construit pour l’ABI Hyprland 0.57.0 sur x86_64 ; il n’est pas compilé dans le répertoire personnel de l’utilisateur. Reconstruisez le plugin lors d’une mise à jour de l’ABI du compositeur.Commandes : `argvus windows list --json`, `watch --json`, `position top|bottom`, `restore-all` et `minimize|restore|activate|maximize|close ADDRESS`. Les adresses des fenêtres proviennent de la liste. `position top --persist` stocke/projette la préférence sans redémarrer la barre principale. Les détails de configuration et d'erreurs d'exécution sont écrits dans le journal ; les échecs d'action visibles affichent également une notification traduite.

En **Espacé + Flottant**, les fenêtres respectent les marges extérieures et les zones réservées par les deux barres. Les limites incluent la bordure et le titre, qui se situe à l'intérieur de la même bordure de fenêtre. La maximisation via les contrôles ARGVUS remplit cette zone avec des marges ; la restauration récupère la géométrie précédente, y compris après le redémarrage d'un service. Le mode plein écran utilise toujours la sortie complète. Les fenêtres flottantes peuvent se chevaucher ; les marges internes du tiling ne les séparent pas.

La section des processus est actualisée chaque seconde et affiche les cinq processus dont la somme des pourcentages de CPU récent et de mémoire résidente est la plus élevée.

`Super + Backspace` masque et affiche la barre des tâches avec un fondu et, lorsque le Dock ARGVUS est disponible dans le mode actuel, le Dock. Le Dock est toujours disponible en Floating Windows ; en Tile Windows, il ne l’est que si **Afficher dans Tile Windows** est activé.

**ARGVUS Dock** · **Super+Alt+D** · Afficher le Dock et lui donner le focus

Lorsque le Dock ARGVUS est disponible, **Super+Alt+D** l’affiche et transfère le focus clavier. Passer en Floating Windows réaffiche un Dock masqué avec **Super+Backspace** en Tile. Les politiques de visibilité s’appliquent dans les deux modes ; Toujours visible réserve de l’espace dans les deux modes. La minimisation et la restauration restent des fonctions de Floating Windows.

Survolez une icône d’application pour afficher son nom. Un clic pour ouvrir ou afficher l’application fait rebondir l’icône.

### ARGVUS Dock Settings

Un clic droit sur le fond du Dock ouvre ses paramètres. Choisissez le bord, l’alignement et le thème. Toujours visible réserve la taille normale des icônes avec les marges intérieures et extérieures. Le zoom utilise une zone supplémentaire. Le masquage automatique et les règles de chevauchement ne réservent aucun espace. La réinitialisation conserve les applications épinglées et leur ordre.

Le premier élément du groupe de visibilité de l’onglet Comportement est **Afficher dans Tile Windows** (`/dock/tile_mode`, désactivé par défaut). Ce même réglage s’applique avec `argvus config set /dock/tile_mode true`, prend effet à l’exécution et est désactivé par Réinitialiser les valeurs par défaut et par `argvus config dock-reset`.

```sh
argvus config dock-theme import harbor.json
argvus config set /dock/theme user-harbor
argvus config dock-theme list
argvus config dock-theme remove user-harbor
argvus config dock-reset
```

Lors d'une nouvelle installation, ces applications sont épinglées au Dock par défaut :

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

Une application épinglée mais non installée reste masquée, conserve sa place et apparaît lorsqu'elle est installée. Ces valeurs par défaut s'appliquent aux nouvelles installations et aux nouveaux profils ; une configuration existante du Dock n'est pas modifiée.

Les docklets Devices, Clipboard et Corbeille sont activés par défaut, dans cet ordre, après les applications. Le thème du Dock par défaut est **ARGVUS Dark**, avec l'agrandissement et l'animation de lancement activés.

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

#### Animation de lancement

- Animation de rebond · `true`
- Hauteur du rebond · `12` px (4–32)
- Durée du rebond · `450` ms (150–800)

Choisissez **ARGVUS Dark** ou **ARGVUS Light** dans Paramètres du Dock → Apparence. La base continue reste derrière les icônes et s’élargit avec la rangée pendant l’agrandissement, afin que les icônes latérales restent dessus. Les icônes restent entièrement visibles au premier plan et les indicateurs sont affichés sur la base.

The Dock uses the ARGVUS Clipboard and ARGVUS Removable Devices icons for the **Clipboard** and **Devices** docklets, selecting the light or dark variant from the active appearance.

Un docklet et la fenêtre qu'il ouvre partagent une seule icône. Lorsque **Clipboard**, **Devices** ou Projects est activé comme docklet, sa fenêtre n'ajoute pas une seconde icône au Dock : le docklet affiche l'indicateur de fenêtre ouverte, et un clic dessus active la fenêtre, ou la réduit si elle est déjà la fenêtre active. Si la fenêtre n'est pas ouverte, un clic sur le docklet l'ouvre.

Le docklet **Corbeille** est activé par défaut ; vous pouvez le désactiver dans Paramètres du Dock → Accessoires du Dock. Son icône indique si la corbeille est vide ou pleine, et compte aussi la corbeille des autres disques. Il est toujours le dernier élément du Dock, à l'extrémité droite ou en bas d'un Dock vertical, quelle que soit la position ou l'ordre des docklets ; il n'a donc pas de bouton de déplacement vers le haut. Un clic ouvre la corbeille dans ARGVUS Files, ou dans le gestionnaire de fichiers par défaut si `argvus-files` n'est pas installé. Le clic droit propose **Ouvrir**, **Vider la corbeille** (désactivé lorsqu'elle est vide) et **Paramètres du Dock**. Le vidage demande toujours confirmation, avec **Annuler** sélectionné, et supprime définitivement les éléments. Paquets facultatifs : `gvfs` (état de la corbeille) et `argvus-files` (ouverture de la corbeille).

Dans Control Panel, cliquez avec le bouton droit sur le résumé d’une notification pour copier le résumé et le corps dans le presse-papiers sur des lignes distinctes. Sans corps, seul le résumé est copié. Le clic gauche continue de développer ou réduire la notification.
