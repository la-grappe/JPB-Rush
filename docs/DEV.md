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
| B1 `pick` | J | Bouton 0 | Ramasser au **stock** |
| B2 `drop` | K | Bouton 1 | Charger au **quai** / poser une caisse |
| B3 `action` | L | Bouton 2 | Valider / **tourner** la caisse en chargement |
| B4 `sprint` | Espace | Bouton 3 | Sprint (réservé, actif) |
| B5 `renfort` | U | Bouton 4 | Renfort (réservé, phases suivantes) |
| B6 `cancel` | H | Bouton 5 | Annuler la dernière caisse posée |

Le mapping est défini dans `project.godot` (section `[input]`) et reste éditable via
**Projet → Paramètres du projet → Contrôles** pour l'ajuster à l'encodeur de la borne.

## Boucle de jeu (slice)

Commande apparaît (haut) → **stock** (gauche) : B1 pour ramasser la charge → **quai** (droite) :
B2/B3 pour déclencher le mini-jeu de chargement → placer les caisses dans le volume du camion
(joystick pour bouger, B3 pour tourner, B2 pour poser, B6 pour annuler) → toutes les caisses
posées avant la fin du timer = camion livré, score marqué. **Game over à 3 camions ratés**
(B1/B3/Entrée pour rejouer).

## Architecture

- `scripts/GameState.gd` — autoload : score, camions ratés, commandes actives, signaux.
- `scripts/Order.gd` / `scripts/BUData.gd` — modèles de données (une commande, les BU). Toute la
  logique est pilotée par ces données → extensible sans toucher au moteur.
- `scripts/Main.gd` — machine à états (`OVERWORLD` / `LOADING` / `GAMEOVER`), spawner, timers ;
  **construit tout l'arbre en code** (la scène `Main.tscn` ne contient que le nœud racine).
- `scripts/Player.gd`, `scripts/Station.gd`, `scripts/LoadingMinigame.gd`, `scripts/HUD.gd`.

## Hors slice (branchables ensuite)

Station SAV, audit conformité, retours matériel, renfort, urgences coupe-file, 5 BU, paliers boss.
Les BU et boutons correspondants sont déjà déclarés (voir `BUData.BUS` et l'input map).

## Export borne (différé)

L'export natif Windows/Linux se configure en fin de parcours (**Projet → Exporter**), sans
réécriture du jeu. Runtime de la borne (« PC + frontend ») à confirmer avant de figer le preset.
