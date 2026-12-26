# SiFa — Sicherheitsfahrschaltung: consolidated specification

> Sources: German Wikipedia, *Sicherheitsfahrschaltung* (oldid 266223416,
> 2026-04-16) — [link](https://de.wikipedia.org/wiki/Sicherheitsfahrschaltung);
> EBO § 28 (non-official text on gesetze-im-internet.de) —
> [link](https://www.gesetze-im-internet.de/ebo/__28.html).
> Extracts in [`sources/`](sources/). Last reviewed: 2026-12-24.

## 1. Purpose and context

Sifa is an on-board device fitted to locomotives and control cars that brings a
train to a stop by **emergency braking (Zwangsbremsung)** when the driver
becomes incapacitated while driving. It complements train protection systems
(PZB/Indusi, LZB, ETCS) and is what enables single-person driving of
locomotives. It is distinct from a dead-man's circuit (*Totmanneinrichtung*).

In Germany, Sifa equipment of leading vehicles has been mandatory since the
Eisenbahn-Bau- und Betriebsordnung (EBO) of 1967-05-08 (formerly § 28 (6),
now EBO § 28 (1) Nr. 6).

## 2. The German Zeit-Zeit-Sifa (model simulated by the game)

The driver keeps a control element (typically a pedal or a push-button)
operated and must **briefly release and re-operate it at least once every
30 seconds**. This periodic release is the driver's vigilance acknowledgement.

### Requirement S1 — periodic acknowledgement (≤ 30 s)

The acknowledgement input must be given while driving; if it is not, the system
escalates. Field controls include pedal, side-window push-button, heads of
traction/brake levers, armrest buttons, or — as a substitute — operation of
other controls (traction controller, PZB).

### Requirement S2 — optical warning after 30 s

If an input element has been held continuously for more than 30 s without a
release, the system first warns the driver **optically** (lamp in the cab).

### Requirement S3 — audible warning after +2.5 s

2.5 s after the optical stage, the system additionally warns the driver
**acoustically** (buzzer/horn).

### Requirement S4 — emergency brake after +2.5 s

2.5 s after the audible stage the Sifa initiates an **emergency braking
(Zwangsbremsung) that acts until the train comes to a standstill**.

### Requirement S5 — release conditions

The brake effect is lifted as soon as the pedal is **released and re-operated**;
in addition, the **traction controller (Fahrschalter) must be moved once to the
zero position**. (The German time-based Sifa has the drawback that triggering is
independent of distance travelled.)

### Requirement S6 — speed gating

In most countries the safety control is active as soon as the vehicle runs
**faster than 3 km/h**. (EBO § 28 (1) Nr. 6 requires the device to respond at
speeds of **20 km/h and more** — the legal minimum for newly equipped vehicles.)

### Requirement S7 — mandatory equipment / daily check

* Equipment is mandatory on leading vehicles (EBO § 28 (1) Nr. 6): *"eine
  Sicherheitsfahrschaltung, die bei Geschwindigkeiten von 20 km/h und mehr
  anspricht und bei Dienstunfähigkeit des Triebfahrzeugführers selbsttätig das
  Anhalten des Zuges oder der Rangierfahrt bewirkt."*
* The function is to be checked at least once a day on each cab, and readiness
  is supervised continuously while driving.

### Requirement S8 — applicable standards

* DIN VDE 0119-207-5 (Germany).
* UIC 641 — conditions for Sifa equipment in international traffic.
* Switzerland: *Ausführungsbestimmungen zur Eisenbahnverordnung* (AB-EBV),
  AB 50.2 — safety control (Sicherheitssteuerung) and train protection.

## 3. Other Sifa variants (for context — not simulated)

| Variant | Region | Behaviour |
|---------|--------|-----------|
| **Zeit-Zeit-Sifa** | DE | 30 s cyclic release; 30 s → optical, +2.5 s → audible, +2.5 s → emergency brake. |
| **RZM-Sifa** (pre-war) | DE | Continuous operation, no periodic release required; engages > 15 km/h; reacts ~8–10 s after the monitor circuit closes. |
| **Zeit-Weg-Sifa (BBC)** | DE/CH | 30 s of continuous operation → lamp; after a further 75 m → buzzer; after another 75 m → emergency brake. |
| **Sifa 86** (DDR) | DE (DR) | System asks for confirmation at random 30–50 s intervals (button); or after 400 m (≤ 100 km/h stock) / 800 m (> 100 km/h stock). |
| **Sicherheitssteuerung / Wachsamkeitskontrolle** | CH | Pedal must stay operated; release → acoustic signal ≤ 3 s, then emergency brake; some stock 50 m → warning, +50 m → emergency brake; may be inert < 15 km/h for shunting. Vigilance confirmation at 500–1600 m or 30–60 s. |
| **Weg-Weg-Sifa** | AT | Pedal kept pressed, release at least every 900 m; after a further 75 m an acoustic warning; then power cut-off / emergency brake. |
| **Sifa** | SE | Pedal held in a middle position (not fully pressed); with train protection on, pedal must not be released. |
| **Sifa** | NL | Active already at standstill once a direction is selected. |

The game implements the **German time-based (Zeit-Zeit) model**.

## 4. Behavioural summary of the simulated model

```
speed < 3 km/h  ──► Sifa idle (timer stopped)
speed ≥ 3 km/h  ──► 30 s counter running
   ├─ acknowledgement ("SiFa" action) at any time  ──► counter restarts (stage 0)
   └─ 30 s elapsed ──► stage 1: optical warning
                        ├─ +2.5 s ──► stage 2: audible warning
                        └─ +2.5 s ──► stage 3: emergency brake (until re-armed)
   re-arm: "SiFa" action while braked ──► brake released, stage 0, counter restarts
```
