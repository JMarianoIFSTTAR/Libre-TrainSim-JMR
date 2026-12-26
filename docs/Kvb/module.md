# KVB — autonomous module (standalone GDScript)

> **Status:** implemented, headless-tested — as a **standalone module**, by
> design independent from the game code. This is *not* the in-game integration
> described in [`README.md`](README.md) (perspective): it is a deterministic,
> RefCounted transposition of the KVB spec, exercised only by headless tests
> and probes.

## Scope

The module transposes [`spec-kvb.md`](spec-kvb.md) (71 PROPOSED requirements)
into pure GDScript classes that can be run headless in a **vanilla Godot 4.7**
project:

* **No interaction with the game code** — no `Player`, `Rail`, `SafetySystem`,
  `Math`, `Root`, no scenes, no autoloads, no `project.godot` changes.
* **RefCounted classes only**, prefixed `Kvb*` to avoid clashing with game
  types (`Signal`, `SignalType`, `Rail`, `Log`, `SafetySystem`…).
* **Didactic model:** the parabola principle is public, SNCF curve
  coefficients / telegram bit formats are not → transparently simplified,
  configurable parameters (GEN-004).

Requirement ⇄ file ⇄ test mapping: [`traceability.md`](traceability.md).

## Files

| File | Class | Role |
|------|-------|------|
| `src/Kvb/kvb_types.gd` | `KvbTypes` | Enums, `Telegram`, `TrainData`, `SignalData`, `BaliseData`, `PointOfInfo`, `KvbEvent`; didactic constants (`OPEN_SIGNAL_LIMIT_KMH`) |
| `src/Kvb/kvb_curves.gd` | `KvbCurves` | Alert/control parabolas, remaining-distance, unit conversions (SUP-002/003/004/005) |
| `src/Kvb/kvb_trackside.gd` | `KvbTrackside` | Signals, points of information (2..5 balises), telegram delivery, PROX registration (ARC/SOL) |
| `src/Kvb/kvb_onboard.gd` | `KvbOnboard` | Antenna, data panel, odometry, slide detection, fixed-step computer (ARC/BRD) |
| `src/Kvb/kvb_supervision.gd` | `KvbSupervision` | The three controls, substitution 30/10, PROX arming, re-arm (SUP/DGR/HMI-005) |
| `src/Kvb/kvb_visualizer.gd` | `KvbVisualizer` | Visu mini (`---`, `00`/`000`, `b`, `p`), warning lamps (HMI) |
| `src/Kvb/kvb_twin.gd` | `KvbTwin` | Shared clock, deterministic stepping, timestamped event log, counters, headless run helper (SIM) |

Tests (gdUnit4, pure — no scene tree): `src/tests/test_kvb_curves.gd`,
`src/tests/test_kvb_trackside.gd`, `src/tests/test_kvb_supervision.gd`,
`src/tests/test_kvb_twin.gd` — **37 cases**.

Probe (end-to-end, KVB-REQ-SIM-008): `testing/probes/kvb_sim_probe.gd` +
`testing/run_probe_kvb_sim.sh`.

## Build & run (headless)

Godot 4.7 is used through Nix (`nix shell nixpkgs#godot_4`), matching the
`testing/` runners.

```bash
# 1. Regenerate the class cache AFTER adding/changing a `class_name` script.
#    Mandatory in headless mode: without it Godot fails with
#    "Identifier KvbCurves not declared" when the tests reference the class.
godot --headless --path src --import

# 2. Full test suite (game baseline + KVB), log in testing/results/tests.log
./testing/run_tests.sh            # expects 114/114, exit 0

# 3. End-to-end probe (closed-stop-signal scenario), log in
#    testing/results/probe_kvb_sim.log
./testing/run_probe_kvb_sim.sh    # expects PROBE OK, exit 0
```

> **CI note:** run the `--import` step once after any `class_name` addition or
> removal (or after cloning), *before* `run_tests.sh`. gdUnit4 runs from the
> project root `src/`; the module adds no scene or autoload, so the import
> step only updates `.godot/global_script_class_cache.cfg`.

## How the twin works (SIM-001..010)

* `KvbTwin` owns one `KvbTrackside`, one or several `KvbOnboard` units, a
  **shared clock** (`time_s`, `fixed_step_s`, `time_scale`) and the event log.
* `step(speeds)` moves every unit, detects balise crossings, feeds the
  supervision, records events; `evaluate_supervision()` runs the three
  controls and updates the counters.
* Determinism: `set_seed()`; identical scenario + seed → identical event log
  (no hidden randomness in the nominal path).
* Events (`KvbEvent`) are **timestamped** and carry the responsible entity;
  discrete detections (`EXEC_STOP`…) are logged **once, on the transition
  into the condition**; counters count **interventions** on their rising edge.

## Didactic caveats (kept explicit)

See also *Deviations and limitations* in [`traceability.md`](traceability.md):

* Curve coefficients, telegram formats and re-arming procedures are **not
  public** → configurable/documented; the parabola principle is kept.
* Substitution 30/10 (35/40 / 12.5/15) and +5/+10 km/h thresholds and the
  200 m gliding boundary are the public values (CGPC / Godard) and are used
  as documented constants.
* The counters expose the **structure** of the CGPC reference figures
  (interventions, overspeed, closed-signal violations, % justified); a
  calibration campaign against the exact numbers is future work (VAL-003).

## Related

* Spec: [`spec-kvb.md`](spec-kvb.md) · mapping: [`traceability.md`](traceability.md)
* In-game integration perspective: [`README.md`](README.md) (this module is
  the standalone transposition; wiring it into `SafetySystem` is out of scope
  here — SIM-010).
