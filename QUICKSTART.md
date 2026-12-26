# Libre-TrainSim-JMR — Quick Start

> Every way to launch the fork — with or without [Nix](https://nixos.org/).
> Companion to the [README](README.md) and to the [user guide](USER_GUIDE.md).

## Table of contents

1. [Prerequisites](#1-prerequisites)
2. [First run — Godot import pass](#2-first-run--godot-import-pass)
3. [Launching with Nix](#3-launching-with-nix)
4. [Launching without Nix](#4-launching-without-nix)
5. [Launching a world directly](#5-launching-a-world-directly)
6. [Validation helpers](#6-validation-helpers)
7. [Related documentation](#7-related-documentation)

---

## 1. Prerequisites

- **With Nix** — [Nix](https://nixos.org/) with access to `nixpkgs`. The pinned
  flake (`flake.nix` + `flake.lock`) provides the validated toolchain:
  Godot 4.7.2 + Mesa 26.3.2.
- **Without Nix** — Godot **4.7.x** installed on the system (the project uses
  `config/features = "4.7"`), plus a working Vulkan driver for windowed runs.
- Windowed launches need a real display; the validation helpers run headless.

## 2. First run — Godot import pass

Once per clean checkout, so Godot generates the `.godot/` cache and the
`.import` sidecars:

```bash
# with Nix
nix shell nixpkgs#godot_4 -c godot --headless --path src --import

# without Nix
godot --headless --path src --import
```

## 3. Launching with Nix

### 3.1 Recommended: `run_game.sh` (windowed, Vulkan + Mesa setup)

`testing/run_game.sh` resolves Mesa (flake → nixpkgs channel → known store
path), sets `VK_ICD_FILENAMES` / `LD_LIBRARY_PATH` and boots Godot on `src`.
The console output is mirrored to `testing/results/game.log`.

```bash
./testing/run_game.sh                                          # main menu
./testing/run_game.sh res://Worlds/Signal-Tutorial/Signal-Tutorial.tscn
#                                                              # open a world directly
```

### 3.2 Manual equivalents

```bash
# Pinned flake — same runtime for every contributor
cd src && nix shell .#godot -c godot --path . --rendering-driver vulkan

# Resolve the Mesa store path explicitly
nix build .#mesa --no-link --print-out-paths

# Dev shell (godot on PATH)
nix develop

# nixpkgs channel (README recipe)
cd src && nix shell nixpkgs#godot_4 nixpkgs#mesa nixpkgs#vulkan-loader -c bash -c '
  MESA=$(nix build nixpkgs#mesa --no-link --print-out-paths 2>/dev/null)
  VK_ICD_FILENAMES=$MESA/share/vulkan/icd.d/intel_icd.x86_64.json \
  LD_LIBRARY_PATH=$MESA/lib \
  godot --path .'
```

## 4. Launching without Nix

1. Install Godot 4.7.x (binary from [godotengine.org](https://godotengine.org/download)
   or your package manager).
2. Import once:

   ```bash
   cd src && godot --headless --path . --import
   ```

3. Launch:

   ```bash
   cd src && godot --path .        # windowed, main menu
   ```

   (or open the project in the Godot editor and press **F5**).

> On non-NixOS, a *Nix-built* Godot binary cannot see the system GPU drivers —
> that is exactly why `run_game.sh` injects a Nix-provided Mesa. A
> system-installed Godot uses the system drivers directly and needs no Mesa
> setup.

## 5. Launching a world directly

```bash
./testing/run_game.sh res://Worlds/Tutorials/Tutorials.tscn    # with Nix
cd src && godot --path . res://Worlds/Tutorials/Tutorials.tscn # without Nix
```

> **This bypasses the menus.** The **Easy Mode** checkbox is part of the
> *train-selection screen* inside the **Play** menu only; it does **not** exist
> when a world is loaded directly. `Root.EasyMode` then keeps its default value
> (`true`), so **PZB/SiFa are disabled**. To use the Easy Mode button or to
> drive with the safety systems (Easy Mode **OFF**), launch the game **without
> arguments** and walk *Play → world → scenario → route → time → train*.

## 6. Validation helpers

All headless, all logged under `testing/results/`:

| Command | Purpose |
|---------|---------|
| `./testing/run_tests.sh` | gdUnit4 suite — 77 tests (`src/tests/`) |
| `./testing/run_probe.sh` | deep world probe (Tutorials / Free Driving, 900 physics frames) |
| `./testing/run_probe_tutorial.sh` | "The Basics" input chain + gamepad bindings |
| `./testing/run_probe_sifa_drive.sh` | SiFa drive chain (EasyMode OFF) |

See [`testing/README.md`](testing/README.md) for the exit codes and the fiche
procedure ([`testing/fiches/`](testing/fiches/README.md)).

## 7. Related documentation

- [`README.md`](README.md) — fork overview, disclaimer, repository layout.
- [`USER_GUIDE.md`](USER_GUIDE.md) — user manual (controls, scenarios walkthrough).
- [`testing/README.md`](testing/README.md) — validation portal and scripts.
- [`docs/`](docs/) — modding documentation (Godot 4 aligned).
