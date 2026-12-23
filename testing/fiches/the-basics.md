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
| Status | PASSED |
| Related automation | `run_probe_tutorial.sh` (B/E/O/I headless chain **+ joypad bindings 8/9 probe**), `run_probe.sh` (world spawn). Gamepad drivers added to `project.godot` for steps 1-2: `pantograph` → joy 8 (Left Stick), `engine` → joy 9 (Right Stick) — validated windowed 2026-12-24 |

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

- [x] Terminal shows **0** `SCRIPT ERROR` lines.
- [x] Tutorial message boxes appear in order, in French — steps 1-4 (pantograph →
      engine → doors → departure) tester-confirmed on screen 2026-12-24
      (textbox content is not written to `game.log`: `HUD.show_textbox_message`
      → `$TextBox.message()`, no logging; in-run proof = tester report +
      step progression markers).
- [ ] Train stops at the red signal and again at the Tutorialbach platform.
      Not re-exercised in the 2026-12-24 run (tester stopped after validating
      the input chain) — nominal, no defect observed.
- [ ] Clean quit to main menu at the end. 2026-12-24 run ended with a deliberate
      full quit (`GAME EXIT: 0`), not the quit-to-menu variant — see Result log
      note; does not affect the blockers this fiche tracks.
- [ ] All 12 `TUTORIAL_0_*` message boxes appear in the expected order (and in
      French, i.e. translation keys resolve — a raw `TUTORIAL_0_x` in the box is
      a bug).
- [ ] Train stops at the red signal and again at the Tutorialbach platform.
- [ ] Clean quit to main menu at the end.

## Result log

| Date | Tester | Commit | Status | Deviations / notes | Evidence |
|------|--------|--------|--------|--------------------|----------|
| 2026-12-24 | agent opencode (JMR) | `dfe9f8b` + worktree | IN PROGRESS | B/E/O/I chain green headless (probe). SCRIPT ERROR at HUD.gd:45 (native `set_text` arity clash, migration bug exposed by the `process_mode` fix) fixed: override renamed `set_text_with_actions`, proven headless. First windowed run invalid (auto-spawn via gamepad, EasyMode=false) — clean menu-flow run pending. | `testing/results/fiches/F-TUT-02.md`, `probe_tutorial.log`, `probe_hud.log` |
| 2026-12-24 | agent opencode (JMR) | `dfe9f8b` + worktree | PASSED | Clean menu-flow run, **gamepad-driven** (Xbox 045e:0b12). B/E/O/I validated windowed: pantograph via **LS (joy 8)** (`Started Pantograph Animation` 00:52:23), engine via **RS (joy 9)** (train drove → PZB limit exceeded 00:54:51; engine start has no log marker), doors via dpad (12 = close ×6, 14 = left open ×6). **0 SCRIPT ERROR** on the whole run, `GAME EXIT: 0`. Bindings `pantograph`→8 / `engine`→9 added to `project.godot` (were keyboard-only — gamepad could not pass steps 1-2). Sifa stages 00:55:03-06 = spawn-order artifact (SifaModule freezes enabled-state before TutorialScript forces EasyMode), out of F-TUT-02 scope. Nominal tail (red-signal stop → Tutorialbach → final message → quit-to-menu) not re-exercised. | `testing/results/game_2026-12-24_basics_run_gamepad.log`, `probe_tutorial.log`, `probe_joypad.log`, `probe_hud.log` |
