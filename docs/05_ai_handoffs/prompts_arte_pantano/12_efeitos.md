# Pântano: Efeitos

> Só o que **falta** gerar. **Um bloco = uma imagem:** copie o bloco inteiro e cole. Antes de cada bloco está o que anexar.
> Salve em `assets/source/pantano/` com o nome do título e me avise. Regras, ordem e checklist: `../prompts_arte_pantano.md`.


A névoa, as poças e as ondas o jogo desenha em código. Só estes precisam de imagem.

### E1 Projéteis: `pantano_projeteis.png`

Nada para anexar.

```
STYLE GUIDE — "Ecos do Abismo", a 2D side-scrolling dark fantasy metroidvania. Area: THE ROTTING MARSH, a drowned academy of Oracles sunk into a bog, where young Oracles learned to edit memories and the most devoted tried it on themselves: where a memory was taken out, fungus grew.
Mood: stifling and pitiful: everything is damp, slow and half alive, and every monster was a student who wanted to get it right. Ruin, melancholy, mystery. NOT clean medieval fantasy, NOT cartoonish, NOT anime, NOT a cute mushroom forest.
Rendering: stylized hand-painted 2D game art, crisp readable silhouette, soft cel-like shading, subtle texture, clean edges suitable for a game sprite. No photorealism, no 3D render look.
Palette (base): desaturated moss-olive and peat brown (the dominant color of the area), cold grey academy stone, faded black, aged off-white paper and robes, worn gold only on old fittings. Accents only where asked: a sickly pale yellow-green for spores, spectral TEAL for echoes and parryable attacks, igneous ORANGE only for attacks that cannot be parried.
Lighting: neutral, even, from upper left.
Readability over detail. The silhouette must read clearly at small size in pure side view.

Paint 4 small game projectiles, each in its own 256x256 cell, left to right (total 1024x256), centered in the cell, pure side view, moving to the RIGHT:
1) the FUNGUS SPIT: a lumpy ball of yellow-green spores about 70 px wide with a glowing ORANGE rim (cannot be parried);
2) the KING'S SPORE BALL: the same kind of ball but bigger, about 110 px wide, orange rim;
3) the KING'S TEAL SPORE: a smooth round spore about 90 px wide glowing spectral TEAL (can be parried), a soft pale core;
4) a TORN PAGE flying like a blade: an off-white paper sheet about 120 px wide, edge-on and slightly curved, its leading edge glowing ORANGE.
No trails, no motion lines. Flat solid magenta (#FF00FF) background. No text.
```

### E2 A raiz do Rei: `pantano_raiz_tira.png`

4 quadros, no jogo: **uma vez** (1 = a marca no chão, segura; 2–4 = sobe). Nada para anexar.

```
STYLE GUIDE — "Ecos do Abismo", a 2D side-scrolling dark fantasy metroidvania. Area: THE ROTTING MARSH, a drowned academy of Oracles sunk into a bog, where young Oracles learned to edit memories and the most devoted tried it on themselves: where a memory was taken out, fungus grew.
Mood: stifling and pitiful: everything is damp, slow and half alive, and every monster was a student who wanted to get it right. Ruin, melancholy, mystery. NOT clean medieval fantasy, NOT cartoonish, NOT anime, NOT a cute mushroom forest.
Rendering: stylized hand-painted 2D game art, crisp readable silhouette, soft cel-like shading, subtle texture, clean edges suitable for a game sprite. No photorealism, no 3D render look.
Palette (base): desaturated moss-olive and peat brown (the dominant color of the area), cold grey academy stone, faded black, aged off-white paper and robes, worn gold only on old fittings. Accents only where asked: a sickly pale yellow-green for spores, spectral TEAL for echoes and parryable attacks, igneous ORANGE only for attacks that cannot be parried.
Lighting: neutral, even, from upper left.
Readability over detail. The silhouette must read clearly at small size in pure side view.

Create a horizontal sprite strip of 4 frames of a ROOT bursting out of the ground, pure side view:
Frame 1: only a small mound of cracked mud with a faint TEAL glow in the cracks (the warning mark on the floor).
Frame 2: the tip of a thick twisted root breaking out, mud flying.
Frame 3: the root at full height, about 260 px tall, twisted, dark brown with pale fungus, its tip glowing TEAL.
Frame 4: the root starting to sink back, cracking.
FRAME RULES: exactly 4 frames, each 256x384 (strip total 1024x384), left to right with no gaps. The ground line is 30 px above the bottom edge in every frame and the root grows from its center. Flat solid magenta (#FF00FF) background. No text, no frame numbers, no motion lines.
```
