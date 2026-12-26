# Libre-TrainSim-JMR

> **⚠️ Disclaimer**
>
> This repository is a fork — **a migration of the game from Godot 3.6 to Godot 4.7.2** — whose code (GDScript, scripts, CI, supplementary documentation) was **to a very large extent produced with AI-assisted coding (via opencode)**. It strives to **follow the available technical documentation, including the railway documentation when publicly available** (official Libre Train Sim documentation, Godot 4 documentation, railway specifications) in order to remain **faithful to reality**; however, it is not a substitute for the official source code or for human review, and **compared to the original, some bugs are certainly still present**.

![Banner](src/Data/Misc/banner/lts_banner_both.png)

[Libre Train Sim](https://libretrainsim.de) is a free and open source train driving simulator created using the Godot Engine. It is licensed under the [GPL v3 license](LICENSE).

**[Play](https://www.libretrainsim.de/download/)** ► **[Contribute](https://github.com/Libre-TrainSim/Libre-TrainSim/wiki/Contribute-to-Libre-TrainSim)**

---

## About

This project was initially created by Jean28518. As the project attracted new contributers, we moved the repository into the [Libre Train Sim Organisation](https://github.com/Libre-TrainSim/). We want to create a modern, fully free train driving simulator running on Linux, Mac, Windows, and Android.

## Leave Feedback

Nothing is perfect. If you found a bug, please feel encouraged to create a [bug report](https://github.com/Libre-TrainSim/Libre-TrainSim/issues/new/). If you want to give more detailed feedback, you can fill out this [form](https://www.libretrainsim.org/feedback/).

**Thank you! :heart:**

## Development Progress

[Follow the development here](https://github.com/Libre-TrainSim/Libre-TrainSim/projects)

## Installation (for contributers)

Fork and clone the repository. Install the latest version of [Godot](https://godotengine.org/download). Start Godot and import the cloned folder.

## Links

- Website: <https://www.libretrainsim.de/>
- GitHub: <https://www.github.com/Libre-TrainSim/Libre-TrainSim>
- YouTube: <https://www.youtube.com/channel/UCsPsL_AkVUZMmKOKJgm7xsQ>
- Itch.io: <https://jean28518.itch.io/libre-train-sim>
- Flathub: <https://flathub.org/apps/details/org.libretrainsim.Libre-TrainSim>
- Discord: <https://discord.gg/AQdAtZZ>

---

## Development (JMR fork)

### Purpose

Demonstration/experimentation fork of Libre Train Sim (a railway driving simulator built with Godot, GPLv3 licensed). The fork's goal is to **port the game from Godot 3.6 to Godot 4.7** and build a reproducible validation chain (gdUnit4 unit tests, headless world-loading probes, CI).

### Layout

- `src/` — Godot project (`project.godot` at `config_version=5`, `.tscn` scenes, `.gd` scripts, resources).
  - `src/Data/Scripts/` — game logic (`Player.gd`, `Rail.gd`, `Wagon.gd`, `Math`/`Root`/`ContentLoader` singletons…), migrated to Godot 4.
  - `src/Editor/` — in-game track editor (~5 400 lines of GDScript over 33 files).
  - `src/Trains/JFR1/` — the only tracked train (git-excluding the other trains/worlds is intentional, see `.gitignore`).
  - `src/addons/` — third-party Godot plugins (jTools, controller_icons, gdUnit4, debug_draw…), including the gdUnit4 test suite.
  - `src/tests/` — gdUnit4 test files (7 files, 77 cases); **must stay under `res://` so gdUnit4 can run them**.
- `flake.nix` / `flake.lock` — reproducible Godot 4.7 + Mesa 26.3.2 runtime (pinned nixpkgs), used by the launch and validation scripts.
- `testing/` — execution portal: `run_tests.sh` (gdUnit4), `run_probe.sh` (deep world probe), `run_probe_tutorial.sh`, `run_probe_sifa_drive.sh`, `run_game.sh` (windowed launch), `probes/` (5 versioned probes), `results/` (generated reports, git-ignored).
- `USER_GUIDE.md` — user manual: install/launch, controls, driving modes, step-by-step walkthrough of every shipped scenario.
- `.github/workflows/` — `validate.yml` (headless import + parse-check of every `.gd` + boot smoke of the main scene on Godot 4.7.2) and `export.yml` (Windows/Linux exports on Godot 4.7.2).
- `Documentation/` — modding documentation (Markdown + PDF), aligned with the 4.7 fork (AnimationSystem.md and LibreTrainSim_Trains.md audited on 2026-12-23), plus the SiFa reference folder (`Documentation/Sifa/`: consolidated spec, spec↔code traceability, sources).

### Status

- **Branch `master` in sync with `origin/master`** (1040 commits, nothing local left to push).
- **Godot 4.7 migration complete and validated**: `config/features = "4.7"`, 161 first-party scripts outside `src/addons` (~19 200 lines), 163 scenes, 733 `.import` sidecars in the Godot 4 format (`.ctex`, UID).
  - Real windowed launch (menu → world): **0 SCRIPT ERROR**; hardware Vulkan rendering (Intel UHD 630 / Mesa ANV) through the Nix environment.
  - Headless probes: deep world probe (Tutorials + Free Driving scenario, train spawned, 900 physics frames OK), plus tutorial-basics, joypad-binding, HUD-message and SiFa-drive probes.
  - gdUnit4 suite (`testing/run_tests.sh`): **77 tests, 0 errors, 0 failures** (Math, Signal, enums, Log, ModContent, ScenarioMeta, Safety).
  - Interactive fiche runs (`testing/fiches/`): 9 scenarios covered; The Basics **PASSED**, SiFa **PASSED**, PZB **FAILED (retest)**, Free Driving IN PROGRESS, the rest READY.
- **Known residuals (outside migration scope)**: single image-fallback warning (no `screenshot.png` for the `Signal-Tutorial` and `German-Safety-Tutorials` worlds), 4 orphan `.import` sidecars (missing source file: `LibreTrainSimBanner.png`, `LibreTrainSimLogo.png`, `Resources/Sounds/AccelerationTransition.wav`, `Resources/Textures/wood floor 2.png`), `SiFa`/`map_center_player` binding conflict on Space.
- **Git hygiene**: `src/.godot/` and `*.uid` ignored; only `.opencode/` and `src/reports/` remain untracked (generated locally, kept out of the repository on purpose).

### Launching (Nix)

The Nix Godot binary cannot see the system GPU drivers (non-NixOS); Mesa must be provided from the Nix store. The fork ships a reproducible flake (`flake.nix` + `flake.lock`) pinning the validated toolchain (Godot 4.7.2 + Mesa 26.3.2):

```bash
# Preferred: pinned flake (same runtime for every contributor)
./testing/run_game.sh                       # windowed Vulkan launch (menu)
./testing/run_game.sh res://Worlds/Signal-Tutorial/Signal-Tutorial.tscn
```

`testing/run_game.sh` resolves Mesa with a cascade: **flake** (`nix build .#mesa`) → **channel** (`nix build nixpkgs#mesa`) → **known store path** (offline, 26.3.2). Other helper scripts (`run_tests.sh`, `run_probe*.sh`) use `nix shell nixpkgs#godot_4` directly.

Manual equivalent:

```bash
cd src && nix shell nixpkgs#godot_4 nixpkgs#mesa nixpkgs#vulkan-loader -c bash -c '
  MESA=$(nix build nixpkgs#mesa --no-link --print-out-paths 2>/dev/null)
  VK_ICD_FILENAMES=$MESA/share/vulkan/icd.d/intel_icd.x86_64.json \
  LD_LIBRARY_PATH=$MESA/lib \
  godot --path .'
```

First import: `nix shell nixpkgs#godot_4 -c godot --headless --path src --import`.
