# F-SIG-04 — KS-Signals

> Interactive test fiche. Conventions: see [README](README.md).

| Field | Value |
|-------|-------|
| ID | F-SIG-04 |
| World | Signal-Tutorial |
| Scenario | `res://Worlds/Signal-Tutorial/scenarios/KS-Signals.tres` |
| Type | guided tutorial |
| Route | Player |
| Train | JFR1_Red |
| Start time | 12:00 (`interval_start = 43200`) |
| Control mode | COMBINED (unchanged by script) |
| Est. duration | ~15 min |
| Status | READY |
| Related automation | none (tutorial flow is scripted in `Worlds/Signal-Tutorial/SignalTutorialScript.gd`) |

## Objective

Drive the **KS** (Kompaktsignal) sequence — the KS variant uses combined
magnets (`PZBMagnet`) at signals — and check the message milestones and
stop-and-return flow.

## Prerequisites

- [ ] Import pass done.
- [ ] Keyboard bindings work out of the box (LTS layout, driving arrows).
- [ ] Console visible.

## Launch

1. `./testing/run_game.sh`
2. Play → **Signal-Tutorial** → **KS-Signals** → route **Player** →
   time **12:00** → train **JFR1_Red** → Easy Mode **ON** → Start.

## Test steps

Player spawned ready to drive. Milestones (`SignalTutorialScript.ks_signals()`):

| # | Action | Expected result |
|---|--------|-----------------|
| 1 | Launch | World loads, **0** SCRIPT ERROR |
| 2 | Drive off (↑↑), hold ~40–80 km/h | `TUTORIAL_KS_0` at ≥ 120 m |
| 3 | Continue | `TUTORIAL_KS_1` at ≥ 420 m, `TUTORIAL_KS_2` at ≥ 820 m |
| 4 | Continue | `TUTORIAL_KS_3` at ≥ 1080 m, `TUTORIAL_KS_4` at ≥ 1420 m, `TUTORIAL_KS_5` at ≥ 1910 m |
| 5 | Brake and stop completely | `TUTORIAL_KS_6` once `speed == 0` |
| 6 | Wait ~3 s | `TUTORIAL_SIGNAL_BYE`, automatic **return to main menu** |
| 7 | Back in menu | Menu responsive; quit cleanly |

## Pass criteria

- [ ] Terminal shows **0** `SCRIPT ERROR` lines.
- [ ] All 7 `TUTORIAL_KS_*` messages (0–6) + `TUTORIAL_SIGNAL_BYE` appear in the
      order given by `ks_signals()`.
- [ ] Train physically reaches 1910 m (combined magnets don't block the path).
- [ ] Auto-return to main menu works.

## Result log

| Date | Tester | Commit | Status | Deviations / notes | Evidence |
|------|--------|--------|--------|--------------------|----------|
| — | | | READY | | `testing/results/fiches/F-SIG-04.md` |
