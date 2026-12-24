# testing/fiches — Interactive scenario test sheets

Manual, GUI test sheets ("fiches de tests") for every scenario shipped in the
game. Each fiche is a walkthrough executed by a **human tester** in the running
simulator. They cover what the automated suite cannot: rendering, HUD, tutorial
step progression, keyboard and safety-system interaction (PZB / SiFa).

Automated coverage stays in `run_tests.sh` (gdUnit4: `Math`, `Signal`, enums)
and `run_probe.sh` (world load / player spawn in Tutorials • Free Driving).

## Inventory

| ID | World | Scenario | Resource (`res://Worlds/...`) | Route | Keys exercised | Status |
|----|-------|----------|------------------------------|-------|----------------|--------|
| F-TUT-01 | Tutorials | Free Driving | `Tutorials/scenarios/Free Driving.tres` | Player Route | ↑ ↓ → ←, autopilot, doors | IN PROGRESS |
| F-TUT-02 | Tutorials | The Basics | `Tutorials/scenarios/The Basics.tres` | Player Route | B, E, O, ↑ ↓ → ←, I | PASSED |
| F-TUT-03 | Tutorials | Advanced Train Driving | `Tutorials/scenarios/Advanced Train Driving.tres` | Player Route | E, O, Space (SiFa), ↑ ↓ → ← | READY |
| F-SIG-01 | Signal-Tutorial | HL-Signals | `Signal-Tutorial/scenarios/HL-Signals.tres` | Player | drive, signals | READY |
| F-SIG-02 | Signal-Tutorial | HV-Form-Signals | `Signal-Tutorial/scenarios/HV-Form-Signals.tres` | Player | drive, signals | READY |
| F-SIG-03 | Signal-Tutorial | HV-Light-Signals | `Signal-Tutorial/scenarios/HV-Light-Signals.tres` | Player | drive, signals | READY |
| F-SIG-04 | Signal-Tutorial | KS-Signals | `Signal-Tutorial/scenarios/KS-Signals.tres` | Player | drive, signals | READY |
| F-GST-01 | German-Safety-Tutorials | PZB | `German-Safety-Tutorials/scenarios/PZB.tres` | Player | PgDn, End, ↑ ↓ | FAILED (retest) |
| F-GST-02 | German-Safety-Tutorials | SiFa | `German-Safety-Tutorials/scenarios/SiFa.tres` | Player | Space (SiFa) | PASSED |

Statuses: `DRAFT → READY → IN PROGRESS → PASSED / FAILED / BLOCKED`.

## Getting the game up interactively

```bash
# First run only: headless import pass (must be done once per clean checkout)
nix shell nixpkgs#godot_4 -c godot --headless --path src --import

# Then launch the real window (Vulkan; sets up MESA ICD + libs automatically)
./testing/run_game.sh
```

## Reaching a scenario in the menus

1. **Play** (main menu)
2. Choose the world: **Tutorials** / **Signal-Tutorial** / **German-Safety-Tutorials**
3. Choose the scenario (see the fiche)
4. Route: **Player Route** (Tutorials) or **Player** (Signal-Tutorial, German-Safety-Tutorials)
5. Time: **12:00** (every shipped scenario has `interval_start = 43200`)
6. Train: **JFR1_Red** (the only tracked train in this fork)
7. Easy Mode checkbox: see the fiche (script may force it anyway)

## Known shared issues / blockers

1. ~~Keyboard bindings broken~~ **FIXED.** The `[input]` section of
   `src/project.godot` was emptied by the Godot 3→4 import (all actions had
   `keycode = 0`). It now ships the bindings from `layout_lts.tres`
   (`res://addons/jean28518.jTools/jSettings/input_presets/layout_lts.tres`),
   so the keyboard works out of the box and *no* Settings → Controls workaround
   is needed anymore. Verified by the `input_probe.gd` headless probe.
2. **PZB boot error spam (≈600 "SCRIPT ERROR").**
   Booting `German-Safety-Tutorials.tscn` directly (as main scene) makes
   `SafetyTutorialScript.gd` call `find_child()` on a null player. Not reproduced
   when the world is started through Play menu. If you see it, you bypassed the
   menu flow.
3. Keep the console visible: a fiche only passes if the terminal shows **0**
   `SCRIPT ERROR` lines during the run.
4. **Known headless-only noise (ignore, cannot be fixed from the project):**
   - `ERROR: Not supported by this display server.` (≈40×) — emitted by the dummy
     display server when `ControllerIcons.gd` calls
     `keyboard_get_keycode_from_physical()`; the API is valid, the dummy server
     just does not implement it.
   - `ERROR: Parameter "material" is null.` (4×, once per imported rail mesh)
     — Godot engine bug
     [godotengine/godot#124183](https://github.com/godotengine/godot/issues/124183):
     the headless *dummy* renderer's material RID owner is not thread-safe, so
     materials built on loader threads are not registered and
     `material_get_instance_shader_parameters()` fails. Real renderers
     (Vulkan/OpenGL) declare thread-safe owners and are unaffected.
   Neither counts towards the "0 SCRIPT ERROR" criterion above.

## Key reference (from `layout_lts.tres`)

| Action | Key | Behavior |
|--------|-----|----------|
| acc+ | ↑ | Combined: increase command toward full power · Separate: power lever up |
| acc- | ↓ | Combined: command toward full brake · Separate: power lever down |
| brake+ | → | Combined: command = full power · Separate: apply brake |
| brake- | ← | Combined: command = 0 · Separate: release brake |
| autopilot | Ctrl+A | Toggle autopilot (see `Player.gd` `toggle_automatic_driving`) |
| engine | E | Start/stop engine |
| pantograph | B | Raise/lower pantograph |
| doorClose / doorLeft / doorRight | O / I / P | Close all / open left / open right |
| SiFa | Space | Acknowledge SiFa alarm |
| pzb_ack / pzb_free / pzb_command | PgDn / End / Suppr | PZB acknowledge / release / command |
| reverser+ / reverser- | F / R | Cycle reverser (N ↔ forward ↔ backward) |
| Horn / FrontLight / InsideLight | H / L / Ctrl+L | Horn / headlight / interior light |
| Cabin View / Outer View / FreeCamera | 1 / 2 / 0 | Camera modes |
| player_camera_3 … 8 | 3 … 8 | More camera presets |
| trainInfo / trainInfoAbove | F1 / F2 | Train info overlays |
| map_open / map_center_player | M / Space | Map |
| ingame_pause / pause | Pause / Esc | Pause |
| open_debug_ui | F12 | Debug UI |

Driving semantics live in `Player.gd` → `getCommand()` (COMBINED vs SEPARATE).

## Recording results

- Records go in `testing/results/fiches/<ID>.md` (folder is **git-ignored**) or in
  the fiche's own *Result log* table.
- Each run: date, tester, build (commit), pass/fail, deviations, evidence
  (console excerpt screenshot / `results/fiches` logs).
- After a result, update the **Status** line in the fiche metadata.

## Fiche template

See [`_TEMPLATE.md`](_TEMPLATE.md). Copy it for new scenarios.
