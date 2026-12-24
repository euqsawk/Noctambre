# Noctambre

Survie rogue-like en portrait, à un pouce. Carte infinie, horde sans fin, un roi à 15 minutes.

Chaque sort a quatre voies : tu en choisis deux, et deux voies au rang 3 s'unissent en une fusion. Six sorts, 24 voies, 36 fusions.

Jouer : https://euqsawk.github.io/Noctambre/

## Travailler dessus

- Godot 4.7.2, rendu Compatibility.
- `scripts/donnees.gd` contient tous les réglages : sorts, voies, fusions, talents, monstres.
- Les planches de `textures/` sont dessinées par les shaders `bake_*`. Pour les refaire : `godot --path . --script outils/cuire.gd`.
- Partie automatique pour l'équilibrage : `godot --headless --path . -- --essai vite=1 duree=1300 graine=1`.
- Chaque envoi sur `main` reconstruit et publie le jeu.

Polices sous licence OFL (voir `fonts/LICENCES_OFL.txt`).
