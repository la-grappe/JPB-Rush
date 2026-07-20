# JPB Rush

Jeu d'arcade maison pour la borne de JPB Audiovisuel, sur le thème de la vie opérationnelle
interne de l'entreprise : le commercial vend, la vente déclenche une préparation matériel,
le matériel doit finir chargé dans les camions avant l'heure de départ.

## Concept

Le joueur incarne un opérateur qui doit faire circuler chaque commande commerciale à travers
la chaîne opérationnelle avant le départ du camion assigné, sur **un seul écran** divisé en
stations fixes.

- **Mécanique** : hybride — déplacement entre stations + mini-jeu de chargement type Tetris
- **Mode** : solo, contre la montre (score attack)
- **Contrôles** : joystick + 6 boutons (borne d'arcade standard)

## Boucle de jeu

1. Une **commande commerciale** apparaît : BU d'origine (couleur), matériel requis,
   camion assigné (VL/PL), compte à rebours visible
2. Déplacement vers la **station Stock**, ramassage des caisses de matériel
3. Détour éventuel par la **station SAV** si une pièce est en panne (mini QTE de réparation)
4. Dépôt au **quai de chargement** → déclenche le **mini-jeu de chargement** (empilement dans
   le volume du camion, contrainte poids/volume selon VL ou PL)
5. Validation avant la fin du décompte → le camion part, points marqués
6. Plusieurs commandes en parallèle = jonglage entre stations, pression croissante

## Éléments opérationnels intégrés

- **5 BU** (Event Services, AV Management, Corporate, Corporate Spear IT, Set Design) =
  5 couleurs de commandes avec du matériel spécifique (son / lumière / vidéo / décors / IT)
- **VL vs PL** : le véhicule assigné limite le volume chargeable dans le mini-jeu
- **Panne matériel** : une caisse peut être défectueuse → détour SAV obligatoire
- **Contrôle qualité / conformité** : un audit surprise bloque un camion non conforme
- **Retour matériel** : déchargement, inspection, remise en stock (niveaux avancés)
- **Urgence dernière minute** : commande prioritaire à traiter en coupe-file
- **Renfort auto-entrepreneur** : bonus limité pour accélérer une tâche

## Layout écran

| Zone | Contenu |
| :--- | :--- |
| Haut | Tableau des commandes commerciales entrantes (files par BU) |
| Gauche | Étagères de stock (matériel par catégorie / BU) |
| Centre-bas | Établi SAV (réparation) |
| Droite | Quai de chargement, camions en attente (VL / PL) |

## Contrôles

| Entrée | Action |
| :--- | :--- |
| Joystick | Déplacement de l'avatar entre les zones |
| Bouton 1 | Ramasser |
| Bouton 2 | Poser / Charger |
| Bouton 3 | Action contextuelle (réparer au SAV, valider une commande) |
| Bouton 4 | Sprint / dash (jauge limitée) |
| Bouton 5 | Appel renfort auto-entrepreneur (bonus limité) |
| Bouton 6 | Annuler / reposer (corriger une erreur de chargement) |

En phase de chargement : joystick pour déplacer la caisse, bouton 3 pour la rotation,
bouton 2 pour valider la pose.

## Score et pénalités

- Points par commande livrée à temps, bonus si le camion est bien rempli
- Pénalités : retard de départ, erreur de matériel, chargement non conforme, VL surchargé
- Game over arcade : 3 camions ratés

## Progression

Montée progressive du nombre de commandes simultanées et réduction des délais.
Paliers « boss » inspirés de vrais pics d'activité : double site, grosse opération.

## À définir

- Moteur / plateforme cible (contraintes du hardware et de l'émulateur de la borne)
- Direction artistique (pixel art rétro, pour coller aux jeux voisins sur la borne)
- Personnages et skins des rôles — à valider en interne avant tout nommage réel
- Équilibrage fin (durées, pénalités, cadence des commandes)
