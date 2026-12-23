# TODO

Actions correctives restantes sur le fork JMR (migration Godot 4.7 et validation).
Numérotage stable : les identifiants `T#` validés à l'audit précédent sont conservés (T10, T12–T15, T17, T21) ; les nouveaux items commencent à T22.

## P1 — Correctifs bloquants

- T12. Renseigner la clé `version/commit` dans `src/project.godot` (`version/label` étant déjà renseignée).
- T13. Déplacer la logique de simulation dépendante du frame rate vers `_physics_process` dans les modules de conduite (`Player`, `Wagon`, `Rail`).
- T22. Ajouter à `.github/workflows/validate.yml` un job CI exécutant la suite gdUnit4 via `testing/run_tests.sh` (exit code bloquant).
- T23. Réécrire les commentaires obsolètes de `.github/workflows/validate.yml` qui décrivent encore les `.import` comme « Godot 3.x » / « 15/183 » : les 740 sidecars sont désormais migrés en Godot 4 et `--import` passe sans échec.
- T24. Résoudre le conflit de bindings sur Espace entre `SiFa` et la carte `map_center_player`.
- T25. Réconcilier ou supprimer les 3 sidecars `.import` orphelins dont le fichier source est absent (`LibreTrainSimBanner.png.import`, `LibreTrainSimLogo.png.import`, `Resources/Textures/wood floor 2.png.import`).
- T26. Ajouter les graphismes de fallback manquants (`screenshot.png`) pour les mondes `German-Safety-Tutorials` et `Signal-Tutorial`, ou documenter explicitement leur absence comme données en amont.

## P2 — Qualité et couverture

- T10. Étendre la couverture gdUnit4 aux modules métier non encore testés (`Player`, `Rail`, `PZB`, `SiFa`).
- T14. Supprimer le code mort et les exemples Godot 3 restants (exemples d'addons, `Test.wav`/`Test.ogg`, utilitaires inutilisés).
- T15. Uniformiser le style GDScript (indentation 4 espaces, typage des signatures, `@onready`) sur les fichiers migrés.
- T21. Rétablir l'auto-échelle mobile des fonts en concevant un équivalent à `AutoDynamicFont` (tailles selon la résolution via `Theme.default_font_size`/`theme_override_font_sizes`), cohérent avec `MobileHUD.tscn` et les variables `screen_*`.
- T27. Mettre à jour `Documentation/` (chemins et terminologie Godot 3 → Godot 4) et la documentation de la procédure de build/run (Nix + Mesa).

## P3 — Optionnel

- T17. (Option) Publier la skill `godot-3x-to-4x` en PR upstream vers `github.com/vl4dt/godot-skills` : vérifier d'abord la conformité aux conventions du repo (`lint-skills.sh`, `validate-skills.sh`, `verify.sh`).
