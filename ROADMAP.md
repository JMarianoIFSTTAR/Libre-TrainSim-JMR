# ROADMAP

Perspectives d'évolution du fork JMR de Libre Train Sim (Godot 4.7).

## 1. Fiabilisation de la validation continue

- R1 — Faire de la validation (suite gdUnit4, probe headless, smoke de lancement réel sous Vulkan/Mesa Nix) un passage bloquant sur `master` et sur chaque PR, sur Linux et Windows. Justification : le portail de test est opérationnel en local ; le verrou doit être appliqué côté CI pour qu'aucune fusion ne puisse régresser silencieusement.
- R2 — Automatiser une passe de non-régression visuelle (lancement fenêtré, rendu matériel Vulkan) reproductible depuis un script versionné plutôt que des commandes inline. Justification : le lancement réel a révélé des erreurs invisibles en headless (`InputEventMouseMotion.speed`) ; seul un scénario fenêtré documenté permet de les rattraper tôt.

## 2. Qualité du code et traçabilité

- R3 — Étendre la traçabilité amont/aval (spécification ↔ code ↔ test) aux modules critiques de conduite, vérifiable par exécution du moteur de test. Justification : les modules `Player`/`Rail`/`PZB`/`SiFa` relèvent de la sécurité ferroviaire ; un comportement sans test ne doit pas être considéré comme validé.
- R4 — Garantir la parité de comportement entre le rendu fenêtré et le headless par une validation dédiée (capture d'états de conduite identiques, absence d'erreurs propres au rendu). Justification : des erreurs invisibles en headless ont été révélées par le lancement fenêtré ; la parité doit devenir un critère de validation systématique.

## 3. Hygiène du dépôt et pérennité

- R5 — Définir une politique explicite des fichiers régénérables (PNG extraits des `.gltf`, `.import` de polices, sidecars orphelins) : script de régénération versionné ou suivi Git assumé, avec documentation. Justification : 86 fichiers untracked et 3 sidecars orphelins rendent l'état du dépôt opaque pour un nouveau contributeur.
- R6 — Garantir la reproductibilité de la chaîne Godot en environnement non-NixOS (binaire Nix + drivers Mesa du store) par un script de lancement unique et documenté. Justification : le lancement dépend aujourd'hui d'un chemin en dur vers le store Nix ; il faut le résoudre à la volée et le figer dans `testing/` ou un script racine.

## 4. Contenu et documentation

- R7 — Maintenir la documentation interne sur Godot 4 (chemins d'éditeur, terminologie, procédure de build/run) pour rester exploitable par les contributeurs. Justification : `Documentation/` référence encore des chemins et une terminologie Godot 3.
- R8 — Enrichir le fork avec des contenus de démonstration (trains, worlds, tutoriels de sécurité ferroviaire) une fois la conduite fiabilisée. Justification : le fork n'apporte pour l'instant aucun contenu propre au-delà des apprentissages de migration.

## 5. Portage mobile

- R9 — Finaliser le support Android après stabilisation desktop (rendu, auto-échelle des fonts, presets d'export 4.7). Justification : l'amont vise Linux/Mac/Windows/Android ; le fork doit conserver cette cible pour rester aligné sur la trajectoire du projet amont.
