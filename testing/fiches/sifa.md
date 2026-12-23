# F-GST-02 — SiFa

> Interactive test fiche. Conventions: see [README](README.md).

| Field | Value |
|-------|-------|
| ID | F-GST-02 |
| World | German-Safety-Tutorials |
| Scenario | `res://Worlds/German-Safety-Tutorials/scenarios/SiFa.tres` |
| Type | safety system |
| Route | Player |
| Train | JFR1_Red |
| Start time | 12:00 (`interval_start = 43200`) |
| Control mode | COMBINED (unchanged by script) |
| Est. duration | ~15 min |
| Status | READY |
| Related automation | none (tutorial flow is scripted in `Worlds/German-Safety-Tutorials/SafetyTutorialScript.gd`) |

## Objective

Exercise the **SiFa** (Sicherheitsfahrschaltung) dead-man vigilance system:
while the train moves, the alarm escalates through **stage 1** (visual hint) →
**stage 2** (warning sound) → **stage 3** (emergency brake), and the driver
resets it with **Space** (`SiFa`). The tutorial deliberately walks through all
stages including the emergency brake, then resets and returns to the menu.
`PZBModule` is removed by the script.

## Prerequisites

- [ ] Import pass done.
- [ ] Keyboard bindings work out of the box (LTS layout, arrows + **Space**).
- [ ] Console visible.
- [ ] Do **not** launch the world directly as main scene (see README → Known
      shared issues).

## Launch

1. `./testing/run_game.sh`
2. Play → **German-Safety-Tutorials** → **SiFa** → route **Player** →
   time **12:00** → train **JFR1_Red** → Easy Mode **OFF** → Start.

## Test steps (message keys match `SIFA_TUTORIAL_*`)

Starting state (script `init()`): doors closed, pantograph up, engine running,
reverser forward, train at standstill. The script disables SiFa key input
initially (`set_process_unhandled_key_input(false)`) and re-enables it at
step 4 — during steps 1–3 pressing Space has no effect, by design.

| # | Action | Expected result |
|---|--------|-----------------|
| 1 | Launch, then start driving (↑↑) | Train moves; `SIFA_TUTORIAL_1`; the SifaTimer starts once speed > 3 km/h |
| 2 | Keep driving, do not touch Space | `SIFA_TUTORIAL_2`; stage **1** (visual hint in the cab) |
| 3 | Keep driving, do not touch Space | `SIFA_TUTORIAL_3`; stage **2** (warning sound) |
| 4 | Keep driving, do not touch Space | `SIFA_TUTORIAL_4`; stage **3** → **emergency brake engaged** |
| 5 | After the emergency brake: press-and-hold **Space** (`SiFa`) | `SIFA_TUTORIAL_5`; stage resets to 0, emergency brakes released |
| 6 | Release **Space** | `SIFA_TUTORIAL_6` on the release |
| 7 | Wait ~3 s | `SIFA_TUTORIAL_7`, automatic **return to main menu** |
| 8 | Back in menu | Menu responsive; quit cleanly |

## Pass criteria

- [ ] Terminal shows **0** `SCRIPT ERROR` lines.
- [ ] All 7 `SIFA_TUTORIAL_*` messages appear in order and in French.
- [ ] The alarm escalates 1 → 2 → 3 and the emergency brake actually engages
      before the reset.
- [ ] Space resets the system (stage 0) and releases the emergency brake.
- [ ] Automatic return to main menu works.

## Result log

| Date | Tester | Commit | Status | Deviations / notes | Evidence |
|------|--------|--------|--------|--------------------|----------|
| — | | | READY | | `testing/results/fiches/F-GST-02.md` |
