# Pântano: Fundo de fora (o livro de pedra)

> Só o que **falta** gerar. **Um bloco = uma imagem:** copie o bloco inteiro e cole. Antes de cada bloco está o que anexar.
> Salve em `assets/source/pantano/` com o nome do título e me avise. Regras, ordem e checklist: `../prompts_arte_pantano.md`.


O brejo é baixo e fechado de névoa: pouca luz do céu, muita umidade. **O gigante da área é um livro de pedra aberto**,
do tamanho de um monte, afundado até a metade, com cogumelos entre as páginas (diretrizes 1.22). Ele aparece **ao longe**
(C1) e mais **perto** (C2), para o jogador reconhecer o Pântano só de olhar.

| Camada | Anda com a câmera | O que tem |
|---|---|---|
| C0 Céu | não anda | céu baixo, cinza-esverdeado, névoa |
| C1 Muito longe | 5% | a silhueta pálida do **livro de pedra** e a torre da academia, na névoa |
| C2 Longe | 15% | o **livro de pedra** maior, com cogumelos entre as páginas; a academia afundada |
| C3 Meio | 30% | árvores mortas, arcos da academia afundados, juncos |
| C4 Perto | 60% | raízes e troncos escuros, cogumelos grandes |
| C5 Frente | 125% | 3 silhuetas quase pretas (juncos, raiz, chapéu de cogumelo) |

**Passo a passo:** gere na ordem **C1 → C2 → C3 → C4 → C0 → C5**, na **mesma conversa**. Anexe na C1
`assets/source/santuario/fundo_c1_muito_longe.jpg` (o mesmo mundo, visto dali). **C0 sem magenta**; **C1 a C5 em
magenta**. Tamanho **1920 × 1080**. Quanto mais longe, mais clara e menos contrastada; nada em C3 e C4 pode parecer
chão que dá para pisar. **Todas repetem na horizontal** (as bordas da esquerda e da direita se continuam).

### C1 Muito longe: `pantano_fundo_c1_muito_longe.png`

Anexe: `assets/source/santuario/fundo_c1_muito_longe.jpg`.

```
STYLE GUIDE — "Ecos do Abismo", a 2D side-scrolling dark fantasy metroidvania. Area: THE ROTTING MARSH, a drowned academy of Oracles sunk into a bog, where young Oracles learned to edit memories and the most devoted tried it on themselves: where a memory was taken out, fungus grew.
Mood: stifling and pitiful: everything is damp, slow and half alive, and every monster was a student who wanted to get it right. Ruin, melancholy, mystery. NOT clean medieval fantasy, NOT cartoonish, NOT anime, NOT a cute mushroom forest.
Rendering: stylized hand-painted 2D illustration, soft painterly shading, clean readable shapes, thin dark outline on the edges that touch the air. No photorealism, no 3D render look, no pixel art.
Palette (base): desaturated moss-olive and peat brown (the dominant color of the area), cold grey academy stone, faded black, aged off-white paper and robes, worn gold only on old fittings. Accents only where asked: a sickly pale yellow-green for spores, spectral TEAL for echoes and parryable attacks, igneous ORANGE only for attacks that cannot be parried.
Lighting: damp, diffuse, greenish-grey daylight filtered through mist, from the upper left. Seen exactly from the side (no perspective, no top view).

Paint the FARTHEST PARALLAX LAYER for a side-scrolling game: across a flat misty marsh, the pale silhouette of a GIGANTIC OPEN STONE BOOK, as big as a hill, sunk halfway into the bog at a tilt, its two stone pages rising like cliffs; beside it, far away, the thin silhouette of an academy tower leaning to one side. Very pale grey-green, almost the color of the sky, very low contrast, soft edges.
Composition: everything in the lower 45% of the image. The bottom 10% is a continuous pale band touching both side edges.
SEAMLESS HORIZONTAL TILE: the left and right edges must continue each other exactly.
No characters. 1920x1080. Flat solid magenta (#FF00FF) everywhere else. No text, no border.
```

### C2 Longe: o livro de pedra: `pantano_fundo_c2_livro.png`

Anexe: as camadas já aprovadas.

