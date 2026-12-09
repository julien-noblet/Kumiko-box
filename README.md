# Coffret Kumiko Kiribako pour Gabarits Sashiko (Zéro charnière, sans supports)

Boîte cadeau paramétrable en OpenSCAD pour ranger des gabarits de Sashiko (`120×120 mm` par défaut), conçue pour une **impression facile, rapide et solide en couches de 0,2 mm sans aucun support** sur **Prusa CORE One** (plateau 250×220 mm).

## Caractéristiques

- **Zéro charnière qui dépasse** : design épuré style coffret japonais *Kiribako*, avec couvercle amovible aimanté (guidé par 2 pions coniques) et façade avant amovible aimantée pour glisser les gabarits à plat.
- **Impression 100 % à plat sans supports** en 3 pièces (`render_part` : `"base"`, `"front"`, `"lid"`).
- **Motif Kumiko Asanoha** et textes **"刺し子 / さしこ"** + **"乃衣美 / ノエミ"** entièrement paramétrables.

## Astuce bicolore (PrusaSlicer)

Sur les pièces `"front"` et `"lid"`, ajoutez un **changement de couleur (M600) à `Z = 2,20 mm`** : le fond reste dans la couleur principale (ex. bois foncé/noir) et tout le motif Kumiko + `"刺し子 / さしこ"` ressort dans la couleur d'accent (ex. doré/crème).

## Assemblage et verrouillage

1. Collez les aimants `Ø8×2 mm` (ou `Ø6×2 mm` en réglant `magnet_d = 6.2`) dans leurs poches (4 paires pour le couvercle, 2 paires pour la façade avant — vérifiez la polarité avant collage).
2. **Façade avant à goupilles rondes (tétines)** : insérez les 3 tétines cylindriques situées sous la façade avant dans les 3 trous du seuil du corps ; les aimants `Ø8×2 mm` du haut la plaquent contre les plots d'angle, et le couvercle posé par-dessus l'empêche de se soulever.
3. Posez le couvercle sur ses 2 pions coniques arrière.
