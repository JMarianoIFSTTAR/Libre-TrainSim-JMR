# F-TUT-02 — The Basics

> Interactive test fiche. Conventions: see [README](README.md).

| Field | Value |
|-------|-------|
| ID | F-TUT-02 |
| World | Tutorials |
| Scenario | `res://Worlds/Tutorials/scenarios/The Basics.tres` |
| Type | guided tutorial |
| Route | Player Route |
| Train | JFR1_Red |
| Start time | 12:00 (`interval_start = 43200`) |
| Control mode | COMBINED (Easy Mode forced ON by `TutorialScript.gd`) |
| Est. duration | ~15 min |
| Status | READY |
| Related automation | none (tutorial flow is scripted in `Worlds/Tutorials/TutorialScript.gd`) |

## Objective

Execute the full 12-step guided tutorial: pantograph → engine → doors →
departure → driving (arrows) → braking before a red signal → speed-limit
announcement → arrival → doors. The tutorial only advances when the expected
state is reached, so a clean progression is a strong end-to-end check.

## Prerequisites

- [ ] Import pass done.
- [ ] Keyboard bindings work out of the box (LTS layout, keys: B, E, O, I, arrows).
- [ ] Console visible.

## Launch

1. `./testing/run_game.sh`
2. Play → **Tutorials** → **The Basics** → route **Player Route** →
   time **12:00** → train **JFR1_Red** → Easy Mode **ON** → Start.

## Test steps (message keys match `TUTORIAL_0_*`)

| # | Action | Expected result |
|---|--------|-----------------|
| 1 | Launch, watch message box | Welcome message (`TUTORIAL_0_0`): raise the pantograph |
| 2 | Press **B** (pantograph) | Message advances to engine prompt (`TUTORIAL_0_10`) |
| 3 | Press **E** (engine) | Engine starts; message → close doors (`TUTORIAL_0_1`) |
| 4 | Press **O** (close doors) | Doors close; message → wait for departure (`TUTORIAL_0_2`) |
| 5 | Let the train leave the station | Message → drive with arrows (`TUTORIAL_0_3`); **Signal2 turns RED** |
| 6 | Hold **↑** until speed > 20 km/h | Step advances |
| 7 | Brake (**↓**), stop before the red signal; press **←** to cut command | At speed 0 the message advances, **Signal2 turns GREEN** (`TUTORIAL_0_4`) |
| 8 | Press **→** (full power) | Message → drive ≥ 700 m on Rail (`TUTORIAL_0_5`) |
| 9 | Continue (blinking speed-limit sign ahead) | Reaching Rail2 advances the tutorial (`TUTORIAL_0_6`) |
| 10 | Brake for the station (announced ~1000 m ahead) | Message → arrive (≥ 250 m into Rail2) (`TUTORIAL_0_7`) |
| 11 | Stop fully in the platform at **Tutorialbach** | Arrival message (`TUTORIAL_0_11`, mentions Ctrl+A autopilot) |
| 12 | Press **I** (open left door) | Step advances (`TUTORIAL_0_8`) |
| 13 | Finish | Final message (`TUTORIAL_0_9`); **Esc** → quit to menu |

## Pass criteria

- [ ] Terminal shows **0** `SCRIPT ERROR` lines.
- [ ] All 12 `TUTORIAL_0_*` message boxes appear in the expected order (and in
      French, i.e. translation keys resolve — a raw `TUTORIAL_0_x` in the box is
      a bug).
- [ ] Train stops at the red signal and again at the Tutorialbach platform.
- [ ] Clean quit to main menu at the end.

## Result log

| Date | Tester | Commit | Status | Deviations / notes | Evidence |
|------|--------|--------|--------|--------------------|----------|
| — | | | READY | | `testing/results/fiches/F-TUT-02.md` |
