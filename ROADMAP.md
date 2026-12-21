# ROADMAP

Perspectives d'évolution du fork JMR de Libre Train Sim (Godot 4.7).

## 1. Achever et fiabiliser la migration Godot 4.7

- R1 — Porter l'ensemble du code GDScript vers la syntaxe Godot 4 (`@export`, `@onready`, `await`, accesseurs, `@tool`) pour rendre les 183 scripts compilables. Justification : le jeu est exécutable seulement si toute la couche de script, base du jeu et de l'éditeur, est migrée.
- R2 — Porter les 147 scènes et leurs types vers Godot 4 (`Node3D`, `StandardMaterial3D`, shaders) en commençant par l'armature commune (`world_object.gd`, `Player.gd`, scènes de l'éditeur). Justification : ces types/classes disparus cassent le chargement de toute la hiérarchie de scènes.
- R3 — Établir une validation journalière de la migration via des exports headless de contrôle sous Godot 4.7. Justification : sans point de contrôle exécutable, chaque lot de migration peut régresser silencieusement.

## 2. Validation automatisée et qualité du code

- R4 — Ajouter un job CI de validation (import headless, vérification des scripts, démarrage `--quit-after`) bloquant les fusions sur `master`. Justification : la CI actuelle ne fait qu'exporter et ne détecte aucune erreur de script/scène.
- R5 — Mettre en place une suite de tests unitaires reproductibles (gdUnit4) couvrant les modules métier (physique, signaux, PZB/SiFa, stations). Justification : aucune garantie de non-régression n'existe aujourd'hui.
- R6 — Instaurer une traçabilité amont/aval (spécification ↔ code ↔ test) pour chaque module, vérifiable par exécution du moteur de test. Justification : un code sans référence ni couverture n'est pas maintenable à plusieurs.

## 3. Hygiène du dépôt et chaîne CI

- R7 — Réaligner la CI et les presets d'export sur Godot 4.7 et revalider les cibles Windows/Linux/macOS/Android. Justification : les jobs d'export utilisent encore Godot 3.6.3 et des chemins de cache obsolètes.
- R8 — Nettoyer les ignores Git (ajouter `src/.godot/`, retirer les traces de cache Godot 3) et stabiliser le suivi des `.uid`. Justification : l'état du dépôt doit refléter uniquement le contenu de travail, sans bruit généré ni fichiers manquants pour les références d'UID.

## 4. Modernisation du code existant

- R9 — Rééquilibrer `_process` / `_physics_process` dans la simulation (physique du train, détection des contacts) pour fiabiliser la conduite indépendamment de la fréquence d'affichage. Justification : 39 fichiers utilisent `_process` pour 2 `_physics_process`, ce qui rend la simulation dépendante du frame rate.
- R10 — Homogénéiser le style GDScript (indentation 4 espaces, typage des paramètres/retours, `@onready`) sur les fichiers migrés. Justification : la base héritée mélange plusieurs conventions et complique la revue.

## 5. Contenu et documentation

- R11 — Rajeunir les documentations internes (chemins de l'éditeur déplacés, terminologie Godot 4) pour les maintenir brouillables par les contributeurs. Justification : les documents actuels référencent des chemins supprimés et une terminologie Godot 3.
- R12 — Enrichir le fork avec de nouveaux contenus de démonstration (trains, worlds, tutoriels de sécurité ferroviaire) une fois la migration stabilisée. Justification : le fork n'apporte pour l'instant aucun contenu propre au-delà de l'amont.
