# F-SIG-02 — HV-Form-Signals

> Interactive test fiche. Conventions: see [README](README.md).

| Field | Value |
|-------|-------|
| ID | F-SIG-02 |
| World | Signal-Tutorial |
| Scenario | `res://Worlds/Signal-Tutorial/scenarios/HV-Form-Signals.tres` |
| Type | guided tutorial |
| Route | Player |
| Train | JFR1_Red |
| Start time | 12:00 (`interval_start = 43200`) |
| Control mode | COMBINED (unchanged by script) |
| Est. duration | ~15 min |
| Status | READY |
| Related automation | none (tutorial flow is scripted in `Worlds/Signal-Tutorial/SignalTutorialScript.gd`) |

## Objective

Drive the HV **form** (semaphore) signal sequence and verify the message
milestones, the stop-and-return flow. Same script logic as F-SIG-01, different
signal type and distance table.

## Prerequisites

- [ ] Import pass done.
- [ ] Keyboard bindings work out of the box (LTS layout, driving arrows).
- [ ] Console visible.

## Launch

1. `./testing/run_game.sh`
2. Play → **Signal-Tutorial** → **HV-Form-Signals** → route **Player** →
   time **12:00** → train **JFR1_Red** → Easy Mode **ON** → Start.

## Test steps

Player is spawned ready to drive (doors closed, pantograph up, engine running).
Milestones (`SignalTutorialScript.hv_form_signals()`):

| # | Action | Expected result |
|---|--------|-----------------|
| 1 | Launch | World loads, **0** SCRIPT ERROR |
| 2 | Drive off (↑↑), hold ~40–80 km/h | `TUTORIAL_HV_FORM_0` at ≥ 120 m |
| 3 | Continue | `TUTORIAL_HV_FORM_1` at ≥ 380 m, `…_2` at ≥ 620 m, `…_3` at ≥ 920 m, `…_4` at ≥ 1220 m |
| 4 | Continue | `TUTORIAL_HV_FORM_5` at ≥ 1420 m, `…_6` at ≥ 1620 m, `…_7` at ≥ 1910 m |
| 5 | Brake and stop completely | `TUTORIAL_HV_FORM_8` once `speed == 0` |
| 6 | Wait ~3 s | `TUTORIAL_SIGNAL_BYE`, automatic **return to main menu** |
| 7 | Back in menu | Menu responsive; quit cleanly |

## Pass criteria

- [ ] Terminal shows **0** `SCRIPT ERROR` lines.
- [ ] All 9 `TUTORIAL_HV_FORM_*` messages (0–8) + `TUTORIAL_SIGNAL_BYE` appear
      in the order given by the script.
- [ ] Train physically reaches 1910 m (route is not blocked).
- [ ] Auto-return to main menu works.

## Result log

| Date | Tester | Commit | Status | Deviations / notes | Evidence |
|------|--------|--------|--------|--------------------|----------|
| — | | | READY | | `testing/results/fiches/F-SIG-02.md` |