```
STYLE GUIDE — "Ecos do Abismo", a 2D side-scrolling dark fantasy metroidvania. Area: THE ROTTING MARSH, a drowned academy of Oracles sunk into a bog, where young Oracles learned to edit memories and the most devoted tried it on themselves: where a memory was taken out, fungus grew.
Mood: stifling and pitiful: everything is damp, slow and half alive, and every monster was a student who wanted to get it right. Ruin, melancholy, mystery. NOT clean medieval fantasy, NOT cartoonish, NOT anime, NOT a cute mushroom forest.
Rendering: stylized hand-painted 2D illustration, soft painterly shading, clean readable shapes, thin dark outline on the edges that touch the air. No photorealism, no 3D render look, no pixel art.
Palette (base): desaturated moss-olive and peat brown (the dominant color of the area), cold grey academy stone, faded black, aged off-white paper and robes, worn gold only on old fittings. Accents only where asked: a sickly pale yellow-green for spores, spectral TEAL for echoes and parryable attacks, igneous ORANGE only for attacks that cannot be parried.
Lighting: damp, diffuse, greenish-grey daylight filtered through mist, from the upper left. Seen exactly from the side (no perspective, no top view).

Paint a FAR PARALLAX LAYER: the GIGANTIC OPEN STONE BOOK seen closer: two huge stone pages rising out of the bog like a broken hill, carved lines of text worn smooth (illegible, no real letters), clusters of pale mushrooms and moss growing between the pages, a few dead trees at its foot. Pale grey-green, low contrast, misty. Only ONE book in the image, off-center.
Composition: everything in the lower 60% of the image. The bottom 10% is a continuous pale band touching both side edges.
SEAMLESS HORIZONTAL TILE: the left and right edges must continue each other exactly.
No characters. 1920x1080. Flat solid magenta (#FF00FF) everywhere else. No text, no border.
```

### C3 Meio: `pantano_fundo_c3_meio.png`

Anexe: as camadas já aprovadas.

```
STYLE GUIDE — "Ecos do Abismo", a 2D side-scrolling dark fantasy metroidvania. Area: THE ROTTING MARSH, a drowned academy of Oracles sunk into a bog, where young Oracles learned to edit memories and the most devoted tried it on themselves: where a memory was taken out, fungus grew.
Mood: stifling and pitiful: everything is damp, slow and half alive, and every monster was a student who wanted to get it right. Ruin, melancholy, mystery. NOT clean medieval fantasy, NOT cartoonish, NOT anime, NOT a cute mushroom forest.
Rendering: stylized hand-painted 2D illustration, soft painterly shading, clean readable shapes, thin dark outline on the edges that touch the air. No photorealism, no 3D render look, no pixel art.
Palette (base): desaturated moss-olive and peat brown (the dominant color of the area), cold grey academy stone, faded black, aged off-white paper and robes, worn gold only on old fittings. Accents only where asked: a sickly pale yellow-green for spores, spectral TEAL for echoes and parryable attacks, igneous ORANGE only for attacks that cannot be parried.
Lighting: damp, diffuse, greenish-grey daylight filtered through mist, from the upper left. Seen exactly from the side (no perspective, no top view).

Paint a MIDDLE PARALLAX LAYER: sunken arches and broken columns of a stone academy half under the bog, dead trees with hanging moss, tall reeds. Muted olive and grey, medium contrast, slightly misty. No flat horizontal surfaces that look like platforms.
Composition: everything in the lower 70% of the image, the bottom edge fully covered.
SEAMLESS HORIZONTAL TILE: the left and right edges must continue each other exactly.
No characters. 1920x1080. Flat solid magenta (#FF00FF) everywhere else. No text, no border.
```

### C4 Perto: `pantano_fundo_c4_perto.png`

Anexe: as camadas já aprovadas.

