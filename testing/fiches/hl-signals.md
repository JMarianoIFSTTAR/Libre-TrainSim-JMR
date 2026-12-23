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
| Status | READY |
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

## Test steps

The script spawns the player with doors closed, pantograph up and engine
running (`force_close_doors`, `force_pantograph_up`, `startEngine`), so no B/E/O
needed — just drive. Messages are triggered exclusively by `distance_on_route`:

| # | Action | Expected result |
|---|--------|-----------------|
| 1 | Launch | World loads, player on the route, **0** SCRIPT ERROR |
| 2 | Drive off (↑↑), hold ~40–80 km/h | `TUTORIAL_HL_0` at ≥ 120 m (HL signal explanation) |
| 3 | Continue | `TUTORIAL_HL_1` at ≥ 320 m, `TUTORIAL_HL_2` at ≥ 620 m, `TUTORIAL_HL_3` at ≥ 910 m |
| 4 | Continue | `TUTORIAL_HL_4` at ≥ 1120 m, `TUTORIAL_HL_5` at ≥ 1320 m, `TUTORIAL_HL_6` at ≥ 1620 m, `TUTORIAL_HL_7` at ≥ 1910 m |
| 5 | Brake and stop the train completely | `TUTORIAL_HL_8` shown once `speed == 0` |
| 6 | Wait ~3 s | `TUTORIAL_SIGNAL_BYE`, then automatic **return to main menu** |
| 7 | Back in menu | Menu responsive; quit cleanly |

## Pass criteria

- [ ] Terminal shows **0** `SCRIPT ERROR` lines.
- [ ] All 9 `TUTORIAL_HL_*` messages (0–8) + `TUTORIAL_SIGNAL_BYE` appear, in
      the order given by `SignalTutorialScript.hl_signals()`.
- [ ] The route has no dead-end: the train can physically reach 1910 m.
- [ ] Auto-return to main menu works (`LoadingScreen.load_main_menu()`).

## Result log

| Date | Tester | Commit | Status | Deviations / notes | Evidence |
|------|--------|--------|--------|--------------------|----------|
| — | | | READY | | `testing/results/fiches/F-SIG-01.md` |
