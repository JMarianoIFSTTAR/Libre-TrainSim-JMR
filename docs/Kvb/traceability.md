# KVB — traceability: specification ↔ autonomous Godot module

Maps every requirement of [`spec-kvb.md`](spec-kvb.md) (71 requirements, all
PROPOSED) to the **standalone module** `src/Kvb/` and its headless tests.
The module is deliberately independent from the game code: RefCounted classes,
`Kvb*` prefix, no `Player`/`Rail`/`SafetySystem`/`Math`/`Root`, exercised only
by gdUnit4 suites and headless probes (VAL-002, following the
`docs/Sifa/traceability.md` pattern).

Line numbers verified on the working tree, 2026-12-26 (module + tests +
probe). Test names refer to the `func test_*` in the given file.

**Status legend:** ✅ Implemented (module) · ⚠️ Partial / didactic
simplification (documented) · ⛔ Documented only (out of the module scope /
optional, kept for the future in-game integration)

## GEN — general system properties

| Req | Specification | Implementation (`src/Kvb/…:lines`) | Tests | Status | Notes |
|-----|---------------|------------------------------------|-------|--------|-------|
| GEN-001 | Fall-back loop: transparent while compliant, acts automatically only on error | `kvb_supervision.gd:195-256` (`evaluate()` returns `NONE` when compliant, `EXEC_ALARM`/`EXEC_STOP` only on exceedance); `kvb_twin.gd:164-181` (counters only on the rising edge of an intervention) | `test_kvb_supervision.gd` `test_execution_speed_compliant_no_alarm` | ✅ | idem |
| GEN-002 | Parallel supervision, not safety-critical in series | whole module design: the supervision consumes state and returns control kinds; it never commands traction (no primary loop) | `test_execution_speed_compliant_no_alarm` | ✅ (by construction) | documented in `module.md` |
| GEN-003 | Link read-only from the mobile: nothing sent back to the ground | no API on `KvbOnboard`/`KvbSupervision` mutates `KvbTrackside` (only the *twin*'s scenario fault `remove_poi` alters the ground) | — (by construction) | ✅ (by construction) | `kvb_trackside.gd:149-161` |
| GEN-004 | Didactic model: no invented SNCF coefficients; transparent simplified model documented | `kvb_curves.gd:9` (configurable parabola), `kvb_types.gd:20` (transparent defaults), `kvb_curves.gd:43,50` (alert/control curves) | `test_kvb_curves.gd` (parabola suite) | ✅ | parabola *principle* public (GD §3.1.4) |
| GEN-005 | KVBP (continuous) documented option, not nominal | — | — | ⛔ | named in spec; module models punctual KVB only |

## ARC — architecture and data interfaces

| Req | Specification | Implementation | Tests | Status | Notes |
|-----|---------------|----------------|-------|--------|-------|
| ARC-001 | Two subsystems (sol/bord), unidirectional, discrete points | `kvb_trackside.gd` / `kvb_onboard.gd` split; telegram delivery at discrete crossings in `kvb_twin.gd:84-119` | `test_kvb_trackside.gd` suite | ✅ | |
| ARC-002 | Point of information = 2..5 balises (≥ 2 → reading direction) | `kvb_trackside.gd:35-57` (`add_point_of_info`), `kvb_types.gd:112` | `test_kvb_trackside.gd` `test_point_of_info_uses_two_balises`, `test_up_to_five_balises_delivered` | ✅ | |
| ARC-003 | Fixed vs switchable balise, coder acquires signal lamp state | `kvb_types.gd:103` (BaliseData, switchable); telegram reflects the *current* aspect at delivery (`kvb_trackside.gd:68-118`) | `test_kvb_trackside.gd` `test_open_signal_delivers_no_constraint` | ✅ | |
| ARC-004 | No ground power: balise energised by the passing antenna | deliveries only happen while the antenna crosses the balise (antenna: `kvb_onboard.gd:18-21`; crossing: `kvb_twin.gd:104`) | — (by construction) | ✅ (by construction) | |
| ARC-005 | On board: antenna, computer, data panel, visualisation panel | `kvb_onboard.gd:1-21` + `kvb_visualizer.gd` | — (architecture) | ✅ | |
| ARC-006 | Data panel: class, max speed, length, deceleration coefficient, EP brake (EMUs: known) | `kvb_types.gd:77` (TrainData), `kvb_onboard.gd:14-16` | consumed by the supervision tests | ✅ | |
| ARC-007 | Computer = deterministic periodic task, configurable step | `kvb_onboard.gd:10-11,56-68` (`step_s`), twin fixed step `kvb_twin.gd:66-79` | `test_kvb_twin.gd` `test_twin_share_clock_and_fixed_step` | ✅ | |
| ARC-008 | Auxiliary automation messages out of scope; interface allows presence in events | `kvb_onboard.gd:44-47` (`auxiliary_messages`) | — | ✅ (interface only) | no effect modelled |

## SOL — trackside model

| Req | Specification | Implementation | Tests | Status | Notes |
|-----|---------------|----------------|-------|--------|-------|
| SOL-001 | POI at the foot of every equipped signal / regulatory point | data model `add_signal`/`add_point_of_info` (`kvb_trackside.gd:15,38`); placement policy is scenario data | — | ✅ (data model) | |
| SOL-002 | Two telegram kinds: target speed (point but) / execution speed | `kvb_types.gd:12` (KvbTelegramKind), `kvb_trackside.gd:63-118` (`telegram_at`) | `test_kvb_trackside.gd` `test_pure_speed_limit_point_is_execution_speed` | ✅ | |
| SOL-003 | Zero execution speed = stop-signal crossing control | `kvb_supervision.gd:138-152` (`_handle_zero_execution`) | `test_kvb_supervision.gd` `test_zero_crossing_announces_stop_signal` | ✅ | |
| SOL-004 | Discriminate signal types as KVB does (auto carré, manual carré/sémaphore, auto sémaphore) | `kvb_types.gd:33` (KvbSignalKind); substitution 30/10 + crossing control depend on kind | `test_kvb_trackside.gd` `test_signal_discrimination_kinds`, `test_closed_carre_delivers_zero_crossing` | ✅ | |
| SOL-005 | Switchable balise encodes the current aspect (permanent supervision) | `kvb_trackside.gd:68-118` (telegram rebuilt from aspect at crossing) + `set_signal_aspect` (`:29`) | `test_kvb_trackside.gd` `test_open_signal_delivers_no_constraint` | ✅ | |
| SOL-006 | PROX balise ≤ 200 m before a mauvais-glissement stop signal, restrictive only if still closed | `kvb_trackside.gd:175-194` (`register_prox`); armed only when closed: `kvb_twin.gd:90-99`, `kvb_supervision.gd:179-188` | `test_kvb_trackside.gd` `test_prox_registration`, `test_kvb_twin.gd` `test_prox_only_when_closed` | ✅ | |
| SOL-007 | Partially equipped networks (saupoudrage) | sparse trackside: no coverage requirement, `telegram_at` may return no constraint | `test_kvb_trackside.gd` `test_no_telegram_on_unequipped_stretch` | ✅ | |
| SOL-008 | KVB-SN digital option | — | — | ⛔ | documented option, not modelled |

## BRD — on-board model

| Req | Specification | Implementation | Tests | Status | Notes |
|-----|---------------|----------------|-------|--------|-------|
| BRD-001 | Antenna energises + reads; one sensor per travel direction | `kvb_onboard.gd:18-21` (antenna/reading_direction), `:84-93` (`accept_reading` dedups) | `test_kvb_trackside.gd` `test_point_of_info_uses_two_balises` | ✅ | |
| BRD-002 | Reading direction detected (≥ 2 balises) before acceptance | `kvb_onboard.gd:21`, direction passed to `telegram_at` (`kvb_twin.gd:106`) | `test_kvb_trackside.gd` `test_point_of_info_uses_two_balises` | ✅ | |
| BRD-003 | Brake reaction time from category + length (no driver input) | `kvb_onboard.gd:110-121` (`brake_reaction_time_s`) | — | ✅ | didactic mapping kept in one place |
| BRD-004 | Speed sensors + odometry (distance since reading) | `kvb_onboard.gd:27-28`, `:96-98` (`distance_since_reading_m`) | used by the deceleration-control tests | ✅ | |
| BRD-005 | Wheel slide / locking detection to avoid *intempestive* stops | `kvb_onboard.gd:34-38,71-81` (`_update_slide`, `is_sliding`); feeds the justified-intervention counter (`kvb_twin.gd:175-176`) | `test_kvb_twin.gd` `test_exception_speed_overspeed_counters` (counter path) | ✅ | didactic criterion (|a| > 5 m/s²) |
| BRD-006 | Didactic `kvb_ack` acknowledgement channel | no standalone API; acknowledgement is part of the didactic re-arm sequence (`kvb_supervision.gd:268-276`) | `test_kvb_supervision.gd` `test_reset_after_intervention` | ⚠️ | real procedural binding not public; modelled as documented event sequence (DGR-006) |

## SUP — supervision laws (the three controls)

| Req | Specification | Implementation | Tests | Status | Notes |
|-----|---------------|----------------|-------|--------|-------|
| SUP-001 | Three controls: deceleration, execution speed, crossing | `kvb_supervision.gd:195-256` (`evaluate`, three sections) | supervision suite | ✅ | |
| SUP-002 | Target speed: check remaining distance vs target | `kvb_curves.gd:60` (`remaining_distance_m`), `kvb_supervision.gd:200-207` | `test_kvb_curves.gd` `test_required_distance_zero_when_at_target`, `test_remaining_distance_clamps_at_zero` | ✅ | |
| SUP-003 | Warn, then automatic stop 5 s later if not slowed | `kvb_supervision.gd:46-48,208-225,259-266` (alert timer) | `test_kvb_supervision.gd` `test_deceleration_alert_then_control_after_5s`, `test_back_above_alert_curve_resets` | ✅ | |
| SUP-004 | Parabolas: alert curve and control curve (didactic coefficients) | `kvb_curves.gd:43` (`alert_curve_m`), `:50` (`control_curve_m`) | `test_kvb_curves.gd` `test_required_distance_is_a_parabola_in_speed`, `test_alert_curve_above_control_curve`, `test_control_speed_inverts_the_curve`, `test_control_speed_never_below_target` | ✅ | coefficients configurable |
| SUP-005 | Several targets → lowest resulting limit | `kvb_curves.gd:82` (most restrictive superscribes/min) | `test_kvb_curves.gd` `test_most_restrictive_keeps_minimum` | ✅ | |
| SUP-006 | Execution speed controlled immediately on reception | `kvb_supervision.gd:114-125` (`process_telegram`, EXECUTION_SPEED) | `test_kvb_supervision.gd` `test_execution_speed_alarm_on_plus5` | ✅ | |
| SUP-007 | +5 km/h → audible alarm | `kvb_supervision.gd:17,240-244` (`EXEC_ALARM`) | `test_execution_speed_alarm_on_plus5` | ✅ | |
| SUP-008 | +10 km/h → automatic stop (emergency brake) | `kvb_supervision.gd:18,235-239` (`EXEC_STOP`) | `test_execution_speed_stop_on_plus10` | ✅ | |
| SUP-009 | Control ends after same-type acquisition + train length | `kvb_supervision.gd:29-31,122-133,248-252` | `test_kvb_supervision.gd` `test_execution_speed_ends_after_train_length` | ✅ | didactic: latest of the same class replaces |
| SUP-010 | Lowest of several execution speeds | single slot `execution_speed_kmh`, replaced by a same-class telegram (`kvb_supervision.gd:130-133`) | — | ⚠️ | didactic simplification: no concurrent stack; documented deviation |
| SUP-011 | Zero execution speed of non-permissive stop signal → crossing control | `kvb_supervision.gd:138-152,282-292` | `test_zero_crossing_announces_stop_signal`; probe `STOP_SIGNAL_CROSSED` | ✅ | |
| SUP-012 | Near announced-closed stop: deceleration control interrupted/substituted | `kvb_supervision.gd:142-147` (`target_speed_kmh = -1`) | `test_zero_crossing_announces_stop_signal` | ✅ | |
| SUP-013 | Substitution 30 km/h (35/40) good gliding > 200 m, 10 km/h (12.5/15) bad gliding < 200 m | `kvb_supervision.gd:20-27,155-176` | `test_kvb_supervision.gd` `test_zero_crossing_bad_gliding_10kmh` (+ good-gliding case), probe | ✅ | `GLIDE_THRESHOLD_M = 200.0` |
| SUP-014 | Substitution character communicated by the announcement POI, shown on visualiser | `kvb_supervision.gd:141,148-151` (`announced_gliding` in event), `kvb_visualizer.gd:58-62` (`00`/`000`) | probe `STOP_SIGNAL_ANNOUNCED` (gliding field) | ✅ | |
| SUP-015 | Mauvais-glissement: restrictive character only via PROX, ≤ 200 m, only if closed | `kvb_supervision.gd:42-44,179-188` (`set_prox`), `kvb_twin.gd:90-99` | `test_prox_only_when_closed` | ✅ | |
| SUP-016 | Differentiate train categories (TGV 220, ME160, …) | `kvb_types.gd:87` (`category_speed_limit_kmh`), used as the limit fallback `kvb_twin.gd:152-153` | — | ✅ | category-specific value consumed |
| SUP-017 | No service-braking curve: only warning + emergency stop | control kinds contain only ALERT/STOP (`kvb_types.gd`, `KvbControlKind`); no service-brake action exists | — (by construction) | ✅ (by construction) | |

## HMI — driver visualisation and controls

| Req | Specification | Implementation | Tests | Status | Notes |
|-----|---------------|----------------|-------|--------|-------|
| HMI-001 | Two panels: auxiliary (yellow, decel) + main (green, exec) | `kvb_visualizer.gd:6-7,24-25,32-33` (main/aux displays) | — | ✅ | colour semantics documented, didactic |
| HMI-002 | Visu mini: `---`, `00`/`000`, `b`, `p` | `kvb_visualizer.gd:11-16,36-67` | — | ✅ | |
| HMI-003 | Only the lowest active control displayed; 30 km/h joint with announcement | `kvb_visualizer.gd:55-67` | — | ✅ | |
| HMI-004 | Sound and/or lamps on +5, auto-stop, ground/on-board fault | `kvb_visualizer.gd:18-22,45-53,70-81` (warning flags) | supervision alarm tests | ✅ | module exposes the warning state; sound playback belongs to the game |
| HMI-005 | Announced-closed info kept until the signal is crossed (punctual transmission) | `kvb_supervision.gd:279-292` (`on_crossed_stop_signal`), `kvb_twin.gd:120-127` | `test_crossing_clears_announced_stop`, `test_closed_signal_crossing_recorded`; probe | ✅ | capacity side effect → DGR-004 |
| HMI-006 | Indicate whether the speed control is active (> 160 km/h requires active unit) | `kvb_visualizer.gd:12,15,63-64` (`---` default, `b` above 160) | — | ⚠️ | `---` is shown by default; the "unit armed" bit vs "control active" distinction is only partly modelled |
| HMI-007 | Lateral signalling not retransmitted | `kvb_visualizer.gd:8-9`; no signal-aspect display exists in the module | — (by construction) | ✅ (by construction) | |

## DGR — degraded modes, faults, reliability

| Req | Specification | Implementation | Tests | Status | Notes |
|-----|---------------|----------------|-------|--------|-------|
| DGR-001 | Distinct ground-fault / on-board-fault events with dedicated warning | `kvb_visualizer.gd:70-81` (`lamp_ground_fault` / `lamp_onboard_fault`) | `test_missing_poi_fault_not_supervised` (ground path) | ✅ | fault events emission path available |
| DGR-002 | Missing/faulty balise handled gracefully; broken POI = scenario parameter | `kvb_twin.gd:29-32` (`fault_remove_poi`), `:86-89`; `kvb_trackside.gd:149-161` (`remove_poi`) | `test_kvb_twin.gd` `test_missing_poi_fault_not_supervised` | ✅ | |
| DGR-003 | Every emergency intervention logged with justified / not-justified judgement | `kvb_twin.gd:164-181` (rising-edge counting + slide-based justification) | `test_exception_speed_overspeed_counters`; probe counters | ✅ | ≈ 25 % justified is a calibration target (SIM-006), not asserted |
| DGR-004 | Capacity side effect (≈ −10 %) reproducible | announced-closed kept until crossing (HMI-005 path), so a driver seeing a re-opened signal is still held | `test_prox_only_when_closed`, `test_closed_signal_crossing_recorded` | ⚠️ | behaviour reproduced; the −10 % figure stays documented, not measured |
| DGR-005 | Maintenance/availability bookkeeping (optional) | — | — | ⛔ | optional, not implemented |
| DGR-006 | Re-arming procedure modelled as a didactic event sequence | `kvb_supervision.gd:79-93,268-276` (`reset`/`reset_after_intervention`, `REARM_AFTER_INTERVENTION` event) | `test_reset_after_intervention`; probe `REARM_AFTER_INTERVENTION` | ✅ | documented deviation: real procedure not public |

## SIM — simulator / digital-twin requirements

| Req | Specification | Implementation | Tests | Status | Notes |
|-----|---------------|----------------|-------|--------|-------|
| SIM-001 | Deterministic fixed-step task; step + time scale configurable | `kvb_twin.gd:13-16` (`fixed_step_s`, `time_scale`), `kvb_onboard.gd:10-11` | `test_twin_share_clock_and_fixed_step` | ✅ | |
| SIM-002 | Twin couples ground + on-board under a shared clock, telegrams on crossing | `kvb_twin.gd:66-79`, `:84-119` | `test_twin_share_clock_and_fixed_step`, `test_telegram_event_timestamped` | ✅ | |
| SIM-003 | All discrete events timestamped and logged with responsible entity | `kvb_types.gd:120` (KvbEvent), `kvb_twin.gd:18-19,128-136,206-211` (`export_log`) | `test_telegram_event_timestamped`, `test_headless_export_log` | ✅ | events emitted on the transition into a condition (not per step) |
| SIM-004 | Replayable and deterministic (identical scenario + seed) | `kvb_twin.gd:39-52` (seed), no hidden randomness in the nominal path | `test_determinism_same_seed`, `test_different_seed_may_differ` | ✅ | |
| SIM-005 | Fault scenarios injectable as scenario parameters | `kvb_twin.gd:29-32,86-89` | `test_missing_poi_fault_not_supervised` | ✅ | |
| SIM-006 | KVB-specific counters vs public CGPC figures | `kvb_twin.gd:21-27,164-203` (counters + snapshot) | `test_exception_speed_overspeed_counters`, `test_closed_signal_crossing_recorded`; probe counters | ✅ | counters countable; calibration *campaigns* vs the exact numbers are future work (VAL-003) |
| SIM-007 | Debug view (curves, last telegram, supervised speed, visualizer) without altering behaviour | data accessible via `last_events`, `counters_snapshot`, `export_log`, curve queries; no interactive debugger in the module | probe prints events + counters | ⚠️ | interactive debug UI belongs to a game console — out of the module scope |
| SIM-008 | Headless execution for CI, exit code derived from event log | `kvb_twin.gd:214-223` (`run_constant_speed`), `testing/probes/kvb_sim_probe.gd`, `testing/run_probe_kvb_sim.sh` | probe: **PROBE OK, exit 0** (2026-12-26) | ✅ | |
| SIM-009 | Faster than real time; structured log export | `kvb_twin.gd:16` (`time_scale`), `:206-211` (`export_log` CSV) | `test_headless_export_log`; probe | ✅ | |
| SIM-010 | Coexist with PZB/SiFa under an aggregated emergency-brake channel | — | — | ⛔ (module scope) | the standalone module never touches `SafetySystem`; aggregation is the future in-game integration (README §3.2) |

## VAL — verification, validation, acceptance

| Req | Specification | Implementation | Tests | Status | Notes |
|-----|---------------|----------------|-------|--------|-------|
| VAL-001 | Every SUP/SOL/BRD requirement covered by at least one targeted test | see the per-domain tables above | gdUnit4 suites + probe | ⚠️ | most covered; a few are by-construction or documented-only (BRD-006 ack API, SUP-010 stack) |
| VAL-002 | Traceability matrix (requirement ↔ `fichier:ligne` ↔ test) maintained | this document, following `docs/Sifa/traceability.md` | — | ✅ | line numbers as of 2026-12-26 |
| VAL-003 | Twin calibrated against public CGPC figures (order of magnitude) + caveats | counters + reference figures commented in `kvb_twin.gd:22-27,184-186`; didactic caveats in `module.md` | counters asserted structurally (`>= 1`), not against the exact CGPC numbers | ⚠️ | a quantitative calibration campaign vs the figures is future work |
| VAL-004 | Acceptance: headless full-pass of the probe suite, zero SCRIPT ERROR | `testing/run_tests.sh` (gdUnit4), `testing/run_probe_kvb_sim.sh` | **114/114 PASSED, exit 0**; probe OK (2026-12-26) | ✅ (headless) | the manual windowed check-list applies to the future in-game integration, ⛔ N/A for the standalone module |

## Deviations and limitations

1. **SUP-010 — single execution-speed slot.** The module keeps one
   `execution_speed_kmh`; a new telegram of the same class replaces the previous
   one (`kvb_supervision.gd:130-133`) instead of maintaining a "lowest of the
   concurrent set" stack. Documented didactic simplification.
2. **BRD-006 — no standalone `kvb_ack` API.** The driver acknowledgement is
   embedded in the didactic re-arm event sequence (`reset_after_intervention`).
   A public `ack` method would be added with the in-game integration.
3. **HMI-006 — "unit armed" bit not separated.** `---` is displayed by default;
   there is no explicit bit distinguishing "unit active" from "control active".
4. **SUP-016 — category table didactic.** `category_speed_limit_kmh` is a
   configurable per-category value; the SNCF category table (TGV 220, ME160…)
   is not public and is not hard-coded.
5. **SIM-007 — no interactive debugger in the module.** The twin exposes the
   diagnostic data (`export_log`, `counters_snapshot`, last events); a debug
   overlay is a game-console feature (README §3.2, `KVB_Debug_Monitor` pattern).
6. **DGR-005 / SOL-008 / GEN-005 — documented options.** Availability
   bookkeeping, KVB-SN digital balises and the KVBP continuous variant are
   listed in the spec as options and are intentionally absent from the module.
7. **SIM-006 / VAL-003 — counters, not yet a calibration campaign.** The
   counters reproduce the *structure* of the CGPC figures (interventions counted
   per rising edge, slide-based justification ~25 % target); running twin
   campaigns to match the public numbers is future work.
8. **Discrete event emission (SIM-003).** Events such as `EXEC_STOP` are logged
   once, on the transition into the condition, and interventions are counted
   once per automatic-stop *event* — matching the CGPC habit of counting events,
   not the steps of a long emergency stop.

## Validation evidence (headless, 2026-12-26)

* `./testing/run_tests.sh` — gdUnit4: **114/114 PASSED, exit 0** (77 game
  baseline + 37 KVB: curves 8, trackside 9, supervision 10, twin 10),
  log `testing/results/tests.log`.
* `./testing/run_probe_kvb_sim.sh` — end-to-end closed-stop-signal scenario
  (KVB-REQ-SIM-008): `PROBE OK`, **exit 0**, log
  `testing/results/probe_kvb_sim.log`; events: `P1 TELEGRAM_READ` →
  `STOP_SIGNAL_ANNOUNCED` (gliding BAD, substitution 10 km/h) → single
  `EXEC_STOP` → `PROX_READ`/`PROX_ARMED` → `STOP_SIGNAL_CROSSED` (closed) →
  `REARM_AFTER_INTERVENTION`; counters `overspeed_interventions 1`,
  `closed_signal_violations 1`, `interventions_total 1`.
