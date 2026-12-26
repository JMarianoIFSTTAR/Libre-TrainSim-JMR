# KVB — perspective: a French KVB-controlled line

> **Status:** perspective / design sketch — nothing implemented.
> This document imagines what it would take to build a railway line operated
> under the French **KVB** system in the JMR fork of Libre Train Sim, reusing
> the patterns already proven by the PZB and SiFa implementations. No code was
> modified to produce this document.

## 1. What KVB is (sourced)

**KVB** (*Contrôle de Vitesse par Balises* — the initial « K » is used instead
of « C » to avoid confusing *contrôle* with *commande*) is the SNCF train
protection system that supervises and enforces train speed in real time. It has
an **on-board installation** and a **trackside installation**:

* **On board (« bord »):**
  * an on-board computer (the *UEVAL* drawer: processing unit, recording unit,
    communication unit — historical hardware: Intel 8085, then Motorola 68020,
    control program written in the formal language **B**);
  * a **driver's visualizer** used for the **initial train parametrisation**
    (maximal speed, train length, braking power, train category) and for
    displaying a limited set of KVB indications — **stop** indications and
    **LTV** (temporary speed restrictions). Lateral signalling is *not*
    retransmitted: KVB is a catch-up loop, not a full cab-signalling system;
  * an **antenna** under the traction unit that interrogates the trackside
    balises (near-field coupling, similar to NFC; a "mirror" system that needs
    no dedicated ground power source, unlike the *crocodile*).
* **Trackside (« sol »):**
  * **balises** placed between the two rails — either **fixed balises** (for
    fixed indications, e.g. a speed-rate transition point) or **switchable
    balises** (for variable indications, e.g. a signal that can display several
    aspects);
  * a **coding cabinet** interfacing the existing signalling with the
    switchable balises.

**Supervision law:** the on-board computer computes **two speed curves** from
the balise data. Crossing the **first curve** triggers an **audible alarm** on
the visualizer urging the driver to slow down as early as possible; crossing
the **second curve** triggers **emergency braking**.

**Deployment & scope:** decided after the Argenton-sur-Creuse accident (1985)
and accelerated after the accidents of 1986/1987 and Melun (1991), deployed
from the early 1990s. Since the 2010s all traction units operating on the
national network (except shunting vehicles) must be equipped: **more than
5 000 units**. KVB can be installed punctually (sharp curves, temporary speed
restrictions) or generalized (converging zones, electrified dead-end tracks) —
unlike ETCS which needs about 100 km minimum to be worth it. The mobile unit
sends **nothing back to the ground**; train location is tracked by separate
systems (SNST, SAATC, SAATP…).

**Overlay features (out of driving scope):** digital balises can inject
BWC/LWC messages (toilet block/release at tunnel entrances), some trains read
platform height and service side (EAS single-agent operation). KVB also replaced
the early pre-announcement balises on 160–220 km/h sections.

> Sources: French Wikipedia, *Contrôle de vitesse par balises* — fetched
> 2026-12-26 via the REST summary API and the `explaintext` extracts API.
> Detailed curve shapes and exact balise message formats are **not public** and
> are **not** reported here; the game would implement a simplified, didactic
> model (same spirit as the existing PZB, which states
> *"This is a simplified version of PZB"* — `src/Data/Scripts/PZBModule.gd:1-5`).

## 2. Why it maps well onto the fork

The fork already implements two intermittent train-protection patterns that are
the natural templates for KVB:

