# Prompt de arte — Golpe pesado do Eco-Vagante (opcional)

**Status:** o golpe pesado já funciona no jogo com os quadros do golpe leve: o 1º quadro (espada
erguida no ombro) fica parado no preparo, o corpo acende em teal e sai um corte 1,55× maior.
Esta tira dá ao golpe uma animação própria. Quando ela existir, eu corto e ponho na folha do player
(linha `attack_heavy`, no lugar da animação montada em código).

Anexe `assets/source/ecovagante_referencia_01.jpg` e `assets/source/ecovagante_attack_tira.jpg`
(para a escala, a espada e o traço baterem com o golpe leve).

```
STYLE GUIDE — "Ecos do Abismo", a 2D side-scrolling dark fantasy metroidvania.
Mood: ruin, melancholy, mystery, corrupted spirituality. NOT clean medieval fantasy, NOT cartoonish, NOT anime.
Rendering: stylized hand-painted 2D game art, crisp readable silhouette, soft cel-like shading, subtle texture, clean edges suitable for a game sprite. No photorealism, no 3D render look.
Palette (base): cold greys, faded black, aged off-white, worn gold, dark mineral brown.
Accent: spectral teal (#3FE0D0-ish) for the eyes, chest rune and sword edge.
Lighting: neutral, even, from upper left. No dramatic background lighting.
Readability over detail. The silhouette must read clearly at small size in pure side view.

Using the attached character reference sheet and the attached light attack strip (same scale and sword), create a horizontal sprite strip of 6 frames of the character doing a HEAVY TWO-HANDED SWORD STRIKE, pure side view facing RIGHT.
Frame 1: wind-up start: both hands on the hilt, sword pulled back over the right shoulder, body turning away, knees bent.
Frame 2: full wind-up: sword raised high behind the head, back arched, weight on the back foot, the blade edge glowing teal brighter.
Frame 3: the swing: a big horizontal arc in front of the body, front foot stepping forward, cloak flying back.
Frame 4: impact: sword fully extended forward at chest height, body leaning in, both arms straight.
Frame 5: follow-through: sword continues down and forward, tip near the ground in front, body low.
Frame 6: recovery: pulling the sword back up, returning toward the idle stance.
Frames 512x512 each, left to right, no gaps (total 3072x512). Standing character about 400 px tall; the ground line is the same in every frame. No slash effect or motion trail (the game draws its own). Flat solid magenta (#FF00FF) background. No ground shadow, no text, no frame borders.
```
Salvar: `assets/source/ecovagante_golpe_pesado_tira.png`.
