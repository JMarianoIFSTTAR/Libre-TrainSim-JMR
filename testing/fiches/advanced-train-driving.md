# F-TUT-03 — Advanced Train Driving

> Interactive test fiche. Conventions: see [README](README.md).

| Field | Value |
|-------|-------|
| ID | F-TUT-03 |
| World | Tutorials |
| Scenario | `res://Worlds/Tutorials/scenarios/Advanced Train Driving.tres` |
| Type | guided tutorial |
| Route | Player Route |
| Train | JFR1_Red |
| Start time | 12:00 (`interval_start = 43200`) |
| Control mode | SEPARATE (forced by `TutorialScript.gd`) |
| Est. duration | ~15 min |
| Status | READY |
| Related automation | none (tutorial flow is scripted in `Worlds/Tutorials/TutorialScript.gd`) |

## Objective

Validate the "hard" tutorial: **Easy Mode forced OFF**, SEPARATE
power/brake control (↑/↓ = power lever, ←/→ = brake release/apply), engine
start, door handling and the **SiFa** safety system (acknowledge the alarm with
**Space**) during a drive Tutorialhausen → Tutorialbach. Because Easy Mode is
off, `SifaModule` is forced enabled.

## Prerequisites

- [ ] Import pass done.
- [ ] Keyboard bindings work out of the box (LTS layout, keys: E, O, ↑ ↓ ← →, **Space**).
- [ ] Console visible.

## Launch

1. `./testing/run_game.sh`
2. Play → **Tutorials** → **Advanced Train Driving** → route **Player Route** →
   time **12:00** → train **JFR1_Red** → Easy Mode **OFF** (the script forces it
   anyway) → Start.

## Test steps (message keys match `TUTORIAL_1_*`)

| # | Action | Expected result |
|---|--------|-----------------|
| 1 | Launch, watch message box | Welcome message (`TUTORIAL_1_0`): start the engine |
| 2 | Press **E** (engine) | Engine starts; message → close doors and leave the station (`TUTORIAL_1_6`) |
| 3 | Press **O** (close doors), wait for departure, drive away (↑ = power up) | Station left (`current_station_node == null`) and doors closed → message → SiFa step |
| 4 | Let the SiFa alarm start; do **not** acknowledge immediately | When the SifaTimer times out the visual hint lights up (`TUTORIAL_1_1`); step advances on `SifaModule.stage > 0` |
| 5 | Press **Space** (SiFa) to reset the alarm | Alarm resets; continue driving |
| 6 | Drive ≥ 800 m on Rail (↑↑↑, watch the 85/70 km/h signs) | Message → advance (`TUTORIAL_1_2`) |
| 7 | Reach Rail2 | Message → drive to the station (`TUTORIAL_1_5`) |
| 8 | Brake softly (**←** release … apply as needed), stop in the platform at **Tutorialbach** | Arrival in station (`TUTORIAL_1_3`) |
| 9 | Finish | Final message (`TUTORIAL_1_4`); **Esc** → quit to menu |

## Pass criteria

- [ ] Terminal shows **0** `SCRIPT ERROR` lines.
- [ ] SEPARATE control behaves differently from COMBINED: ↑/↓ only move the
      power lever, ← releases the brake and → applies it (`Player.gd`
      `getCommand()`).
- [ ] SiFa alarm advances through its stages and is reset with **Space**.
- [ ] All `TUTORIAL_1_*` messages appear in order, in French (translation keys
      resolved).
- [ ] Clean quit to main menu.

## Result log

| Date | Tester | Commit | Status | Deviations / notes | Evidence |
|------|--------|--------|--------|--------------------|----------|
| — | | | READY | | `testing/results/fiches/F-TUT-03.md` |