| Pattern | Existing (PZB / SiFa) | KVB equivalent needed |
|---------|------------------------|----------------------|
| Trackside device placed on a rail | `PZBMagnet.gd` (extends `RailLogic`), scene `src/Data/Modules/PZBMagnet.tscn`, attached via `attached_rail` + `on_rail_position`, registered with the rail by `set_to_rail()` | A `KvBBalise` raillogic (fixed and switchable variants) |
| On-board safety logic | `PZBModule.gd` / `SifaModule.gd` (both extend `SafetySystem`), instantiated under the player's `SafetySystems` node | A `KVBModule` extending `SafetySystem` |
| Emergency brake channel | `SafetySystem.requires_emergency_braking`, aggregated per frame by `Player.check_security()` | Reuse **as is** — no `Player.gd` change needed for the brake channel |
| Signalling/balise interplay | `PZBMagnet.update_active` listens to the attached signal's `signal_changed`; combined magnets switch Hz with the signal aspect | Switchable balises listen to `signal_changed` and encode the announced state |
| Speed supervision | `PZBModule._calc_pzb_speed_limit()` produces a limit; `_process` compares `player.speed` and triggers `emergency_brake("overspeed")` | KVB computes **two curves** from the last balise telegram; alarm on curve 1, emergency brake on curve 2 |
| Driver visual feedback | `src/Data/Screens/ScreenSpeedometer/screen_pzb.gd` (pzb_type, 500/1000 Hz lamps) and `screen_speedometer.gd` (SiFa lamp) | A `screen_kvb.gd` visualizer: parametrisation echo, stop / LTV indication, alarm lamp |
| Settings | `game/gameplay/sifa_enabled` / `pzb_enabled` in `JSettings.gd`, toggles in the settings UI, disabled under `Root.EasyMode` and for AI trains | `game/gameplay/kvb_enabled` following the same convention |
| Input actions | `pzb_ack`, `pzb_free`, `pzb_command`, `SiFa` in `src/project.godot` | `kvb_ack` (acknowledge/alarm), optionally a KVB "veille/effacement" action |

## 3. Modifications needed (by layer)

### 3.1 Trackside — balises and world content

1. **New raillogic type.** Add `KVB_BALISE := "KvBBalise"` to
   `src/Data/Scripts/Enums/rail_logic_types.gd` (next to `PZB_MAGNET`).
2. **New balise node.** `src/Data/Scripts/KvBBalise.gd` extends `RailLogic`
   (model: `PZBMagnet.gd`). Exports:
   * `is_switchable: bool` — fixed vs switchable balise;
   * `telegram: Dictionary` — the data delivered to the train (target speed,
     limit-change marker, distance-to-target, board identity);
   * `attached_signal: NodePath` (switchable only) — resolved in `_ready()`
     like `PZBMagnet`. `update_active()` recomputes the telegram from the
     signal aspect (`signal_changed`), e.g. a restrictive aspect encodes a
     stop or reduced-speed telegram.
3. **New scene.** `src/Data/Modules/KvBBalise.tscn` (visual: low rectangular
   transponder between the rails — new `.obj`/material) plus a switchable
   variant and a coding-cabinet visual next to the signal.
4. **A French-signalling world.** A new world (e.g. under `src/Worlds/`,
   following the tutorial-world layout) with a short double-track line,
   block signals, speed boards and balises placed with
   `attached_rail` / `on_rail_position`. French-style signal visual instances
   (new `Resources/SignalTypes/` subfolder) — a content task independent of
   the safety logic.
5. **Speed restriction boards.** Reuse `SpeedLimitSignal.gd` /
   `SpeedLimitWarnSignal.gd` or add French LTV-style visuals for the
   parametrised temporary restrictions announced by the balises.

### 3.2 On board — the KVB module

6. **`src/Data/Scripts/KVBModule.gd`** extends `SafetySystem`
   (model: `PZBModule.gd`):
   * a mode bitfield (e.g. `IDLE / MONITORING / ALARM / EMERGENCY` +
     `_TELEGRAM_RECEIVED`) mirroring the existing `PZBMode` bitmask pattern so
     a future `KVB_Debug_Monitor.gd` can render it;
   * **train parametrisation** on `_ready()` from the player (category, braking
     power via a chosen `kvb_train_type`, train length) — the in-game analog of
     the driver's initial parametrisation;
   * **two-curve supervision**: on balise crossing (`RailLogic` signal,
     connected in the same style as `_on_passed_signal` in `PZBModule.gd:259`)
     store the telegram, then per frame extrapolate the target point and
     compute the **control curve** and the **braking curve** (didactic linear
     curves over distance/energy; exact SNCF curves are not public). Crossing
     curve 1 → `send_message` + audible alarm + visualizer lamp; crossing
     curve 2 → `emergency_brake("overspeed")` through the shared
     `SafetySystem` channel;
   * release/acknowledgement path (`kvb_ack`): like `pzb_free`, clears the
     alarm once the speed is compliant or the driver confirms the restriction;
   * enablement rule identical to PZB/SiFa:
     `(not Root.EasyMode) and jSettings.get_kvb() and player != null`, with
     `_force_enabled()` for the tutorial script.
