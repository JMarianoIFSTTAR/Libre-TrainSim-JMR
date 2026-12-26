# SiFa — traceability: specification ↔ Godot code

Maps every requirement of [`spec-sifa.md`](spec-sifa.md) to the LibreTrainSim
implementation (`fichier:ligne`). Line numbers verified on commit `d09969a`.

**Status legend:** ✅ Conforme · ⚠️ Écart / simplification · ⛔ Non applicable

| Req | Specification | Godot implementation | Status | Notes |
|-----|---------------|----------------------|--------|-------|
| S1 | Periodic acknowledgement ≤ 30 s (release & re-operate the element) | `src/Data/Scripts/SifaModule.gd:45-54` — `_unhandled_input`, `Input.is_action_just_pressed("SiFa")`; input action `SiFa` bound to **Space** (project settings, "SiFa" action) | ✅ (simulated) | The real control is a held pedal released cyclically; the game uses a discrete `SiFa` action/button press as acknowledgement. Functionally equivalent. |
| S2 | Optical warning after 30 s without acknowledgement | `SifaModule.gd:58-65` — `_on_SifaTimer_timeout` emits `sifa_visual_hint(true)`, `stage = 1`; timer `SifaTimer` = **30.0 s, one-shot** (`src/Data/Modules/SifaModule.tscn:11-13`); display: `src/Data/Screens/ScreenSpeedometer/screen_speedometer.gd:32` (connect), `:83-84` (`$Info/Sifa.visible = is_turned_on`) | ✅ | Generic signal so cabs/trains can render it differently (`SifaModule.gd:6-8`). |
| S3 | Audible warning after +2.5 s | `SifaModule.gd:71-75` — `stage = 2`, `$SifaSound.play()`; `WarningTimer` = **2.5 s, one-shot** (`SifaModule.tscn:15-17`); sound `res://Resources/Sounds/SiFa.ogg` | ✅ | Same timer reused for both warning stages (each one-shot, restarted). |
| S4 | Emergency brake after +2.5 s, holds until standstill | `SifaModule.gd:81-82` — `stage = 3`, `enable_emergency_brakes()` → `src/Data/Scripts/SafetySystem.gd:7-9` (`requires_emergency_braking = true`); enforcement: `src/Data/Scripts/Player.gd:1279-1288` `check_security()` aggregates every sibling SafetySystem (`enforced_braking = enforced_braking or sys.requires_emergency_braking`), blocks traction (`Player.gd:527,541,562`), penalty + brake sound on onset (`:1286-1288`) | ✅ | `PZBModule` and `SifaModule` both extend `SafetySystem`; Sifa uses the shared channel. Brake persists until S5 re-arm (matches "acts until standstill"). |
| S5 | Release = operate the element **and** move traction controller (Fahrschalter) to zero once | `SifaModule.gd:46-54` — re-arm on `SiFa` press: `stage = 0`, `release_emergency_brakes()` immediately; **no traction-controller-to-zero condition anywhere** | ⚠️ Écart (permissif) | The game frees the brake on the button press alone. The real German spec also requires the controller zero position (anti-inadvertent re-arm). Documented choice; see "Deviations". |
| S6 | Active above 3 km/h | `SifaModule.gd:38-42` — `_process`: `if player.speed < Math.kmh_to_speed(3): $SifaTimer.stop()`; restart only when `is_stopped() and stage == 0` | ✅ | Threshold matches the source ("most countries > 3 km/h"); **stricter than EBO legal minimum (20 km/h)** — didactic choice. A stage already started is not silently cancelled by slowing down (timer alone stops), which is consistent with "brake holds until re-armed". |
| S7 | Equipment condition / enablement | `SifaModule.gd:17-26` — `is_sifa_enabled = (not Root.EasyMode) and jSettings.get_sifa() and player != null`; setting `game/gameplay/sifa_enabled` toggled in UI (`src/addons/jean28518.jTools/jSettings/JSettings.gd:119,214-220`), default on (`:49`); tutorial forces it on (`src/Worlds/German-Safety-Tutorials/SafetyTutorialScript.gd:30`) | ✅ | Simulates "equipped vs not (EasyMode/AI)" rather than a per-cab legal mandate. EBO equipment rule itself → ⛔ N/A (simulator). |
| S8 | Daily functional check / continuous readiness check | No dedicated "self-test" feature; readiness is exercised by the SiFa tutorial scenario (F-GST-02) and the headless probe (`testing/probes/sifa_drive_probe.gd`) | ⛔ N/A / covered by testing | Real-world single-driver daily check; out of scope for a simulator but covered functionally by the tutorial. |
| S9 | Standards (DIN VDE 0119-207-5, UIC 641, AB-EBV) | — | ⛔ N/A | Referenced for documentation only (as cited by the source article). |

## Bonuses / extras found in the code (beyond the strict requirement)

* **Anti-race guard** `was_sifa_reset` (`SifaModule.gd:51,62,68,78`): a re-arm
  during the awaited `WarningTimer.timeout` cancels the escalation — matches the
  real behaviour "acknowledgement resets the cycle".
* **Acknowledgment sound** (`SifaModule.gd:47`, `jAudioManager` playing
  `click.ogg`) — driver feedback only.
* **Live debug overlay** (`SifaModule.tscn:22-104`,
  `src/Data/Scripts/Sifa_Debug_Monitor.gd`): timers, stage, reset flag,
  emergency-brake flag — used to validate the chain, not part of the spec.
* **Simulated "equipment per train"** via the generic `sifa_visual_hint` signal:
  `screen_speedometer.gd` shows the lamp on the speedometer HUD; other cabs can
  provide their own lamp.

## Deviations and limitations

1. **E1 — re-arm without controller-to-zero** (`SifaModule.gd:53`). The real
   spec conditions the release on releasing+re-operating the pedal *and* moving
   the traction controller to zero. The game releases on the button press alone
   (more permissive / easier to teach). If realism is desired, Sifa could
   require `player.command == 0` (or a controller zero transition) before
   `release_emergency_brakes()`.
2. **E2 — activation threshold 3 km/h vs 20 km/h (EBO)**. The game follows the
   general international practice (> 3 km/h) rather than the German legal
   minimum engagement speed. More sensitive than the law — acceptable, and
   needed for the tutorial to stay under train-protection context.
3. **E3 — pedal holding not modelled**. The game cannot detect "driver kept the
   pedal pressed without releasing"; the acknowledgement is the `SiFa` action.
   Equivalent for driving simulation; no dead-man mid-position case (SE) or
   at-standstill activation (NL) is simulated.
4. **Limit — only the German time-based variant**. Weg-Weg (AT), Zeit-Weg and
   Wachsamkeitskontrolle (CH), Sifa 86 (random 30–50 s), Swedish/NL variants are
   out of scope.

## Validation evidence

* **Headless probe** `testing/probes/sifa_drive_probe.gd` (3 phases: drive →
  escalate → re-arm), log `testing/results/probe_sifa_drive.log` — PROBE OK, exit 0.
* **Live graphical run** 2026-12-24: steps 0→6, escalation 1→2→3, re-arm ×2,
  "Félicitations, vous avez fini le tutoriel sur le Sifa.", `GAME EXIT 0`,
  0 SCRIPT ERROR (log `testing/results/game.log`).
