# F-SIG-01 — HL-Signals

> Interactive test fiche. Conventions: see [README](README.md).

| Field | Value |
|-------|-------|
| ID | F-SIG-01 |
| World | Signal-Tutorial |
| Scenario | `res://Worlds/Signal-Tutorial/scenarios/HL-Signals.tres` |
| Type | guided tutorial |
| Route | Player |
| Train | JFR1_Red |
| Start time | 12:00 (`interval_start = 43200`) |
| Control mode | COMBINED (unchanged by script) |
| Est. duration | ~15 min |
| Status | PASSED (run 4, 2026-12-24) |
| Related automation | none (tutorial flow is scripted in `Worlds/Signal-Tutorial/SignalTutorialScript.gd`) |

## Objective

Drive the Signal-Tutorial world through the **HL** (H/L signalling) sequence and
check that each tutorial message appears at the right `distance_on_route`
milestone, the final stop is detected, and the run ends with a clean return to
the main menu (`LoadingScreen.load_main_menu()`).

## Prerequisites

- [ ] Import pass done.
- [ ] Keyboard bindings work out of the box (LTS layout, driving arrows).
- [ ] Console visible.

## Launch

1. `./testing/run_game.sh`
2. Play → **Signal-Tutorial** → **HL-Signals** → route **Player** →
   time **12:00** → train **JFR1_Red** → Easy Mode **ON** → Start.

   > Easy Mode **must be ticked** in the menu. It now **defaults to ON** since
   > the 2026-12-24 fix (`button_pressed = true`, `play_menu.tscn` line 323 —
   > the Godot 3 `pressed` property was silently ignored by Godot 4, leaving the
   > box OFF). With Easy Mode ON, PZB and SiFa are disabled, so the drive
   > reduces to F + ↑. Still double-check the box is ticked before Start.

## Test steps

The script spawns the player with doors closed, pantograph up and engine
running (`force_close_doors`, `force_pantograph_up`, `startEngine` — but no
reverser, see *Drivability constraints* below), so no B/E/O needed — just set
the reverser and drive. Messages are triggered exclusively by
`distance_on_route`:

| # | Action | Expected result |
|---|--------|-----------------|
| 1 | Launch | World loads, player on the route, **0** SCRIPT ERROR |
| 2 | Press **F** (reverser forward), then drive off (↑) | `TUTORIAL_HL_0` at ≥ 120 m (HL signal explanation) |
| 3 | Continue | `TUTORIAL_HL_1` at ≥ 320 m, `TUTORIAL_HL_2` at ≥ 620 m, `TUTORIAL_HL_3` at ≥ 910 m |
| 4 | Continue | `TUTORIAL_HL_4` at ≥ 1120 m, `TUTORIAL_HL_5` at ≥ 1320 m, `TUTORIAL_HL_6` at ≥ 1620 m, `TUTORIAL_HL_7` at ≥ 1910 m |
| 5 | Brake and stop the train completely | `TUTORIAL_HL_8` shown once `speed == 0` |
| 6 | Wait ~3 s | `TUTORIAL_SIGNAL_BYE`, then automatic **return to main menu** |
| 7 | Back in menu | Menu responsive; quit cleanly |

## Drivability constraints (found 2026-12-24, run 2)

The scenario does **not** pre-position the reverser: `SignalTutorialScript.gd`
`init()` only forces doors / pantograph / engine (lines 25–27). The reverser
spawns in **neutral**, so the train never moves and the HUD repeats
`HINT_REVERSER_NEUTRAL` until you press **F** (`reverser+`) — **R** is reverse
(`src/project.godot` lines 357–365). This applies whatever the Easy Mode
setting.

The two safety systems below are **only live when Easy Mode is OFF** — run 2
and run 3 happened with the checkbox accidentally left OFF (a migration bug:
`pressed = true` in `play_menu.tscn` was silently ignored by Godot 4, so the
box actually started unchecked; fixed 2026-12-24 with `button_pressed = true`).
Since the fix, the log shows them disabled (`EasyMode=true`, run 4, log lines
1822–1823). If they ever appear again, Easy Mode was unticked:
- **PZB** (`PZBModule.gd:68`): enters restrictive mode right after spawn;
  overspeed triggers an emergency brake — observed at **45,0 km/h** on
  2026-12-24 (`PZBModule.gd:289`). Stay under the limit, acknowledge with
  **PgDn** (`pzb_ack`).
- **SiFa** (`SifaModule.gd:23`): escalates stage 1 → 2 → 3 then
  emergency-brakes if not acknowledged (observed on the same run). Press
  **Space** every few seconds.

## Pass criteria

- [ ] Terminal shows **0** `SCRIPT ERROR` lines.
- [ ] All 9 `TUTORIAL_HL_*` messages (0–8) + `TUTORIAL_SIGNAL_BYE` appear, in
      the order given by `SignalTutorialScript.hl_signals()`.
- [ ] The route has no dead-end: the train can physically reach 1910 m.
- [ ] Auto-return to main menu works (`LoadingScreen.load_main_menu()`).

## Result log

| Date | Tester | Commit | Status | Deviations / notes | Evidence |
|------|--------|--------|--------|--------------------|----------|
| 2026-12-24 | mariano | (this commit) | PASSED | All 9 tutorial steps (0→1 … 8→9) fired in order, every TextBox shown, auto-return to main menu, `GAME EXIT: 0`; **0** SCRIPT ERROR. PZB/SiFa confirmed disabled (`EasyMode=true`) after the `button_pressed` fix. Minor: ~51 min idle pause with an open TextBox; benign "too fast" HUD messages (limits 60/40 km/h) do not brake the train in Easy Mode. | `testing/results/game.log` (lines 1822-1823, 2776-2835) |
