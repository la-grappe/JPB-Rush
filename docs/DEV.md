# JPB Rush — Développement (vertical slice)

Prototype jouable en **Godot 4** (GDScript). Ce document couvre l'installation locale, le
lancement et les contrôles. Le projet est écrit à la main : au tout premier lancement, Godot
importe les ressources et régénère les `uid` / le cache `.godot/` (ignoré par git).

## Installer Godot

1. Télécharger **Godot 4.3+ Standard** (GDScript, *pas* la version .NET/Mono) sur
   [godotengine.org/download](https://godotengine.org/download) — archive ZIP portable, aucune
   installation système requise.
2. Extraire l'exécutable (ex. `Godot_v4.x-stable_win64.exe`) où tu veux.

## Ouvrir et lancer

1. Lancer l'exécutable Godot → **Import** → sélectionner le `project.godot` à la racine du dépôt.
2. Appuyer sur **F5** pour lancer (la scène principale est `scenes/Main.tscn`).

### Smoke-test rapide en ligne de commande

> **Premier lancement sur un clone neuf : importer d'abord.** Le cache des classes globales
> (`.godot/global_script_class_cache.cfg`, ignoré par git) n'existe pas encore, donc les
> `class_name` ne sont pas enregistrés et le test de parse ci-dessous remonte de fausses erreurs
> « Could not find type "Player"/"Station"/… ». Générer le cache une fois :
>
> ```bash
> godot --headless --import --path .
> ```
>
> (Ouvrir le projet dans l'éditeur une fois produit le même effet.)

Charger ensuite le projet sans ouvrir la fenêtre — repère les erreurs de parse GDScript :

```bash
godot --headless --quit --path .
```

Aucune erreur en console = les scripts et la scène se chargent correctement.

Test d'exécution (instancie `Main.tscn`, lance `_ready`/`_process`) — ici ~50 s de jeu
simulées à delta fixe pour couvrir spawn, expiration des timers et game over :

```bash
godot --headless --path . --fixed-fps 60 --quit-after 3000
```

Le mode headless ne simule **aucune entrée** : il valide le chargement et l'exécution, mais le
playtest interactif (F5, boucle stock → quai → chargement) reste à faire à la main.

## Contrôles

| Entrée | Clavier (dev) | Manette (borne) | Action |
| :-- | :-- | :-- | :-- |
| Déplacement | Flèches / WASD | Stick / D-pad | Déplacer l'avatar |
| **B1 `pick` (ACTION)** | **J** | Bouton 0 | **Action de zone** : prendre au **stock** • réparer au **SAV** • charger au **quai** • **déposer** une caisse en chargement |
| B2 `drop` | K | Bouton 1 | **Faire partir le camion** en chargement (dès que les obligatoires sont posées) |
| **B3 `action` (OPTION)** | **L** | Bouton 2 | **Option** : **tourner** la caisse en chargement |
| B4 `sprint` | Espace | Bouton 3 | Sprint (réservé, actif) |
| B5 `renfort` | U | Bouton 4 | Renfort (réservé, phases suivantes) |
| B6 `cancel` | H | Bouton 5 | Annuler la dernière caisse posée |

**Convention : J = bouton d'action de chaque zone, L = bouton option.** Le mapping physique
(`project.godot`) est inchangé ; c'est le rôle de chaque touche qui a été réattribué dans le code.

Le mapping est défini dans `project.godot` (section `[input]`) et reste éditable via
**Projet → Paramètres du projet → Contrôles** pour l'ajuster à l'encodeur de la borne.

## Boucle de jeu (slice)

Commande apparaît (haut) → **stock** (gauche) : B1 pour ramasser la charge → *(détour **SAV** au
centre-bas si la caisse est en panne)* → **quai** (droite) : B2/B3 pour déclencher le mini-jeu de
chargement.

### Détour SAV (réparation)

Environ **une commande sur trois part en panne** (`order.needs_repair`), signalée par le tag
`[SAV]` dans la liste des commandes et le marqueur rouge « SAV ! » sur l'avatar qui la porte. Le
**quai refuse** une caisse en panne. Il faut passer par l'**établi SAV** (centre-bas) : en entrant
dans la zone, le **mini-jeu de réparation** (barre de timing) se déclenche — appuyer **J** quand
le curseur est dans la zone verte. Réussite = caisse réparée, on repart vers le quai ; un raté
déplace la zone verte (le martelage ne suffit pas). Le timer de la commande continue de décompter
pendant la réparation : trop lent = camion raté.

### Mini-jeu de chargement (puzzle de rangement)

Le camion a une grille **verticale** (plus haute que large : VL 4×6, PL 6×8). Une **file de
caisses** aux formes variées doit y être rangée ; chaque nouvelle caisse apparaît **en haut** de
la grille et se descend façon Tetris. Les formes sont définies dans `scripts/CrateShapes.gd` :
`dot`, `duo`, `line3`, `square`, `ell` (L), `tee` (T).

- Les **N premières caisses sont OBLIGATOIRES** (N = `order.crates_required`, 3 à 5 selon le
  camion) ; les **2-3 suivantes sont des caisses BONUS** (facultatives, tirent vers le blanc à
  l'écran). La file est calibrée pour rester toujours rangeable (obligatoires ≤ ~60 % du volume).
- Contrôles : **joystick** déplace le curseur (l'ancre de la pièce), **L** (option) tourne la
  pièce (4 orientations, ré-ajustée pour rester dans la grille), **J** (action) dépose la caisse si
  la place est libre, **H** annule la dernière caisse posée. Le fantôme est **vert** si posable,
  **rouge** sinon. Un aperçu « À VENIR » montre les prochaines formes.
- **K = faire partir le camion** : disponible dès que les obligatoires sont posées ; termine en
  succès immédiat avec le chargement en cours (bonus de temps maximal).
- Fin : file épuisée **ou** B1 après obligatoires = **succès**. Timer à 0 = succès si les
  obligatoires sont posées, sinon **camion raté**. Plus le camion est rempli, plus le bonus de
  remplissage est élevé (`fill_ratio × 250` au score).

**Game over à 3 camions ratés** (B1/B3/Entrée pour rejouer).

## Architecture

- `scripts/GameState.gd` — autoload : score, camions ratés, commandes actives, signaux.
- `scripts/Order.gd` / `scripts/BUData.gd` — modèles de données (une commande, les BU). Toute la
  logique est pilotée par ces données → extensible sans toucher au moteur.
- `scripts/Main.gd` — machine à états (`OVERWORLD` / `LOADING` / `GAMEOVER`), spawner, timers ;
  **construit tout l'arbre en code** (la scène `Main.tscn` ne contient que le nœud racine).
- `scripts/Player.gd`, `scripts/Station.gd`, `scripts/LoadingMinigame.gd`, `scripts/HUD.gd`.

## Hors slice (branchables ensuite)

Audit conformité, retours matériel, renfort, urgences coupe-file, 5 BU, paliers boss.
(Station SAV : ✅ implémentée.)
Les BU et boutons correspondants sont déjà déclarés (voir `BUData.BUS` et l'input map).

## Export borne (différé)

L'export natif Windows/Linux se configure en fin de parcours (**Projet → Exporter**), sans
réécriture du jeu. Runtime de la borne (« PC + frontend ») à confirmer avant de figer le preset.
