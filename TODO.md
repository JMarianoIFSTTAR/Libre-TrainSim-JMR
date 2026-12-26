# TODO

Corrective actions remaining on the JMR fork (Godot 4.7 migration and validation).
Stable numbering: identifiers already referenced elsewhere are kept (T10, T12–T15, T17, T21); new items start at T30.

## P1 — Blocking fixes

- T12. Fill in the `version/commit` key in `src/project.godot` (`version/label` is already set).
- T13. Move frame-rate-dependent simulation logic into `_physics_process` in the driving modules (`Player`, `Wagon`, `Rail`).
- T22. Add a CI job to `.github/workflows/validate.yml` running the gdUnit4 suite through `testing/run_tests.sh` (blocking exit code).
- T23. Rewrite the obsolete comments in `.github/workflows/validate.yml` that still describe the `.import` sidecars as "Godot 3.x" / "15/183": the 733 sidecars are migrated to Godot 4 and `--import` passes without failure.
- T24. Resolve the Space binding conflict between `SiFa` and the `map_center_player` action.
- T25. Reconcile or remove the 4 orphan `.import` sidecars whose source file is absent (`LibreTrainSimBanner.png.import`, `LibreTrainSimLogo.png.import`, `Resources/Sounds/AccelerationTransition.wav.import`, `Resources/Textures/wood floor 2.png.import`).
- T26. Add the missing fallback graphics (`screenshot.png`) for the `German-Safety-Tutorials` and `Signal-Tutorial` worlds, or explicitly document their absence as upstream data.

## P2 — Quality and coverage

- T10. Extend gdUnit4 coverage to the business modules not yet tested (`Player`, `Rail`, `PZB`, `SiFa`).
- T14. Remove dead code and remaining Godot 3 examples (addon examples, `Test.wav`/`Test.ogg`, unused utilities).
- T15. Normalize GDScript style (4-space indentation, typed signatures, `@onready`) on the migrated files.
- T21. Restore mobile font autoscaling by designing an `AutoDynamicFont` equivalent (resolution-based sizes via `Theme.default_font_size`/`theme_override_font_sizes`), consistent with `MobileHUD.tscn` and the `screen_*` variables.
- T27. Finish updating `Documentation/` (remaining Godot 3 → Godot 4 paths and terminology) so the modding docs match the fork's 4.7 layout.
- T28. Validate every walkthrough step of `USER_GUIDE.md` against the running game for the scenarios whose fiche is not yet PASSED (Free Driving, Advanced Train Driving, HV-Form, HV-Light, KS, PZB).
- T30. Validate `JFR1_Grey` end-to-end: boot it (via a test scenario referencing it or a direct scene probe) with the headless probe and a windowed fiche run, and confirm 0 `SCRIPT ERROR` plus working doors, screens and sounds.
- T31. Align `SpecificScriptingGrey.gd` with the Red cabin script: branch on `control_type` (drive the Acc/Brake rolls separately in SEPARATE mode) and add the `failed_scenario` guard.

## P3 — Optional

- T17. (Optional) Publish the `godot-3x-to-4x` skill as an upstream PR to `github.com/vl4dt/godot-skills`: first check compliance with the repository conventions (`lint-skills.sh`, `validate-skills.sh`, `verify.sh`).
- T29. (Optional) Update `USER_GUIDE.md` (controls, launch paths, milestone tables) whenever the fiche inventory or the input layout changes.
