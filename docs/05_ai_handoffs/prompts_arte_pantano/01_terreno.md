# Pântano: Terreno (o chão natural)

> Só o que **falta** gerar. **Um bloco = uma imagem:** copie o bloco inteiro e cole. Antes de cada bloco está o que anexar.
> Salve em `assets/source/pantano/` com o nome do título e me avise. Regras, ordem e checklist: `../prompts_arte_pantano.md`.


Mesmo processo da Vila e do Santuário: a IA recebe o **molde** e pinta as peças já encaixando. Mesmos moldes; só muda
o material. **Não anexe os arquivos `_guia`.**

**O chão do Pântano é NATURAL** (dev, 24/12): turfa, raízes, musgo e lodo, sem blocos, lajes nem tijolos. A 1ª T1 saiu
com a alvenaria das Ruínas e repetia o chão das outras áreas. A academia afundada aparece nas **peças** e nos **fundos**
(arcos, estantes, a fonte, o trono), nunca no chão que se pisa. No máximo uma pedra solta, redonda e meio enterrada.

### T1 Todas as junções (a principal): `pantano_terreno_01.png`

**Refazer (24/12, dev).** A 1ª saiu com blocos de pedra, a mesma alvenaria das Ruínas e das outras áreas. O chão do Pântano é **natural**: turfa, raízes, musgo e lodo, sem tijolo nem laje. A antiga ficou em `pantano_terreno_01.png`: salve a nova por cima, com o mesmo nome.

Anexe, nesta ordem: 1) `assets/source/moldes/molde_terreno_01.png` 2) `assets/source/cavernas/cavernas_terreno_01.jpg`
(só como exemplo de material **natural** pintado num molde; o molde dela é outro e as cores e cristais não entram).

```
STYLE GUIDE — "Ecos do Abismo", a 2D side-scrolling dark fantasy metroidvania. Area: THE ROTTING MARSH, a drowned academy of Oracles sunk into a bog, where young Oracles learned to edit memories and the most devoted tried it on themselves: where a memory was taken out, fungus grew.
Mood: stifling and pitiful: everything is damp, slow and half alive, and every monster was a student who wanted to get it right. Ruin, melancholy, mystery. NOT clean medieval fantasy, NOT cartoonish, NOT anime, NOT a cute mushroom forest.
Rendering: stylized hand-painted 2D illustration, soft painterly shading, clean readable shapes, thin dark outline on the edges that touch the air. No photorealism, no 3D render look, no pixel art.
Palette (base): desaturated moss-olive and peat brown (the dominant color of the area), cold grey academy stone, faded black, aged off-white paper and robes, worn gold only on old fittings. Accents only where asked: a sickly pale yellow-green for spores, spectral TEAL for echoes and parryable attacks, igneous ORANGE only for attacks that cannot be parried.
Lighting: damp, diffuse, greenish-grey daylight filtered through mist, from the upper left. Seen exactly from the side (no perspective, no top view).

I am attaching 2 images:
- IMAGE 1 is a LAYOUT MASK for a side-view game terrain. Grey = solid ground. Magenta = empty air.
- IMAGE 2 is only an EXAMPLE of a natural ground material painted on another mask for another level: see how a natural material wraps every shape, with a thick cap on the tops and the faces fitting around the corners. Do NOT copy its shapes, its colors or its crystals.

Task: paint IMAGE 1, filling every grey area with the natural ground of the marsh described below.
Every grey shape must stay exactly where it is, with exactly the same size and outline. Do not add, remove, move or resize anything. The magenta stays perfectly flat #FF00FF, with no shadow, glow or texture on it.

The ground is NATURAL bog earth, NOT masonry: absolutely no bricks, no cut blocks, no flagstones, no tiles, no carved stone, no grid pattern of any kind.
Floor, wall and ceiling must look clearly DIFFERENT:
- FLOOR (the top surface of every shape, where a character walks): a thick cap of dark wet PEAT EARTH, packed and slightly lumpy, covered by a mat of flat olive moss and short wet grass, with a few small pale mushrooms and fallen dead leaves. Peat brown and moss olive. The top line is straight and level overall (small soft bumps of a few pixels are fine), exactly at the top of the grey shape.
- WALLS (the left and right sides of every shape): a cut bank of layered peat and dark mud, with thick tangled ROOTS running through it, wet streaks, moss hanging over the top edge, a few shelf fungi, and here and there ONE half-buried round grey boulder (natural, never cut).
- CEILINGS (the underside of every shape): overhanging dark earth held together by a mass of dangling roots and strands of pale fungus, dripping, staying INSIDE the grey area.
- OUTER CORNERS: rounded, the moss mat folding over the edge, roots poking out.
- INNER CORNERS (floor meeting a wall that goes up): a soft slope of mud, dead leaves and small mushrooms along the bottom of the wall.
- DEEP INSIDE the big shapes: the earth gets darker the farther it is from the air, down to a dark green-black in the middle, with faint root shapes. Only the faces next to the air are light.
- Same texture scale, same light and same style everywhere in the image.

Output: same size and proportions as IMAGE 1 (3:2). No text, no grid lines, no numbers, no border, no characters.
```

