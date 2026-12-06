# Coffret Kumiko Print-in-Place pour Gabarits Sashiko

Boîte cadeau paramétrable en OpenSCAD pour ranger des gabarits de Sashiko (120×120 mm par défaut), optimisée pour une impression **Print-in-Place sans supports** sur **Prusa CORE One** (plateau 250×220 mm).

## Structure du projet

- [kumiko_sashiko_box.scad](kumiko_sashiko_box.scad) — Fichier principal paramétrable (dimensions, hauteur de pile, choix du système de fermeture, mode impression / aperçu).
- [lib/kumiko_asanoha.scad](lib/kumiko_asanoha.scad) — Générateur de motif **Kumiko Asanoha** (feuille de chanvre) en bas-relief et gravure.
- [lib/pip_hinge.scad](lib/pip_hinge.scad) — Charnière captive biconique Print-in-Place sans supports.
- `closures/` — 3 modules de fermeture interchangeables via le paramètre `closure_type` :
  - [closures/snap_fit.scad](closures/snap_fit.scad) (`"snap"`) : Clips et ergots souples 100 % imprimés + onglets de préhension.
  - [closures/magnets.scad](closures/magnets.scad) (`"magnet"`) : Poches pour aimants néodymes (Ø6×2 mm par défaut).
  - [closures/rotary_latch.scad](closures/rotary_latch.scad) (`"latch"`) : Loquet rotatif japonais encastré Print-in-Place.

## Paramètres recommandés (PrusaSlicer / CORE One)

- **Buse** : 0.4 mm
- **Hauteur de couche** : 0.20 mm (Structural ou Speed)
- **Matériau** : PLA, PLA mat (très joli pour le style bois/papier japonais) ou PETG
- **Supports** : **Aucun** (`print_layout = true`)
- **Remplissage** : 15 % Gyroid, 3 périmètres
- **Empreinte sur plateau** : ~130 × 170 mm (hauteur ~100 mm)

## Première mise en mouvement après impression

1. Laissez refroidir complètement le plateau avant de décoller la boîte.
2. Actionnez doucement les deux vantaux supérieurs et la façade avant pour libérer les charnières captives.
3. Si vous utilisez `closure_type = "latch"`, tournez délicatement le loquet rotatif encastré sur la façade avant.
