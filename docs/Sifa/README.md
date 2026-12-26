# SiFa — documentation folder

Reference material for the **Sicherheitsfahrschaltung (SiFa)** vigilance system
as implemented by LibreTrainSim (`src/Data/Scripts/SifaModule.gd`).

## Contents

| File | Purpose |
|------|---------|
| [`spec-sifa.md`](spec-sifa.md) | Consolidated specification (English), requirement per requirement, with the source each statement is based on. |
| [`traceability.md`](traceability.md) | Traceability matrix spec ↔ Godot code (`fichier:ligne`), conformance status, deviations, notes. |
| [`sources/sicherheitsfahrschaltung-de.md`](sources/sicherheitsfahrschaltung-de.md) | Extracted, converted-to-Markdown source article (German Wikipedia, CC-BY-SA). |
| [`sources/ebo-28.md`](sources/ebo-28.md) | Official German legal basis: EBO § 28 (equipment of leading vehicles), Point 6 = Sifa. |

## How this was produced (2026-12-24)

* The built-in web-search provider was unavailable (HTTP 402), so documents were
  fetched directly with `webfetch` from primary URLs.
* Primary sources consulted:
  * German Wikipedia — *Sicherheitsfahrschaltung* (version `oldid=266223416`,
    last edited 2026-04-16) — describes the German **Zeit-Zeit-Sifa** (the model
    the game implements) with its 30 s / 2.5 s / 2.5 s escalation.
  * `gesetze-im-internet.de` — EBO § 28 (non-official consolidated text) for the
    legal equipment requirement.
* Standards named by the Wikipedia article (DIN VDE 0119-207-5, UIC 641,
  Swiss AB-EBV) are reported **as cited by that article**; they were not
  consulted directly.

## Traceability result (summary)

The game matches the German ZeIT-Zeit-Sifa behaviour closely
(30 s → optical → +2.5 s → audible → +2.5 s → emergency brake, activation above
3 km/h). Two deviations are documented in [`traceability.md`](traceability.md):

1. **Re-arm does not require the traction controller to be returned to zero**
   (the real spec conditions the release on it — `SifaModule.gd:46-54`).
2. **Activation threshold is 3 km/h** (general practice per the source) while
   EBO § 28(1) Nr. 6 sets the legal minimum engagement at 20 km/h — the game is
   stricter/more didactic.

## Related

* Interactive test fiche: [`testing/fiches/sifa.md`](../../testing/fiches/sifa.md) (F-GST-02).
* Headless probe: `testing/probes/sifa_drive_probe.gd`, runner `testing/run_probe_sifa_drive.sh`.
* Fix commit: `d09969a` (tutorial blocker: COMBINED control + rolls reset).
