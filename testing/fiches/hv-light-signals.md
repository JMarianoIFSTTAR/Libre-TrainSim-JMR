# F-SIG-03 — HV-Light-Signals

> Interactive test fiche. Conventions: see [README](README.md).

| Field | Value |
|-------|-------|
| ID | F-SIG-03 |
| World | Signal-Tutorial |
| Scenario | `res://Worlds/Signal-Tutorial/scenarios/HV-Light-Signals.tres` |
| Type | guided tutorial |
| Route | Player |
| Train | JFR1_Red |
| Start time | 12:00 (`interval_start = 43200`) |
| Control mode | COMBINED (unchanged by script) |
| Est. duration | ~15 min |
| Status | READY |
| Related automation | none (tutorial flow is scripted in `Worlds/Signal-Tutorial/SignalTutorialScript.gd`) |

## Objective

Drive the HV **light** (coloured light) signal sequence. Note the script is
slightly irregular: it reuses the shared `TUTORIAL_HV_FORM_5` / `…_6` message
keys for the 1420 m / 1620 m milestones — the fiche treats that as expected
behaviour (shared German text), worth noting in the result log.

## Prerequisites

- [ ] Import pass done.
- [ ] Keyboard bindings work out of the box (LTS layout, driving arrows).
- [ ] Console visible.

## Launch

1. `./testing/run_game.sh`
2. Play → **Signal-Tutorial** → **HV-Light-Signals** → route **Player** →
   time **12:00** → train **JFR1_Red** → Easy Mode **ON** → Start.

## Test steps

Player spawned ready to drive. Milestones (`SignalTutorialScript.hv_light_signals()`):

| # | Action | Expected result |
|---|--------|-----------------|
| 1 | Launch | World loads, **0** SCRIPT ERROR |
| 2 | Drive off (↑↑), hold ~40–80 km/h | `TUTORIAL_HV_LIGHT_0` at ≥ 120 m |
| 3 | Continue | `TUTORIAL_HV_LIGHT_1` at ≥ 380 m, `…_2` at ≥ 620 m, `…_3` at ≥ 920 m, `…_4` at ≥ 1220 m |
| 4 | Continue | `TUTORIAL_HV_FORM_5` at ≥ 1420 m (shared key), `TUTORIAL_HV_FORM_6` at ≥ 1620 m (shared key), `TUTORIAL_HV_LIGHT_7` at ≥ 1910 m |
| 5 | Brake and stop completely | `TUTORIAL_HV_LIGHT_8` once `speed == 0` |
| 6 | Wait ~3 s | `TUTORIAL_SIGNAL_BYE`, automatic **return to main menu** |
| 7 | Back in menu | Menu responsive; quit cleanly |

## Pass criteria

- [ ] Terminal shows **0** `SCRIPT ERROR` lines.
- [ ] All messages appear in the order given by `hv_light_signals()` (the
      `TUTORIAL_HV_LIGHT_*` set with the two shared `TUTORIAL_HV_FORM_*` keys).
- [ ] If a `TUTORIAL_HV_*` key is displayed raw (untranslated) in the message
      box, that is a translation bug → report as **FAILED**.
- [ ] Train physically reaches 1910 m; auto-return to main menu works.

## Result log

| Date | Tester | Commit | Status | Deviations / notes | Evidence |
|------|--------|--------|--------|--------------------|----------|
| — | | | READY | | `testing/results/fiches/F-SIG-03.md` |