### T2 Variações: `pantano_terreno_02.png`

**Refazer (24/12), depois da T1 nova.** Na 1ª tentativa a laje de cima ficou fina demais (ela desce até a linha do meio do molde) e o de baixo encostou nas bordas (o molde tem uma faixa magenta dos dois lados). Use a **edição de imagem** sobre o próprio molde, não a geração nova, e confira lado a lado com o molde antes de salvar.

Anexe: 1) `assets/source/moldes/molde_terreno_02.png` 2) a sua T1 aprovada (`pantano_terreno_01.png`).

```
STYLE GUIDE — "Ecos do Abismo", a 2D side-scrolling dark fantasy metroidvania. Area: THE ROTTING MARSH, a drowned academy of Oracles sunk into a bog, where young Oracles learned to edit memories and the most devoted tried it on themselves: where a memory was taken out, fungus grew.
Mood: stifling and pitiful: everything is damp, slow and half alive, and every monster was a student who wanted to get it right. Ruin, melancholy, mystery. NOT clean medieval fantasy, NOT cartoonish, NOT anime, NOT a cute mushroom forest.
Rendering: stylized hand-painted 2D illustration, soft painterly shading, clean readable shapes, thin dark outline on the edges that touch the air. No photorealism, no 3D render look, no pixel art.
Palette (base): desaturated moss-olive and peat brown (the dominant color of the area), cold grey academy stone, faded black, aged off-white paper and robes, worn gold only on old fittings. Accents only where asked: a sickly pale yellow-green for spores, spectral TEAL for echoes and parryable attacks, igneous ORANGE only for attacks that cannot be parried.
Lighting: damp, diffuse, greenish-grey daylight filtered through mist, from the upper left. Seen exactly from the side (no perspective, no top view).

I am attaching 2 images:
- IMAGE 1 is a LAYOUT MASK (grey = solid ground, magenta = air): a wide horizontal slab at the top and a U shape at the bottom.
- IMAGE 2 is the approved terrain painting of this level. Use EXACTLY its material: same moss-covered peat earth on the floor, same root-filled banks of layered peat on the walls, same dangling roots under the ceilings, same texture scale and colors. Natural ground only: no bricks, no blocks, no flagstones.

Task: paint IMAGE 1, filling every grey area with that same material. Every grey shape stays exactly where it is, with the same size and outline. The magenta stays perfectly flat #FF00FF.
The long straight edges are the important part here. Along their length, make them VARIED, but always at the same height and thickness, so any piece fits next to any other:
- floors: a shallow puddle of dark water sunk into the moss, a patch of reeds cut short, a cluster of tiny pale mushrooms, a half-buried rotten branch;
- walls: a thick knot of roots, a big shelf fungus, a half-buried round boulder, a seam of wet clay with a trickle of water;
- ceilings: a dripping root, a hanging strand of pale fungus.
Deep inside the big shapes the earth fades to dark green-black.

Output: same size and proportions as IMAGE 1 (3:2). No text, no grid lines, no border, no characters.
```

### T5 Boca da névoa, no chão natural: `pantano_boca_nevoa.png`

Substitui só a peça 3 da T4 (a boca saiu num piso de tijolos). Anexe a sua T1 **nova** aprovada.

```
STYLE GUIDE — "Ecos do Abismo", a 2D side-scrolling dark fantasy metroidvania. Area: THE ROTTING MARSH, a drowned academy of Oracles sunk into a bog, where young Oracles learned to edit memories and the most devoted tried it on themselves: where a memory was taken out, fungus grew.
Mood: stifling and pitiful: everything is damp, slow and half alive, and every monster was a student who wanted to get it right. Ruin, melancholy, mystery. NOT clean medieval fantasy, NOT cartoonish, NOT anime, NOT a cute mushroom forest.
Rendering: stylized hand-painted 2D illustration, soft painterly shading, clean readable shapes, thin dark outline on the edges that touch the air. No photorealism, no 3D render look, no pixel art.
Palette (base): desaturated moss-olive and peat brown (the dominant color of the area), cold grey academy stone, faded black, aged off-white paper and robes, worn gold only on old fittings. Accents only where asked: a sickly pale yellow-green for spores, spectral TEAL for echoes and parryable attacks, igneous ORANGE only for attacks that cannot be parried.
Lighting: damp, diffuse, greenish-grey daylight filtered through mist, from the upper left. Seen exactly from the side (no perspective, no top view).

The attached image is the approved terrain of this level (natural peat ground): match its material and brushwork.
Paint ONE piece, 512x512, pure side view: a MIST VENT in the marsh ground. A strip of the same moss-covered peat floor, 512 wide, its flat top surface 120 px above the bottom edge and its left and right edges matching so it continues the floor. In the middle, a hole about 200 px wide sunk into the earth, ringed by pale swollen fungus lips and roots, a faint sickly yellow-green stain on the moss around it. No mist drawn (the game draws the mist). No bricks, no stones. Flat solid magenta (#FF00FF) above the floor. No text, no characters.
```
