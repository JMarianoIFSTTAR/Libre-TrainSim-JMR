# F-GST-01 — PZB

> Interactive test fiche. Conventions: see [README](README.md).

| Field | Value |
|-------|-------|
| ID | F-GST-01 |
| World | German-Safety-Tutorials |
| Scenario | `res://Worlds/German-Safety-Tutorials/scenarios/PZB.tres` |
| Type | safety system |
| Route | Player |
| Train | JFR1_Red |
| Start time | 12:00 (`interval_start = 43200`) |
| Control mode | COMBINED (unchanged by script) |
| Est. duration | ~20 min |
| Status | READY |
| Related automation | none (tutorial flow is scripted in `Worlds/German-Safety-Tutorials/SafetyTutorialScript.gd`) |

## Objective

Exercise the **PZB** (Punktförmige Zugbeeinflussung) intermittent train
protection end to end: acknowledge the 1000 Hz magnet (hold **PgDn**), respect
the 85 km/h limit, release with **End** (`pzb_free`) after the green signal,
overrun the 500 Hz section, stop, then the engineermode release sequence.
The scenario starts the train already moving at **120 km/h**
(`initial_speed = 120.0`); `SifaModule` is removed by the script.

## Prerequisites

- [ ] Import pass done.
- [ ] Keyboard bindings work out of the box (LTS layout, arrows + **PgDn** + **End**).
- [ ] Console visible.
- [ ] Do **not** launch the world directly as main scene (see README → Known
      shared issues: PZB boot error spam when the player node is absent).

## Launch

1. `./testing/run_game.sh`
2. Play → **German-Safety-Tutorials** → **PZB** → route **Player** →
   time **12:00** → train **JFR1_Red** → Easy Mode **OFF** → Start.

## Test steps (message keys match `PZB_TUTORIAL_*`)

Starting state (script `init()`): doors closed, pantograph up, engine on,
reverser forward, `speed = 120 km/h`, `currentSpeedLimit = 120`.

| # | Action | Expected result |
|---|--------|-----------------|
| 1 | Launch | World loads, train already rolling at 120 km/h, **0** SCRIPT ERROR |
| 2 | Drive toward **Signal** | `PZB_TUTORIAL_1` once the train is < 100 m from Signal |
| 3 | Before/at the 1000 Hz magnet: **press and hold PgDn** (`pzb_ack`), release only after the magnet | `PZB_TUTORIAL_2`; PZB enters `MONITORING` (1000 Hz). If you fail to acknowledge → `PZB_TUTORIAL_100` (failure path) |
| 4 | Keep driving; do not exceed the PZB limit | `PZB_TUTORIAL_3`; PZB speed limit becomes **85 km/h**. Overspeed → `PZB_TUTORIAL_200` (failure path) |
| 5 | Observe the PZB restriction | `PZB_TUTORIAL_4` (hidden/restrictive mode) |
| 6 | Drive toward **PZBMagnet2** | `PZB_TUTORIAL_5` at < 75 m from PZBMagnet2; **Signal2 turns GREEN** |
| 7 | After Signal2 is green press **End** (`pzb_free`) | `PZB_TUTORIAL_6`; PZB mode returns to `IDLE` |
| 8 | Drive on (acceleration allowed again) | `PZB_TUTORIAL_7` once < 200 m from **PZBMagnet5** |
| 9 | Overrun the 500 Hz magnet, obey the limit | `PZB_TUTORIAL_8`; `_500Hz` active, limit drops (~85 km/h) |
| 10 | Brake and stop the train completely | `PZB_TUTORIAL_9` once `speed == 0` |
| 11 | Wait ~15 s | `PZB_TUTORIAL_10` |
| 12 | Continue waiting (~20 s) | `PZB_TUTORIAL_11`; **Signal4 turns GREEN** |
| 13 | Press **End** (`pzb_free`) to leave the restrictive state | `PZB_TUTORIAL_12`; mode `IDLE` |
| 14 | Wait ~3 s | `PZB_TUTORIAL_13`, automatic **return to main menu** |
| 15 | Back in menu | Menu responsive; quit cleanly |

## Pass criteria

- [ ] Terminal shows **0** `SCRIPT ERROR` lines.
- [ ] Neither failure message (`PZB_TUTORIAL_100`, `PZB_TUTORIAL_200`) appears.
- [ ] PZB mode transitions tracked in the HUD/cabin indicator: monitoring →
      85 km/h limit → idle → 500 Hz → stop → idle.
- [ ] Automatic return to main menu works.
- [ ] Record the emergency-brake behaviour if the tester misses an
      acknowledgement (expected physics: hard brake, both modes).

## Result log

| Date | Tester | Commit | Status | Deviations / notes | Evidence |
|------|--------|--------|--------|--------------------|----------|
| — | | | READY | | `testing/results/fiches/F-GST-01.md` |