```
STYLE GUIDE — "Ecos do Abismo", a 2D side-scrolling dark fantasy metroidvania. Area: THE ROTTING MARSH, a drowned academy of Oracles sunk into a bog, where young Oracles learned to edit memories and the most devoted tried it on themselves: where a memory was taken out, fungus grew.
Mood: stifling and pitiful: everything is damp, slow and half alive, and every monster was a student who wanted to get it right. Ruin, melancholy, mystery. NOT clean medieval fantasy, NOT cartoonish, NOT anime, NOT a cute mushroom forest.
Rendering: stylized hand-painted 2D illustration, soft painterly shading, clean readable shapes, thin dark outline on the edges that touch the air. No photorealism, no 3D render look, no pixel art.
Palette (base): desaturated moss-olive and peat brown (the dominant color of the area), cold grey academy stone, faded black, aged off-white paper and robes, worn gold only on old fittings. Accents only where asked: a sickly pale yellow-green for spores, spectral TEAL for echoes and parryable attacks, igneous ORANGE only for attacks that cannot be parried.
Lighting: damp, diffuse, greenish-grey daylight filtered through mist, from the upper left. Seen exactly from the side (no perspective, no top view).

Paint a NEAR PARALLAX LAYER: dark twisted roots, leaning dead trunks and a few big shelf mushrooms, dark peat-brown and olive, almost no detail in the shadows. No flat horizontal surfaces that look like platforms.
Composition: everything in the lower 60% of the image, the bottom edge fully covered.
SEAMLESS HORIZONTAL TILE: the left and right edges must continue each other exactly.
No characters. 1920x1080. Flat solid magenta (#FF00FF) everywhere else. No text, no border.
```

### C0 Céu: `pantano_fundo_c0_ceu.png`

Anexe as camadas já aprovadas.

```
STYLE GUIDE — "Ecos do Abismo", a 2D side-scrolling dark fantasy metroidvania. Area: THE ROTTING MARSH, a drowned academy of Oracles sunk into a bog, where young Oracles learned to edit memories and the most devoted tried it on themselves: where a memory was taken out, fungus grew.
Mood: stifling and pitiful: everything is damp, slow and half alive, and every monster was a student who wanted to get it right. Ruin, melancholy, mystery. NOT clean medieval fantasy, NOT cartoonish, NOT anime, NOT a cute mushroom forest.
Rendering: stylized hand-painted 2D illustration, soft painterly shading, clean readable shapes, thin dark outline on the edges that touch the air. No photorealism, no 3D render look, no pixel art.
Palette (base): desaturated moss-olive and peat brown (the dominant color of the area), cold grey academy stone, faded black, aged off-white paper and robes, worn gold only on old fittings. Accents only where asked: a sickly pale yellow-green for spores, spectral TEAL for echoes and parryable attacks, igneous ORANGE only for attacks that cannot be parried.
Lighting: damp, diffuse, greenish-grey daylight filtered through mist, from the upper left. Seen exactly from the side (no perspective, no top view).

Paint the SKY LAYER (the very back): a low, heavy sky over a marsh, grey-green clouds and thick mist, a faint pale light behind the clouds near the top. No ground, no objects. Soft gradient, lighter near the bottom where the mist is. SEAMLESS HORIZONTAL TILE. 1920x1080, filling the whole image (no magenta). No text, no border.
```

### C5 Frente: `pantano_fundo_c5_frente.png`

Anexe as camadas já aprovadas.

```
STYLE GUIDE — "Ecos do Abismo", a 2D side-scrolling dark fantasy metroidvania. Area: THE ROTTING MARSH, a drowned academy of Oracles sunk into a bog, where young Oracles learned to edit memories and the most devoted tried it on themselves: where a memory was taken out, fungus grew.
Mood: stifling and pitiful: everything is damp, slow and half alive, and every monster was a student who wanted to get it right. Ruin, melancholy, mystery. NOT clean medieval fantasy, NOT cartoonish, NOT anime, NOT a cute mushroom forest.
Rendering: stylized hand-painted 2D illustration, soft painterly shading, clean readable shapes, thin dark outline on the edges that touch the air. No photorealism, no 3D render look, no pixel art.
Palette (base): desaturated moss-olive and peat brown (the dominant color of the area), cold grey academy stone, faded black, aged off-white paper and robes, worn gold only on old fittings. Accents only where asked: a sickly pale yellow-green for spores, spectral TEAL for echoes and parryable attacks, igneous ORANGE only for attacks that cannot be parried.
Lighting: damp, diffuse, greenish-grey daylight filtered through mist, from the upper left. Seen exactly from the side (no perspective, no top view).

Paint the FOREGROUND LAYER that passes in front of the player: three separate almost-black silhouettes spaced across the image, touching the bottom edge: a clump of tall reeds, a curved hanging root, and one big mushroom cap on a thin stalk. Very dark, soft edges, no detail. SEAMLESS HORIZONTAL TILE. 1920x1080. Flat solid magenta (#FF00FF) everywhere else. No text, no border.
```
