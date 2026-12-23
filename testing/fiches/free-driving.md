# F-TUT-01 — Free Driving

> Interactive test fiche. Conventions: see [README](README.md).

| Field | Value |
|-------|-------|
| ID | F-TUT-01 |
| World | Tutorials |
| Scenario | `res://Worlds/Tutorials/scenarios/Free Driving.tres` |
| Type | free driving |
| Route | Player Route |
| Train | JFR1_Red |
| Start time | 12:00 (`interval_start = 43200`) |
| Control mode | COMBINED (Easy Mode on) |
| Est. duration | 10–15 min |
| Status | IN PROGRESS |
| Related automation | `run_probe.sh` (headless world load + player spawn); no gdUnit4 case |

## Objective

Verify the Free Driving scenario boots cleanly from the Play menu (no SCRIPT
ERROR), is drivable with keyboard + autopilot (Ctrl+A), and every loop of a
real run works: departure on time, manual and automatic driving, station stop,
doors. This is the baseline migration scenario.

## Prerequisites

- [ ] Import pass done (`nix shell nixpkgs#godot_4 -c godot --headless --path src --import`).
- [ ] **LTS input layout applied** in Settings → Controls (InputMap migration
      bug workaround, see [README](README.md)); otherwise ↑ ↓ → ← and Ctrl+A
      do nothing.
- [ ] Console visible next to the game window.

## Launch

1. `./testing/run_game.sh`
2. Play → **Tutorials** → **Free Driving** → route **Player Route** →
   time **12:00** → train **JFR1_Red** → Easy Mode **ON** → Start.

## Test steps

| # | Action | Expected result |
|---|--------|-----------------|
| 1 | Start the game, observe console | Main menu opens, **0** SCRIPT ERROR |
| 2 | Navigate menus and launch | Loading screen → world; train spawns at the platform of **Tutorialhausen** (City1) |
| 3 | Wait for departure (12:00) | HUD schedule says 12:00; depart message appears; train may depart |
| 4 | Press **F** until reverser = forward | Reverser indicator shows Fwd |
| 5 | Hold **↑** (acc+) | Speed rises; tachometer/command in HUD follows |
| 6 | Press **→** (brake+) | In COMBINED, command jumps to full power (speed increases faster) |
| 7 | Press **←** (brake-) | Command returns to 0, speed decays (coast) |
| 8 | Hold **↓** (acc-) | Command goes toward brake, train decelerates/brakes |
| 9 | Press **Ctrl+A** | Autopilot engages (`AutomaticDriving enabled` in log); train regulates speed and stops smoothly at signal/station |
| 10 | Let autopilot stop the train at **Tutorialbach** (City2) | Train stops fully in the platform zone; no run-through |
| 11 | Press **I** / **P** / **O** | Left / right doors open, then close |
| 12 | Press **Ctrl+A** again | Autopilot disengages (`AutomaticDriving disabled`), manual control back |
| 13 | Re-engage autopilot and let the journey finish, or **Esc** → pause → quit to menu | Clean return to main menu; no crash |

## Pass criteria

- [ ] Terminal shows **0** `SCRIPT ERROR` lines for the whole run.
- [ ] Train driven manually (accelerate / brake / cut to zero) exactly as the
      arrows describe in COMBINED mode.
- [ ] Autopilot (Ctrl+A) engages and disengages, drives the train to the
      Tutorialbach platform and stops there.
- [ ] Doors open/close; escape/pause/menu flow works.

## Result log

| Date | Tester | Commit | Status | Deviations / notes | Evidence |
|------|--------|--------|--------|--------------------|----------|
| 2026-12-23 | (autopilot live run in progress) | HEAD | IN PROGRESS | Keyboard partially dependence on InputMap workaround | `testing/results/fiches/F-TUT-01.md` |
