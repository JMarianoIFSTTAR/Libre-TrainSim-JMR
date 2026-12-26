# KVB — Consolidated technical specification (simulator / digital twin)

> **Status:** specification document — no code implements it yet (the KVB doc
> is a perspective: `docs/Kvb/README.md`). This single document consolidates
> the required behaviour to reproduce the French **KVB** (*Contrôle de Vitesse
> par Balises*) train-protection operating mode in a **simulator** (interactive,
> cab-in-the-loop) or a **digital twin** (coupled ground/on-board model with
> timestamped event logs used for analysis and validation).
>
> **Requirement status:** every requirement is currently **`PROPOSED`**
> (written and sourced, nothing implemented). Statuses are tracked in the
> `Status` column of each table and follow the vocabulary of §0; they move to
> `READY` / `IN PROGRESS` / `PASSED` (or `FAILED` / `BLOCKED`) as the
> implementation progresses.
>
> Sources (fetched 2026-12-26, extracts in [`sources/`](sources/)):
> **CGPC** = avis n° 005721-01, bilan LOTI du KVB (March 2008),
> [`sources/cgpc-loti-2008.md`](sources/cgpc-loti-2008.md);
> **GD** = Marc Godard, *Le KVB* (technical page),
> [`sources/godard-kvb.md`](sources/godard-kvb.md);
> **RV** = Retiveau, *La signalisation ferroviaire* (1987),
> [`sources/retiveau-1987.md`](sources/retiveau-1987.md);
> **WK** = French Wikipedia, *Contrôle de vitesse par balises* (secondary).
> Section numbers (§) refer to the Godard page. Last reviewed: 2026-12-26.

## 0. Requirement numbering and status convention

Every requirement has a **stable identifier**:

```
KVB-REQ-<DOMAIN>-<NNN>
```

* `KVB-REQ` — fixed prefix for all KVB specification items (the README stays a
  design/implementation sketch; this document is the single source of
  *requirements*).
* `<DOMAIN>` — three-letter subsystem/concern code:

| Domain | Scope |
|--------|-------|
| `GEN` | General system properties (didactic model, transparency, read-only link) |
| `ARC` | Architecture and data interfaces ground ⇄ on-board |
| `SOL` | Trackside model (balises, coding cabinet, telegrams, placement) |
| `BRD` | On-board model (antenna, computer, data panel, odometry) |
| `SUP` | Supervision laws (the three controls, curves, thresholds) |
| `HMI` | Driver visualisation and controls |
| `DGR` | Degraded modes, faults, reliability, side effects |
| `SIM` | Simulator / digital-twin requirements (coupling, time, logs, replay) |
| `VAL` | Verification, validation and acceptance |

* `<NNN>` — zero-padded sequential number **within** the domain (never reused).
* **Stability rule:** an identifier never changes meaning. Any modification of
  an existing requirement is a **new** identifier (replacing clause added
  under the new ID); an obsolete requirement keeps its ID with status
  *SUPERSEDED BY <id>*.
* **Normative wording:** *shall* = mandatory; *should* = recommended; *may* =
  optional. Requirements marked **didactic** deliberately simplify a real-world
  detail whose exact SNCF parametrisation is **not public** (parabola shape is
  public, exact coefficients are not).
* **Status vocabulary** (aligned with the fiche lifecycle in
  `testing/fiches/README.md` — `DRAFT → READY → IN PROGRESS → PASSED / FAILED /
  BLOCKED` — and extended with the stability rule):

| Status | Meaning |
|--------|---------|
| `PROPOSED` | Written and sourced; **not implemented yet** (initial state of every requirement in this document) |
| `READY` | Reviewed and approved, ready to be implemented |
| `IN PROGRESS` | Implementation underway |
| `PASSED` | Implemented and validated (headless probe and/or windowed fiche run, project `0 SCRIPT ERROR` criterion) |
| `FAILED` | Fiche/probe run failed — retest needed |
| `BLOCKED` | Blocked by an external dependency |
| `SUPERSEDED BY <id>` | Obsolete/replaced — the identifier is kept for stability (stability rule above) |

## 1. GEN — general system properties

