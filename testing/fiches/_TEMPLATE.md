# <ID> — <Scenario name>

> Interactive test fiche. Conventions: see [README](README.md).

| Field | Value |
|-------|-------|
| ID | F-XXX-NN |
| World | `<World>` |
| Scenario | `res://Worlds/<World>/scenarios/<Scenario>.tres` |
| Type | `guided tutorial` / `free driving` / `safety system` |
| Route | `<Route>` |
| Train | JFR1_Red |
| Start time | 12:00 (`interval_start = 43200`) |
| Control mode | COMBINED / SEPARATE |
| Est. duration | `<min>` |
| Status | `DRAFT / READY / IN PROGRESS / PASSED / FAILED / BLOCKED` |
| Related automation | `run_tests.sh` (gdUnit4), `run_probe.sh` (world probe) |

## Objective

<What this test demonstrates and why it matters for the migration validation.>

## Prerequisites

- [ ] Import pass done: `nix shell nixpkgs#godot_4 -c godot --headless --path src --import`
- [ ] Keyboard bindings work out of the box (the `[input]` section of
      `project.godot` now ships the **LTS** layout, InputMap migration bug
      fixed — no Settings → Controls workaround needed). Keys exercised: `<keys>`.
- [ ] Console visible next to the game window.

## Launch

1. `./testing/run_game.sh`
2. Menu navigation: Play → `<World>` → `<Scenario>` →
   route `<Route>` → time 12:00 → train JFR1_Red →
   Easy Mode `ON/OFF` → Start.

## Test steps

| # | Action | Expected result |
|---|--------|-----------------|
| 1 | <launch action> | <observable state — world loads, no SCRIPT ERROR> |
| 2 | <key/action> | <behaviour, HUD value, message key visible> |
| … | … | … |

## Pass criteria

- [ ] Terminal shows **0** `SCRIPT ERROR` lines for the whole run.
- [ ] <key observable behaviour achieved>.
- [ ] <tutorial/safety flow reached its final step, clean return to main menu>.

## Result log

| Date | Tester | Commit | Status | Deviations / notes | Evidence |
|------|--------|--------|--------|--------------------|----------|
| — | | | DRAFT | | `testing/results/fiches/<ID>.md` |