7. **Module scene** `src/Data/Modules/KVBModule.tscn` with the timers/sounds
   (alarm) and a debug overlay (`KVB_Debug_Monitor.gd` following
   `PZB_Debug_Monitor.gd`).
8. **Train integration.** Instance `KVBModule.tscn` under the player's
   `SafetySystems` node in the train scenes (e.g. `JFR1_Red.tscn:732`). The
   emergency-brake aggregation in `Player.check_security()` needs **no change**.
9. **Cabin visualizer.** `src/Data/Screens/ScreenSpeedometer/screen_kvb.gd`
   (model: `screen_pzb.gd`): shows parametrisation category, target/last
   telegram, **stop** and **LTV** indications, alarm lamp; tied to a
   `kvb_changed` signal emitted by the module.

### 3.3 Configuration and input

10. **Project settings** `src/project.godot`: `game/gameplay/kvb_enabled`
    (default on) and new input actions `kvb_ack` (and optionally
    `kvb_effacement`) — **watch out for the existing Space binding conflict**
    flagged for SiFa (T24); pick unbound keys.
11. **Settings UI** `src/addons/jean28518.jTools/jSettings/JSettings.gd`:
    add `get_kvb()/set_kvb()` and a `%KVB` checkbox next to `%SIFA`/`%PZB`
    (lines ~119-120, ~215-229).

### 3.4 Scenarios, tutorial and validation

12. **Scenario** for the new world (`*.tres`, following `scenarios/PZB.tres`):
    train spawn, route, `rail_logic_settings` for the signals, with a tutorial
    script (model: `src/Worlds/German-Safety-Tutorials/SafetyTutorialScript.gd`)
    driving a step sequence with `KVB_TUTORIAL_*` messages and failure paths
    (missed acknowledge, overspeed on curve 1/2).
13. **Fiche** `testing/fiches/kvb.md` (model: `testing/fiches/pzb.md`,
    F-GST style; e.g. F-KVB-01), table-driven: acknowledge, observe the LTV
    limit, let the alarm ring, overrun → emergency brake, release sequence.
14. **Headless probe** `testing/probes/kvb_drive_probe.gd` + runner
    (model: `sifa_drive_probe.gd` / `run_probe_sifa_drive.sh`) feeding the CI
    gdUnit4 suite.
15. **Traceability** `docs/Kvb/traceability.md` (model:
    `docs/Sifa/traceability.md`): requirement ↔ `fichier:ligne`, conformance
    status, deviations (the two-curve model is necessarily simplified).

## 4. What is explicitly out of scope (didactic simulator)

* Exact SNCF curve shapes, balise telegram formats and coding cabinet
  protocols — **not public**; a transparently simplified model is used instead.
* Mobile-to-ground transmission (KVB emits nothing; nor would the game).
* Overlay features: BWC/LWC toilet messages, platform-height reading, EAS
  service-side, SAATC/SAATP tracking.
* ETCS replacement — out of reach for a hobby simulator (mentioned for context).

## 5. Suggested order of work

1. Balise node + scene + raillogic type (3.1.1–3.1.3) with a probe.
2. `KVBModule` with the two-curve logic and `kvb_ack` (3.2.6–3.2.7).
3. Settings + input + cabin visualizer (3.3, 3.2.9).
4. French world + scenario + tutorial script (3.1.4–3.1.5, 3.4.12).
5. Fiche + headless probe + traceability (3.4.13–3.4.15).

## Related

* Existing templates: `docs/Sifa/` (spec + traceability structure),
  `testing/fiches/pzb.md` and `testing/fiches/sifa.md`.
* Roadmap: fits R8 (demonstration content) and R3 (traceability of safety
  modules).
