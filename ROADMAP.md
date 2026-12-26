# ROADMAP

Evolution outlook for the JMR fork of Libre Train Sim (Godot 4.7).

## 1. Continuous-validation reliability

- R1 — Make validation (gdUnit4 suite, headless probes, real windowed boot smoke under Vulkan/Mesa Nix) a blocking gate on `master` and on every PR, on Linux and Windows. Justification: the execution portal is fully operational locally (77/77 gdUnit4 tests, deep probe, fiche runs), but gdUnit4 is not yet wired into CI; the lock must be enforced so no merge can silently regress.
- R2 — Automate a reproducible visual non-regression pass (windowed launch, hardware Vulkan) driven by a versioned script instead of inline commands. Justification: the real windowed launch revealed errors invisible in headless mode (`InputEventMouseMotion.speed`); `run_game.sh` reduces the manual setup, but the visual regression pass itself is still a manual fiche procedure.

## 2. Code quality and traceability

- R3 — Extend upstream/downstream traceability (specification ↔ code ↔ test) to the critical driving modules, verifiable by running the test engine. Justification: a spec-to-code traceability matrix exists for SiFa (`Documentation/Sifa/traceability.md`); the `Player`/`Rail`/`PZB`/`SiFa` modules are railway-safety relevant and behaviour without a test must not be considered validated.
- R4 — Guarantee behavioural parity between windowed rendering and headless mode through a dedicated validation (identical driving-state captures, absence of render-specific errors). Justification: errors invisible in headless mode were revealed by the windowed launch; parity must become a systematic validation criterion.

## 3. Repository hygiene and sustainability

- R5 — Define an explicit policy for regenerable files (PNGs extracted from the `.gltf` files, font `.import` sidecars, orphan sidecars): a versioned regeneration script or an accepted Git-tracking decision, with documentation. Justification: 4 orphan `.import` sidecars and the regenerable PNGs make the repository state opaque for a new contributor.

## 4. Content and documentation

- R7 — Keep the internal documentation aligned on Godot 4 (editor paths, terminology, build/run procedure) so it stays usable by contributors. Justification: most of `Documentation/` is now aligned (`AnimationSystem.md`, `LibreTrainSim_Trains.md`, `Documentation/Sifa/`); the launch/build procedure is pinned by the flake and documented in the README, only residual 3.x wording remains in the modding docs.
- R8 — Enrich the fork with demonstration content (trains, worlds, railway-safety tutorials) once driving is reliable. Justification: beyond the validated SiFa/PZB tutorials and migration learnings, the fork still ships no own content.
- R10 — Keep the user documentation (`USER_GUIDE.md`) aligned with the fiche-based validation chain and grow it as demonstration content ships. Justification: the fork now includes a consolidated user manual; as a usage contract it must stay consistent with the fiches (`testing/fiches/`) and with the content additions planned in R8.

## 5. Mobile port

- R9 — Finalize Android support after desktop stabilization (rendering, font autoscaling, 4.7 export presets). Justification: upstream targets Linux/Mac/Windows/Android; the fork must keep that target to stay aligned with the upstream trajectory.
