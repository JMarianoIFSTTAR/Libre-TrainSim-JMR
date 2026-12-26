# testing/

Execution portal for the Libre-TrainSim-JMR validation suite
(convention `jmr-audit-dev`: `testing/` sits at repository root, next to `src/`).

## Layout

| Path                        | Role                                                              |
|-----------------------------|-------------------------------------------------------------------|
| `run_tests.sh`              | Run the gdUnit4 test suite (141 tests) headless                    |
| `run_probe.sh`              | Run the headless world-loading probe (deep probe, 900 physics frames) |
| `run_game.sh`               | Launch the game interactively (Vulkan, MESA driver setup) for the fiche runs |
| `probes/deep_world_probe.gd`| The probe script, versioned here so the portal is reproducible    |
| `fiches/`                   | Interactive (human) test sheets, one per shipped scenario         |
| `results/`                  | Generated reports and logs (**git-ignored**)                      |

> **Note:** the gdUnit4 test files themselves live in `src/tests/`, not here.
> Godot only discovers and runs test scripts located inside the project tree
> (`res://tests`), so `src/tests/` **is** the test suite directory; this
> `testing/` portal only wraps its execution (jmr-audit-dev was designed for
> pytest-style layouts, where `testing/` holds the tests directly).

## Interactive test fiches (`fiches/`)

The 9 shipped scenarios are covered by manual, GUI test sheets in `testing/fiches/`
(see `fiches/README.md` for the inventory and the shared prerequisites, in
particular the **LTS input layout** workaround for the InputMap migration bug).
Run them with:

```bash
./testing/run_game.sh            # boot the game (Vulkan window)
./testing/run_game.sh res://Worlds/Signal-Tutorial/Signal-Tutorial.tscn   # open a world directly
```

## Compatibility with jmr-audit-dev

- `src/` → Godot project root (main package).
- `testing/` → this directory: entry points + versioned probes + reports.
- `testing/results/` → generated outputs (ignored by Git, cf. `.gitignore`).
- Traceability: each feature is validated by a test in `src/tests/` run
  through `run_tests.sh`; the world-loading behaviour is exercised by
  `run_probe.sh`. The test engine (gdUnit4) is the invariant entry point.

## Prerequisites

- [Nix](https://nixos.org/) with access to `nixpkgs` (the scripts use
  `nix shell nixpkgs#godot_4`).
- First run needs the Godot 4 import pass:
  `nix shell nixpkgs#godot_4 -c godot --headless --path src --import`

## Usage

```bash
# Run the gdUnit4 suite
./testing/run_tests.sh

# Run the deep world-loading probe (Tutorials / Free Driving)
./testing/run_probe.sh

# Launch the game interactively for a fiche run (Vulkan, MESA driver)
./testing/run_game.sh
```

Exit codes (gdUnit4): `0` = OK, `101` = orphan nodes, `100/103/104/105` =
errors. The probe exits `0` only when `/root/Root` autoload, the world scene,
the player node and 900 physics frames all succeed.
