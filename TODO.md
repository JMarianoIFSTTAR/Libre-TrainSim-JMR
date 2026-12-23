# TODO

Actions correctives priorisées pour l'état actuel du fork JMR (migration Godot 4.7).

## P1 — Bloquant : le projet ne s'exécute pas en Godot 4.7

- T1. Migrer les 35 scripts `.gd` utilisant `export(...)`/`onready`/`setget`/`yield`/`tool` vers la syntaxe Godot 4 (`@export`, `@onready`, accesseurs, `await`, `@tool`).
- T2. Corriger les 25 scripts `extends` de classes Godot 3 (`Spatial`, `KinematicBody`, …), en commençant par `world_object.gd` puis leurs dérivés (`Player.gd`, `Rail.gd`, `Wagon.gd`).
- T3. Migrer les 61 scènes contenant des types Godot 3 (`Spatial`, `SpatialMaterial`, `StreamTexture`) vers leurs équivalents Godot 4 (`Node3D`, `StandardMaterial3D`, …).
- T4. Valider l'absence d'erreurs de parsing et de chargement en exécutant Godot 4.7 headless (`--check-only` puis `--quit-after` sur chaque scène) et corriger les erreurs remontées.
- T5. Revérifier la configuration d'entrée et de rendu de `project.godot` pour Godot 4.7 et contrôler le mapping des actions `[input]` au premier lancement.
- T6. Realigner la CI d'export et `export_presets.cfg` sur Godot 4.7 stable (`GODOT_VERSION` dans `export.yml`, caches, presets) et produire un export de contrôle.

## P2 — Hygiène du dépôt et qualité

- T7. Ajouter `src/.godot/` au `.gitignore` et retirer les règles de cache Godot 3 sans objet (`src/.import/`, `*.csv.import`, `*.translation`).
- T8. Mettre sous version Git les 187 fichiers `.uid` générés par Godot 4.4+.
- T9. Ajouter un job CI de validation headless (import + `--check-only` + smoke-run) pour bloquer toute régression de scripts sur `master`.
- T10. Initialiser une suite de tests reproductibles (gdUnit4) et couvrir en priorité les modules métier (`Math`, `Player`, `Rail`, `Signal`, PZB/SiFa).
- T11. Corriger les chemins et la terminologie obsolètes dans `Documentation/LibreTrainSim_Trains.md` et `src/README.gd` (chemins `addons/Libre_Train_Sim_Editor/` supprimés, noms Godot 4).
- T12. Isoler la migration dans un commit dédié avec message descriptif et renseigner `version/label`/`version/commit`.

## P3 — Dette technique et maintenance

- T13. Déplacer la logique de simulation dépendante du frame rate vers `_physics_process` dans les modules de conduite (Player, Wagon, Rail).
- T14. Supprimer le code mort et les exemples Godot 3 restants (exemples d'addons, `Test.wav`/`Test.ogg`, utilitaires inutilisés).
- T15. Uniformiser le style GDScript (indentation 4 espaces, typage des signatures, `@onready`) sur les fichiers migrés.
- T16. Purger `src/.godot/` et tout artefact de cache avant engagement, et documenter la procédure de build/run Godot 4.7.
- T17. (Option) Publier la skill `godot-3x-to-4x` (`.opencode/skills/skills/godot-3x-to-4x/`, créée localement le 2026-12-23) en PR upstream vers `github.com/vl4dt/godot-skills` : vérifier d'abord la conformité aux conventions du repo (`lint-skills.sh`, `validate-skills.sh`, `verify.sh`), et décider de commiter `.opencode/` localement seulement si un équivalent n'est pas déjà proposé en amont.
- T18. ✅ Migrer les propriétés de scènes Godot 3 restantes que Godot 4.7 ignore silencieusement (fait, commit `T18` 2026-12-23) : `pause_mode`→`process_mode` (HUD, MobileHUD, WagonSound, FreeCamera, AdvancedEngineSound, PZBModule, SifaModule, screen_speedometer, JSettings, Editor), `window_title`→`title`, `popup_exclusive`→`exclusive` et `rect_min_size`→`min_size = Vector2i` sur les dialogs (input_settings, empty_popup, new_mod_popup, notice_popup, RailAttachments, JSettings, SnapDialog) ; `custom_fonts/`/`custom_colors/`/`custom_styles/`/`custom_constants/`/`custom_icons/`→`theme_override_*` (~25 fichiers), y compris `fg`/`bg`→`fill`/`background` sur ProgressBar (sonde ThemeDB) ; connexions `popup_hide`→`visibility_changed` (notice_popup), connexion morte retirée (empty_popup), `Configuration.gd` `_on_visibility_changed` 0-arg + `if not visible:` ; `.gd` : `input_rich_text_label.gd`, `input_settings.gd`, `jEssentials.gd`, `dock.gd`. Validé : import réel exit 0, `MIGRATION_CHECK total=183 ok=183 failed=0`. Résidus `pause_mode`/`window_title`/`popup_exclusive`/`resizable`/`custom_*` : 0. `margin_*`/`rect_*` (Control) et `align`/`valign` : `align`/`valign` sont convertis par le loader 4.7 (sonde probe_load) → rien à faire ; `margin_*`/`rect_*` (Control, ~3100 l.) sont **ignorés silencieusement au chargement** (sonde probe_load) → reportés au lot « scènes en profondeur » (conversion `offset_*`/`custom_minimum_size`/`rotation`/`pivot_offset`/`clip_contents`).
- T19. ✅ Corriger les erreurs runtime des autoloads qui polluent les logs headless (fait, commit `T19` 2026-12-23). Diagnostic : sur les 3 `SCRIPT ERROR` du log de référence, **2 étaient des artefacts du miroir de validation** (son `project.godot` périmé, régénéré par Godot avec `config/name="gdval"` et sans les clés `[game]`, contrairement au vrai `src/project.godot` qui déclare bien `game/audio/*` et `game/debug/*` — confirmé par sonde `has_setting` sur mini-projet). Seule est réelle l'erreur Godot 4 `Nonexistent function 'update' in base 'Control'` (autoload `debug_draw`). Corrections : `debug_draw.gd` `_canvas_item.update()`→`queue_redraw()` (CanvasItem Godot 4) + API font avec `font_size` (`get_ascent(16)`, `get_height(16)`, `get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, 16)`) ; lectures rendues défensives dans `debug_ui.gd` (`get_setting(..., défaut)` pour les 4 clés `game/debug/*`) et `JSettings.gd` 2 endroits (`get_setting("game/audio/*", 1.0)`), cohérent avec les défauts du `project.godot`. Effet de bord : resynchronisation du `project.godot` du miroir (copie du vrai). Validé : import réel `src/` exit 0, `MIGRATION_CHECK total=183 ok=183 failed=0`, **`SCRIPT ERROR` : 0** dans out36 (contre 3 dans out35).
