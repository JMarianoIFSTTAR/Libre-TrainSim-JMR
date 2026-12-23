# Libre-TrainSim-JMR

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
- Google Play: <https://play.google.com/store/apps/details?id=org.godotengine.libretrainsim>
- Flathub: <https://flathub.org/apps/details/org.libretrainsim.Libre-TrainSim>
- Discord: <https://discord.gg/AQdAtZZ>

---

## Développement (fork JMR)

### Objet

Fork de démonstration/expérimentation de Libre Train Sim (simulateur de conduite ferroviaire sous Godot, licence GPLv3). L'objectif du fork est de **porter le jeu de Godot 3.6 vers Godot 4.7** et de mettre en place une chaîne de validation reproductible (tests unitaires gdUnit4, probe headless de chargement du monde, CI).

### Structure

- `src/` — projet Godot (config `project.godot` en `config_version=5`, scènes `.tscn`, scripts `.gd`, ressources).
  - `src/Data/Scripts/` — logique de jeu (`Player.gd`, `Rail.gd`, `Wagon.gd`, singletons `Math`/`Root`/`ContentLoader`…), migrée Godot 4.
  - `src/Editor/` — éditeur de voie intégré (8 000+ lignes GDScript).
  - `src/Trains/JFR1/` — unique train suivi (l'exclusion Git des autres trains/worlds est volontaire, voir `.gitignore`).
  - `src/addons/` — plugins Godot tiers (jTools, controller_icons, gdUnit4, debug_draw…), y compris la suite de tests gdUnit4.
  - `src/tests/` — fichiers de test gdUnit4 (3 fichiers, 29 cas) ; **doivent rester dans `res://` pour être exécutés par gdUnit4**.
- `testing/` — portail d'exécution : `run_tests.sh` (gdUnit4), `run_probe.sh` (probe monde complet), `probes/` (probe versionné), `results/` (rapports générés, ignorés par Git).
- `.github/workflows/` — `validate.yml` (import headless + scan de tous les `.gd` + boot smoke de la scène principale sur Godot 4.7.2) et `export.yml` (exports Windows/Linux sur Godot 4.7.2).
- `Documentation/` — documentation de modding (Markdown + PDF), à rafraîchir (terminologie/chemins Godot 3).

### État

- **Branche `master`, 29 commits locaux non poussés** (dont migration, fixes runtime, portail de tests).
- **Migration Godot 4.7 achevée et validée** : 186 scripts / ~21 000 lignes, 163 scènes, 740 sidecars `.import` au format Godot 4 (`.ctex`, UID).
  - Lancement réel fenêtré (menu → monde) : **0 SCRIPT ERROR** ; rendu matériel Vulkan (Intel UHD 630 / Mesa ANV) via l'environnement Nix.
  - Probe headless (`testing/run_probe.sh`) : monde Tutorials + scénario Free Driving chargés, train spawné, 900 frames de physique sans erreur.
  - Suite gdUnit4 (`testing/run_tests.sh`) : **29 tests, 0 erreur, 0 échec**.
- **Rendus restants (hors périmètre migration)** : avertissement unique de fallback d'image (2 mondes Tutorial sans `screenshot.png`), 3 sidecars `.import` orphelins (fichier source absent), conflit de bindings `SiFa`/`map_center_player` sur Espace.
- **Hygiène Git** : `src/.godot/` et `*.uid` ignorés ; 86 fichiers untracked régénérables (PNG extraits des `.gltf`, `.import` de polices) laissés hors dépôt à dessein.

### Lancement (Nix)

Le binaire Godot Nix ne voit pas les drivers GPU du système (non-NixOS) ; il faut fournir Mesa du store Nix :

```bash
cd src && nix shell nixpkgs#godot_4 nixpkgs#mesa nixpkgs#vulkan-loader -c bash -c '
  MESA=$(nix build nixpkgs#mesa --no-link --print-out-paths 2>/dev/null)
  VK_ICD_FILENAMES=$MESA/share/vulkan/icd.d/intel_icd.x86_64.json \
  LD_LIBRARY_PATH=$MESA/lib \
  godot --path .'
```

Première importation : `nix shell nixpkgs#godot_4 -c godot --headless --path src --import`.
