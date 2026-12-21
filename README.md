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

Fork de démonstration/expérimentation de Libre Train Sim (simulateur de conduite ferroviaire sous Godot, licence GPLv3). L'objectif de développement actuel du fork est la **migration du moteur Godot 3.6 vers Godot 4.7** puis la mise en place d'une chaîne de validation reproductible.

### Structure

- `src/` — projet Godot (config `project.godot`, scènes `.tscn`, scripts `.gd`, ressources).
  - `src/Data/Scripts/` — logique de jeu (`Player.gd`, `Rail.gd`, `Wagon.gd`, singletons `Math`/`Root`/`ContentLoader`…).
  - `src/Editor/` — éditeur de voie intégré (8 000+ lignes GDScript).
  - `src/Trains/JFR1/` — unique train suivi (l'exclusion Git des autres trains/worlds est volontaire, voir `.gitignore`).
  - `src/addons/` — plugins Godot tiers (jTools, controller_icons, debug_draw…).
- `Documentation/` — documentation de modding (fichier Markdown + PDF).
- `.github/workflows/export.yml` — CI d'export (Windows/Linux/macOS).

### État

- Branche `master`, dépôt à jour avec l'amont : 985 commits, HEAD = amont Godot **3.6.3** ; aucun commit propre au fork.
- Working tree : **migration partielle vers Godot 4.7** — 682 fichiers modifiés, tous sur la couche d'import (`project.godot` en `config_version=5`, ~667 `.import` régénérés : `StreamTexture` → `CompressedTexture2D` + UID) ; **aucun script (`.gd`) ni scène (`.tscn`) migré**.
- Code : 183 scripts / ~20 800 lignes, 147 scènes, tous en syntaxe Godot 3. **Validation Godot 4.7.2 (headless, Flatpak) mesurée : 160/183 scripts échouent à la compilation** (24 OK) — ~523 erreurs : mots-clés `export`/`onready`/`tool`/`yield` (~110), API renommées (`DirAccess`, `path_join()`, `rad_to_deg()`…), `connect()` en `Callable`, types supprimés (`Spatial`, `Sprite`, `SpatialMaterial`), et en cascade les autoloads/enums (`Math`, `Root`, `Log`) — le jeu **ne démarre pas**, la scène principale ne se charge pas.
- CI toujours épinglée à Godot **3.6.3** → incohérente avec le projet migré ; **aucune suite de tests** ; Godot **4.7.2 détecté** sur la machine (Flatpak `org.godotengine.Godot`, headless OK) — validation automatisée possible.
- Hygiène Git : `src/.godot/` non ignoré, 187 fichiers `.uid` non suivis (à committer, requis Godot 4.4+).
