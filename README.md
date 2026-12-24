# Noctambre

Survie rogue-like en portrait, à un pouce. Carte infinie, horde sans fin, un roi à 15 minutes.

Chaque niveau donne un point à placer dans la Constellation, un arbre de 337 points à six côtés, un par sort. Un point reste caché tant qu'aucun de ses voisins n'est débloqué.

Les coffres des élites et des rois donnent du stuff, gardé d'une partie à l'autre : six emplacements, cinq raretés, douze pouvoirs légendaires.

Jouer : https://euqsawk.github.io/Noctambre/

## Travailler dessus

- Godot 4.7.2, rendu Compatibility.
- `scripts/donnees.gd` : sorts, voies, fusions, monstres. `scripts/arbre.gd` : la Constellation. `scripts/stuff.gd` : objets et raretés.
- Les planches de `textures/` sont dessinées par les shaders `bake_*`. Pour les refaire : `godot --path . --script outils/cuire.gd`.
- Partie automatique pour l'équilibrage : `godot --headless --path . -- --essai vite=1 duree=1300 graine=1`.
- Chaque envoi sur `main` reconstruit et publie le jeu.

Polices sous licence OFL (voir `fonts/LICENCES_OFL.txt`).