| ID | Requirement | Source | Status |
|----|-------------|--------|--------|
| `KVB-REQ-GEN-001` | The simulated system shall reproduce the KVB as a **fall-back loop** ("filet de rattrapage"): it shall stay **transparent** while the driver respects the rules and shall act **automatically** only on driver error or non-compliance. | CGPC §II.2, GD §1.2 | PROPOSED |
| `KVB-REQ-GEN-002` | The system shall be modelled as **not safety-critical in series** with the driver: it is a parallel supervision, *not* the primary control loop. | CGPC §II.2 | PROPOSED |
| `KVB-REQ-GEN-003` | The link shall be **read-only** from the mobile: the mobile unit sends **nothing back to the ground**; ground state is not modified by the train. | CGPC, WK (README §1) | PROPOSED |
| `KVB-REQ-GEN-004` | The model shall be **didactic**: exact SNCF curve coefficients, telegram bit formats and coding-cabinet protocols are **not public** and shall not be invented; a transparently simplified model shall be used and documented (parabola *principle* is public — GD §3.1.4). | GD §3.1.4, README §4 | PROPOSED |
| `KVB-REQ-GEN-005` | The model shall target the **punctual-transmission KVB** as the nominal mode; the continuous variant **KVBP** (coded current in the rails) is a documented option, not required for the nominal simulator. | GD §3.1.1 | PROPOSED |

## 2. ARC — architecture and data interfaces

| ID | Requirement | Source | Status |
|----|-------------|--------|--------|
| `KVB-REQ-ARC-001` | The architecture shall have two subsystems — **trackside ("sol")** and **on-board ("bord")** — exchanging data **unidirectionally** at discrete points. | GD §3.1.1 | PROPOSED |
| `KVB-REQ-ARC-002` | Ground data shall be delivered by **points of information** made of **2 to 5 balises** (minimum 2 so the mobile can determine the reading direction). | GD §3.1.2 | PROPOSED |
| `KVB-REQ-ARC-003` | A balise shall be either **fixed** (invariable telegram) or **switchable** (variable telegram), the switchable type connected to a **coder** that acquires the signal lamp states and, additionally, positions of certain safety installations. | GD §3.1.2 | PROPOSED |
| `KVB-REQ-ARC-004` | Balises shall have **no ground power source**: they are energised by the passing mobile's antenna; without an antenna below them they transmit nothing. | GD §3.1.3, RV (27 MHz induction) | PROPOSED |
| `KVB-REQ-ARC-005` | The on-board subsystem shall comprise: antenna, **computer** (calculateur), **data panel** (panneau de données) and **visualisation panel**. | GD §3.1.3 | PROPOSED |
| `KVB-REQ-ARC-006` | The data panel shall provide the computer with the train's **class** (automotrice, marchandise, messagerie, voyageur), **max speed**, **length** and **deceleration coefficient**, plus presence of the **electropneumatic brake**; on EMUs these values are known directly (no panel). | GD §3.1.3 | PROPOSED |
| `KVB-REQ-ARC-007` | The computer shall be modelled as a **deterministic periodic task** (fixed computation step, configurable) holding the last processed telegram and the estimated train state. | GD §3.1.3 (UEVAL computer), SIM-001 | PROPOSED |
| `KVB-REQ-ARC-008` | Transmission of *auxiliary* automation messages (TVM arming, door/WC control, TGV air-tightness, radio switching) is **out of simulation scope**; the interface shall allow their presence in events without modelling their effect. | GD §3.1.1 | PROPOSED |

## 3. SOL — trackside model

