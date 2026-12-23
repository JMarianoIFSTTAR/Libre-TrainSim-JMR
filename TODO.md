# TODO

Actions restantes pour la migration Godot 4.7 du fork JMR.

T10. Étendre la couverture gdUnit4 aux modules métier non encore testés (`Player`, `Rail`, `PZB`, `SiFa`).
T12. Renseigner les clés `version/label` et `version/commit` dans `src/project.godot`.
T13. Déplacer la logique de simulation dépendante du frame rate vers `_physics_process` dans les modules de conduite (`Player`, `Wagon`, `Rail`).
T14. Supprimer le code mort et les exemples Godot 3 restants (exemples d'addons, `Test.wav`/`Test.ogg`, utilitaires inutilisés).
T15. Uniformiser le style GDScript (indentation 4 espaces, typage des signatures, `@onready`) sur les fichiers migrés.
T16. Purger `src/.godot/` et tout artefact de cache avant engagement, et documenter la procédure de build/run Godot 4.7.
T17. (Option) Publier la skill `godot-3x-to-4x` en PR upstream vers `github.com/vl4dt/godot-skills` : vérifier d'abord la conformité aux conventions du repo (`lint-skills.sh`, `validate-skills.sh`, `verify.sh`), et décider de committer `.opencode/` localement seulement si un équivalent n'est pas déjà proposé en amont.
T21. Rétablir l'auto-échelle mobile des fonts en Godot 4.x : concevoir un équivalent à `AutoDynamicFont` (tailles selon la résolution via `Theme.default_font_size`/`theme_override_font_sizes`, ou fonts Multiples de Résolution), cohérent avec `MobileHUD.tscn` et `screen_*`.
