# Libre-TrainSim-JMR — User Guide

> How to install, launch, drive and complete every scenario shipped in this
> fork. This manual consolidates the interactive test sheets in
> [`testing/fiches/`](testing/fiches/README.md) into a single usage document.
>
> Fork note: this is an AI-assisted fork migrating the game from Godot 3.6 to
> Godot 4.7.2 — see the [README disclaimer](README.md). Compared to the
> original, some bugs are certainly still present.

## Table of contents

1. [Quick start](#1-quick-start)
2. [Menus and launching a scenario](#2-menus-and-launching-a-scenario)
3. [Controls](#3-controls)
4. [Driving modes: COMBINED vs SEPARATE](#4-driving-modes-combined-vs-separate)
5. [Scenarios](#5-scenarios)
6. [Safety systems reference](#6-safety-systems-reference)
7. [Troubleshooting and known issues](#7-troubleshooting-and-known-issues)
8. [Further reading](#8-further-reading)

---

## 1. Quick start

Prerequisites:

- [Nix](https://nixos.org/) with access to `nixpkgs` (the launch scripts use
  `nix shell nixpkgs#godot_4`). A pinned, reproducible Godot 4.7.2 + Mesa
  26.3.2 runtime is provided by the flake (`flake.nix`).
- The game window needs a real display (Vulkan / Mesa ANV).

First run — Godot import pass (required once per clean checkout):

```bash
nix shell nixpkgs#godot_4 -c godot --headless --path src --import
```

Then launch the game:

```bash
./testing/run_game.sh                       # windowed launch, main menu
./testing/run_game.sh res://Worlds/Signal-Tutorial/Signal-Tutorial.tscn   # open a world directly
```

The fork ships the JFR1 train family (Red and Grey variants) and four worlds:

| World | Scenarios |
|-------|-----------|
| `Tutorials` | Free Driving, The Basics, Advanced Train Driving |
| `Signal-Tutorial` | HL-Signals, HV-Form-Signals, HV-Light-Signals, KS-Signals |
| `German-Safety-Tutorials` | PZB, SiFa |

---

## 2. Menus and launching a scenario

All scenarios follow the same menu path:

1. **Play** (main menu)
2. Choose the **world** (Tutorials / Signal-Tutorial / German-Safety-Tutorials)
3. Choose the **scenario**
4. Route: **Player Route** (Tutorials) or **Player** (Signal-Tutorial and
   German-Safety-Tutorials)
5. Time: **12:00** (every shipped scenario has `interval_start = 43200`)
6. Train: **JFR1_Red** (the scenarios hard-code this variant; the fork tracks the whole JFR1 family, Red and Grey)
7. **Easy Mode**: see below — the tutorials force it in some cases

The menu checkbox matters:

- **Easy Mode ON** → the two safety systems (PZB and SiFa) are disabled, and
  control is *COMBINED* (see [§4](#4-driving-modes-combined-vs-separate)).
- **Easy Mode OFF** → PZB / SiFa are live; control defaults to the train's
  setting (SEPARATE for JFR1_Red unless the scenario script forces otherwise).
- The tutorials usually override it: *The Basics* forces Easy Mode **ON**,
  *Advanced Train Driving* forces it **OFF**, the Signal-Tutorials run best
  with it **ON**, and the Safety tutorials must have it **OFF**.

The checkbox defaults to **ON** since the 2026-12-24 fix (the Godot 3 `pressed`
property was silently ignored by Godot 4, leaving the box unticked). Still
double-check it before pressing Start.

---

## 3. Controls

Keyboard layout shipped with the game (`layout_lts.tres` — works out of the
box; no Settings → Controls workaround needed):

| Action | Key | Behavior |
|--------|-----|----------|
| acc+ | ↑ | Combined: increase command toward full power · Separate: power lever up |
| acc- | ↓ | Combined: command toward full brake · Separate: power lever down |
| brake+ | → | Combined: command = full power · Separate: apply brake |
| brake- | ← | Combined: command = 0 · Separate: release brake |
| autopilot | Ctrl+A | Toggle autopilot (see `Player.gd` `toggle_automatic_driving`) |
| engine | E | Start / stop engine |
| pantograph | B | Raise / lower pantograph |
| doorClose / doorLeft / doorRight | O / I / P | Close all / open left / open right |
| SiFa | Space | Acknowledge the SiFa alarm |
| pzb_ack / pzb_free / pzb_command | PgDn / End / Suppr | PZB acknowledge / release / command |
| reverser+ / reverser- | F / R | Cycle reverser (neutral ↔ forward ↔ backward) |
| Horn / FrontLight / InsideLight | H / L / Ctrl+L | Horn / headlight / interior light |
| Cabin View / Outer View / FreeCamera | 1 / 2 / 0 | Camera modes |
| player_camera_3 … 8 | 3 … 8 | Additional camera presets |
| trainInfo / trainInfoAbove | F1 / F2 | Train info overlays |
| map_open / map_center_player | M / Space | Map open / centre map on player |
| ingame_pause / pause | Pause / Esc | Pause |
| open_debug_ui | F12 | Debug UI |

Gamepad note (The Basics tutorial): `pantograph` is bound to joy **8** (Left
Stick) and `engine` to joy **9** (Right Stick); doors are on the D-pad.

Driving semantics live in `Player.gd` → `getCommand()` (COMBINED vs SEPARATE).

---

## 4. Driving modes: COMBINED vs SEPARATE

Same keys, different meaning, depending on the mode:

| Input | COMBINED (Easy Mode) | SEPARATE (no Easy Mode) |
|-------|----------------------|-------------------------|
| **↑** | command toward full power | power lever up |
| **↓** | command toward full brake | power lever down |
| **→** | command jumps to **full power** | apply brake |
| **←** | command returns to **0** (coast) | release brake |

Practical workflow (COMBINED): hold **↑** to accelerate, **→** for full power,
**←** to cut the command to zero and coast, **↓** to brake. **Ctrl+A** engages
the autopilot, which regulates speed and stops smoothly at signals and
stations; press **Ctrl+A** again to take manual control back.

SEPARATE mode (Advanced Train Driving tutorial) gives a separate power lever
(**↑**/**↓**) and brake controls (**←** release / **→** apply) — closer to a
real power controller.

---

## 5. Scenarios

Each entry lists the launch path, the key sequence, and what to expect. All
in-game tutorial messages are in French; if a raw key such as `TUTORIAL_0_0`
appears in a message box, that is a translation bug.

### 5.1 Tutorials

#### Free Driving — F-TUT-01 (baseline scenario)

Launch: Play → **Tutorials** → **Free Driving** → Player Route → 12:00 →
JFR1_Red → Easy Mode **ON**.

1. The train spawns at the platform of **Tutorialhausen** (City1).
2. Press **F** until the reverser shows forward, then hold **↑**.
3. Practice the COMBINED commands (**→** full power, **←** coast, **↓** brake).
4. Press **Ctrl+A** — autopilot drives and stops smoothly at the next station,
   **Tutorialbach** (City2).
5. Open/close doors with **I** / **P** / **O**.
6. **Ctrl+A** again to resume manual driving, or **Esc** → quit to menu.

#### The Basics — F-TUT-02 (guided tutorial, COMBINED forced)

Launch: Play → **Tutorials** → **The Basics** → Player Route → 12:00 →
JFR1_Red → Easy Mode **ON** (forced).

Follow the message box; the tutorial only advances when the expected state is
reached:

| # | Action | Expected |
|---|--------|----------|
| 1 | **B** (pantograph) | message advances |
| 2 | **E** (engine) | engine starts |
| 3 | **O** (close doors) | departure message |
| 4 | wait for departure, hold **↑** | speed > 20 km/h |
| 5 | brake (**↓**), stop **before the red signal**, **←** to cut command | signal turns green |
| 6 | **→** full power, drive ≥ 700 m | message advances |
| 7 | brake for the station (announced ~1000 m ahead) | message advances |
| 8 | stop fully at the **Tutorialbach** platform | arrival message |
| 9 | **I** (open left door) | final message |

#### Advanced Train Driving — F-TUT-03 (SEPARATE + SiFa)

Launch: Play → **Tutorials** → **Advanced Train Driving** → Player Route →
12:00 → JFR1_Red → Easy Mode **OFF** (forced by script).

1. **E** (engine), **O** (close doors), depart with **↑** (power lever up).
2. When the SiFa alarm starts, acknowledge with **Space** (watch the cab hint).
3. Drive ≥ 800 m (watch the 85/70 km/h signs), then down to the station.
4. Brake softly (**←** release / **→** apply — SEPARATE mode), stop at the
   **Tutorialbach** platform.

### 5.2 Signal-Tutorial (HL / HV-Form / HV-Light / KS)

Common behaviour: the player spawns ready to drive (doors closed, pantograph
up, engine running) — no B/E/O needed. **The reverser spawns in neutral: press
F before driving.** Messages are triggered by distance milestones
(`distance_on_route`); brake to a full stop to trigger the final message, wait
~3 s, and the game returns to the main menu automatically.

Launch: Play → **Signal-Tutorial** → scenario → Player → 12:00 → JFR1_Red →
Easy Mode **ON**.

| Scenario | Drive | Message milestones (metres) |
|----------|-------|-----------------------------|
| **HL-Signals** | hold ~40–80 km/h | `TUTORIAL_HL_0..7` at 120 / 320 / 620 / 910 / 1120 / 1320 / 1620 / 1910, `TUTORIAL_HL_8` at stop |
| **HV-Form-Signals** | same | `TUTORIAL_HV_FORM_0..7` at 120 / 380 / 620 / 920 / 1220 / 1420 / 1620 / 1910, `…_8` at stop |
| **HV-Light-Signals** | same | `TUTORIAL_HV_LIGHT_0..4` + two shared `TUTORIAL_HV_FORM_5/6` keys + `TUTORIAL_HV_LIGHT_7/8` |
| **KS-Signals** | same | `TUTORIAL_KS_0..5` at 120 / 420 / 820 / 1080 / 1420 / 1910, `TUTORIAL_KS_6` at stop |

Each ends with `TUTORIAL_SIGNAL_BYE` then an automatic return to the main menu.

### 5.3 German-Safety-Tutorials

> The safety tutorials must run with **Easy Mode OFF** — otherwise PZB/SiFa
> stay disabled and the scenario cannot progress.

#### PZB — F-GST-01 (intermittent train protection)

Launch: Play → **German-Safety-Tutorials** → **PZB** → Player → 12:00 →
JFR1_Red → Easy Mode **OFF**. The train starts already rolling at **120 km/h**.

1. Approach the first signal (< 100 m).
2. At the **1000 Hz magnet**: **press and hold PgDn** (`pzb_ack`), release
   after the magnet → PZB enters *monitoring* (85 km/h limit).
3. Drive the restrictive section (do not exceed 85 km/h) to **PZBMagnet2**
   (Signal2 turns green), then press **End** (`pzb_free`) → PZB back to idle.
4. At the **500 Hz magnet**: obey the lowered limit (`_500Hz` active).
5. Brake and stop completely; wait ~15 s then ~20 s (Signal4 turns green).
6. Press **End** (`pzb_free`) to leave the restrictive state; wait ~3 s →
   automatic return to main menu.

Failure paths: missing the 1000 Hz acknowledgement or overspeeding triggers an
**emergency brake** (messages `PZB_TUTORIAL_100` / `PZB_TUTORIAL_200`; the
log shows a reason such as `ack timeout` or `500Hz without prior monitoring`).

> Fiche status: **FAILED (retest)** — the tutorial flow was partly validated
> (steps 0→7 on 2026-12-24) but the full sequence is still to be re-run. Treat
> it as a work in progress.

#### SiFa — F-GST-02 (dead-man vigilance)

Launch: Play → **German-Safety-Tutorials** → **SiFa** → Player → 12:00 →
JFR1_Red → Easy Mode **OFF**.

1. Depart (↑↑); the SiFa timer starts once speed > 3 km/h.
2. Do **not** press Space: the alarm escalates *stage 1* (visual hint in the
   cab) → *stage 2* (warning sound) → *stage 3* (**emergency brake**).
3. After the emergency brake, **press-and-hold Space** until the stage resets
   to 0 and the brake is released, then release Space.
4. Wait ~3 s → automatic return to main menu.

> During steps 1–3, SiFa key input is disabled by the script by design —
> pressing Space has no effect until step 4.

---

## 6. Safety systems reference

### SiFa (Zeit-Zeit-Sifa, German dead-man vigilance)

Implemented per the German *Zeit-Zeit-Sifa*: **30 s** → optical hint, **+2.5 s**
→ warning sound, **+2.5 s** → emergency brake (held until re-armed); active
above **3 km/h**. Specification and full spec↔code traceability:
[`Documentation/Sifa/`](Documentation/Sifa/README.md).

Two documented, permissive deviations (E1: the brake is freed on the SiFa
button press alone, without the traction-controller-to-zero dance; E2:
activation threshold is 3 km/h rather than the EBO § 28(1) 20 km/h legal
minimum).

### PZB (Punktförmige Zugbeeinflussung)

Intermittent train protection: balises/magnets in the track drive a cab
indicator and speed restrictions.

| Event | Key | Effect |
|-------|-----|--------|
| 1000 Hz magnet | hold **PgDn** | enter *monitoring*, speed limit 85 km/h |
| 500 Hz magnet | — | restrictive mode, lower limit |
| green signal past | **End** | back to idle (`pzb_free`) |
| overspeed / missed ack | — | **emergency brake** (reason logged) |

---

## 7. Troubleshooting and known issues

- **PZB boot error spam (≈600 "SCRIPT ERROR")** when launching
  `German-Safety-Tutorials.tscn` *directly* as main scene
  (`SafetyTutorialScript.gd` calls `find_child()` on a null player). Always
  start from the **Play menu**.
- **"0 SCRIPT ERROR" criterion**: a run only passes clean if the terminal
  shows no `SCRIPT ERROR` lines. Some headless-only noise is expected and can
  be ignored (it does not count):
  - `ERROR: Not supported by this display server.` (≈40×) — the dummy display
    server does not implement `keyboard_get_keycode_from_physical()`.
  - `ERROR: Parameter "material" is null.` (4×) — Godot engine bug
    [godotengine/godot#124183](https://github.com/godotengine/godot/issues/124183),
    headless renderer only; Vulkan/OpenGL unaffected.
- **Known residuals** (from the README): one image-fallback warning (no
  `screenshot.png` for Signal-Tutorial and German-Safety-Tutorials), 4 orphan
  `.import` sidecars, and a **SiFa / map_center_player binding conflict on
  Space**.
- Keyboard bindings are shipped by default (`layout_lts.tres`); they were
  broken by the Godot 3→4 import and are fixed.
- Compared to the original Libre Train Sim, **some bugs are certainly still
  present** — bug reports are welcome on the GitHub issue tracker
  (`OC`-labelled when filed via the opencode agent).

---

## 8. Further reading

- [`testing/fiches/README.md`](testing/fiches/README.md) — fiche inventory,
  shared prerequisites, key reference, and how results are recorded.
- [`testing/README.md`](testing/README.md) — test suite and probe scripts.
- [`Documentation/`](Documentation/) — technical / modding documentation
  (trains, animation system, SiFa specification and sources).
- [Libre Train Sim wiki](https://github.com/Libre-TrainSim/Libre-TrainSim/wiki)
  — official documentation (modding-oriented).
- [libretrainsim.de](https://www.libretrainsim.de/) — official website,
  downloads and links.