| ID | Requirement | Source | Status |
|----|-------------|--------|--------|
| `KVB-REQ-SOL-001` | Points of information shall be placed **at the foot of every equipped signal** and at every point where a regulatory prescription applies (switch point, successive-switch clearance, axis of a passenger building…). | GD §3.1.2 | PROPOSED |
| `KVB-REQ-SOL-002` | A point of information shall deliver one of two telegram kinds: (a) a **target speed** (*vitesse but*) completed by a **target distance** and, when not level, a **target profile** — together a "point but"; (b) an **execution speed** (*vitesse d'exécution*). | GD §3.1.2 | PROPOSED |
| `KVB-REQ-SOL-003` | A **zero execution speed** telegram shall mean "stop-signal crossing control" for a non-permissive stop signal. | GD §3.1.2/3.1.4 | PROPOSED |
| `KVB-REQ-SOL-004` | The simulator shall **discriminate signal types** as KVB does: automatic-block *carrés* (crossing control + 30 km/h to the next end-of-block signal), manual-block carrés/sémaphores (crossing control only), automatic-block sémaphores (30 km/h to the next end-of-block signal). | GD §2.2 | PROPOSED |
| `KVB-REQ-SOL-005` | A **switchable balise** shall encode the **current** aspect of its signal: when the signal aspect changes, the telegram delivered at the next crossing shall reflect the new aspect (permanent supervision of the paired signal). | GD §3.1.2 | PROPOSED |
| `KVB-REQ-SOL-006` | A **PROX balise** ("balise X") shall be placeable up to **200 m** before a *mauvais-glissement* stop signal and shall transmit the restrictive character **only if** the signal is still closed when approached (display "000"). | GD §3.1.4 | PROPOSED |
| `KVB-REQ-SOL-007` | The simulator shall support **partially equipped networks** (saupoudrage): trains may run on stretches with no balises, and the equipment scope is a data property, not a global setting. | GD §2.1 (Poissy–Vernon vs Vernon–Rouen) | PROPOSED |
| `KVB-REQ-SOL-008` | **KVB-SN** (digital trackside, from 1996): the model shall allow, as an option, digital points of information with fewer balises and one coder per several signals, with on-board units reading both analogue and digital telegrams. | GD §3.2.3 | PROPOSED |

## 4. BRD — on-board model

| ID | Requirement | Source | Status |
|----|-------------|--------|--------|
| `KVB-REQ-BRD-001` | The antenna shall be modelled by (a) energising the balise under it and (b) reading its telegram; only one sensor per direction of travel is active. | GD §3.1.3 | PROPOSED |
| `KVB-REQ-BRD-002` | The computer shall detect the **reading direction** of a point of information (hence the ≥ 2 balises) before accepting a telegram. | GD §3.1.2 | PROPOSED |
| `KVB-REQ-BRD-003` | The computer shall estimate the **brake reaction time** from the train **category + length** (the driver no longer enters a reaction time). | GD §2.2 | PROPOSED |
| `KVB-REQ-BRD-004` | Speed measurement shall come from sensors and shall support **odometry** (distance travelled since telegram reading) used by the deceleration check. | GD §3.1.4 | PROPOSED |
| `KVB-REQ-BRD-005` | The model shall detect **wheel slide / locking / brake application** from the speed/acceleration signals to avoid *intempestive* interventions (wrong emergency brake calls). | GD §3.1.4 | PROPOSED |
| `KVB-REQ-BRD-006` | [didactic] A `kvb_ack`-style acknowledgement/ack channel shall exist for the driver (warning acknowledgement); its real-world procedural binding is not public and shall be modelled explicitly as didactic. | WK, README §3.2 | PROPOSED |

## 5. SUP — supervision laws (the three controls)

### 5.1 Deceleration control (courbes d'alerte et de contrôle)

| ID | Requirement | Source | Status |
|----|-------------|--------|--------|
| `KVB-REQ-SUP-001` | The computer shall perform **three controls**: deceleration control, execution-speed control, and crossing control of non-permissive stop signals. | GD §3.1.4 | PROPOSED |
| `KVB-REQ-SUP-002` | On reception of a **target speed** ("point but"), the computer shall check whether the remaining distance to the target point (target distance − distance travelled since the point-of-information reading) is sufficient to respect the target speed given the board data and actual speed. | GD §3.1.4 | PROPOSED |
| `KVB-REQ-SUP-003` | If the remaining distance becomes insufficient, the computer shall **warn the driver**, then start **automatic-stop operations 5 seconds later** if the speed has not dropped sufficiently. | GD §3.1.4 | PROPOSED |
| `KVB-REQ-SUP-004` | The envelopes of minimum distances shall form **parabolas** on a distance/speed diagram — the "**alert curve**" (warning) and the "**control curve**" (automatic stop). [didactic: parabola *principle* shall be kept; exact coefficients are not public and shall be configured.] | GD §3.1.4 | PROPOSED |
| `KVB-REQ-SUP-005` | When **several target speeds** are treated simultaneously, the curves shall "superpose" and the **lowest** resulting limit shall apply for both alert and control curves. | GD §3.1.4 | PROPOSED |

### 5.2 Execution-speed control

| ID | Requirement | Source | Status |
|----|-------------|--------|--------|
| `KVB-REQ-SUP-006` | An **execution speed** shall be controlled immediately on reception. | GD §3.1.4 | PROPOSED |
| `KVB-REQ-SUP-007` | Exceeding the controlled speed by **+5 km/h** shall trigger an **audible alarm** to the driver. | GD §3.1.4 | PROPOSED |
| `KVB-REQ-SUP-008` | Exceeding the controlled speed by **+10 km/h** shall trigger **automatic-stop operations** (emergency brake). | GD §3.1.4 | PROPOSED |
| `KVB-REQ-SUP-009` | The execution-speed control shall end after acquisition of another execution speed of the **same type** (TIV temporary, permanent, switches…) and a travelled distance equal to the **train length** as validated on the data panel. | GD §3.1.4 | PROPOSED |
| `KVB-REQ-SUP-010` | When several execution speeds apply, the **lowest** shall be used. | GD §3.1.4 | PROPOSED |

### 5.3 Crossing control and approach-rate substitution

| ID | Requirement | Source | Status |
|----|-------------|--------|--------|
| `KVB-REQ-SUP-011` | Processing a **zero execution speed** of a **non-permissive stop signal** shall trigger automatic-stop operations (crossing control). | GD §3.1.4 | PROPOSED |
| `KVB-REQ-SUP-012` | Near an announced-closed stop signal the deceleration control shall be **interrupted** (it must allow crossing a once-opened signal) and **substituted** by an execution-speed control; this substitution is preferred over a driver-controlled inhibition. | GD §3.1.4 | PROPOSED |
| `KVB-REQ-SUP-013` | The substitution rate shall be **30 km/h** (alarm at 35, automatic stop at 40) when the distance from the stop signal to the first protected point is **> 200 m** (bon glissement), and **10 km/h** (12.5 / 15) when **< 200 m** (mauvais glissement). | GD §3.1.4 | PROPOSED |
| `KVB-REQ-SUP-014` | The substitution character (good/bad gliding) shall be communicated by the point of information of the **announcement** signal (which transmits the zero target speed) and shown on the visualiser. | GD §3.1.4 | PROPOSED |
| `KVB-REQ-SUP-015` | In the *mauvais-glissement* case the restrictive character shall only be transmitted by a **PROX** balise placed at most 200 m before the stop signal, and only if the signal is still closed (see SOL-006). | GD §3.1.4 | PROPOSED |

### 5.4 Train categories and braking

| ID | Requirement | Source | Status |
|----|-------------|--------|--------|
| `KVB-REQ-SUP-016` | The supervision shall **differentiate train categories** (TGV 220 km/h, ME160, …) because signalled/technical speed limits vary by category; speed-limit control shall use the category-specific value. | GD §2.2 | PROPOSED |
| `KVB-REQ-SUP-017` | The **service-braking curve** is not part of the model (it was removed from the SNCF design): the simulator shall implement only warning + emergency-stop actions. | GD §2.2 | PROPOSED |

## 6. HMI — driver visualisation and controls

| ID | Requirement | Source | Status |
|----|-------------|--------|--------|
| `KVB-REQ-HMI-001` | The simulator shall provide two panels: an **auxiliary visualizer (yellow)** mainly for deceleration control and a **main visualizer (green)** mainly for execution-speed control. | GD §3.1.5 | PROPOSED |
| `KVB-REQ-HMI-002` | The minimal display ("visu mini") shall show: `---` (speed control active, Vmax ≤ 160 km/h), `00` / `000` (closed-stop-signal announcement with 40 / 15 km/h approach rate), `b` (control active for V > 160 km/h), `p` (pre-announcement / 160 km/h control for trains allowed above 160). | GD §2.2, §3.1.5 | PROPOSED |
| `KVB-REQ-HMI-003` | Only the indication of the **lowest** active control shall be displayed; the 30 km/h control indication may be displayed jointly with a closed-stop-signal announcement. | GD §3.1.5 | PROPOSED |
| `KVB-REQ-HMI-004` | The simulator shall warn by **sound and/or lamps** on: exceeding the execution speed by 5 km/h, automatic-stop operations triggered, and **ground fault** / **on-board fault** detection. | GD §3.1.5 | PROPOSED |
| `KVB-REQ-HMI-005` | Because the transmission is punctual, the simulator shall keep the "announced closed" info **until the announced signal is actually crossed**, even if it has re-opened (the mobile cannot know earlier); this is a documented side effect on capacity (CGPC: ≈ −10 % theoretical capacity at saturation). | CGPC §III.5/IV.4, GD §3.1.4 | PROPOSED |
| `KVB-REQ-HMI-006` | The simulator shall indicate whether the speed control is **active**, since running > 160 km/h on lines with trackside signalling requires an active train-protection unit. | GD §3.1.5 | PROPOSED |
| `KVB-REQ-HMI-007` | Lateral signalling is **not** retransmitted: KVB is a fall-back loop, not cab signalling; the visualizer shall not display arbitrary signal aspects. | WK, README §1 | PROPOSED |

## 7. DGR — degraded modes, faults, reliability

| ID | Requirement | Source | Status |
|----|-------------|--------|--------|
| `KVB-REQ-DGR-001` | The simulator shall detect and report **ground-side faults** (sols) and **on-board faults** (engin) as distinct events with dedicated warning. | GD §3.1.5 | PROPOSED |
| `KVB-REQ-DGR-002` | The model shall handle a **missing/faulty balise** gracefully: without a balise reading the point is simply not supervised (punctual system); a deliberately broken point of information shall be a scenario parameter. | GD §3.1.2, CGPC §III.3 (14 000/120 000 balises replaced) | PROPOSED |
| `KVB-REQ-DGR-003` | Every **emergency intervention** (prise en charge) shall be logged with a judgement (justified / not justified) so the twin can reproduce the observed reality that only ≈ **25 %** were justified in service. | CGPC §III.5 | PROPOSED |
| `KVB-REQ-DGR-004` | The simulator shall be able to reproduce the **capacity side effect**: a driver seeing a previously-announced-closed signal open may not accelerate before passing it (≈ −10 % line capacity at saturation, ≈ 30 M€/an). | CGPC §III.5 | PROPOSED |
| `KVB-REQ-DGR-005` | **Maintenance/availability** bookkeeping shall be optional: trackside availability targets were not met in service (balise replacement campaigns); the twin may expose per-component availability counters. | CGPC §III.5 | PROPOSED |
| `KVB-REQ-DGR-006` | The re-arming procedure after an automatic stop is **not public**; it shall be modelled explicitly as a didactic event sequence (e.g. speed compliant + driver acknowledgement), documented as a deviation. | README §3.2 (kvb_ack), spec-Sifa S5 pattern | PROPOSED |

## 8. SIM — simulator / digital-twin requirements

| ID | Requirement | Source / note | Status |
|----|-------------|---------------|--------|
| `KVB-REQ-SIM-001` | The on-board model shall run as a **deterministic, fixed-step** task; the step and the time scale (slow-motion, real time, accelerated) shall be configuration parameters. | ARC-007; digital-twin campaigns | PROPOSED |
| `KVB-REQ-SIM-002` | The twin shall couple **ground state** (signals, switchable balises, coders) and **on-board state** (each equipped unit) under a **shared clock**, delivering telegrams to units when their sensor crosses a point of information. | ARC-001/004 | PROPOSED |
| `KVB-REQ-SIM-003` | All discrete events — balise readings, aspect changes, curve-threshold crossings, +5/+10 km/h detections, automatic stops, fault detections — shall be **timestamped and logged** with the responsible entity (train id, signal id, balise id). | GD §3.1.4 (event classes) | PROPOSED |
| `KVB-REQ-SIM-004` | The twin shall be **replayable and deterministic**: identical scenario + seed shall produce identical event logs (no hidden randomness in the nominal path). | SIM-003 | PROPOSED |
| `KVB-REQ-SIM-005` | Fault scenarios (missing balise, faulty coder, signal re-opening, overspeed) shall be injectable as scenario parameters, not hard-coded. | DGR-002/004 | PROPOSED |
| `KVB-REQ-SIM-006` | The twin shall maintain **KVB-specific counters** for calibration against public reference figures: number of overspeed interventions (7 300 over 2001–03), closed-signal violations (140 in 1993 → ≈65/yr 1994–2006, 49 in 2006, ≈ −38 %), protected-point engagements (< 5 from 2004, ≈ −53 %), justified-intervention share (≈ 25 %). | CGPC §III.3/III.5 | PROPOSED |
| `KVB-REQ-SIM-007` | A **debug view** shall display for any unit: the active alert/control curves, the last telegram, the supervised speed and the current visualizer indications — without affecting the supervised behaviour. | README §3.2 (KVB_Debug_Monitor pattern) | PROPOSED |
| `KVB-REQ-SIM-008` | The simulator shall support **headless execution** for CI: scripted inputs (acknowledge, commands), no display required, exit code derived from the event log. | testing/README (probe pattern) | PROPOSED |
| `KVB-REQ-SIM-009` | The twin may run **faster than real time** to enable statistical campaigns; results shall be exported as structured logs (CSV/JSON) for post-processing. | SIM-004/006 | PROPOSED |
| `KVB-REQ-SIM-010` | The simulator shall coexist with the other safety systems already modelled (PZB, SiFa) under a common, aggregated **emergency-brake channel** and consistent enablement rules (disabled in simplified "Easy Mode"). | README §2, §3.2 (SafetySystem pattern) | PROPOSED |

## 9. VAL — verification, validation, acceptance

| ID | Requirement | Source / note | Status |
|----|-------------|---------------|--------|
| `KVB-REQ-VAL-001` | Every SUP/SOL/BRD requirement shall be covered by at least one **targeted test** (fiche style F-KVB-xx, cf. `testing/fiches/`): acknowledge, LTV respect, alarm on +5, emergency stop on +10, release sequence, stop-signal crossing. | testing/fiches/README (convention) | PROPOSED |
| `KVB-REQ-VAL-002` | A **traceability matrix** (requirement ↔ `fichier:ligne` ↔ test) shall be maintained once code exists, following `docs/Sifa/traceability.md`. | docs/Sifa/traceability.md | PROPOSED |
| `KVB-REQ-VAL-003` | The twin shall be **calibrated** against the public CGPC figures (order of magnitude only — see SIM-006) and the calibration caveats documented (the model is didactic). | CGPC | PROPOSED |
| `KVB-REQ-VAL-004` | Acceptance requires a **headless full-pass** of the probe suite (zero `SCRIPT ERROR` criterion per project convention) and a manual check-list pass (Easy Mode off) on a windowed run. | README, testing/README | PROPOSED |

## Annexe A — Quick traceability: requirement domain ⇄ source section

| Domain | Main sources |
|--------|--------------|
| GEN, DGR (capacity, 25 %, lifecycle) | CGPC §§II, III, IV |
| ARC, SOL, BRD, SUP, HMI | GD §§2.2, 3.1.2–3.1.5 |
| SOL (balise baseline, 27 MHz) | RV (chapitre répétition par balise) |
| Context, "K" etymology, >5 000 units | WK (secondary) |

## Annexe B — References

1. CGPC — *Avis n° 005721-01 sur le bilan LOTI du KVB*, March 2008 —
   https://www.vie-publique.fr/files/rapport/pdf/084000322.pdf (extract:
   `sources/cgpc-loti-2008.md`).
2. Marc Godard — *Le KVB* —
   http://web.archive.org/web/20160111041020/http://marc.godard.pagesperso-orange.fr/kvb/kvb.htm
   (extract: `sources/godard-kvb.md`).
3. Roger Retiveau — *La signalisation ferroviaire*, 1987 —
   https://lafibre.info/images/doc/198710_la_signalisation_ferroviaire_roger_retiveau.pdf
   (extract: `sources/retiveau-1987.md`).
4. French Wikipedia — *Contrôle de vitesse par balises* (fetched 2026-12-26).
5. `docs/Sifa/spec-sifa.md` and `docs/Sifa/traceability.md` — the specification
   and traceability convention this document extends to KVB.
