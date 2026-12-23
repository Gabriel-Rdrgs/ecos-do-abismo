# Prompts de arte: Pântano da Podridão (cenário, peças, inimigos, chefe, ícones e o Pulo Duplo)

> Gerado por `tools/levels/pantano/gerar_prompts_arte.py` (mude lá e gere de novo). Layout e mapas:
> `docs/01_game_design/layout_pantano.md`; inimigos: `docs/01_game_design/inimigos_pantano.md`.

**Status (23/12):** a gerar. As salas ainda não existem; vão entrar com arte provisória (peças desenhadas em código e o
tileset das Ruínas tingido), e cada imagem daqui substitui uma peça provisória. Pode mandar aos poucos.

**Um prompt = uma imagem.** Cada bloco já está **completo** (guia de estilo + descrição + o que desenhar + regras de
tamanho): copie o bloco inteiro e cole. Os prompts estão em **inglês** (o gerador segue melhor); as explicações, em
português. **Antes de cada bloco está escrito o que anexar.** Salve tudo em `assets/source/pantano/` com o nome
indicado e me avise: eu recorto o magenta, monto as folhas e ligo no jogo.

**Se o gerador errar** o tamanho, o número de quadros ou a forma, gere de novo do zero numa conversa nova (pedir
"conserta" na mesma conversa costuma mudar o desenho). Frases prontas no fim do arquivo.

**A paleta do Pântano** (diretrizes 1.22: cada área tem a sua, e as vizinhas não repetem a cor dominante): verde-musgo
apagado e marrom de turfa dominam; a pedra cinza-fria da academia; o branco-velho do papel e das túnicas. O
**amarelo-esverdeado dos esporos** aparece pouco e sempre doente. **Teal** = eco e golpe aparável; **laranja** = golpe
não aparável e perigo (o lodo tem a borda laranja). O Santuário é dourado, a Vila é marrom, as Cavernas são teal: o
Pântano é o único verde.

**Personagens marcantes** (pedido do dev): a Primeira da Turma e o Rei precisam parecer **alguém**, com o cuidado da
Liriel e da Elowen. Se a referência sair genérica, gere de novo antes de fazer as tiras.

## Ordem recomendada
1. **Inimigos** (o que o jogador mais olha): referência + aviso + golpe de cada um já bastam para começar.
   Fungo (F) e Aluno (A) primeiro; depois Sapo (S), Folhas (L), a Primeira da Turma (P) e o Rei (R).
2. **Materiais** (T1–T3) e as **peças especiais** (T4: lodo, chapéu, boca da névoa, os dois anéis).
3. **Fundo de fora** (C0–C5, com o livro de pedra) e os **fundos de dentro** (CI1–CI4).
4. Peças do cenário (P1–P9), ícones (I1–I4), efeitos (E1–E2) e o Pulo Duplo do Vagante (D1–D3).

**Fica para depois, com proposta própria ao dev:** o Ivo (aparência junto das falas), a visão do Pântano e a cena do Rei.

## Lista

| # | Asset | Onde entra |
|---|---|---|
| T1–T3 | Materiais: a pedra da academia afundada no lodo | terreno de todas as salas (skin `"pantano"`) |
| T4 | Peças especiais: lodo podre, chapéu de cogumelo, boca da névoa, os dois anéis, parede escura, grade | M2, M4, M5, M6, M7, M9 |
| C0–C5 | Fundo de fora (6 camadas), com o **livro de pedra** gigante | M1, M2, M3, M6, M7 |
| CI1–CI4 | Fundos de dentro: estufa, torre, auditório, canal | M4, M5, M8, M9 |
| P1–P9 | Peças: fonte, estufa inteira, portão da arena, trono, monta-cargas, armário, casa do canaleiro, decoração, tocos | várias |
| I1–I4 | Ícones: Pulo Duplo, Fragmento da Chama I, Caderno do Ivo, Lição Decorada | tela de habilidade, inventário |
| E1–E2 | Efeitos: projéteis e a raiz do Rei | inimigos e chefe |
| F1–F9 | Fungo Cuspidor | M1, M2, M4, M6 |
| S1–S12 | Sapo Saltador | M2, M6, M7 |
| A1–A10 | Aluno Enlouquecido | M5 |
| L1–L6 | Folhas Soltas | M5, M9 |
| P-1–P-14 | A Primeira da Turma (elite) | M3 |
| R1–R23 | Rei dos Esporos (chefe), com a coroa solta | M8 |
| D1–D3 | Pulo Duplo do Vagante (espada, machado, Lâminas) | player |

---

## Materiais (T1–T4)

Mesmo processo da Vila e do Santuário: a IA recebe o **molde** e pinta as peças já encaixando. Mesmos moldes; só muda
o material. **Não anexe os arquivos `_guia`.** A academia é **construída** (blocos de pedra, como as Ruínas), mas
afundada: o lodo, o musgo e o fungo tomaram as bordas.

### T1 Todas as junções (a principal): `pantano_terreno_01.png`

Anexe, nesta ordem: 1) `assets/source/moldes/molde_terreno_01.png` 2) `assets/source/ruinas_terreno_01.jpg`.

```
STYLE GUIDE — "Ecos do Abismo", a 2D side-scrolling dark fantasy metroidvania. Area: THE ROTTING MARSH, a drowned academy of Oracles sunk into a bog, where young Oracles learned to edit memories and the most devoted tried it on themselves: where a memory was taken out, fungus grew.
Mood: stifling and pitiful: everything is damp, slow and half alive, and every monster was a student who wanted to get it right. Ruin, melancholy, mystery. NOT clean medieval fantasy, NOT cartoonish, NOT anime, NOT a cute mushroom forest.
Rendering: stylized hand-painted 2D illustration, soft painterly shading, clean readable shapes, thin dark outline on the edges that touch the air. No photorealism, no 3D render look, no pixel art.
Palette (base): desaturated moss-olive and peat brown (the dominant color of the area), cold grey academy stone, faded black, aged off-white paper and robes, worn gold only on old fittings. Accents only where asked: a sickly pale yellow-green for spores, spectral TEAL for echoes and parryable attacks, igneous ORANGE only for attacks that cannot be parried.
Lighting: damp, diffuse, greenish-grey daylight filtered through mist, from the upper left. Seen exactly from the side (no perspective, no top view).

I am attaching 2 images:
- IMAGE 1 is a LAYOUT MASK for a side-view game terrain. Grey = solid ground. Magenta = empty air.
- IMAGE 2 is a terrain that was already painted on this exact mask for another level. Copy HOW it is built: the same scale of blocks, the thick cap on every top, the blocks interlocking around the corners, every grey shape filled exactly. Do NOT copy its colors: this level is a drowned academy in a marsh.

Task: paint IMAGE 1 again, filling every grey area with the material of the drowned academy, built the same way as IMAGE 2.
Every grey shape must stay exactly where it is, with exactly the same size and outline. Do not add, remove, move or resize anything. The magenta stays perfectly flat #FF00FF, with no shadow, glow or texture on it.

Floor, wall and ceiling must look clearly DIFFERENT:
- FLOOR (the top surface of every shape, where a character walks): a thick cap of old academy flagstones, worn and slightly sunk, half covered by a layer of dark wet peat mud and flat moss, with a few small pale mushrooms in the joints. Peat brown, moss olive and cold grey. The top line is perfectly straight and level, exactly at the top of the grey shape.
- WALLS (the left and right sides of every shape): cut academy stone blocks of cold grey, stained dark green-brown up to a damp water line, with moss in the joints, thin hanging roots and a few shelf fungi growing out of the cracks.
- CEILINGS (the underside of every shape): dark damp stone with dripping roots and small pale fungus hanging down, staying INSIDE the grey area.
- OUTER CORNERS: one big rounded cornerstone wrapping both faces, softened by moss.
- INNER CORNERS (floor meeting a wall that goes up): a line of mud, dead leaves and small mushrooms along the bottom of the wall.
- DEEP INSIDE the big shapes: the stone gets darker the farther it is from the air, down to a dark green-black in the middle. Only the faces next to the air are light.
- Same block size, same light and same style everywhere in the image.

Output: same size and proportions as IMAGE 1 (3:2). No text, no grid lines, no numbers, no border, no characters.
```

### T2 Variações: `pantano_terreno_02.png`

Anexe: 1) `assets/source/moldes/molde_terreno_02.png` 2) a sua T1 aprovada (`pantano_terreno_01.png`).

```
STYLE GUIDE — "Ecos do Abismo", a 2D side-scrolling dark fantasy metroidvania. Area: THE ROTTING MARSH, a drowned academy of Oracles sunk into a bog, where young Oracles learned to edit memories and the most devoted tried it on themselves: where a memory was taken out, fungus grew.
Mood: stifling and pitiful: everything is damp, slow and half alive, and every monster was a student who wanted to get it right. Ruin, melancholy, mystery. NOT clean medieval fantasy, NOT cartoonish, NOT anime, NOT a cute mushroom forest.
Rendering: stylized hand-painted 2D illustration, soft painterly shading, clean readable shapes, thin dark outline on the edges that touch the air. No photorealism, no 3D render look, no pixel art.
Palette (base): desaturated moss-olive and peat brown (the dominant color of the area), cold grey academy stone, faded black, aged off-white paper and robes, worn gold only on old fittings. Accents only where asked: a sickly pale yellow-green for spores, spectral TEAL for echoes and parryable attacks, igneous ORANGE only for attacks that cannot be parried.
Lighting: damp, diffuse, greenish-grey daylight filtered through mist, from the upper left. Seen exactly from the side (no perspective, no top view).

I am attaching 2 images:
- IMAGE 1 is a LAYOUT MASK (grey = solid ground, magenta = air): a wide horizontal slab at the top and a U shape at the bottom.
- IMAGE 2 is the approved terrain painting of this level. Use EXACTLY its material: same mud-covered flagstones on the floor, same grey academy blocks with moss and a damp line on the walls, same dripping roots under the ceilings, same block size and colors.

Task: paint IMAGE 1, filling every grey area with that same material. Every grey shape stays exactly where it is, with the same size and outline. The magenta stays perfectly flat #FF00FF.
The long straight edges are the important part here. Along their length, make them VARIED, but always at the same height and thickness, so any piece fits next to any other:
- floors: a sunken flagstone full of dark water, a carved slab with faded letters (illegible), a patch of flat moss, a cluster of tiny pale mushrooms;
- walls: a block with a carved academic seal worn smooth, a big shelf fungus, a crack with hanging roots, a rusty iron ring;
- ceilings: a dripping root, a hanging strand of pale fungus.
Deep inside the big shapes the stone fades to dark green-black.

Output: same size and proportions as IMAGE 1 (3:2). No text, no grid lines, no border, no characters.
```

### T3 Beirais, tábuas e floreiras: `pantano_plataformas_01.png`

Anexe: 1) `assets/source/moldes/molde_plataformas_01.png` 2) a sua T1 aprovada. Confira que nenhum suporte foi
pintado por cima da parede. Cada viga do mapa vira uma destas peças (o gerador escolhe pela sala).

```
STYLE GUIDE — "Ecos do Abismo", a 2D side-scrolling dark fantasy metroidvania. Area: THE ROTTING MARSH, a drowned academy of Oracles sunk into a bog, where young Oracles learned to edit memories and the most devoted tried it on themselves: where a memory was taken out, fungus grew.
Mood: stifling and pitiful: everything is damp, slow and half alive, and every monster was a student who wanted to get it right. Ruin, melancholy, mystery. NOT clean medieval fantasy, NOT cartoonish, NOT anime, NOT a cute mushroom forest.
Rendering: stylized hand-painted 2D illustration, soft painterly shading, clean readable shapes, thin dark outline on the edges that touch the air. No photorealism, no 3D render look, no pixel art.
Palette (base): desaturated moss-olive and peat brown (the dominant color of the area), cold grey academy stone, faded black, aged off-white paper and robes, worn gold only on old fittings. Accents only where asked: a sickly pale yellow-green for spores, spectral TEAL for echoes and parryable attacks, igneous ORANGE only for attacks that cannot be parried.
Lighting: damp, diffuse, greenish-grey daylight filtered through mist, from the upper left. Seen exactly from the side (no perspective, no top view).

I am attaching 2 images:
- IMAGE 1 is a LAYOUT MASK (grey = solid, magenta = air).
- IMAGE 2 is the approved terrain painting of this level: use exactly its material, colors and block size.

Task: paint IMAGE 1, seen exactly from the side, keeping every grey shape exactly where it is and exactly the same size:
- The two tall grey columns at the left and right edges: plain academy walls like IMAGE 2. Keep them exactly as wide as the mask.
- The two ledges sticking out of the walls (each one is a thin slab with a slanted part underneath): an old wooden BOOKSHELF board, dark and swollen with damp, with a few rotten books still on it, whose slanted underside is a carved wooden bracket. Paint the bracket ONLY inside the slanted grey part; never paint over the wall.
- The slab at the top center, with the two thin dark vertical bars above it: a long iron-and-wood PLANTER box from a greenhouse, overgrown with fungus, hanging from two rusted chains (the two bars).
- The slab at the bottom center: a FALLEN TREE TRUNK lying flat, half sunk in dark mud, bark covered in moss and small mushrooms.
Every walkable top is perfectly straight and level, exactly at the top of its grey shape. The magenta stays perfectly flat #FF00FF.

Output: same size and proportions as IMAGE 1 (3:2). No text, no grid lines, no border, no characters.
```

### T4 Peças especiais: `pantano_especiais_01.png`

Anexe a sua T1 aprovada. Seis peças que o jogador precisa **reconhecer de longe**: cada uma é uma regra da área.

```
STYLE GUIDE — "Ecos do Abismo", a 2D side-scrolling dark fantasy metroidvania. Area: THE ROTTING MARSH, a drowned academy of Oracles sunk into a bog, where young Oracles learned to edit memories and the most devoted tried it on themselves: where a memory was taken out, fungus grew.
Mood: stifling and pitiful: everything is damp, slow and half alive, and every monster was a student who wanted to get it right. Ruin, melancholy, mystery. NOT clean medieval fantasy, NOT cartoonish, NOT anime, NOT a cute mushroom forest.
Rendering: stylized hand-painted 2D illustration, soft painterly shading, clean readable shapes, thin dark outline on the edges that touch the air. No photorealism, no 3D render look, no pixel art.
Palette (base): desaturated moss-olive and peat brown (the dominant color of the area), cold grey academy stone, faded black, aged off-white paper and robes, worn gold only on old fittings. Accents only where asked: a sickly pale yellow-green for spores, spectral TEAL for echoes and parryable attacks, igneous ORANGE only for attacks that cannot be parried.
Lighting: damp, diffuse, greenish-grey daylight filtered through mist, from the upper left. Seen exactly from the side (no perspective, no top view).

The attached image is the approved terrain of this level: match its material and brushwork.
Paint a sheet of 6 special pieces, each in its own 512x512 cell, two rows of three (total 1536x1024), pure side view, flat solid magenta (#FF00FF) between and around them:
1) ROTTING MUD (top left): a horizontal strip of deep, thick bog mud seen from the side, 512 wide and 160 tall, placed at the BOTTOM of its cell: dark green-black sludge with sickly yellow-green bubbles and a thin glowing ORANGE rim along its top surface (the sign of danger). Its left and right edges must match so it can repeat horizontally. Its top surface is perfectly flat.
2) MUSHROOM CAP (top middle): a single big flat MUSHROOM CAP about 256 px wide, pale off-white with a thin TEAL edge, on a short thick stalk that goes down out of the bottom of the cell (as if growing out of the mud below). Springy and slightly glossy: it invites a bounce. The top of the cap is 200 px above the bottom edge.
3) MIST VENT (top right): a hole in a muddy stone floor, about 200 px wide, ringed by pale fungus lips, a faint yellow-green stain around it; the floor surface is flat and sits 120 px above the bottom edge. No mist drawn (the game draws the mist).
4) THE TWO RINGS (bottom left): a 256x512 slab of grey academy stone, and on it TWO rings of small PALE GLOWING MUSHROOMS growing in perfect circles, one ABOVE the other, about 90 px wide each. The sign of the double jump: clear and calm, never orange.
5) DARK CRACKED WALL (bottom middle): a 128x512 vertical strip of academy wall, but BLACK, deeply cracked, with a thin dark mist seeping out of the cracks. Its top and bottom edges must match so it can be stacked.
6) CANAL GRATE (bottom right): a 128x512 vertical iron GRATE with thick bars, covered in slime and green rust, with a cold blue-white light behind it (a sunken city far away). Its top and bottom edges must match.
No text, no characters.
```

---

## Fundo de fora: 6 camadas (M1, M2, M3, M6, M7)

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

## Fundos de dentro (M4, M5, M8, M9)

Uma camada só para cada lugar fechado (a parede do fundo, que anda 15% com a câmera); o resto vem da névoa e da
decoração. Anexe a T1 aprovada em todas. 1920 × 1080, **repetem na horizontal e na vertical** (a Torre e o Canal são
altos). Escuras e com pouco contraste: o fundo não compete com o chão.

### CI1 Estufas (M4): `pantano_fundo_ci1_estufa.png`

Anexe a sua T1 aprovada.

```
STYLE GUIDE — "Ecos do Abismo", a 2D side-scrolling dark fantasy metroidvania. Area: THE ROTTING MARSH, a drowned academy of Oracles sunk into a bog, where young Oracles learned to edit memories and the most devoted tried it on themselves: where a memory was taken out, fungus grew.
Mood: stifling and pitiful: everything is damp, slow and half alive, and every monster was a student who wanted to get it right. Ruin, melancholy, mystery. NOT clean medieval fantasy, NOT cartoonish, NOT anime, NOT a cute mushroom forest.
Rendering: stylized hand-painted 2D illustration, soft painterly shading, clean readable shapes, thin dark outline on the edges that touch the air. No photorealism, no 3D render look, no pixel art.
Palette (base): desaturated moss-olive and peat brown (the dominant color of the area), cold grey academy stone, faded black, aged off-white paper and robes, worn gold only on old fittings. Accents only where asked: a sickly pale yellow-green for spores, spectral TEAL for echoes and parryable attacks, igneous ORANGE only for attacks that cannot be parried.
Lighting: damp, diffuse, greenish-grey daylight filtered through mist, from the upper left. Seen exactly from the side (no perspective, no top view).

Paint a BACK WALL PARALLAX LAYER for a side-scrolling game, seen exactly from the side: the inside wall of a long ruined GREENHOUSE of iron and glass: tall arched iron frames, most glass panes broken or fogged, rows of fungus beds on stepped shelves, pale spores floating; dim green-grey light through the dirty glass. Dark, low contrast, no flat horizontal surfaces that look like platforms.
SEAMLESS TILE: the left and right edges continue each other, and so do the top and bottom edges.
1920x1080, filling the whole image (no magenta). No characters, no text, no border.
```

### CI2 Torre dos Alunos (M5): `pantano_fundo_ci2_torre.png`

Anexe a sua T1 aprovada.

```
STYLE GUIDE — "Ecos do Abismo", a 2D side-scrolling dark fantasy metroidvania. Area: THE ROTTING MARSH, a drowned academy of Oracles sunk into a bog, where young Oracles learned to edit memories and the most devoted tried it on themselves: where a memory was taken out, fungus grew.
Mood: stifling and pitiful: everything is damp, slow and half alive, and every monster was a student who wanted to get it right. Ruin, melancholy, mystery. NOT clean medieval fantasy, NOT cartoonish, NOT anime, NOT a cute mushroom forest.
Rendering: stylized hand-painted 2D illustration, soft painterly shading, clean readable shapes, thin dark outline on the edges that touch the air. No photorealism, no 3D render look, no pixel art.
Palette (base): desaturated moss-olive and peat brown (the dominant color of the area), cold grey academy stone, faded black, aged off-white paper and robes, worn gold only on old fittings. Accents only where asked: a sickly pale yellow-green for spores, spectral TEAL for echoes and parryable attacks, igneous ORANGE only for attacks that cannot be parried.
Lighting: damp, diffuse, greenish-grey daylight filtered through mist, from the upper left. Seen exactly from the side (no perspective, no top view).

Paint a BACK WALL PARALLAX LAYER for a side-scrolling game, seen exactly from the side: the inside back wall of a narrow students' dormitory tower: dark wooden panels, rows of small empty beds seen far away on wooden floors, blackboards covered in faded chalk lines (illegible), damp stains and fungus creeping down from above. Dark, low contrast, no flat horizontal surfaces that look like platforms.
SEAMLESS TILE: the left and right edges continue each other, and so do the top and bottom edges.
1920x1080, filling the whole image (no magenta). No characters, no text, no border.
```

### CI3 Auditório do Trono (M8): `pantano_fundo_ci3_auditorio.png`

Anexe a sua T1 aprovada.

```
STYLE GUIDE — "Ecos do Abismo", a 2D side-scrolling dark fantasy metroidvania. Area: THE ROTTING MARSH, a drowned academy of Oracles sunk into a bog, where young Oracles learned to edit memories and the most devoted tried it on themselves: where a memory was taken out, fungus grew.
Mood: stifling and pitiful: everything is damp, slow and half alive, and every monster was a student who wanted to get it right. Ruin, melancholy, mystery. NOT clean medieval fantasy, NOT cartoonish, NOT anime, NOT a cute mushroom forest.
Rendering: stylized hand-painted 2D illustration, soft painterly shading, clean readable shapes, thin dark outline on the edges that touch the air. No photorealism, no 3D render look, no pixel art.
Palette (base): desaturated moss-olive and peat brown (the dominant color of the area), cold grey academy stone, faded black, aged off-white paper and robes, worn gold only on old fittings. Accents only where asked: a sickly pale yellow-green for spores, spectral TEAL for echoes and parryable attacks, igneous ORANGE only for attacks that cannot be parried.
Lighting: damp, diffuse, greenish-grey daylight filtered through mist, from the upper left. Seen exactly from the side (no perspective, no top view).

Paint a BACK WALL PARALLAX LAYER for a side-scrolling game, seen exactly from the side: the back wall of a ruined academic AUDITORIUM: tiers of empty stone benches rising in the dark, tall lecture windows blocked by fungus, huge pale mushroom growths spreading over everything like a living ceiling, a faint yellow-green glow of spores in the air. Dark, low contrast, no flat horizontal surfaces that look like platforms.
SEAMLESS TILE: the left and right edges continue each other, and so do the top and bottom edges.
1920x1080, filling the whole image (no magenta). No characters, no text, no border.
```

### CI4 Canal Velho (M9): `pantano_fundo_ci4_canal.png`

Anexe a sua T1 aprovada.

```
STYLE GUIDE — "Ecos do Abismo", a 2D side-scrolling dark fantasy metroidvania. Area: THE ROTTING MARSH, a drowned academy of Oracles sunk into a bog, where young Oracles learned to edit memories and the most devoted tried it on themselves: where a memory was taken out, fungus grew.
Mood: stifling and pitiful: everything is damp, slow and half alive, and every monster was a student who wanted to get it right. Ruin, melancholy, mystery. NOT clean medieval fantasy, NOT cartoonish, NOT anime, NOT a cute mushroom forest.
Rendering: stylized hand-painted 2D illustration, soft painterly shading, clean readable shapes, thin dark outline on the edges that touch the air. No photorealism, no 3D render look, no pixel art.
Palette (base): desaturated moss-olive and peat brown (the dominant color of the area), cold grey academy stone, faded black, aged off-white paper and robes, worn gold only on old fittings. Accents only where asked: a sickly pale yellow-green for spores, spectral TEAL for echoes and parryable attacks, igneous ORANGE only for attacks that cannot be parried.
Lighting: damp, diffuse, greenish-grey daylight filtered through mist, from the upper left. Seen exactly from the side (no perspective, no top view).

Paint a BACK WALL PARALLAX LAYER for a side-scrolling game, seen exactly from the side: the back wall of an old stone CANAL deep below the marsh: wet cut-stone walls, iron rungs, old lock gates with rusted wheels, water stains in horizontal bands, a cold blue-grey light from far below. Dark, low contrast, no flat horizontal surfaces that look like platforms.
SEAMLESS TILE: the left and right edges continue each other, and so do the top and bottom edges.
1920x1080, filling the whole image (no magenta). No characters, no text, no border.
```

---

## Peças do cenário (P1–P9)

Cada peça em magenta liso, vista lateral pura, apoiada numa linha de chão **40 px acima da borda de baixo** (o que
pende do teto encosta na borda de cima). Anexe a T1 aprovada em todas (a mesma pedra).

### P1 A fonte da academia (M3): `pantano_fonte.png`

2. Anexe a sua T1 aprovada. células: a fonte como está e a fonte depois que a Elowen pegou a água (igual, com um círculo de ondas)

```
STYLE GUIDE — "Ecos do Abismo", a 2D side-scrolling dark fantasy metroidvania. Area: THE ROTTING MARSH, a drowned academy of Oracles sunk into a bog, where young Oracles learned to edit memories and the most devoted tried it on themselves: where a memory was taken out, fungus grew.
Mood: stifling and pitiful: everything is damp, slow and half alive, and every monster was a student who wanted to get it right. Ruin, melancholy, mystery. NOT clean medieval fantasy, NOT cartoonish, NOT anime, NOT a cute mushroom forest.
Rendering: stylized hand-painted 2D illustration, soft painterly shading, clean readable shapes, thin dark outline on the edges that touch the air. No photorealism, no 3D render look, no pixel art.
Palette (base): desaturated moss-olive and peat brown (the dominant color of the area), cold grey academy stone, faded black, aged off-white paper and robes, worn gold only on old fittings. Accents only where asked: a sickly pale yellow-green for spores, spectral TEAL for echoes and parryable attacks, igneous ORANGE only for attacks that cannot be parried.
Lighting: damp, diffuse, greenish-grey daylight filtered through mist, from the upper left. Seen exactly from the side (no perspective, no top view).

The attached image is the approved terrain of this level: match its stone, colors and brushwork.
Two cells of 768x512 side by side (total 1536x512). In both: the old FOUNTAIN of the academy courtyard seen from the side: a low round basin of grey stone with a carved rim, a small column in the middle with a worn stone bowl on top, and inside the basin perfectly STILL, DARK, CLEAR water, the only clean water in the marsh: no fungus, no moss on it, a faint silver reflection. Cell 2 is identical except for a few gentle concentric ripples on the water surface. The basin floor rests on the ground line.
Pure side view. Flat solid magenta (#FF00FF) background. No characters, no text, no border.
```

### P2 A estufa inteira, com a Âncora (M4): `pantano_estufa_inteira.png`

1. Anexe a sua T1 aprovada. imagem: a moldura que fica em volta da Âncora

```
STYLE GUIDE — "Ecos do Abismo", a 2D side-scrolling dark fantasy metroidvania. Area: THE ROTTING MARSH, a drowned academy of Oracles sunk into a bog, where young Oracles learned to edit memories and the most devoted tried it on themselves: where a memory was taken out, fungus grew.
Mood: stifling and pitiful: everything is damp, slow and half alive, and every monster was a student who wanted to get it right. Ruin, melancholy, mystery. NOT clean medieval fantasy, NOT cartoonish, NOT anime, NOT a cute mushroom forest.
Rendering: stylized hand-painted 2D illustration, soft painterly shading, clean readable shapes, thin dark outline on the edges that touch the air. No photorealism, no 3D render look, no pixel art.
Palette (base): desaturated moss-olive and peat brown (the dominant color of the area), cold grey academy stone, faded black, aged off-white paper and robes, worn gold only on old fittings. Accents only where asked: a sickly pale yellow-green for spores, spectral TEAL for echoes and parryable attacks, igneous ORANGE only for attacks that cannot be parried.
Lighting: damp, diffuse, greenish-grey daylight filtered through mist, from the upper left. Seen exactly from the side (no perspective, no top view).

The attached image is the approved terrain of this level: match its stone, colors and brushwork.
One image of 1024x768: the only INTACT GREENHOUSE bay left: a tall arched iron frame with all its glass panes whole and clean, a little fogged, a soft warm grey light inside, a few healthy green plants in clay pots (the only healthy plants in the marsh). The middle of the bay is EMPTY (the game places the rest anchor there). Its base rests on the ground line.
Pure side view. Flat solid magenta (#FF00FF) background. No characters, no text, no border.
```

### P3 O portão da arena com fungo (M8): `pantano_portao_arena.png`

2. Anexe a sua T1 aprovada. quadros: o fungo murcho e o fungo inchado (a respiração)

```
STYLE GUIDE — "Ecos do Abismo", a 2D side-scrolling dark fantasy metroidvania. Area: THE ROTTING MARSH, a drowned academy of Oracles sunk into a bog, where young Oracles learned to edit memories and the most devoted tried it on themselves: where a memory was taken out, fungus grew.
Mood: stifling and pitiful: everything is damp, slow and half alive, and every monster was a student who wanted to get it right. Ruin, melancholy, mystery. NOT clean medieval fantasy, NOT cartoonish, NOT anime, NOT a cute mushroom forest.
Rendering: stylized hand-painted 2D illustration, soft painterly shading, clean readable shapes, thin dark outline on the edges that touch the air. No photorealism, no 3D render look, no pixel art.
Palette (base): desaturated moss-olive and peat brown (the dominant color of the area), cold grey academy stone, faded black, aged off-white paper and robes, worn gold only on old fittings. Accents only where asked: a sickly pale yellow-green for spores, spectral TEAL for echoes and parryable attacks, igneous ORANGE only for attacks that cannot be parried.
Lighting: damp, diffuse, greenish-grey daylight filtered through mist, from the upper left. Seen exactly from the side (no perspective, no top view).

The attached image is the approved terrain of this level: match its stone, colors and brushwork.
Two cells of 512x768 side by side (total 1024x768): the stone GATE of the auditorium, a tall arched doorway of academy stone, its frame overgrown with thick pale fungus and a heavy mushroom growth over the lintel. Cell 1: the fungus deflated, flat and tight against the stone. Cell 2: the SAME gate, the fungus SWOLLEN, puffed out, with pale yellow-green spores at its gills, as if inhaling. The opening of the doorway is magenta (empty). The base rests on the ground line.
Pure side view. Flat solid magenta (#FF00FF) background. No characters, no text, no border.
```

### P4 O trono do Reitor (M8): `pantano_trono.png`

2. Anexe a sua T1 aprovada. células: inteiro (com raízes) e rachado (depois da fase 1)

```
STYLE GUIDE — "Ecos do Abismo", a 2D side-scrolling dark fantasy metroidvania. Area: THE ROTTING MARSH, a drowned academy of Oracles sunk into a bog, where young Oracles learned to edit memories and the most devoted tried it on themselves: where a memory was taken out, fungus grew.
Mood: stifling and pitiful: everything is damp, slow and half alive, and every monster was a student who wanted to get it right. Ruin, melancholy, mystery. NOT clean medieval fantasy, NOT cartoonish, NOT anime, NOT a cute mushroom forest.
Rendering: stylized hand-painted 2D illustration, soft painterly shading, clean readable shapes, thin dark outline on the edges that touch the air. No photorealism, no 3D render look, no pixel art.
Palette (base): desaturated moss-olive and peat brown (the dominant color of the area), cold grey academy stone, faded black, aged off-white paper and robes, worn gold only on old fittings. Accents only where asked: a sickly pale yellow-green for spores, spectral TEAL for echoes and parryable attacks, igneous ORANGE only for attacks that cannot be parried.
Lighting: damp, diffuse, greenish-grey daylight filtered through mist, from the upper left. Seen exactly from the side (no perspective, no top view).

The attached image is the approved terrain of this level: match its stone, colors and brushwork.
Two cells of 768x768 side by side (total 1536x768): the RECTOR'S THRONE of the auditorium, a tall high-backed chair of carved academy stone with a worn gold seal on top. Cell 1: thick roots and fungus grown all over it, as if something sat there for a hundred years (the seat itself is empty). Cell 2: the same throne CRACKED down the middle, the roots torn and hanging loose. The base rests on a ground line 60 px above the bottom edge.
Pure side view. Flat solid magenta (#FF00FF) background. No characters, no text, no border.
```

### P5 O monta-cargas e a trava (M5): `pantano_monta_cargas.png`

3. Anexe a sua T1 aprovada. células: a plataforma, a trava presa, a trava solta

```
STYLE GUIDE — "Ecos do Abismo", a 2D side-scrolling dark fantasy metroidvania. Area: THE ROTTING MARSH, a drowned academy of Oracles sunk into a bog, where young Oracles learned to edit memories and the most devoted tried it on themselves: where a memory was taken out, fungus grew.
Mood: stifling and pitiful: everything is damp, slow and half alive, and every monster was a student who wanted to get it right. Ruin, melancholy, mystery. NOT clean medieval fantasy, NOT cartoonish, NOT anime, NOT a cute mushroom forest.
Rendering: stylized hand-painted 2D illustration, soft painterly shading, clean readable shapes, thin dark outline on the edges that touch the air. No photorealism, no 3D render look, no pixel art.
Palette (base): desaturated moss-olive and peat brown (the dominant color of the area), cold grey academy stone, faded black, aged off-white paper and robes, worn gold only on old fittings. Accents only where asked: a sickly pale yellow-green for spores, spectral TEAL for echoes and parryable attacks, igneous ORANGE only for attacks that cannot be parried.
Lighting: damp, diffuse, greenish-grey daylight filtered through mist, from the upper left. Seen exactly from the side (no perspective, no top view).

The attached image is the approved terrain of this level: match its stone, colors and brushwork.
Three cells of 512x512 side by side (total 1536x512): 1) a small wooden DUMBWAITER platform of the tower, 4 tiles wide (about 480 px), heavy planks with an iron frame and two iron rings on top for the chains, seen from the side, centered; 2) the LOCK LEVER on a stone wall plate, rusty, jammed in the up position, with a broken chain; 3) the same lever pulled DOWN, free. The lever plates rest on the ground line.
Pure side view. Flat solid magenta (#FF00FF) background. No characters, no text, no border.
```

### P6 O armário das Três Batidas (M5): `pantano_armario.png`

2. Anexe a sua T1 aprovada. células: fechado e aberto (vazio por dentro)

```
STYLE GUIDE — "Ecos do Abismo", a 2D side-scrolling dark fantasy metroidvania. Area: THE ROTTING MARSH, a drowned academy of Oracles sunk into a bog, where young Oracles learned to edit memories and the most devoted tried it on themselves: where a memory was taken out, fungus grew.
Mood: stifling and pitiful: everything is damp, slow and half alive, and every monster was a student who wanted to get it right. Ruin, melancholy, mystery. NOT clean medieval fantasy, NOT cartoonish, NOT anime, NOT a cute mushroom forest.
Rendering: stylized hand-painted 2D illustration, soft painterly shading, clean readable shapes, thin dark outline on the edges that touch the air. No photorealism, no 3D render look, no pixel art.
Palette (base): desaturated moss-olive and peat brown (the dominant color of the area), cold grey academy stone, faded black, aged off-white paper and robes, worn gold only on old fittings. Accents only where asked: a sickly pale yellow-green for spores, spectral TEAL for echoes and parryable attacks, igneous ORANGE only for attacks that cannot be parried.
Lighting: damp, diffuse, greenish-grey daylight filtered through mist, from the upper left. Seen exactly from the side (no perspective, no top view).

The attached image is the approved terrain of this level: match its stone, colors and brushwork.
Two cells of 384x512 side by side (total 768x512): a tall narrow wooden WARDROBE built into a dormitory wall, dark swollen wood, a small carved knot as a handle. Cell 1: closed, with three small worn marks near the handle, as if knocked on from inside for years. Cell 2: the door open, the inside dark and empty, a folded blanket on the floor. The base rests on the ground line.
Pure side view. Flat solid magenta (#FF00FF) background. No characters, no text, no border.
```

### P7 A casa do canaleiro (M9): `pantano_casa_canaleiro.png`

1. Anexe a sua T1 aprovada. imagem: o fundo do nicho onde fica a Âncora escondida

```
STYLE GUIDE — "Ecos do Abismo", a 2D side-scrolling dark fantasy metroidvania. Area: THE ROTTING MARSH, a drowned academy of Oracles sunk into a bog, where young Oracles learned to edit memories and the most devoted tried it on themselves: where a memory was taken out, fungus grew.
Mood: stifling and pitiful: everything is damp, slow and half alive, and every monster was a student who wanted to get it right. Ruin, melancholy, mystery. NOT clean medieval fantasy, NOT cartoonish, NOT anime, NOT a cute mushroom forest.
Rendering: stylized hand-painted 2D illustration, soft painterly shading, clean readable shapes, thin dark outline on the edges that touch the air. No photorealism, no 3D render look, no pixel art.
Palette (base): desaturated moss-olive and peat brown (the dominant color of the area), cold grey academy stone, faded black, aged off-white paper and robes, worn gold only on old fittings. Accents only where asked: a sickly pale yellow-green for spores, spectral TEAL for echoes and parryable attacks, igneous ORANGE only for attacks that cannot be parried.
Lighting: damp, diffuse, greenish-grey daylight filtered through mist, from the upper left. Seen exactly from the side (no perspective, no top view).

The attached image is the approved terrain of this level: match its stone, colors and brushwork.
One image of 768x512: the inside of a tiny room carved into the canal wall where an old canal keeper lived: a narrow cot, a cold iron lantern on a hook, a coil of rope, a small shelf with a cup, a lock-gate wheel leaning on the wall. Quiet, still, a little warm in the gloom. The space in the middle is EMPTY (the game places the rest anchor there). The floor rests on the ground line.
Pure side view. Flat solid magenta (#FF00FF) background. No characters, no text, no border.
```

### P8 Decoração (8 peças): `pantano_deco.png`

8. Anexe a sua T1 aprovada. peças

```
STYLE GUIDE — "Ecos do Abismo", a 2D side-scrolling dark fantasy metroidvania. Area: THE ROTTING MARSH, a drowned academy of Oracles sunk into a bog, where young Oracles learned to edit memories and the most devoted tried it on themselves: where a memory was taken out, fungus grew.
Mood: stifling and pitiful: everything is damp, slow and half alive, and every monster was a student who wanted to get it right. Ruin, melancholy, mystery. NOT clean medieval fantasy, NOT cartoonish, NOT anime, NOT a cute mushroom forest.
Rendering: stylized hand-painted 2D illustration, soft painterly shading, clean readable shapes, thin dark outline on the edges that touch the air. No photorealism, no 3D render look, no pixel art.
Palette (base): desaturated moss-olive and peat brown (the dominant color of the area), cold grey academy stone, faded black, aged off-white paper and robes, worn gold only on old fittings. Accents only where asked: a sickly pale yellow-green for spores, spectral TEAL for echoes and parryable attacks, igneous ORANGE only for attacks that cannot be parried.
Lighting: damp, diffuse, greenish-grey daylight filtered through mist, from the upper left. Seen exactly from the side (no perspective, no top view).

The attached image is the approved terrain of this level: match its stone, colors and brushwork.
Eight separate props, each in its own 512x512 cell, two rows of four (total 2048x1024), standing on the ground line of their cell (hanging items touch the top edge): 1) a tall academy BOOKSHELF, swollen with damp, books fallen out; 2) a student WRITING DESK with an inkwell and a pile of wet pages; 3) a BLACKBOARD on legs covered in faded chalk lines (illegible); 4) a narrow dormitory BED, the blanket perfectly made; 5) a pile of drowned BOOKS with mushrooms growing out of them; 6) a cluster of tall pale MUSHROOMS; 7) REEDS and roots in shallow water; 8) a carved academy PLAQUE on a post, letters worn away (illegible).
Pure side view. Flat solid magenta (#FF00FF) background. No characters, no text, no border.
```

### P9 Tocos e floreiras de esperar: `pantano_tocos.png`

2. Anexe a sua T1 aprovada. peças (o jogo põe em cima dos blocos de 2 tiles onde se espera a névoa passar)

```
STYLE GUIDE — "Ecos do Abismo", a 2D side-scrolling dark fantasy metroidvania. Area: THE ROTTING MARSH, a drowned academy of Oracles sunk into a bog, where young Oracles learned to edit memories and the most devoted tried it on themselves: where a memory was taken out, fungus grew.
Mood: stifling and pitiful: everything is damp, slow and half alive, and every monster was a student who wanted to get it right. Ruin, melancholy, mystery. NOT clean medieval fantasy, NOT cartoonish, NOT anime, NOT a cute mushroom forest.
Rendering: stylized hand-painted 2D illustration, soft painterly shading, clean readable shapes, thin dark outline on the edges that touch the air. No photorealism, no 3D render look, no pixel art.
Palette (base): desaturated moss-olive and peat brown (the dominant color of the area), cold grey academy stone, faded black, aged off-white paper and robes, worn gold only on old fittings. Accents only where asked: a sickly pale yellow-green for spores, spectral TEAL for echoes and parryable attacks, igneous ORANGE only for attacks that cannot be parried.
Lighting: damp, diffuse, greenish-grey daylight filtered through mist, from the upper left. Seen exactly from the side (no perspective, no top view).

The attached image is the approved terrain of this level: match its stone, colors and brushwork.
Two props, each in its own 512x512 cell (total 1024x512): 1) a broad cut TREE STUMP about 256 px wide and 256 px tall, its top flat and level, roots spreading into the mud, moss on the sides; 2) a heavy stone PLANTER box of the greenhouse, about 256 px wide and 256 px tall, its top flat and level, overgrown with fungus on the sides. Both stand on the ground line; their flat tops are where a character stands, so keep them perfectly level.
Pure side view. Flat solid magenta (#FF00FF) background. No characters, no text, no border.
```

## Ícones (I1–I4)

Fundo **preto** liso (como os outros ícones). 512 × 512. Legíveis em tamanho pequeno.

### I1 Pulo Duplo (medalhão da habilidade): `pulo_duplo_medalhao.png`

Anexe `assets/source/cavernas/garra_medalhao.jpg` (o mesmo formato de medalhão).

```
STYLE GUIDE — "Ecos do Abismo", a 2D side-scrolling dark fantasy metroidvania. Area: THE ROTTING MARSH, a drowned academy of Oracles sunk into a bog, where young Oracles learned to edit memories and the most devoted tried it on themselves: where a memory was taken out, fungus grew.
Mood: stifling and pitiful: everything is damp, slow and half alive, and every monster was a student who wanted to get it right. Ruin, melancholy, mystery. NOT clean medieval fantasy, NOT cartoonish, NOT anime, NOT a cute mushroom forest.
Rendering: stylized hand-painted 2D illustration, soft painterly shading, clean readable shapes, thin dark outline on the edges that touch the air. No photorealism, no 3D render look, no pixel art.
Palette (base): desaturated moss-olive and peat brown (the dominant color of the area), cold grey academy stone, faded black, aged off-white paper and robes, worn gold only on old fittings. Accents only where asked: a sickly pale yellow-green for spores, spectral TEAL for echoes and parryable attacks, igneous ORANGE only for attacks that cannot be parried.
Lighting: damp, diffuse, greenish-grey daylight filtered through mist, from the upper left. Seen exactly from the side (no perspective, no top view).

Round medallion icon for an ability, 512x512: "THE SECOND ATTEMPT" (double jump): two small rings of pale glowing mushrooms, one above the other, over a rising arc of spectral TEAL light, carved into a polished dark stone disc with a thin worn-gold rim. Readable at small size. Flat solid BLACK background. No text.
```

### I2 Fragmento da Chama I: `fragmento_chama_1.png`

Anexe `assets/source/cavernas/fragmento_chama_2.jpg` (o II, para o mesmo desenho).

```
STYLE GUIDE — "Ecos do Abismo", a 2D side-scrolling dark fantasy metroidvania. Area: THE ROTTING MARSH, a drowned academy of Oracles sunk into a bog, where young Oracles learned to edit memories and the most devoted tried it on themselves: where a memory was taken out, fungus grew.
Mood: stifling and pitiful: everything is damp, slow and half alive, and every monster was a student who wanted to get it right. Ruin, melancholy, mystery. NOT clean medieval fantasy, NOT cartoonish, NOT anime, NOT a cute mushroom forest.
Rendering: stylized hand-painted 2D illustration, soft painterly shading, clean readable shapes, thin dark outline on the edges that touch the air. No photorealism, no 3D render look, no pixel art.
Palette (base): desaturated moss-olive and peat brown (the dominant color of the area), cold grey academy stone, faded black, aged off-white paper and robes, worn gold only on old fittings. Accents only where asked: a sickly pale yellow-green for spores, spectral TEAL for echoes and parryable attacks, igneous ORANGE only for attacks that cannot be parried.
Lighting: damp, diffuse, greenish-grey daylight filtered through mist, from the upper left. Seen exactly from the side (no perspective, no top view).

Key item icon, 512x512: "FRAGMENT OF THE WHITE FLAME I", a jagged shard of pale stone with a small WHITE-GOLD flame burning inside it, as if trapped, with a thin film of dried moss on one edge (it was found in a marsh). Soft glow, readable at small size. Flat solid BLACK background. No text.
```

### I3 Caderno do Ivo: `caderno_do_ivo.png`

Nada para anexar.

```
STYLE GUIDE — "Ecos do Abismo", a 2D side-scrolling dark fantasy metroidvania. Area: THE ROTTING MARSH, a drowned academy of Oracles sunk into a bog, where young Oracles learned to edit memories and the most devoted tried it on themselves: where a memory was taken out, fungus grew.
Mood: stifling and pitiful: everything is damp, slow and half alive, and every monster was a student who wanted to get it right. Ruin, melancholy, mystery. NOT clean medieval fantasy, NOT cartoonish, NOT anime, NOT a cute mushroom forest.
Rendering: stylized hand-painted 2D illustration, soft painterly shading, clean readable shapes, thin dark outline on the edges that touch the air. No photorealism, no 3D render look, no pixel art.
Palette (base): desaturated moss-olive and peat brown (the dominant color of the area), cold grey academy stone, faded black, aged off-white paper and robes, worn gold only on old fittings. Accents only where asked: a sickly pale yellow-green for spores, spectral TEAL for echoes and parryable attacks, igneous ORANGE only for attacks that cannot be parried.
Lighting: damp, diffuse, greenish-grey daylight filtered through mist, from the upper left. Seen exactly from the side (no perspective, no top view).

Key item icon, 512x512: an old student NOTEBOOK, small, its cover of worn dark leather swollen with damp, tied with a faded ribbon, a few loose pages sticking out with tidy handwriting lines (illegible), one corner chewed by mold. Readable at small size. Flat solid BLACK background. No text.
```

### I4 Lição Decorada (Memória): `licao_decorada.png`

Anexe um ícone de Memória que já existe (para o mesmo formato).

```
STYLE GUIDE — "Ecos do Abismo", a 2D side-scrolling dark fantasy metroidvania. Area: THE ROTTING MARSH, a drowned academy of Oracles sunk into a bog, where young Oracles learned to edit memories and the most devoted tried it on themselves: where a memory was taken out, fungus grew.
Mood: stifling and pitiful: everything is damp, slow and half alive, and every monster was a student who wanted to get it right. Ruin, melancholy, mystery. NOT clean medieval fantasy, NOT cartoonish, NOT anime, NOT a cute mushroom forest.
Rendering: stylized hand-painted 2D illustration, soft painterly shading, clean readable shapes, thin dark outline on the edges that touch the air. No photorealism, no 3D render look, no pixel art.
Palette (base): desaturated moss-olive and peat brown (the dominant color of the area), cold grey academy stone, faded black, aged off-white paper and robes, worn gold only on old fittings. Accents only where asked: a sickly pale yellow-green for spores, spectral TEAL for echoes and parryable attacks, igneous ORANGE only for attacks that cannot be parried.
Lighting: damp, diffuse, greenish-grey daylight filtered through mist, from the upper left. Seen exactly from the side (no perspective, no top view).

Memory charm icon, 512x512: a small CLOSED BOOK with three white chalk tally marks on its cover, bound with a thin iron ruler across it like a clasp, inside a round frame of worn gold. Calm, precise. Readable at small size. Flat solid BLACK background. No text.
```

## Efeitos (E1–E2)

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

---

## Fungo Cuspidor (F1–F9)

Teal **nunca** no Fungo: o cuspe dele é laranja (não se apara). O chapéu respira junto da área.

### F1 Referência: `pantano_fungo_referencia.png`

Gere esta primeiro. Nada para anexar.

```
STYLE GUIDE — "Ecos do Abismo", a 2D side-scrolling dark fantasy metroidvania. Area: THE ROTTING MARSH, a drowned academy of Oracles sunk into a bog, where young Oracles learned to edit memories and the most devoted tried it on themselves: where a memory was taken out, fungus grew.
Mood: stifling and pitiful: everything is damp, slow and half alive, and every monster was a student who wanted to get it right. Ruin, melancholy, mystery. NOT clean medieval fantasy, NOT cartoonish, NOT anime, NOT a cute mushroom forest.
Rendering: stylized hand-painted 2D game art, crisp readable silhouette, soft cel-like shading, subtle texture, clean edges suitable for a game sprite. No photorealism, no 3D render look.
Palette (base): desaturated moss-olive and peat brown (the dominant color of the area), cold grey academy stone, faded black, aged off-white paper and robes, worn gold only on old fittings. Accents only where asked: a sickly pale yellow-green for spores, spectral TEAL for echoes and parryable attacks, igneous ORANGE only for attacks that cannot be parried.
Lighting: neutral, even, from upper left.
Readability over detail. The silhouette must read clearly at small size in pure side view.

THE CHARACTER (keep identical in every image): a "Spitting Fungus", what is left of a student who took so much out of himself that only the root remained. A small hunched body of grey-brown bark-like flesh, ROOTED into the ground (no legs: thick roots spread from its base), arms fused to its sides. Over it, a WIDE flat MUSHROOM CAP, peat-brown on top with pale yellow-green spotted gills underneath, shaped like the hood of a student's cape. Under the cap, in the shadow, a small round MOUTH-hole and two pale dots for eyes. Tired and sad, never angry.

Create a reference sheet: the SAME character three times, same scale, on the same ground line: 1) pure side view facing RIGHT, standing still; 2) the same pose as a flat dark silhouette; 3) three-quarter view facing right. Canvas 1536x512, each view in its own 512x512 cell, left to right. The fungus is about 220 px tall and 260 px wide (the cap is the widest part). Its root base sits on the SAME ground line in every frame, 40 px above the bottom edge, and the body stays horizontally centered. Flat solid magenta (#FF00FF) background. No ground shadow, no text, no labels, no borders.
```

### F2 Parado, respirando: `pantano_fungo_idle_tira.png`

4 quadros, no jogo: **laço**. Anexe `pantano_fungo_referencia.png`.

```
STYLE GUIDE — "Ecos do Abismo", a 2D side-scrolling dark fantasy metroidvania. Area: THE ROTTING MARSH, a drowned academy of Oracles sunk into a bog, where young Oracles learned to edit memories and the most devoted tried it on themselves: where a memory was taken out, fungus grew.
Mood: stifling and pitiful: everything is damp, slow and half alive, and every monster was a student who wanted to get it right. Ruin, melancholy, mystery. NOT clean medieval fantasy, NOT cartoonish, NOT anime, NOT a cute mushroom forest.
Rendering: stylized hand-painted 2D game art, crisp readable silhouette, soft cel-like shading, subtle texture, clean edges suitable for a game sprite. No photorealism, no 3D render look.
Palette (base): desaturated moss-olive and peat brown (the dominant color of the area), cold grey academy stone, faded black, aged off-white paper and robes, worn gold only on old fittings. Accents only where asked: a sickly pale yellow-green for spores, spectral TEAL for echoes and parryable attacks, igneous ORANGE only for attacks that cannot be parried.
Lighting: neutral, even, from upper left.
Readability over detail. The silhouette must read clearly at small size in pure side view.

THE CHARACTER (keep identical in every image): a "Spitting Fungus", what is left of a student who took so much out of himself that only the root remained. A small hunched body of grey-brown bark-like flesh, ROOTED into the ground (no legs: thick roots spread from its base), arms fused to its sides. Over it, a WIDE flat MUSHROOM CAP, peat-brown on top with pale yellow-green spotted gills underneath, shaped like the hood of a student's cape. Under the cap, in the shadow, a small round MOUTH-hole and two pale dots for eyes. Tired and sad, never angry.

Using the attached reference image (same character, same scale, same ground line), create a horizontal sprite strip of 4 frames, pure side view facing RIGHT:
Frame 1: resting, the cap relaxed.
Frame 2: the cap swelling slightly, rising 6 px.
Frame 3: the cap at its fullest.
Frame 4: the cap shrinking back (loops with frame 1).
FRAME RULES: exactly 4 frames, each 512x512 (strip total 2048x512), left to right with no gaps and no borders. The fungus is about 220 px tall and 260 px wide (the cap is the widest part). Its root base sits on the SAME ground line in every frame, 40 px above the bottom edge, and the body stays horizontally centered. Same scale in every frame. Flat solid magenta (#FF00FF) background. No ground shadow, no text, no frame numbers, no motion lines, no sparks or effects (the game draws its own).
```

### F3 Aviso do cuspe (0,6 s: o chapéu incha): `pantano_fungo_windup_tira.png`

2 quadros, no jogo: **uma vez, segura o quadro 2**. Anexe `pantano_fungo_referencia.png` + uma tira já aprovada deste personagem.

```
STYLE GUIDE — "Ecos do Abismo", a 2D side-scrolling dark fantasy metroidvania. Area: THE ROTTING MARSH, a drowned academy of Oracles sunk into a bog, where young Oracles learned to edit memories and the most devoted tried it on themselves: where a memory was taken out, fungus grew.
Mood: stifling and pitiful: everything is damp, slow and half alive, and every monster was a student who wanted to get it right. Ruin, melancholy, mystery. NOT clean medieval fantasy, NOT cartoonish, NOT anime, NOT a cute mushroom forest.
Rendering: stylized hand-painted 2D game art, crisp readable silhouette, soft cel-like shading, subtle texture, clean edges suitable for a game sprite. No photorealism, no 3D render look.
Palette (base): desaturated moss-olive and peat brown (the dominant color of the area), cold grey academy stone, faded black, aged off-white paper and robes, worn gold only on old fittings. Accents only where asked: a sickly pale yellow-green for spores, spectral TEAL for echoes and parryable attacks, igneous ORANGE only for attacks that cannot be parried.
Lighting: neutral, even, from upper left.
Readability over detail. The silhouette must read clearly at small size in pure side view.

THE CHARACTER (keep identical in every image): a "Spitting Fungus", what is left of a student who took so much out of himself that only the root remained. A small hunched body of grey-brown bark-like flesh, ROOTED into the ground (no legs: thick roots spread from its base), arms fused to its sides. Over it, a WIDE flat MUSHROOM CAP, peat-brown on top with pale yellow-green spotted gills underneath, shaped like the hood of a student's cape. Under the cap, in the shadow, a small round MOUTH-hole and two pale dots for eyes. Tired and sad, never angry.

Using the attached reference image (same character, same scale, same ground line), create a horizontal sprite strip of 2 frames, pure side view facing RIGHT:
Frame 1: the cap starts to swell up, the body leaning back.
Frame 2: the cap HUGELY swollen and tilted back, the gills glowing ORANGE, the mouth wide open.
FRAME RULES: exactly 2 frames, each 512x512 (strip total 1024x512), left to right with no gaps and no borders. The fungus is about 220 px tall and 260 px wide (the cap is the widest part). Its root base sits on the SAME ground line in every frame, 40 px above the bottom edge, and the body stays horizontally centered. Same scale in every frame. Flat solid magenta (#FF00FF) background. No ground shadow, no text, no frame numbers, no motion lines, no sparks or effects (the game draws its own).
```

### F4 Cuspe: `pantano_fungo_spit_tira.png`

3 quadros, no jogo: **uma vez**. Anexe `pantano_fungo_referencia.png` + uma tira já aprovada deste personagem.

```
STYLE GUIDE — "Ecos do Abismo", a 2D side-scrolling dark fantasy metroidvania. Area: THE ROTTING MARSH, a drowned academy of Oracles sunk into a bog, where young Oracles learned to edit memories and the most devoted tried it on themselves: where a memory was taken out, fungus grew.
Mood: stifling and pitiful: everything is damp, slow and half alive, and every monster was a student who wanted to get it right. Ruin, melancholy, mystery. NOT clean medieval fantasy, NOT cartoonish, NOT anime, NOT a cute mushroom forest.
Rendering: stylized hand-painted 2D game art, crisp readable silhouette, soft cel-like shading, subtle texture, clean edges suitable for a game sprite. No photorealism, no 3D render look.
Palette (base): desaturated moss-olive and peat brown (the dominant color of the area), cold grey academy stone, faded black, aged off-white paper and robes, worn gold only on old fittings. Accents only where asked: a sickly pale yellow-green for spores, spectral TEAL for echoes and parryable attacks, igneous ORANGE only for attacks that cannot be parried.
Lighting: neutral, even, from upper left.
Readability over detail. The silhouette must read clearly at small size in pure side view.

THE CHARACTER (keep identical in every image): a "Spitting Fungus", what is left of a student who took so much out of himself that only the root remained. A small hunched body of grey-brown bark-like flesh, ROOTED into the ground (no legs: thick roots spread from its base), arms fused to its sides. Over it, a WIDE flat MUSHROOM CAP, peat-brown on top with pale yellow-green spotted gills underneath, shaped like the hood of a student's cape. Under the cap, in the shadow, a small round MOUTH-hole and two pale dots for eyes. Tired and sad, never angry.

Using the attached reference image (same character, same scale, same ground line), create a horizontal sprite strip of 3 frames, pure side view facing RIGHT:
Frame 1: the cap snaps forward, the mouth pushed forward.
Frame 2: the cap flattened forward, the mouth at its widest (the spit leaves here; do not draw it).
Frame 3: the cap bouncing back to rest.
FRAME RULES: exactly 3 frames, each 512x512 (strip total 1536x512), left to right with no gaps and no borders. The fungus is about 220 px tall and 260 px wide (the cap is the widest part). Its root base sits on the SAME ground line in every frame, 40 px above the bottom edge, and the body stays horizontally centered. Same scale in every frame. Flat solid magenta (#FF00FF) background. No ground shadow, no text, no frame numbers, no motion lines, no sparks or effects (the game draws its own).
```

### F5 Fecha o chapéu (de perto): `pantano_fungo_close_tira.png`

2 quadros, no jogo: **uma vez, segura o quadro 2 (o jogo toca de trás para a frente para abrir)**. Anexe `pantano_fungo_referencia.png` + uma tira já aprovada deste personagem.

```
STYLE GUIDE — "Ecos do Abismo", a 2D side-scrolling dark fantasy metroidvania. Area: THE ROTTING MARSH, a drowned academy of Oracles sunk into a bog, where young Oracles learned to edit memories and the most devoted tried it on themselves: where a memory was taken out, fungus grew.
Mood: stifling and pitiful: everything is damp, slow and half alive, and every monster was a student who wanted to get it right. Ruin, melancholy, mystery. NOT clean medieval fantasy, NOT cartoonish, NOT anime, NOT a cute mushroom forest.
Rendering: stylized hand-painted 2D game art, crisp readable silhouette, soft cel-like shading, subtle texture, clean edges suitable for a game sprite. No photorealism, no 3D render look.
Palette (base): desaturated moss-olive and peat brown (the dominant color of the area), cold grey academy stone, faded black, aged off-white paper and robes, worn gold only on old fittings. Accents only where asked: a sickly pale yellow-green for spores, spectral TEAL for echoes and parryable attacks, igneous ORANGE only for attacks that cannot be parried.
Lighting: neutral, even, from upper left.
Readability over detail. The silhouette must read clearly at small size in pure side view.

THE CHARACTER (keep identical in every image): a "Spitting Fungus", what is left of a student who took so much out of himself that only the root remained. A small hunched body of grey-brown bark-like flesh, ROOTED into the ground (no legs: thick roots spread from its base), arms fused to its sides. Over it, a WIDE flat MUSHROOM CAP, peat-brown on top with pale yellow-green spotted gills underneath, shaped like the hood of a student's cape. Under the cap, in the shadow, a small round MOUTH-hole and two pale dots for eyes. Tired and sad, never angry.

Using the attached reference image (same character, same scale, same ground line), create a horizontal sprite strip of 2 frames, pure side view facing RIGHT:
Frame 1: the cap starts to fold down over the body.
Frame 2: the cap fully CLOSED down to the ground like a shell, the body hidden underneath, only the rim and roots visible.
FRAME RULES: exactly 2 frames, each 512x512 (strip total 1024x512), left to right with no gaps and no borders. The fungus is about 220 px tall and 260 px wide (the cap is the widest part). Its root base sits on the SAME ground line in every frame, 40 px above the bottom edge, and the body stays horizontally centered. Same scale in every frame. Flat solid magenta (#FF00FF) background. No ground shadow, no text, no frame numbers, no motion lines, no sparks or effects (the game draws its own).
```

### F6 Levou golpe: `pantano_fungo_hurt_tira.png`

2 quadros, no jogo: **uma vez**. Anexe `pantano_fungo_referencia.png` + uma tira já aprovada deste personagem.

```
STYLE GUIDE — "Ecos do Abismo", a 2D side-scrolling dark fantasy metroidvania. Area: THE ROTTING MARSH, a drowned academy of Oracles sunk into a bog, where young Oracles learned to edit memories and the most devoted tried it on themselves: where a memory was taken out, fungus grew.
Mood: stifling and pitiful: everything is damp, slow and half alive, and every monster was a student who wanted to get it right. Ruin, melancholy, mystery. NOT clean medieval fantasy, NOT cartoonish, NOT anime, NOT a cute mushroom forest.
Rendering: stylized hand-painted 2D game art, crisp readable silhouette, soft cel-like shading, subtle texture, clean edges suitable for a game sprite. No photorealism, no 3D render look.
Palette (base): desaturated moss-olive and peat brown (the dominant color of the area), cold grey academy stone, faded black, aged off-white paper and robes, worn gold only on old fittings. Accents only where asked: a sickly pale yellow-green for spores, spectral TEAL for echoes and parryable attacks, igneous ORANGE only for attacks that cannot be parried.
Lighting: neutral, even, from upper left.
Readability over detail. The silhouette must read clearly at small size in pure side view.

THE CHARACTER (keep identical in every image): a "Spitting Fungus", what is left of a student who took so much out of himself that only the root remained. A small hunched body of grey-brown bark-like flesh, ROOTED into the ground (no legs: thick roots spread from its base), arms fused to its sides. Over it, a WIDE flat MUSHROOM CAP, peat-brown on top with pale yellow-green spotted gills underneath, shaped like the hood of a student's cape. Under the cap, in the shadow, a small round MOUTH-hole and two pale dots for eyes. Tired and sad, never angry.

Using the attached reference image (same character, same scale, same ground line), create a horizontal sprite strip of 2 frames, pure side view facing RIGHT:
Frame 1: a recoil: the cap jolts back, a few pale spore flakes breaking off.
Frame 2: back to almost the normal pose.
FRAME RULES: exactly 2 frames, each 512x512 (strip total 1024x512), left to right with no gaps and no borders. The fungus is about 220 px tall and 260 px wide (the cap is the widest part). Its root base sits on the SAME ground line in every frame, 40 px above the bottom edge, and the body stays horizontally centered. Same scale in every frame. Flat solid magenta (#FF00FF) background. No ground shadow, no text, no frame numbers, no motion lines, no sparks or effects (the game draws its own).
```

### F7 Postura quebrada (atordoado): `pantano_fungo_stun_tira.png`

4 quadros, no jogo: **1–2 uma vez, 3–4 em laço**. Anexe `pantano_fungo_referencia.png` + uma tira já aprovada deste personagem.

```
STYLE GUIDE — "Ecos do Abismo", a 2D side-scrolling dark fantasy metroidvania. Area: THE ROTTING MARSH, a drowned academy of Oracles sunk into a bog, where young Oracles learned to edit memories and the most devoted tried it on themselves: where a memory was taken out, fungus grew.
Mood: stifling and pitiful: everything is damp, slow and half alive, and every monster was a student who wanted to get it right. Ruin, melancholy, mystery. NOT clean medieval fantasy, NOT cartoonish, NOT anime, NOT a cute mushroom forest.
Rendering: stylized hand-painted 2D game art, crisp readable silhouette, soft cel-like shading, subtle texture, clean edges suitable for a game sprite. No photorealism, no 3D render look.
Palette (base): desaturated moss-olive and peat brown (the dominant color of the area), cold grey academy stone, faded black, aged off-white paper and robes, worn gold only on old fittings. Accents only where asked: a sickly pale yellow-green for spores, spectral TEAL for echoes and parryable attacks, igneous ORANGE only for attacks that cannot be parried.
Lighting: neutral, even, from upper left.
Readability over detail. The silhouette must read clearly at small size in pure side view.

THE CHARACTER (keep identical in every image): a "Spitting Fungus", what is left of a student who took so much out of himself that only the root remained. A small hunched body of grey-brown bark-like flesh, ROOTED into the ground (no legs: thick roots spread from its base), arms fused to its sides. Over it, a WIDE flat MUSHROOM CAP, peat-brown on top with pale yellow-green spotted gills underneath, shaped like the hood of a student's cape. Under the cap, in the shadow, a small round MOUTH-hole and two pale dots for eyes. Tired and sad, never angry.

Using the attached reference image (same character, same scale, same ground line), create a horizontal sprite strip of 4 frames, pure side view facing RIGHT:
Frame 1: the guard breaks: the cap thrown open wide and tilted to the side.
Frame 2: the cap drooping, limp, the eyes dimmed.
Frame 3: dazed: drooping, swaying slightly to the left.
Frame 4: dazed: drooping, swaying slightly to the right.
FRAME RULES: exactly 4 frames, each 512x512 (strip total 2048x512), left to right with no gaps and no borders. The fungus is about 220 px tall and 260 px wide (the cap is the widest part). Its root base sits on the SAME ground line in every frame, 40 px above the bottom edge, and the body stays horizontally centered. Same scale in every frame. Flat solid magenta (#FF00FF) background. No ground shadow, no text, no frame numbers, no motion lines, no sparks or effects (the game draws its own).
```

### F8 Morte (murcha): `pantano_fungo_death_tira.png`

4 quadros, no jogo: **uma vez**. Anexe `pantano_fungo_referencia.png` + uma tira já aprovada deste personagem.

```
STYLE GUIDE — "Ecos do Abismo", a 2D side-scrolling dark fantasy metroidvania. Area: THE ROTTING MARSH, a drowned academy of Oracles sunk into a bog, where young Oracles learned to edit memories and the most devoted tried it on themselves: where a memory was taken out, fungus grew.
Mood: stifling and pitiful: everything is damp, slow and half alive, and every monster was a student who wanted to get it right. Ruin, melancholy, mystery. NOT clean medieval fantasy, NOT cartoonish, NOT anime, NOT a cute mushroom forest.
Rendering: stylized hand-painted 2D game art, crisp readable silhouette, soft cel-like shading, subtle texture, clean edges suitable for a game sprite. No photorealism, no 3D render look.
Palette (base): desaturated moss-olive and peat brown (the dominant color of the area), cold grey academy stone, faded black, aged off-white paper and robes, worn gold only on old fittings. Accents only where asked: a sickly pale yellow-green for spores, spectral TEAL for echoes and parryable attacks, igneous ORANGE only for attacks that cannot be parried.
Lighting: neutral, even, from upper left.
Readability over detail. The silhouette must read clearly at small size in pure side view.

THE CHARACTER (keep identical in every image): a "Spitting Fungus", what is left of a student who took so much out of himself that only the root remained. A small hunched body of grey-brown bark-like flesh, ROOTED into the ground (no legs: thick roots spread from its base), arms fused to its sides. Over it, a WIDE flat MUSHROOM CAP, peat-brown on top with pale yellow-green spotted gills underneath, shaped like the hood of a student's cape. Under the cap, in the shadow, a small round MOUTH-hole and two pale dots for eyes. Tired and sad, never angry.

Using the attached reference image (same character, same scale, same ground line), create a horizontal sprite strip of 4 frames, pure side view facing RIGHT:
Frame 1: the cap cracks, losing its color.
Frame 2: the cap collapses sideways, the body bending.
Frame 3: everything wilting into the mud, spores drifting off.
Frame 4: a small dry wilted heap of grey fungus and roots on the ground.
FRAME RULES: exactly 4 frames, each 512x512 (strip total 2048x512), left to right with no gaps and no borders. The fungus is about 220 px tall and 260 px wide (the cap is the widest part). Its root base sits on the SAME ground line in every frame, 40 px above the bottom edge, and the body stays horizontally centered. Same scale in every frame. Flat solid magenta (#FF00FF) background. No ground shadow, no text, no frame numbers, no motion lines, no sparks or effects (the game draws its own).
```

### F9 Conferir

Ponha as tiras lado a lado: o chapéu tem o mesmo tamanho em todas e a base fica na mesma linha.

## Sapo Saltador (S1–S12)

O papo e a língua acendem em **laranja** (agarrão: não se apara). Nunca teal no Sapo.

### S1 Referência: `pantano_sapo_referencia.png`

Gere esta primeiro. Nada para anexar.

```
STYLE GUIDE — "Ecos do Abismo", a 2D side-scrolling dark fantasy metroidvania. Area: THE ROTTING MARSH, a drowned academy of Oracles sunk into a bog, where young Oracles learned to edit memories and the most devoted tried it on themselves: where a memory was taken out, fungus grew.
Mood: stifling and pitiful: everything is damp, slow and half alive, and every monster was a student who wanted to get it right. Ruin, melancholy, mystery. NOT clean medieval fantasy, NOT cartoonish, NOT anime, NOT a cute mushroom forest.
Rendering: stylized hand-painted 2D game art, crisp readable silhouette, soft cel-like shading, subtle texture, clean edges suitable for a game sprite. No photorealism, no 3D render look.
Palette (base): desaturated moss-olive and peat brown (the dominant color of the area), cold grey academy stone, faded black, aged off-white paper and robes, worn gold only on old fittings. Accents only where asked: a sickly pale yellow-green for spores, spectral TEAL for echoes and parryable attacks, igneous ORANGE only for attacks that cannot be parried.
Lighting: neutral, even, from upper left.
Readability over detail. The silhouette must read clearly at small size in pure side view.

THE CHARACTER (keep identical in every image): a "Leaping Toad", a bog animal the size of a big dog, fat from eating spores. Squat heavy body of olive and peat-brown warty skin, pale off-white belly, strong folded hind legs, small cold eyes on top of the head. A cluster of pale yellow-green SPORE BUBBLES grows on its back. Under its jaw, a big THROAT SAC that is dull grey at rest. Not a student: just an animal, heavy and patient.

Create a reference sheet: the SAME character three times, same scale, on the same ground line: 1) pure side view facing RIGHT, standing still; 2) the same pose as a flat dark silhouette; 3) three-quarter view facing right. Canvas 1536x512, each view in its own 512x512 cell, left to right. The toad is about 200 px tall and 320 px wide when sitting. Its feet stay on the SAME ground line in every frame, 40 px above the bottom edge, and the body stays horizontally centered. Flat solid magenta (#FF00FF) background. No ground shadow, no text, no labels, no borders.
```

### S2 Parado: `pantano_sapo_idle_tira.png`

2 quadros, no jogo: **laço**. Anexe `pantano_sapo_referencia.png`.

```
STYLE GUIDE — "Ecos do Abismo", a 2D side-scrolling dark fantasy metroidvania. Area: THE ROTTING MARSH, a drowned academy of Oracles sunk into a bog, where young Oracles learned to edit memories and the most devoted tried it on themselves: where a memory was taken out, fungus grew.
Mood: stifling and pitiful: everything is damp, slow and half alive, and every monster was a student who wanted to get it right. Ruin, melancholy, mystery. NOT clean medieval fantasy, NOT cartoonish, NOT anime, NOT a cute mushroom forest.
Rendering: stylized hand-painted 2D game art, crisp readable silhouette, soft cel-like shading, subtle texture, clean edges suitable for a game sprite. No photorealism, no 3D render look.
Palette (base): desaturated moss-olive and peat brown (the dominant color of the area), cold grey academy stone, faded black, aged off-white paper and robes, worn gold only on old fittings. Accents only where asked: a sickly pale yellow-green for spores, spectral TEAL for echoes and parryable attacks, igneous ORANGE only for attacks that cannot be parried.
Lighting: neutral, even, from upper left.
Readability over detail. The silhouette must read clearly at small size in pure side view.

THE CHARACTER (keep identical in every image): a "Leaping Toad", a bog animal the size of a big dog, fat from eating spores. Squat heavy body of olive and peat-brown warty skin, pale off-white belly, strong folded hind legs, small cold eyes on top of the head. A cluster of pale yellow-green SPORE BUBBLES grows on its back. Under its jaw, a big THROAT SAC that is dull grey at rest. Not a student: just an animal, heavy and patient.

Using the attached reference image (same character, same scale, same ground line), create a horizontal sprite strip of 2 frames, pure side view facing RIGHT:
Frame 1: sitting, throat sac slowly pulsing.
Frame 2: the same pose, the body 4 px lower, the sac slightly bigger (loops with frame 1).
FRAME RULES: exactly 2 frames, each 512x512 (strip total 1024x512), left to right with no gaps and no borders. The toad is about 200 px tall and 320 px wide when sitting. Its feet stay on the SAME ground line in every frame, 40 px above the bottom edge, and the body stays horizontally centered. Same scale in every frame. Flat solid magenta (#FF00FF) background. No ground shadow, no text, no frame numbers, no motion lines, no sparks or effects (the game draws its own).
```

### S3 Agacha (aviso do salto, 0,35 s): `pantano_sapo_crouch_tira.png`

2 quadros, no jogo: **uma vez, segura o quadro 2**. Anexe `pantano_sapo_referencia.png` + uma tira já aprovada deste personagem.

```
STYLE GUIDE — "Ecos do Abismo", a 2D side-scrolling dark fantasy metroidvania. Area: THE ROTTING MARSH, a drowned academy of Oracles sunk into a bog, where young Oracles learned to edit memories and the most devoted tried it on themselves: where a memory was taken out, fungus grew.
Mood: stifling and pitiful: everything is damp, slow and half alive, and every monster was a student who wanted to get it right. Ruin, melancholy, mystery. NOT clean medieval fantasy, NOT cartoonish, NOT anime, NOT a cute mushroom forest.
Rendering: stylized hand-painted 2D game art, crisp readable silhouette, soft cel-like shading, subtle texture, clean edges suitable for a game sprite. No photorealism, no 3D render look.
Palette (base): desaturated moss-olive and peat brown (the dominant color of the area), cold grey academy stone, faded black, aged off-white paper and robes, worn gold only on old fittings. Accents only where asked: a sickly pale yellow-green for spores, spectral TEAL for echoes and parryable attacks, igneous ORANGE only for attacks that cannot be parried.
Lighting: neutral, even, from upper left.
Readability over detail. The silhouette must read clearly at small size in pure side view.

THE CHARACTER (keep identical in every image): a "Leaping Toad", a bog animal the size of a big dog, fat from eating spores. Squat heavy body of olive and peat-brown warty skin, pale off-white belly, strong folded hind legs, small cold eyes on top of the head. A cluster of pale yellow-green SPORE BUBBLES grows on its back. Under its jaw, a big THROAT SAC that is dull grey at rest. Not a student: just an animal, heavy and patient.

Using the attached reference image (same character, same scale, same ground line), create a horizontal sprite strip of 2 frames, pure side view facing RIGHT:
Frame 1: lowering the body, hind legs folding.
Frame 2: pressed flat to the ground, hind legs fully loaded, eyes fixed forward.
FRAME RULES: exactly 2 frames, each 512x512 (strip total 1024x512), left to right with no gaps and no borders. The toad is about 200 px tall and 320 px wide when sitting. Its feet stay on the SAME ground line in every frame, 40 px above the bottom edge, and the body stays horizontally centered. Same scale in every frame. Flat solid magenta (#FF00FF) background. No ground shadow, no text, no frame numbers, no motion lines, no sparks or effects (the game draws its own).
```

### S4 Salto: `pantano_sapo_jump_tira.png`

3 quadros, no jogo: **uma vez (o jogo segura o 2 na subida e o 3 na queda)**. Anexe `pantano_sapo_referencia.png` + uma tira já aprovada deste personagem.

```
STYLE GUIDE — "Ecos do Abismo", a 2D side-scrolling dark fantasy metroidvania. Area: THE ROTTING MARSH, a drowned academy of Oracles sunk into a bog, where young Oracles learned to edit memories and the most devoted tried it on themselves: where a memory was taken out, fungus grew.
Mood: stifling and pitiful: everything is damp, slow and half alive, and every monster was a student who wanted to get it right. Ruin, melancholy, mystery. NOT clean medieval fantasy, NOT cartoonish, NOT anime, NOT a cute mushroom forest.
Rendering: stylized hand-painted 2D game art, crisp readable silhouette, soft cel-like shading, subtle texture, clean edges suitable for a game sprite. No photorealism, no 3D render look.
Palette (base): desaturated moss-olive and peat brown (the dominant color of the area), cold grey academy stone, faded black, aged off-white paper and robes, worn gold only on old fittings. Accents only where asked: a sickly pale yellow-green for spores, spectral TEAL for echoes and parryable attacks, igneous ORANGE only for attacks that cannot be parried.
Lighting: neutral, even, from upper left.
Readability over detail. The silhouette must read clearly at small size in pure side view.

THE CHARACTER (keep identical in every image): a "Leaping Toad", a bog animal the size of a big dog, fat from eating spores. Squat heavy body of olive and peat-brown warty skin, pale off-white belly, strong folded hind legs, small cold eyes on top of the head. A cluster of pale yellow-green SPORE BUBBLES grows on its back. Under its jaw, a big THROAT SAC that is dull grey at rest. Not a student: just an animal, heavy and patient.

Using the attached reference image (same character, same scale, same ground line), create a horizontal sprite strip of 3 frames, pure side view facing RIGHT:
Frame 1: launching: hind legs fully stretched, body angled up.
Frame 2: in the air, rising: legs trailing behind, body stretched.
Frame 3: in the air, falling: legs spread and reaching down, belly forward, the underside glowing faintly ORANGE (the landing hurts).
FRAME RULES: exactly 3 frames, each 512x512 (strip total 1536x512), left to right with no gaps and no borders. The toad is about 200 px tall and 320 px wide when sitting. Its feet stay on the SAME ground line in every frame, 40 px above the bottom edge, and the body stays horizontally centered. Same scale in every frame. Flat solid magenta (#FF00FF) background. No ground shadow, no text, no frame numbers, no motion lines, no sparks or effects (the game draws its own).
```

### S5 Pouso: `pantano_sapo_land_tira.png`

2 quadros, no jogo: **uma vez**. Anexe `pantano_sapo_referencia.png` + uma tira já aprovada deste personagem.

```
STYLE GUIDE — "Ecos do Abismo", a 2D side-scrolling dark fantasy metroidvania. Area: THE ROTTING MARSH, a drowned academy of Oracles sunk into a bog, where young Oracles learned to edit memories and the most devoted tried it on themselves: where a memory was taken out, fungus grew.
Mood: stifling and pitiful: everything is damp, slow and half alive, and every monster was a student who wanted to get it right. Ruin, melancholy, mystery. NOT clean medieval fantasy, NOT cartoonish, NOT anime, NOT a cute mushroom forest.
Rendering: stylized hand-painted 2D game art, crisp readable silhouette, soft cel-like shading, subtle texture, clean edges suitable for a game sprite. No photorealism, no 3D render look.
Palette (base): desaturated moss-olive and peat brown (the dominant color of the area), cold grey academy stone, faded black, aged off-white paper and robes, worn gold only on old fittings. Accents only where asked: a sickly pale yellow-green for spores, spectral TEAL for echoes and parryable attacks, igneous ORANGE only for attacks that cannot be parried.
Lighting: neutral, even, from upper left.
Readability over detail. The silhouette must read clearly at small size in pure side view.

THE CHARACTER (keep identical in every image): a "Leaping Toad", a bog animal the size of a big dog, fat from eating spores. Squat heavy body of olive and peat-brown warty skin, pale off-white belly, strong folded hind legs, small cold eyes on top of the head. A cluster of pale yellow-green SPORE BUBBLES grows on its back. Under its jaw, a big THROAT SAC that is dull grey at rest. Not a student: just an animal, heavy and patient.

Using the attached reference image (same character, same scale, same ground line), create a horizontal sprite strip of 2 frames, pure side view facing RIGHT:
Frame 1: slamming into the ground, body squashed flat, mud splashing.
Frame 2: recovering to the sitting pose.
FRAME RULES: exactly 2 frames, each 512x512 (strip total 1024x512), left to right with no gaps and no borders. The toad is about 200 px tall and 320 px wide when sitting. Its feet stay on the SAME ground line in every frame, 40 px above the bottom edge, and the body stays horizontally centered. Same scale in every frame. Flat solid magenta (#FF00FF) background. No ground shadow, no text, no frame numbers, no motion lines, no sparks or effects (the game draws its own).
```

### S6 Papo inchado (aviso da língua, 0,35 s): `pantano_sapo_sac_tira.png`

2 quadros, no jogo: **uma vez, segura o quadro 2**. Anexe `pantano_sapo_referencia.png` + uma tira já aprovada deste personagem.

```
STYLE GUIDE — "Ecos do Abismo", a 2D side-scrolling dark fantasy metroidvania. Area: THE ROTTING MARSH, a drowned academy of Oracles sunk into a bog, where young Oracles learned to edit memories and the most devoted tried it on themselves: where a memory was taken out, fungus grew.
Mood: stifling and pitiful: everything is damp, slow and half alive, and every monster was a student who wanted to get it right. Ruin, melancholy, mystery. NOT clean medieval fantasy, NOT cartoonish, NOT anime, NOT a cute mushroom forest.
Rendering: stylized hand-painted 2D game art, crisp readable silhouette, soft cel-like shading, subtle texture, clean edges suitable for a game sprite. No photorealism, no 3D render look.
Palette (base): desaturated moss-olive and peat brown (the dominant color of the area), cold grey academy stone, faded black, aged off-white paper and robes, worn gold only on old fittings. Accents only where asked: a sickly pale yellow-green for spores, spectral TEAL for echoes and parryable attacks, igneous ORANGE only for attacks that cannot be parried.
Lighting: neutral, even, from upper left.
Readability over detail. The silhouette must read clearly at small size in pure side view.

THE CHARACTER (keep identical in every image): a "Leaping Toad", a bog animal the size of a big dog, fat from eating spores. Squat heavy body of olive and peat-brown warty skin, pale off-white belly, strong folded hind legs, small cold eyes on top of the head. A cluster of pale yellow-green SPORE BUBBLES grows on its back. Under its jaw, a big THROAT SAC that is dull grey at rest. Not a student: just an animal, heavy and patient.

Using the attached reference image (same character, same scale, same ground line), create a horizontal sprite strip of 2 frames, pure side view facing RIGHT:
Frame 1: the throat sac starts to inflate.
Frame 2: the throat sac HUGELY inflated and glowing bright ORANGE, the mouth tight shut, the body leaning forward.
FRAME RULES: exactly 2 frames, each 512x512 (strip total 1024x512), left to right with no gaps and no borders. The toad is about 200 px tall and 320 px wide when sitting. Its feet stay on the SAME ground line in every frame, 40 px above the bottom edge, and the body stays horizontally centered. Same scale in every frame. Flat solid magenta (#FF00FF) background. No ground shadow, no text, no frame numbers, no motion lines, no sparks or effects (the game draws its own).
```

### S7 A língua: `pantano_sapo_tongue_tira.png`

3 quadros, no jogo: **uma vez**. Anexe `pantano_sapo_referencia.png` + uma tira já aprovada deste personagem.

```
STYLE GUIDE — "Ecos do Abismo", a 2D side-scrolling dark fantasy metroidvania. Area: THE ROTTING MARSH, a drowned academy of Oracles sunk into a bog, where young Oracles learned to edit memories and the most devoted tried it on themselves: where a memory was taken out, fungus grew.
Mood: stifling and pitiful: everything is damp, slow and half alive, and every monster was a student who wanted to get it right. Ruin, melancholy, mystery. NOT clean medieval fantasy, NOT cartoonish, NOT anime, NOT a cute mushroom forest.
Rendering: stylized hand-painted 2D game art, crisp readable silhouette, soft cel-like shading, subtle texture, clean edges suitable for a game sprite. No photorealism, no 3D render look.
Palette (base): desaturated moss-olive and peat brown (the dominant color of the area), cold grey academy stone, faded black, aged off-white paper and robes, worn gold only on old fittings. Accents only where asked: a sickly pale yellow-green for spores, spectral TEAL for echoes and parryable attacks, igneous ORANGE only for attacks that cannot be parried.
Lighting: neutral, even, from upper left.
Readability over detail. The silhouette must read clearly at small size in pure side view.

THE CHARACTER (keep identical in every image): a "Leaping Toad", a bog animal the size of a big dog, fat from eating spores. Squat heavy body of olive and peat-brown warty skin, pale off-white belly, strong folded hind legs, small cold eyes on top of the head. A cluster of pale yellow-green SPORE BUBBLES grows on its back. Under its jaw, a big THROAT SAC that is dull grey at rest. Not a student: just an animal, heavy and patient.

Using the attached reference image (same character, same scale, same ground line), create a horizontal sprite strip of 3 frames, pure side view facing RIGHT:
Frame 1: the mouth snaps open, the tongue shooting out about 200 px forward.
Frame 2: the tongue fully extended straight forward, about 380 px long, its sticky tip glowing ORANGE.
Frame 3: the tongue pulling back in.
FRAME RULES: exactly 3 frames, each 512x512 (strip total 1536x512), left to right with no gaps and no borders. The toad is about 200 px tall and 320 px wide when sitting. Its feet stay on the SAME ground line in every frame, 40 px above the bottom edge, and the body stays horizontally centered. Same scale in every frame. Flat solid magenta (#FF00FF) background. No ground shadow, no text, no frame numbers, no motion lines, no sparks or effects (the game draws its own).
```

### S8 Língua presa no chão (a hora de bater): `pantano_sapo_stuck_tira.png`

2 quadros, no jogo: **laço (1,0 s)**. Anexe `pantano_sapo_referencia.png` + uma tira já aprovada deste personagem.

```
STYLE GUIDE — "Ecos do Abismo", a 2D side-scrolling dark fantasy metroidvania. Area: THE ROTTING MARSH, a drowned academy of Oracles sunk into a bog, where young Oracles learned to edit memories and the most devoted tried it on themselves: where a memory was taken out, fungus grew.
Mood: stifling and pitiful: everything is damp, slow and half alive, and every monster was a student who wanted to get it right. Ruin, melancholy, mystery. NOT clean medieval fantasy, NOT cartoonish, NOT anime, NOT a cute mushroom forest.
Rendering: stylized hand-painted 2D game art, crisp readable silhouette, soft cel-like shading, subtle texture, clean edges suitable for a game sprite. No photorealism, no 3D render look.
Palette (base): desaturated moss-olive and peat brown (the dominant color of the area), cold grey academy stone, faded black, aged off-white paper and robes, worn gold only on old fittings. Accents only where asked: a sickly pale yellow-green for spores, spectral TEAL for echoes and parryable attacks, igneous ORANGE only for attacks that cannot be parried.
Lighting: neutral, even, from upper left.
Readability over detail. The silhouette must read clearly at small size in pure side view.

THE CHARACTER (keep identical in every image): a "Leaping Toad", a bog animal the size of a big dog, fat from eating spores. Squat heavy body of olive and peat-brown warty skin, pale off-white belly, strong folded hind legs, small cold eyes on top of the head. A cluster of pale yellow-green SPORE BUBBLES grows on its back. Under its jaw, a big THROAT SAC that is dull grey at rest. Not a student: just an animal, heavy and patient.

Using the attached reference image (same character, same scale, same ground line), create a horizontal sprite strip of 2 frames, pure side view facing RIGHT:
Frame 1: the tongue stretched forward along the ground, its tip STUCK in the mud, the toad straining.
Frame 2: the same, pulling a little harder (loops with frame 1).
FRAME RULES: exactly 2 frames, each 512x512 (strip total 1024x512), left to right with no gaps and no borders. The toad is about 200 px tall and 320 px wide when sitting. Its feet stay on the SAME ground line in every frame, 40 px above the bottom edge, and the body stays horizontally centered. Same scale in every frame. Flat solid magenta (#FF00FF) background. No ground shadow, no text, no frame numbers, no motion lines, no sparks or effects (the game draws its own).
```

### S9 Desequilibrado (pogo nas costas): `pantano_sapo_offbalance_tira.png`

2 quadros, no jogo: **uma vez**. Anexe `pantano_sapo_referencia.png` + uma tira já aprovada deste personagem.

```
STYLE GUIDE — "Ecos do Abismo", a 2D side-scrolling dark fantasy metroidvania. Area: THE ROTTING MARSH, a drowned academy of Oracles sunk into a bog, where young Oracles learned to edit memories and the most devoted tried it on themselves: where a memory was taken out, fungus grew.
Mood: stifling and pitiful: everything is damp, slow and half alive, and every monster was a student who wanted to get it right. Ruin, melancholy, mystery. NOT clean medieval fantasy, NOT cartoonish, NOT anime, NOT a cute mushroom forest.
Rendering: stylized hand-painted 2D game art, crisp readable silhouette, soft cel-like shading, subtle texture, clean edges suitable for a game sprite. No photorealism, no 3D render look.
Palette (base): desaturated moss-olive and peat brown (the dominant color of the area), cold grey academy stone, faded black, aged off-white paper and robes, worn gold only on old fittings. Accents only where asked: a sickly pale yellow-green for spores, spectral TEAL for echoes and parryable attacks, igneous ORANGE only for attacks that cannot be parried.
Lighting: neutral, even, from upper left.
Readability over detail. The silhouette must read clearly at small size in pure side view.

THE CHARACTER (keep identical in every image): a "Leaping Toad", a bog animal the size of a big dog, fat from eating spores. Squat heavy body of olive and peat-brown warty skin, pale off-white belly, strong folded hind legs, small cold eyes on top of the head. A cluster of pale yellow-green SPORE BUBBLES grows on its back. Under its jaw, a big THROAT SAC that is dull grey at rest. Not a student: just an animal, heavy and patient.

Using the attached reference image (same character, same scale, same ground line), create a horizontal sprite strip of 2 frames, pure side view facing RIGHT:
Frame 1: landed on its side, legs kicking.
Frame 2: rolling back onto its feet, dazed.
FRAME RULES: exactly 2 frames, each 512x512 (strip total 1024x512), left to right with no gaps and no borders. The toad is about 200 px tall and 320 px wide when sitting. Its feet stay on the SAME ground line in every frame, 40 px above the bottom edge, and the body stays horizontally centered. Same scale in every frame. Flat solid magenta (#FF00FF) background. No ground shadow, no text, no frame numbers, no motion lines, no sparks or effects (the game draws its own).
```

### S10 Levou golpe: `pantano_sapo_hurt_tira.png`

2 quadros, no jogo: **uma vez**. Anexe `pantano_sapo_referencia.png` + uma tira já aprovada deste personagem.

```
STYLE GUIDE — "Ecos do Abismo", a 2D side-scrolling dark fantasy metroidvania. Area: THE ROTTING MARSH, a drowned academy of Oracles sunk into a bog, where young Oracles learned to edit memories and the most devoted tried it on themselves: where a memory was taken out, fungus grew.
Mood: stifling and pitiful: everything is damp, slow and half alive, and every monster was a student who wanted to get it right. Ruin, melancholy, mystery. NOT clean medieval fantasy, NOT cartoonish, NOT anime, NOT a cute mushroom forest.
Rendering: stylized hand-painted 2D game art, crisp readable silhouette, soft cel-like shading, subtle texture, clean edges suitable for a game sprite. No photorealism, no 3D render look.
Palette (base): desaturated moss-olive and peat brown (the dominant color of the area), cold grey academy stone, faded black, aged off-white paper and robes, worn gold only on old fittings. Accents only where asked: a sickly pale yellow-green for spores, spectral TEAL for echoes and parryable attacks, igneous ORANGE only for attacks that cannot be parried.
Lighting: neutral, even, from upper left.
Readability over detail. The silhouette must read clearly at small size in pure side view.

THE CHARACTER (keep identical in every image): a "Leaping Toad", a bog animal the size of a big dog, fat from eating spores. Squat heavy body of olive and peat-brown warty skin, pale off-white belly, strong folded hind legs, small cold eyes on top of the head. A cluster of pale yellow-green SPORE BUBBLES grows on its back. Under its jaw, a big THROAT SAC that is dull grey at rest. Not a student: just an animal, heavy and patient.

Using the attached reference image (same character, same scale, same ground line), create a horizontal sprite strip of 2 frames, pure side view facing RIGHT:
Frame 1: a recoil, body flinching back, a spore bubble bursting on its back.
Frame 2: back to almost the normal pose.
FRAME RULES: exactly 2 frames, each 512x512 (strip total 1024x512), left to right with no gaps and no borders. The toad is about 200 px tall and 320 px wide when sitting. Its feet stay on the SAME ground line in every frame, 40 px above the bottom edge, and the body stays horizontally centered. Same scale in every frame. Flat solid magenta (#FF00FF) background. No ground shadow, no text, no frame numbers, no motion lines, no sparks or effects (the game draws its own).
```

### S11 Postura quebrada (atordoado): `pantano_sapo_stun_tira.png`

4 quadros, no jogo: **1–2 uma vez, 3–4 em laço**. Anexe `pantano_sapo_referencia.png` + uma tira já aprovada deste personagem.

```
STYLE GUIDE — "Ecos do Abismo", a 2D side-scrolling dark fantasy metroidvania. Area: THE ROTTING MARSH, a drowned academy of Oracles sunk into a bog, where young Oracles learned to edit memories and the most devoted tried it on themselves: where a memory was taken out, fungus grew.
Mood: stifling and pitiful: everything is damp, slow and half alive, and every monster was a student who wanted to get it right. Ruin, melancholy, mystery. NOT clean medieval fantasy, NOT cartoonish, NOT anime, NOT a cute mushroom forest.
Rendering: stylized hand-painted 2D game art, crisp readable silhouette, soft cel-like shading, subtle texture, clean edges suitable for a game sprite. No photorealism, no 3D render look.
Palette (base): desaturated moss-olive and peat brown (the dominant color of the area), cold grey academy stone, faded black, aged off-white paper and robes, worn gold only on old fittings. Accents only where asked: a sickly pale yellow-green for spores, spectral TEAL for echoes and parryable attacks, igneous ORANGE only for attacks that cannot be parried.
Lighting: neutral, even, from upper left.
Readability over detail. The silhouette must read clearly at small size in pure side view.

THE CHARACTER (keep identical in every image): a "Leaping Toad", a bog animal the size of a big dog, fat from eating spores. Squat heavy body of olive and peat-brown warty skin, pale off-white belly, strong folded hind legs, small cold eyes on top of the head. A cluster of pale yellow-green SPORE BUBBLES grows on its back. Under its jaw, a big THROAT SAC that is dull grey at rest. Not a student: just an animal, heavy and patient.

Using the attached reference image (same character, same scale, same ground line), create a horizontal sprite strip of 4 frames, pure side view facing RIGHT:
Frame 1: the guard breaks: the body flips half over.
Frame 2: lying belly up, legs limp.
Frame 3: dazed: belly up, rocking slightly to the left.
Frame 4: dazed: belly up, rocking slightly to the right.
FRAME RULES: exactly 4 frames, each 512x512 (strip total 2048x512), left to right with no gaps and no borders. The toad is about 200 px tall and 320 px wide when sitting. Its feet stay on the SAME ground line in every frame, 40 px above the bottom edge, and the body stays horizontally centered. Same scale in every frame. Flat solid magenta (#FF00FF) background. No ground shadow, no text, no frame numbers, no motion lines, no sparks or effects (the game draws its own).
```

### S12 Morte: `pantano_sapo_death_tira.png`

4 quadros, no jogo: **uma vez**. Anexe `pantano_sapo_referencia.png` + uma tira já aprovada deste personagem.

```
STYLE GUIDE — "Ecos do Abismo", a 2D side-scrolling dark fantasy metroidvania. Area: THE ROTTING MARSH, a drowned academy of Oracles sunk into a bog, where young Oracles learned to edit memories and the most devoted tried it on themselves: where a memory was taken out, fungus grew.
Mood: stifling and pitiful: everything is damp, slow and half alive, and every monster was a student who wanted to get it right. Ruin, melancholy, mystery. NOT clean medieval fantasy, NOT cartoonish, NOT anime, NOT a cute mushroom forest.
Rendering: stylized hand-painted 2D game art, crisp readable silhouette, soft cel-like shading, subtle texture, clean edges suitable for a game sprite. No photorealism, no 3D render look.
Palette (base): desaturated moss-olive and peat brown (the dominant color of the area), cold grey academy stone, faded black, aged off-white paper and robes, worn gold only on old fittings. Accents only where asked: a sickly pale yellow-green for spores, spectral TEAL for echoes and parryable attacks, igneous ORANGE only for attacks that cannot be parried.
Lighting: neutral, even, from upper left.
Readability over detail. The silhouette must read clearly at small size in pure side view.

THE CHARACTER (keep identical in every image): a "Leaping Toad", a bog animal the size of a big dog, fat from eating spores. Squat heavy body of olive and peat-brown warty skin, pale off-white belly, strong folded hind legs, small cold eyes on top of the head. A cluster of pale yellow-green SPORE BUBBLES grows on its back. Under its jaw, a big THROAT SAC that is dull grey at rest. Not a student: just an animal, heavy and patient.

Using the attached reference image (same character, same scale, same ground line), create a horizontal sprite strip of 4 frames, pure side view facing RIGHT:
Frame 1: the spore bubbles on its back burst one after another.
Frame 2: the toad slumps, the throat sac deflating.
Frame 3: it sinks halfway into the mud.
Frame 4: only the top of its back and a few deflated bubbles left above the mud.
FRAME RULES: exactly 4 frames, each 512x512 (strip total 2048x512), left to right with no gaps and no borders. The toad is about 200 px tall and 320 px wide when sitting. Its feet stay on the SAME ground line in every frame, 40 px above the bottom edge, and the body stays horizontally centered. Same scale in every frame. Flat solid magenta (#FF00FF) background. No ground shadow, no text, no frame numbers, no motion lines, no sparks or effects (the game draws its own).
```

## Aluno Enlouquecido (A1–A10)

O brilho da lição é **teal** (a estocada se apara). Nada laranja no Aluno.

### A1 Referência: `pantano_aluno_referencia.png`

Gere esta primeiro. Nada para anexar.

```
STYLE GUIDE — "Ecos do Abismo", a 2D side-scrolling dark fantasy metroidvania. Area: THE ROTTING MARSH, a drowned academy of Oracles sunk into a bog, where young Oracles learned to edit memories and the most devoted tried it on themselves: where a memory was taken out, fungus grew.
Mood: stifling and pitiful: everything is damp, slow and half alive, and every monster was a student who wanted to get it right. Ruin, melancholy, mystery. NOT clean medieval fantasy, NOT cartoonish, NOT anime, NOT a cute mushroom forest.
Rendering: stylized hand-painted 2D game art, crisp readable silhouette, soft cel-like shading, subtle texture, clean edges suitable for a game sprite. No photorealism, no 3D render look.
Palette (base): desaturated moss-olive and peat brown (the dominant color of the area), cold grey academy stone, faded black, aged off-white paper and robes, worn gold only on old fittings. Accents only where asked: a sickly pale yellow-green for spores, spectral TEAL for echoes and parryable attacks, igneous ORANGE only for attacks that cannot be parried.
Lighting: neutral, even, from upper left.
Readability over detail. The silhouette must read clearly at small size in pure side view.

THE CHARACTER (keep identical in every image): a "Maddened Student", a young Oracle still in the middle of a lesson. Thin, slightly stooped, in a long torn student robe of aged off-white with a dark collar, hood down, short messy hair, a gaunt young face with empty eyes. Pale yellow-green fungus grows out of his back and his left shoulder like a shelf. In his LEFT hand an OPEN BOOK held close to the face; in his RIGHT hand a long thin iron SCRIBE'S STYLUS, like a short rapier. He murmurs while he reads.

Create a reference sheet: the SAME character three times, same scale, on the same ground line: 1) pure side view facing RIGHT, standing still; 2) the same pose as a flat dark silhouette; 3) three-quarter view facing right. Canvas 1536x512, each view in its own 512x512 cell, left to right. The student is about 380 px tall standing. His feet stay on the SAME ground line in every frame, 40 px above the bottom edge, and the body stays horizontally centered. Flat solid magenta (#FF00FF) background. No ground shadow, no text, no labels, no borders.
```

### A2 Andando, lendo: `pantano_aluno_walk_tira.png`

4 quadros, no jogo: **laço**. Anexe `pantano_aluno_referencia.png`.

```
STYLE GUIDE — "Ecos do Abismo", a 2D side-scrolling dark fantasy metroidvania. Area: THE ROTTING MARSH, a drowned academy of Oracles sunk into a bog, where young Oracles learned to edit memories and the most devoted tried it on themselves: where a memory was taken out, fungus grew.
Mood: stifling and pitiful: everything is damp, slow and half alive, and every monster was a student who wanted to get it right. Ruin, melancholy, mystery. NOT clean medieval fantasy, NOT cartoonish, NOT anime, NOT a cute mushroom forest.
Rendering: stylized hand-painted 2D game art, crisp readable silhouette, soft cel-like shading, subtle texture, clean edges suitable for a game sprite. No photorealism, no 3D render look.
Palette (base): desaturated moss-olive and peat brown (the dominant color of the area), cold grey academy stone, faded black, aged off-white paper and robes, worn gold only on old fittings. Accents only where asked: a sickly pale yellow-green for spores, spectral TEAL for echoes and parryable attacks, igneous ORANGE only for attacks that cannot be parried.
Lighting: neutral, even, from upper left.
Readability over detail. The silhouette must read clearly at small size in pure side view.

THE CHARACTER (keep identical in every image): a "Maddened Student", a young Oracle still in the middle of a lesson. Thin, slightly stooped, in a long torn student robe of aged off-white with a dark collar, hood down, short messy hair, a gaunt young face with empty eyes. Pale yellow-green fungus grows out of his back and his left shoulder like a shelf. In his LEFT hand an OPEN BOOK held close to the face; in his RIGHT hand a long thin iron SCRIBE'S STYLUS, like a short rapier. He murmurs while he reads.

Using the attached reference image (same character, same scale, same ground line), create a horizontal sprite strip of 4 frames, pure side view facing RIGHT:
Frame 1: a slow step with the left foot, reading the open book.
Frame 2: passing pose, lips moving.
Frame 3: a slow step with the right foot, the stylus hanging low.
Frame 4: passing pose again (the loop returns to frame 1).
FRAME RULES: exactly 4 frames, each 512x512 (strip total 2048x512), left to right with no gaps and no borders. The student is about 380 px tall standing. His feet stay on the SAME ground line in every frame, 40 px above the bottom edge, and the body stays horizontally centered. Same scale in every frame. Flat solid magenta (#FF00FF) background. No ground shadow, no text, no frame numbers, no motion lines, no sparks or effects (the game draws its own).
```

### A3 A lição: as duas batidas: `pantano_aluno_taps_tira.png`

3 quadros, no jogo: **uma vez (1–2 = 1ª batida, 2–3 = 2ª)**. Anexe `pantano_aluno_referencia.png` + uma tira já aprovada deste personagem.

```
STYLE GUIDE — "Ecos do Abismo", a 2D side-scrolling dark fantasy metroidvania. Area: THE ROTTING MARSH, a drowned academy of Oracles sunk into a bog, where young Oracles learned to edit memories and the most devoted tried it on themselves: where a memory was taken out, fungus grew.
Mood: stifling and pitiful: everything is damp, slow and half alive, and every monster was a student who wanted to get it right. Ruin, melancholy, mystery. NOT clean medieval fantasy, NOT cartoonish, NOT anime, NOT a cute mushroom forest.
Rendering: stylized hand-painted 2D game art, crisp readable silhouette, soft cel-like shading, subtle texture, clean edges suitable for a game sprite. No photorealism, no 3D render look.
Palette (base): desaturated moss-olive and peat brown (the dominant color of the area), cold grey academy stone, faded black, aged off-white paper and robes, worn gold only on old fittings. Accents only where asked: a sickly pale yellow-green for spores, spectral TEAL for echoes and parryable attacks, igneous ORANGE only for attacks that cannot be parried.
Lighting: neutral, even, from upper left.
Readability over detail. The silhouette must read clearly at small size in pure side view.

THE CHARACTER (keep identical in every image): a "Maddened Student", a young Oracle still in the middle of a lesson. Thin, slightly stooped, in a long torn student robe of aged off-white with a dark collar, hood down, short messy hair, a gaunt young face with empty eyes. Pale yellow-green fungus grows out of his back and his left shoulder like a shelf. In his LEFT hand an OPEN BOOK held close to the face; in his RIGHT hand a long thin iron SCRIBE'S STYLUS, like a short rapier. He murmurs while he reads.

Using the attached reference image (same character, same scale, same ground line), create a horizontal sprite strip of 3 frames, pure side view facing RIGHT:
Frame 1: the stylus raised, about to tap the open book.
Frame 2: the stylus TAPPING the page, its tip glowing TEAL.
Frame 3: the stylus raised again for the second tap, the tip still glowing TEAL.
FRAME RULES: exactly 3 frames, each 512x512 (strip total 1536x512), left to right with no gaps and no borders. The student is about 380 px tall standing. His feet stay on the SAME ground line in every frame, 40 px above the bottom edge, and the body stays horizontally centered. Same scale in every frame. Flat solid magenta (#FF00FF) background. No ground shadow, no text, no frame numbers, no motion lines, no sparks or effects (the game draws its own).
```

### A4 A estocada: `pantano_aluno_thrust_tira.png`

2 quadros, no jogo: **uma vez**. Anexe `pantano_aluno_referencia.png` + uma tira já aprovada deste personagem.

```
STYLE GUIDE — "Ecos do Abismo", a 2D side-scrolling dark fantasy metroidvania. Area: THE ROTTING MARSH, a drowned academy of Oracles sunk into a bog, where young Oracles learned to edit memories and the most devoted tried it on themselves: where a memory was taken out, fungus grew.
Mood: stifling and pitiful: everything is damp, slow and half alive, and every monster was a student who wanted to get it right. Ruin, melancholy, mystery. NOT clean medieval fantasy, NOT cartoonish, NOT anime, NOT a cute mushroom forest.
Rendering: stylized hand-painted 2D game art, crisp readable silhouette, soft cel-like shading, subtle texture, clean edges suitable for a game sprite. No photorealism, no 3D render look.
Palette (base): desaturated moss-olive and peat brown (the dominant color of the area), cold grey academy stone, faded black, aged off-white paper and robes, worn gold only on old fittings. Accents only where asked: a sickly pale yellow-green for spores, spectral TEAL for echoes and parryable attacks, igneous ORANGE only for attacks that cannot be parried.
Lighting: neutral, even, from upper left.
Readability over detail. The silhouette must read clearly at small size in pure side view.

THE CHARACTER (keep identical in every image): a "Maddened Student", a young Oracle still in the middle of a lesson. Thin, slightly stooped, in a long torn student robe of aged off-white with a dark collar, hood down, short messy hair, a gaunt young face with empty eyes. Pale yellow-green fungus grows out of his back and his left shoulder like a shelf. In his LEFT hand an OPEN BOOK held close to the face; in his RIGHT hand a long thin iron SCRIBE'S STYLUS, like a short rapier. He murmurs while he reads.

Using the attached reference image (same character, same scale, same ground line), create a horizontal sprite strip of 2 frames, pure side view facing RIGHT:
Frame 1: a fast lunge: the stylus thrust straight forward at chest height, arm fully extended, glowing TEAL, the book held back.
Frame 2: holding the lunge, the front foot planted.
FRAME RULES: exactly 2 frames, each 512x512 (strip total 1024x512), left to right with no gaps and no borders. The student is about 380 px tall standing. His feet stay on the SAME ground line in every frame, 40 px above the bottom edge, and the body stays horizontally centered. Same scale in every frame. Flat solid magenta (#FF00FF) background. No ground shadow, no text, no frame numbers, no motion lines, no sparks or effects (the game draws its own).
```

### A5 Relendo (a janela): `pantano_aluno_reread_tira.png`

2 quadros, no jogo: **laço (0,9 s)**. Anexe `pantano_aluno_referencia.png` + uma tira já aprovada deste personagem.

```
STYLE GUIDE — "Ecos do Abismo", a 2D side-scrolling dark fantasy metroidvania. Area: THE ROTTING MARSH, a drowned academy of Oracles sunk into a bog, where young Oracles learned to edit memories and the most devoted tried it on themselves: where a memory was taken out, fungus grew.
Mood: stifling and pitiful: everything is damp, slow and half alive, and every monster was a student who wanted to get it right. Ruin, melancholy, mystery. NOT clean medieval fantasy, NOT cartoonish, NOT anime, NOT a cute mushroom forest.
Rendering: stylized hand-painted 2D game art, crisp readable silhouette, soft cel-like shading, subtle texture, clean edges suitable for a game sprite. No photorealism, no 3D render look.
Palette (base): desaturated moss-olive and peat brown (the dominant color of the area), cold grey academy stone, faded black, aged off-white paper and robes, worn gold only on old fittings. Accents only where asked: a sickly pale yellow-green for spores, spectral TEAL for echoes and parryable attacks, igneous ORANGE only for attacks that cannot be parried.
Lighting: neutral, even, from upper left.
Readability over detail. The silhouette must read clearly at small size in pure side view.

THE CHARACTER (keep identical in every image): a "Maddened Student", a young Oracle still in the middle of a lesson. Thin, slightly stooped, in a long torn student robe of aged off-white with a dark collar, hood down, short messy hair, a gaunt young face with empty eyes. Pale yellow-green fungus grows out of his back and his left shoulder like a shelf. In his LEFT hand an OPEN BOOK held close to the face; in his RIGHT hand a long thin iron SCRIBE'S STYLUS, like a short rapier. He murmurs while he reads.

Using the attached reference image (same character, same scale, same ground line), create a horizontal sprite strip of 2 frames, pure side view facing RIGHT:
Frame 1: standing still, nose in the open book, the stylus forgotten at his side.
Frame 2: the same, turning his head slightly (loops with frame 1).
FRAME RULES: exactly 2 frames, each 512x512 (strip total 1024x512), left to right with no gaps and no borders. The student is about 380 px tall standing. His feet stay on the SAME ground line in every frame, 40 px above the bottom edge, and the body stays horizontally centered. Same scale in every frame. Flat solid magenta (#FF00FF) background. No ground shadow, no text, no frame numbers, no motion lines, no sparks or effects (the game draws its own).
```

### A6 Vira a página: `pantano_aluno_page_tira.png`

3 quadros, no jogo: **uma vez**. Anexe `pantano_aluno_referencia.png` + uma tira já aprovada deste personagem.

```
STYLE GUIDE — "Ecos do Abismo", a 2D side-scrolling dark fantasy metroidvania. Area: THE ROTTING MARSH, a drowned academy of Oracles sunk into a bog, where young Oracles learned to edit memories and the most devoted tried it on themselves: where a memory was taken out, fungus grew.
Mood: stifling and pitiful: everything is damp, slow and half alive, and every monster was a student who wanted to get it right. Ruin, melancholy, mystery. NOT clean medieval fantasy, NOT cartoonish, NOT anime, NOT a cute mushroom forest.
Rendering: stylized hand-painted 2D game art, crisp readable silhouette, soft cel-like shading, subtle texture, clean edges suitable for a game sprite. No photorealism, no 3D render look.
Palette (base): desaturated moss-olive and peat brown (the dominant color of the area), cold grey academy stone, faded black, aged off-white paper and robes, worn gold only on old fittings. Accents only where asked: a sickly pale yellow-green for spores, spectral TEAL for echoes and parryable attacks, igneous ORANGE only for attacks that cannot be parried.
Lighting: neutral, even, from upper left.
Readability over detail. The silhouette must read clearly at small size in pure side view.

THE CHARACTER (keep identical in every image): a "Maddened Student", a young Oracle still in the middle of a lesson. Thin, slightly stooped, in a long torn student robe of aged off-white with a dark collar, hood down, short messy hair, a gaunt young face with empty eyes. Pale yellow-green fungus grows out of his back and his left shoulder like a shelf. In his LEFT hand an OPEN BOOK held close to the face; in his RIGHT hand a long thin iron SCRIBE'S STYLUS, like a short rapier. He murmurs while he reads.

Using the attached reference image (same character, same scale, same ground line), create a horizontal sprite strip of 3 frames, pure side view facing RIGHT:
Frame 1: lifting a page with the stylus hand.
Frame 2: the page halfway turned.
Frame 3: the page turned, starting to read again.
FRAME RULES: exactly 3 frames, each 512x512 (strip total 1536x512), left to right with no gaps and no borders. The student is about 380 px tall standing. His feet stay on the SAME ground line in every frame, 40 px above the bottom edge, and the body stays horizontally centered. Same scale in every frame. Flat solid magenta (#FF00FF) background. No ground shadow, no text, no frame numbers, no motion lines, no sparks or effects (the game draws its own).
```

### A7 Levou golpe: `pantano_aluno_hurt_tira.png`

2 quadros, no jogo: **uma vez**. Anexe `pantano_aluno_referencia.png` + uma tira já aprovada deste personagem.

```
STYLE GUIDE — "Ecos do Abismo", a 2D side-scrolling dark fantasy metroidvania. Area: THE ROTTING MARSH, a drowned academy of Oracles sunk into a bog, where young Oracles learned to edit memories and the most devoted tried it on themselves: where a memory was taken out, fungus grew.
Mood: stifling and pitiful: everything is damp, slow and half alive, and every monster was a student who wanted to get it right. Ruin, melancholy, mystery. NOT clean medieval fantasy, NOT cartoonish, NOT anime, NOT a cute mushroom forest.
Rendering: stylized hand-painted 2D game art, crisp readable silhouette, soft cel-like shading, subtle texture, clean edges suitable for a game sprite. No photorealism, no 3D render look.
Palette (base): desaturated moss-olive and peat brown (the dominant color of the area), cold grey academy stone, faded black, aged off-white paper and robes, worn gold only on old fittings. Accents only where asked: a sickly pale yellow-green for spores, spectral TEAL for echoes and parryable attacks, igneous ORANGE only for attacks that cannot be parried.
Lighting: neutral, even, from upper left.
Readability over detail. The silhouette must read clearly at small size in pure side view.

THE CHARACTER (keep identical in every image): a "Maddened Student", a young Oracle still in the middle of a lesson. Thin, slightly stooped, in a long torn student robe of aged off-white with a dark collar, hood down, short messy hair, a gaunt young face with empty eyes. Pale yellow-green fungus grows out of his back and his left shoulder like a shelf. In his LEFT hand an OPEN BOOK held close to the face; in his RIGHT hand a long thin iron SCRIBE'S STYLUS, like a short rapier. He murmurs while he reads.

Using the attached reference image (same character, same scale, same ground line), create a horizontal sprite strip of 2 frames, pure side view facing RIGHT:
Frame 1: a recoil, head snapping back, the book clutched to the chest.
Frame 2: back to almost the normal pose.
FRAME RULES: exactly 2 frames, each 512x512 (strip total 1024x512), left to right with no gaps and no borders. The student is about 380 px tall standing. His feet stay on the SAME ground line in every frame, 40 px above the bottom edge, and the body stays horizontally centered. Same scale in every frame. Flat solid magenta (#FF00FF) background. No ground shadow, no text, no frame numbers, no motion lines, no sparks or effects (the game draws its own).
```

### A8 Postura quebrada: deixa cair o livro: `pantano_aluno_stun_tira.png`

4 quadros, no jogo: **1–2 uma vez, 3–4 em laço**. Anexe `pantano_aluno_referencia.png` + uma tira já aprovada deste personagem.

```
STYLE GUIDE — "Ecos do Abismo", a 2D side-scrolling dark fantasy metroidvania. Area: THE ROTTING MARSH, a drowned academy of Oracles sunk into a bog, where young Oracles learned to edit memories and the most devoted tried it on themselves: where a memory was taken out, fungus grew.
Mood: stifling and pitiful: everything is damp, slow and half alive, and every monster was a student who wanted to get it right. Ruin, melancholy, mystery. NOT clean medieval fantasy, NOT cartoonish, NOT anime, NOT a cute mushroom forest.
Rendering: stylized hand-painted 2D game art, crisp readable silhouette, soft cel-like shading, subtle texture, clean edges suitable for a game sprite. No photorealism, no 3D render look.
Palette (base): desaturated moss-olive and peat brown (the dominant color of the area), cold grey academy stone, faded black, aged off-white paper and robes, worn gold only on old fittings. Accents only where asked: a sickly pale yellow-green for spores, spectral TEAL for echoes and parryable attacks, igneous ORANGE only for attacks that cannot be parried.
Lighting: neutral, even, from upper left.
Readability over detail. The silhouette must read clearly at small size in pure side view.

THE CHARACTER (keep identical in every image): a "Maddened Student", a young Oracle still in the middle of a lesson. Thin, slightly stooped, in a long torn student robe of aged off-white with a dark collar, hood down, short messy hair, a gaunt young face with empty eyes. Pale yellow-green fungus grows out of his back and his left shoulder like a shelf. In his LEFT hand an OPEN BOOK held close to the face; in his RIGHT hand a long thin iron SCRIBE'S STYLUS, like a short rapier. He murmurs while he reads.

Using the attached reference image (same character, same scale, same ground line), create a horizontal sprite strip of 4 frames, pure side view facing RIGHT:
Frame 1: the guard breaks: the BOOK falls out of his hand, his arms thrown out.
Frame 2: kneeling, staring at the book on the ground.
Frame 3: dazed: kneeling, swaying slightly to the left.
Frame 4: dazed: kneeling, swaying slightly to the right.
FRAME RULES: exactly 4 frames, each 512x512 (strip total 2048x512), left to right with no gaps and no borders. The student is about 380 px tall standing. His feet stay on the SAME ground line in every frame, 40 px above the bottom edge, and the body stays horizontally centered. Same scale in every frame. Flat solid magenta (#FF00FF) background. No ground shadow, no text, no frame numbers, no motion lines, no sparks or effects (the game draws its own).
```

### A9 Morte: `pantano_aluno_death_tira.png`

4 quadros, no jogo: **uma vez**. Anexe `pantano_aluno_referencia.png` + uma tira já aprovada deste personagem.

```
STYLE GUIDE — "Ecos do Abismo", a 2D side-scrolling dark fantasy metroidvania. Area: THE ROTTING MARSH, a drowned academy of Oracles sunk into a bog, where young Oracles learned to edit memories and the most devoted tried it on themselves: where a memory was taken out, fungus grew.
Mood: stifling and pitiful: everything is damp, slow and half alive, and every monster was a student who wanted to get it right. Ruin, melancholy, mystery. NOT clean medieval fantasy, NOT cartoonish, NOT anime, NOT a cute mushroom forest.
Rendering: stylized hand-painted 2D game art, crisp readable silhouette, soft cel-like shading, subtle texture, clean edges suitable for a game sprite. No photorealism, no 3D render look.
Palette (base): desaturated moss-olive and peat brown (the dominant color of the area), cold grey academy stone, faded black, aged off-white paper and robes, worn gold only on old fittings. Accents only where asked: a sickly pale yellow-green for spores, spectral TEAL for echoes and parryable attacks, igneous ORANGE only for attacks that cannot be parried.
Lighting: neutral, even, from upper left.
Readability over detail. The silhouette must read clearly at small size in pure side view.

THE CHARACTER (keep identical in every image): a "Maddened Student", a young Oracle still in the middle of a lesson. Thin, slightly stooped, in a long torn student robe of aged off-white with a dark collar, hood down, short messy hair, a gaunt young face with empty eyes. Pale yellow-green fungus grows out of his back and his left shoulder like a shelf. In his LEFT hand an OPEN BOOK held close to the face; in his RIGHT hand a long thin iron SCRIBE'S STYLUS, like a short rapier. He murmurs while he reads.

Using the attached reference image (same character, same scale, same ground line), create a horizontal sprite strip of 4 frames, pure side view facing RIGHT:
Frame 1: he stops, looks at the book one last time.
Frame 2: drops to his knees, the stylus falling.
Frame 3: collapsing forward, the fungus on his back spreading over him.
Frame 4: a body under a blanket of pale fungus, the book open beside it.
FRAME RULES: exactly 4 frames, each 512x512 (strip total 2048x512), left to right with no gaps and no borders. The student is about 380 px tall standing. His feet stay on the SAME ground line in every frame, 40 px above the bottom edge, and the body stays horizontally centered. Same scale in every frame. Flat solid magenta (#FF00FF) background. No ground shadow, no text, no frame numbers, no motion lines, no sparks or effects (the game draws its own).
```

### A10 Conferir

O livro fica sempre na mão esquerda e o estilete na direita em todas as tiras.

## Folhas Soltas (L1–L6)

### L1 Referência: `pantano_folhas_referencia.png`

Gere esta primeiro. Nada para anexar. Peça três folhas diferentes (a referência mostra uma; nas tiras, varie só a escrita apagada).

```
STYLE GUIDE — "Ecos do Abismo", a 2D side-scrolling dark fantasy metroidvania. Area: THE ROTTING MARSH, a drowned academy of Oracles sunk into a bog, where young Oracles learned to edit memories and the most devoted tried it on themselves: where a memory was taken out, fungus grew.
Mood: stifling and pitiful: everything is damp, slow and half alive, and every monster was a student who wanted to get it right. Ruin, melancholy, mystery. NOT clean medieval fantasy, NOT cartoonish, NOT anime, NOT a cute mushroom forest.
Rendering: stylized hand-painted 2D game art, crisp readable silhouette, soft cel-like shading, subtle texture, clean edges suitable for a game sprite. No photorealism, no 3D render look.
Palette (base): desaturated moss-olive and peat brown (the dominant color of the area), cold grey academy stone, faded black, aged off-white paper and robes, worn gold only on old fittings. Accents only where asked: a sickly pale yellow-green for spores, spectral TEAL for echoes and parryable attacks, igneous ORANGE only for attacks that cannot be parried.
Lighting: neutral, even, from upper left.
Readability over detail. The silhouette must read clearly at small size in pure side view.

THE CHARACTER (keep identical in every image): a "Loose Leaf", a page the students tore out of themselves. A single big sheet of old aged off-white paper, damp at the edges, covered in faded handwriting lines (illegible, no real letters), slightly curled like a wing, with a faint TEAL tint along its torn edge. It has no face: only the shape of the page.

Create a reference sheet: the SAME character three times, same scale, on the same ground line: 1) pure side view facing RIGHT, standing still; 2) the same pose as a flat dark silhouette; 3) three-quarter view facing right. Canvas 1536x512, each view in its own 512x512 cell, left to right. The page is about 150 px wide and 110 px tall. When it lies on the floor it touches a ground line 40 px above the bottom edge; when it flies it stays centered in its frame. Flat solid magenta (#FF00FF) background. No ground shadow, no text, no labels, no borders.
```

### L2 Dormindo no chão: `pantano_folhas_sleep_tira.png`

2 quadros, no jogo: **laço**. Anexe `pantano_folhas_referencia.png`.

```
STYLE GUIDE — "Ecos do Abismo", a 2D side-scrolling dark fantasy metroidvania. Area: THE ROTTING MARSH, a drowned academy of Oracles sunk into a bog, where young Oracles learned to edit memories and the most devoted tried it on themselves: where a memory was taken out, fungus grew.
Mood: stifling and pitiful: everything is damp, slow and half alive, and every monster was a student who wanted to get it right. Ruin, melancholy, mystery. NOT clean medieval fantasy, NOT cartoonish, NOT anime, NOT a cute mushroom forest.
Rendering: stylized hand-painted 2D game art, crisp readable silhouette, soft cel-like shading, subtle texture, clean edges suitable for a game sprite. No photorealism, no 3D render look.
Palette (base): desaturated moss-olive and peat brown (the dominant color of the area), cold grey academy stone, faded black, aged off-white paper and robes, worn gold only on old fittings. Accents only where asked: a sickly pale yellow-green for spores, spectral TEAL for echoes and parryable attacks, igneous ORANGE only for attacks that cannot be parried.
Lighting: neutral, even, from upper left.
Readability over detail. The silhouette must read clearly at small size in pure side view.

THE CHARACTER (keep identical in every image): a "Loose Leaf", a page the students tore out of themselves. A single big sheet of old aged off-white paper, damp at the edges, covered in faded handwriting lines (illegible, no real letters), slightly curled like a wing, with a faint TEAL tint along its torn edge. It has no face: only the shape of the page.

Using the attached reference image (same character, same scale, same ground line), create a horizontal sprite strip of 2 frames, pure side view facing RIGHT:
Frame 1: lying flat on the ground like any other old page, very still.
Frame 2: the same, one corner lifting a little in a draft (loops with frame 1).
FRAME RULES: exactly 2 frames, each 512x512 (strip total 1024x512), left to right with no gaps and no borders. The page is about 150 px wide and 110 px tall. When it lies on the floor it touches a ground line 40 px above the bottom edge; when it flies it stays centered in its frame. Same scale in every frame. Flat solid magenta (#FF00FF) background. No ground shadow, no text, no frame numbers, no motion lines, no sparks or effects (the game draws its own).
```

### L3 Acordando (o farfalhar): `pantano_folhas_wake_tira.png`

3 quadros, no jogo: **uma vez**. Anexe `pantano_folhas_referencia.png` + uma tira já aprovada deste personagem.

```
STYLE GUIDE — "Ecos do Abismo", a 2D side-scrolling dark fantasy metroidvania. Area: THE ROTTING MARSH, a drowned academy of Oracles sunk into a bog, where young Oracles learned to edit memories and the most devoted tried it on themselves: where a memory was taken out, fungus grew.
Mood: stifling and pitiful: everything is damp, slow and half alive, and every monster was a student who wanted to get it right. Ruin, melancholy, mystery. NOT clean medieval fantasy, NOT cartoonish, NOT anime, NOT a cute mushroom forest.
Rendering: stylized hand-painted 2D game art, crisp readable silhouette, soft cel-like shading, subtle texture, clean edges suitable for a game sprite. No photorealism, no 3D render look.
Palette (base): desaturated moss-olive and peat brown (the dominant color of the area), cold grey academy stone, faded black, aged off-white paper and robes, worn gold only on old fittings. Accents only where asked: a sickly pale yellow-green for spores, spectral TEAL for echoes and parryable attacks, igneous ORANGE only for attacks that cannot be parried.
Lighting: neutral, even, from upper left.
Readability over detail. The silhouette must read clearly at small size in pure side view.

THE CHARACTER (keep identical in every image): a "Loose Leaf", a page the students tore out of themselves. A single big sheet of old aged off-white paper, damp at the edges, covered in faded handwriting lines (illegible, no real letters), slightly curled like a wing, with a faint TEAL tint along its torn edge. It has no face: only the shape of the page.

Using the attached reference image (same character, same scale, same ground line), create a horizontal sprite strip of 3 frames, pure side view facing RIGHT:
Frame 1: the page curling up from the ground.
Frame 2: rising into the air, edges fluttering.
Frame 3: floating upright, curved like a wing.
FRAME RULES: exactly 3 frames, each 512x512 (strip total 1536x512), left to right with no gaps and no borders. The page is about 150 px wide and 110 px tall. When it lies on the floor it touches a ground line 40 px above the bottom edge; when it flies it stays centered in its frame. Same scale in every frame. Flat solid magenta (#FF00FF) background. No ground shadow, no text, no frame numbers, no motion lines, no sparks or effects (the game draws its own).
```

### L4 Voando: `pantano_folhas_fly_tira.png`

3 quadros, no jogo: **laço**. Anexe `pantano_folhas_referencia.png` + uma tira já aprovada deste personagem.

```
STYLE GUIDE — "Ecos do Abismo", a 2D side-scrolling dark fantasy metroidvania. Area: THE ROTTING MARSH, a drowned academy of Oracles sunk into a bog, where young Oracles learned to edit memories and the most devoted tried it on themselves: where a memory was taken out, fungus grew.
Mood: stifling and pitiful: everything is damp, slow and half alive, and every monster was a student who wanted to get it right. Ruin, melancholy, mystery. NOT clean medieval fantasy, NOT cartoonish, NOT anime, NOT a cute mushroom forest.
Rendering: stylized hand-painted 2D game art, crisp readable silhouette, soft cel-like shading, subtle texture, clean edges suitable for a game sprite. No photorealism, no 3D render look.
Palette (base): desaturated moss-olive and peat brown (the dominant color of the area), cold grey academy stone, faded black, aged off-white paper and robes, worn gold only on old fittings. Accents only where asked: a sickly pale yellow-green for spores, spectral TEAL for echoes and parryable attacks, igneous ORANGE only for attacks that cannot be parried.
Lighting: neutral, even, from upper left.
Readability over detail. The silhouette must read clearly at small size in pure side view.

THE CHARACTER (keep identical in every image): a "Loose Leaf", a page the students tore out of themselves. A single big sheet of old aged off-white paper, damp at the edges, covered in faded handwriting lines (illegible, no real letters), slightly curled like a wing, with a faint TEAL tint along its torn edge. It has no face: only the shape of the page.

Using the attached reference image (same character, same scale, same ground line), create a horizontal sprite strip of 3 frames, pure side view facing RIGHT:
Frame 1: floating, edges curled up.
Frame 2: floating, edges flat.
Frame 3: floating, edges curled down (loops with frame 1).
FRAME RULES: exactly 3 frames, each 512x512 (strip total 1536x512), left to right with no gaps and no borders. The page is about 150 px wide and 110 px tall. When it lies on the floor it touches a ground line 40 px above the bottom edge; when it flies it stays centered in its frame. Same scale in every frame. Flat solid magenta (#FF00FF) background. No ground shadow, no text, no frame numbers, no motion lines, no sparks or effects (the game draws its own).
```

### L5 Treme e mergulha: `pantano_folhas_dive_tira.png`

3 quadros, no jogo: **1–2 em laço no aviso (0,4 s), 3 no mergulho**. Anexe `pantano_folhas_referencia.png` + uma tira já aprovada deste personagem.

```
STYLE GUIDE — "Ecos do Abismo", a 2D side-scrolling dark fantasy metroidvania. Area: THE ROTTING MARSH, a drowned academy of Oracles sunk into a bog, where young Oracles learned to edit memories and the most devoted tried it on themselves: where a memory was taken out, fungus grew.
Mood: stifling and pitiful: everything is damp, slow and half alive, and every monster was a student who wanted to get it right. Ruin, melancholy, mystery. NOT clean medieval fantasy, NOT cartoonish, NOT anime, NOT a cute mushroom forest.
Rendering: stylized hand-painted 2D game art, crisp readable silhouette, soft cel-like shading, subtle texture, clean edges suitable for a game sprite. No photorealism, no 3D render look.
Palette (base): desaturated moss-olive and peat brown (the dominant color of the area), cold grey academy stone, faded black, aged off-white paper and robes, worn gold only on old fittings. Accents only where asked: a sickly pale yellow-green for spores, spectral TEAL for echoes and parryable attacks, igneous ORANGE only for attacks that cannot be parried.
Lighting: neutral, even, from upper left.
Readability over detail. The silhouette must read clearly at small size in pure side view.

THE CHARACTER (keep identical in every image): a "Loose Leaf", a page the students tore out of themselves. A single big sheet of old aged off-white paper, damp at the edges, covered in faded handwriting lines (illegible, no real letters), slightly curled like a wing, with a faint TEAL tint along its torn edge. It has no face: only the shape of the page.

Using the attached reference image (same character, same scale, same ground line), create a horizontal sprite strip of 3 frames, pure side view facing RIGHT:
Frame 1: stopped in mid-air, trembling, its torn edge glowing brighter TEAL.
Frame 2: the same, trembling the other way.
Frame 3: diving forward and down edge-first like a thrown blade.
FRAME RULES: exactly 3 frames, each 512x512 (strip total 1536x512), left to right with no gaps and no borders. The page is about 150 px wide and 110 px tall. When it lies on the floor it touches a ground line 40 px above the bottom edge; when it flies it stays centered in its frame. Same scale in every frame. Flat solid magenta (#FF00FF) background. No ground shadow, no text, no frame numbers, no motion lines, no sparks or effects (the game draws its own).
```

### L6 Rasga (morte): `pantano_folhas_tear_tira.png`

3 quadros, no jogo: **uma vez**. Anexe `pantano_folhas_referencia.png` + uma tira já aprovada deste personagem.

```
STYLE GUIDE — "Ecos do Abismo", a 2D side-scrolling dark fantasy metroidvania. Area: THE ROTTING MARSH, a drowned academy of Oracles sunk into a bog, where young Oracles learned to edit memories and the most devoted tried it on themselves: where a memory was taken out, fungus grew.
Mood: stifling and pitiful: everything is damp, slow and half alive, and every monster was a student who wanted to get it right. Ruin, melancholy, mystery. NOT clean medieval fantasy, NOT cartoonish, NOT anime, NOT a cute mushroom forest.
Rendering: stylized hand-painted 2D game art, crisp readable silhouette, soft cel-like shading, subtle texture, clean edges suitable for a game sprite. No photorealism, no 3D render look.
Palette (base): desaturated moss-olive and peat brown (the dominant color of the area), cold grey academy stone, faded black, aged off-white paper and robes, worn gold only on old fittings. Accents only where asked: a sickly pale yellow-green for spores, spectral TEAL for echoes and parryable attacks, igneous ORANGE only for attacks that cannot be parried.
Lighting: neutral, even, from upper left.
Readability over detail. The silhouette must read clearly at small size in pure side view.

THE CHARACTER (keep identical in every image): a "Loose Leaf", a page the students tore out of themselves. A single big sheet of old aged off-white paper, damp at the edges, covered in faded handwriting lines (illegible, no real letters), slightly curled like a wing, with a faint TEAL tint along its torn edge. It has no face: only the shape of the page.

Using the attached reference image (same character, same scale, same ground line), create a horizontal sprite strip of 3 frames, pure side view facing RIGHT:
Frame 1: a tear running down the middle of the page.
Frame 2: torn in two halves pulling apart.
Frame 3: small scraps of paper falling.
FRAME RULES: exactly 3 frames, each 512x512 (strip total 1536x512), left to right with no gaps and no borders. The page is about 150 px wide and 110 px tall. When it lies on the floor it touches a ground line 40 px above the bottom edge; when it flies it stays centered in its frame. Same scale in every frame. Flat solid magenta (#FF00FF) background. No ground shadow, no text, no frame numbers, no motion lines, no sparks or effects (the game draws its own).
```

## A Primeira da Turma (P-1–P-14)

Elite: tem de parecer uma pessoa (o cuidado da Liriel e da Elowen). Régua **teal** (aparável); página e avanço com o
livro em **laranja**. A túnica dela é a única **limpa** do Pântano.

### P-1 Referência: `pantano_primeira_referencia.png`

Gere esta primeiro. Nada para anexar.

```
STYLE GUIDE — "Ecos do Abismo", a 2D side-scrolling dark fantasy metroidvania. Area: THE ROTTING MARSH, a drowned academy of Oracles sunk into a bog, where young Oracles learned to edit memories and the most devoted tried it on themselves: where a memory was taken out, fungus grew.
Mood: stifling and pitiful: everything is damp, slow and half alive, and every monster was a student who wanted to get it right. Ruin, melancholy, mystery. NOT clean medieval fantasy, NOT cartoonish, NOT anime, NOT a cute mushroom forest.
Rendering: stylized hand-painted 2D game art, crisp readable silhouette, soft cel-like shading, subtle texture, clean edges suitable for a game sprite. No photorealism, no 3D render look.
Palette (base): desaturated moss-olive and peat brown (the dominant color of the area), cold grey academy stone, faded black, aged off-white paper and robes, worn gold only on old fittings. Accents only where asked: a sickly pale yellow-green for spores, spectral TEAL for echoes and parryable attacks, igneous ORANGE only for attacks that cannot be parried.
Lighting: neutral, even, from upper left.
Readability over detail. The silhouette must read clearly at small size in pure side view.

THE CHARACTER (keep identical in every image): "The Top of the Class", the best student of the drowned academy. She erased every mistake she ever made, and so she never makes the same mistake twice. A young Oracle woman, tall and very straight, in a CLEAN student robe of aged off-white with a dark collar (the only robe in the marsh without fungus), hair pulled back tight, a calm face with no expression. A thick CLOSED BOOK is strapped to her LEFT forearm like a small shield, with a few white chalk tally marks on its cover. In her RIGHT hand a long iron RULER, used like a sword. Her posture is that of someone who always answers correctly. She must look like a specific person, not a generic enemy.

Create a reference sheet: the SAME character three times, same scale, on the same ground line: 1) pure side view facing RIGHT, standing still; 2) the same pose as a flat dark silhouette; 3) three-quarter view facing right. Canvas 1536x512, each view in its own 512x512 cell, left to right. She is about 430 px tall standing. Her feet stay on the SAME ground line in every frame, 40 px above the bottom edge, and the body stays horizontally centered. Flat solid magenta (#FF00FF) background. No ground shadow, no text, no labels, no borders.
```

### P-2 Em guarda: `pantano_primeira_idle_tira.png`

4 quadros, no jogo: **laço**. Anexe `pantano_primeira_referencia.png`.

```
STYLE GUIDE — "Ecos do Abismo", a 2D side-scrolling dark fantasy metroidvania. Area: THE ROTTING MARSH, a drowned academy of Oracles sunk into a bog, where young Oracles learned to edit memories and the most devoted tried it on themselves: where a memory was taken out, fungus grew.
Mood: stifling and pitiful: everything is damp, slow and half alive, and every monster was a student who wanted to get it right. Ruin, melancholy, mystery. NOT clean medieval fantasy, NOT cartoonish, NOT anime, NOT a cute mushroom forest.
Rendering: stylized hand-painted 2D game art, crisp readable silhouette, soft cel-like shading, subtle texture, clean edges suitable for a game sprite. No photorealism, no 3D render look.
Palette (base): desaturated moss-olive and peat brown (the dominant color of the area), cold grey academy stone, faded black, aged off-white paper and robes, worn gold only on old fittings. Accents only where asked: a sickly pale yellow-green for spores, spectral TEAL for echoes and parryable attacks, igneous ORANGE only for attacks that cannot be parried.
Lighting: neutral, even, from upper left.
Readability over detail. The silhouette must read clearly at small size in pure side view.

THE CHARACTER (keep identical in every image): "The Top of the Class", the best student of the drowned academy. She erased every mistake she ever made, and so she never makes the same mistake twice. A young Oracle woman, tall and very straight, in a CLEAN student robe of aged off-white with a dark collar (the only robe in the marsh without fungus), hair pulled back tight, a calm face with no expression. A thick CLOSED BOOK is strapped to her LEFT forearm like a small shield, with a few white chalk tally marks on its cover. In her RIGHT hand a long iron RULER, used like a sword. Her posture is that of someone who always answers correctly. She must look like a specific person, not a generic enemy.

Using the attached reference image (same character, same scale, same ground line), create a horizontal sprite strip of 4 frames, pure side view facing RIGHT:
Frame 1: standing in guard, the book-shield forward, the ruler held low and back.
Frame 2: the same, a calm breath.
Frame 3: the same, eyes following something.
Frame 4: the same (loops with frame 1).
FRAME RULES: exactly 4 frames, each 512x512 (strip total 2048x512), left to right with no gaps and no borders. She is about 430 px tall standing. Her feet stay on the SAME ground line in every frame, 40 px above the bottom edge, and the body stays horizontally centered. Same scale in every frame. Flat solid magenta (#FF00FF) background. No ground shadow, no text, no frame numbers, no motion lines, no sparks or effects (the game draws its own).
```

### P-3 Andando: `pantano_primeira_walk_tira.png`

4 quadros, no jogo: **laço**. Anexe `pantano_primeira_referencia.png` + uma tira já aprovada deste personagem.

```
STYLE GUIDE — "Ecos do Abismo", a 2D side-scrolling dark fantasy metroidvania. Area: THE ROTTING MARSH, a drowned academy of Oracles sunk into a bog, where young Oracles learned to edit memories and the most devoted tried it on themselves: where a memory was taken out, fungus grew.
Mood: stifling and pitiful: everything is damp, slow and half alive, and every monster was a student who wanted to get it right. Ruin, melancholy, mystery. NOT clean medieval fantasy, NOT cartoonish, NOT anime, NOT a cute mushroom forest.
Rendering: stylized hand-painted 2D game art, crisp readable silhouette, soft cel-like shading, subtle texture, clean edges suitable for a game sprite. No photorealism, no 3D render look.
Palette (base): desaturated moss-olive and peat brown (the dominant color of the area), cold grey academy stone, faded black, aged off-white paper and robes, worn gold only on old fittings. Accents only where asked: a sickly pale yellow-green for spores, spectral TEAL for echoes and parryable attacks, igneous ORANGE only for attacks that cannot be parried.
Lighting: neutral, even, from upper left.
Readability over detail. The silhouette must read clearly at small size in pure side view.

THE CHARACTER (keep identical in every image): "The Top of the Class", the best student of the drowned academy. She erased every mistake she ever made, and so she never makes the same mistake twice. A young Oracle woman, tall and very straight, in a CLEAN student robe of aged off-white with a dark collar (the only robe in the marsh without fungus), hair pulled back tight, a calm face with no expression. A thick CLOSED BOOK is strapped to her LEFT forearm like a small shield, with a few white chalk tally marks on its cover. In her RIGHT hand a long iron RULER, used like a sword. Her posture is that of someone who always answers correctly. She must look like a specific person, not a generic enemy.

Using the attached reference image (same character, same scale, same ground line), create a horizontal sprite strip of 4 frames, pure side view facing RIGHT:
Frame 1: a precise step with the left foot, book forward.
Frame 2: passing pose.
Frame 3: a precise step with the right foot.
Frame 4: passing pose again.
FRAME RULES: exactly 4 frames, each 512x512 (strip total 2048x512), left to right with no gaps and no borders. She is about 430 px tall standing. Her feet stay on the SAME ground line in every frame, 40 px above the bottom edge, and the body stays horizontally centered. Same scale in every frame. Flat solid magenta (#FF00FF) background. No ground shadow, no text, no frame numbers, no motion lines, no sparks or effects (the game draws its own).
```

### P-4 Aviso da régua (0,45 s): `pantano_primeira_ruler_windup_tira.png`

2 quadros, no jogo: **uma vez, segura o quadro 2**. Anexe `pantano_primeira_referencia.png` + uma tira já aprovada deste personagem.

```
STYLE GUIDE — "Ecos do Abismo", a 2D side-scrolling dark fantasy metroidvania. Area: THE ROTTING MARSH, a drowned academy of Oracles sunk into a bog, where young Oracles learned to edit memories and the most devoted tried it on themselves: where a memory was taken out, fungus grew.
Mood: stifling and pitiful: everything is damp, slow and half alive, and every monster was a student who wanted to get it right. Ruin, melancholy, mystery. NOT clean medieval fantasy, NOT cartoonish, NOT anime, NOT a cute mushroom forest.
Rendering: stylized hand-painted 2D game art, crisp readable silhouette, soft cel-like shading, subtle texture, clean edges suitable for a game sprite. No photorealism, no 3D render look.
Palette (base): desaturated moss-olive and peat brown (the dominant color of the area), cold grey academy stone, faded black, aged off-white paper and robes, worn gold only on old fittings. Accents only where asked: a sickly pale yellow-green for spores, spectral TEAL for echoes and parryable attacks, igneous ORANGE only for attacks that cannot be parried.
Lighting: neutral, even, from upper left.
Readability over detail. The silhouette must read clearly at small size in pure side view.

THE CHARACTER (keep identical in every image): "The Top of the Class", the best student of the drowned academy. She erased every mistake she ever made, and so she never makes the same mistake twice. A young Oracle woman, tall and very straight, in a CLEAN student robe of aged off-white with a dark collar (the only robe in the marsh without fungus), hair pulled back tight, a calm face with no expression. A thick CLOSED BOOK is strapped to her LEFT forearm like a small shield, with a few white chalk tally marks on its cover. In her RIGHT hand a long iron RULER, used like a sword. Her posture is that of someone who always answers correctly. She must look like a specific person, not a generic enemy.

Using the attached reference image (same character, same scale, same ground line), create a horizontal sprite strip of 2 frames, pure side view facing RIGHT:
Frame 1: raising the ruler above her head.
Frame 2: the ruler held HIGH, its edge glowing TEAL, the body still and exact.
FRAME RULES: exactly 2 frames, each 512x512 (strip total 1024x512), left to right with no gaps and no borders. She is about 430 px tall standing. Her feet stay on the SAME ground line in every frame, 40 px above the bottom edge, and the body stays horizontally centered. Same scale in every frame. Flat solid magenta (#FF00FF) background. No ground shadow, no text, no frame numbers, no motion lines, no sparks or effects (the game draws its own).
```

### P-5 A régua desce: `pantano_primeira_ruler_strike_tira.png`

2 quadros, no jogo: **uma vez**. Anexe `pantano_primeira_referencia.png` + uma tira já aprovada deste personagem.

```
STYLE GUIDE — "Ecos do Abismo", a 2D side-scrolling dark fantasy metroidvania. Area: THE ROTTING MARSH, a drowned academy of Oracles sunk into a bog, where young Oracles learned to edit memories and the most devoted tried it on themselves: where a memory was taken out, fungus grew.
Mood: stifling and pitiful: everything is damp, slow and half alive, and every monster was a student who wanted to get it right. Ruin, melancholy, mystery. NOT clean medieval fantasy, NOT cartoonish, NOT anime, NOT a cute mushroom forest.
Rendering: stylized hand-painted 2D game art, crisp readable silhouette, soft cel-like shading, subtle texture, clean edges suitable for a game sprite. No photorealism, no 3D render look.
Palette (base): desaturated moss-olive and peat brown (the dominant color of the area), cold grey academy stone, faded black, aged off-white paper and robes, worn gold only on old fittings. Accents only where asked: a sickly pale yellow-green for spores, spectral TEAL for echoes and parryable attacks, igneous ORANGE only for attacks that cannot be parried.
Lighting: neutral, even, from upper left.
Readability over detail. The silhouette must read clearly at small size in pure side view.

THE CHARACTER (keep identical in every image): "The Top of the Class", the best student of the drowned academy. She erased every mistake she ever made, and so she never makes the same mistake twice. A young Oracle woman, tall and very straight, in a CLEAN student robe of aged off-white with a dark collar (the only robe in the marsh without fungus), hair pulled back tight, a calm face with no expression. A thick CLOSED BOOK is strapped to her LEFT forearm like a small shield, with a few white chalk tally marks on its cover. In her RIGHT hand a long iron RULER, used like a sword. Her posture is that of someone who always answers correctly. She must look like a specific person, not a generic enemy.

Using the attached reference image (same character, same scale, same ground line), create a horizontal sprite strip of 2 frames, pure side view facing RIGHT:
Frame 1: the ruler slashing down in front of her.
Frame 2: the ruler down at the end of the strike, the body balanced.
FRAME RULES: exactly 2 frames, each 512x512 (strip total 1024x512), left to right with no gaps and no borders. She is about 430 px tall standing. Her feet stay on the SAME ground line in every frame, 40 px above the bottom edge, and the body stays horizontally centered. Same scale in every frame. Flat solid magenta (#FF00FF) background. No ground shadow, no text, no frame numbers, no motion lines, no sparks or effects (the game draws its own).
```

### P-6 Arranca e joga a página: `pantano_primeira_page_throw_tira.png`

3 quadros, no jogo: **uma vez**. Anexe `pantano_primeira_referencia.png` + uma tira já aprovada deste personagem.

```
STYLE GUIDE — "Ecos do Abismo", a 2D side-scrolling dark fantasy metroidvania. Area: THE ROTTING MARSH, a drowned academy of Oracles sunk into a bog, where young Oracles learned to edit memories and the most devoted tried it on themselves: where a memory was taken out, fungus grew.
Mood: stifling and pitiful: everything is damp, slow and half alive, and every monster was a student who wanted to get it right. Ruin, melancholy, mystery. NOT clean medieval fantasy, NOT cartoonish, NOT anime, NOT a cute mushroom forest.
Rendering: stylized hand-painted 2D game art, crisp readable silhouette, soft cel-like shading, subtle texture, clean edges suitable for a game sprite. No photorealism, no 3D render look.
Palette (base): desaturated moss-olive and peat brown (the dominant color of the area), cold grey academy stone, faded black, aged off-white paper and robes, worn gold only on old fittings. Accents only where asked: a sickly pale yellow-green for spores, spectral TEAL for echoes and parryable attacks, igneous ORANGE only for attacks that cannot be parried.
Lighting: neutral, even, from upper left.
Readability over detail. The silhouette must read clearly at small size in pure side view.

THE CHARACTER (keep identical in every image): "The Top of the Class", the best student of the drowned academy. She erased every mistake she ever made, and so she never makes the same mistake twice. A young Oracle woman, tall and very straight, in a CLEAN student robe of aged off-white with a dark collar (the only robe in the marsh without fungus), hair pulled back tight, a calm face with no expression. A thick CLOSED BOOK is strapped to her LEFT forearm like a small shield, with a few white chalk tally marks on its cover. In her RIGHT hand a long iron RULER, used like a sword. Her posture is that of someone who always answers correctly. She must look like a specific person, not a generic enemy.

Using the attached reference image (same character, same scale, same ground line), create a horizontal sprite strip of 3 frames, pure side view facing RIGHT:
Frame 1: opening the book-shield and gripping a page.
Frame 2: tearing the page out, its edge glowing ORANGE.
Frame 3: throwing it forward with a flick of the wrist (the page leaves here; do not draw it flying).
FRAME RULES: exactly 3 frames, each 512x512 (strip total 1536x512), left to right with no gaps and no borders. She is about 430 px tall standing. Her feet stay on the SAME ground line in every frame, 40 px above the bottom edge, and the body stays horizontally centered. Same scale in every frame. Flat solid magenta (#FF00FF) background. No ground shadow, no text, no frame numbers, no motion lines, no sparks or effects (the game draws its own).
```

### P-7 Aviso do avanço com o livro (0,5 s): `pantano_primeira_charge_windup_tira.png`

2 quadros, no jogo: **uma vez, segura o quadro 2**. Anexe `pantano_primeira_referencia.png` + uma tira já aprovada deste personagem.

```
STYLE GUIDE — "Ecos do Abismo", a 2D side-scrolling dark fantasy metroidvania. Area: THE ROTTING MARSH, a drowned academy of Oracles sunk into a bog, where young Oracles learned to edit memories and the most devoted tried it on themselves: where a memory was taken out, fungus grew.
Mood: stifling and pitiful: everything is damp, slow and half alive, and every monster was a student who wanted to get it right. Ruin, melancholy, mystery. NOT clean medieval fantasy, NOT cartoonish, NOT anime, NOT a cute mushroom forest.
Rendering: stylized hand-painted 2D game art, crisp readable silhouette, soft cel-like shading, subtle texture, clean edges suitable for a game sprite. No photorealism, no 3D render look.
Palette (base): desaturated moss-olive and peat brown (the dominant color of the area), cold grey academy stone, faded black, aged off-white paper and robes, worn gold only on old fittings. Accents only where asked: a sickly pale yellow-green for spores, spectral TEAL for echoes and parryable attacks, igneous ORANGE only for attacks that cannot be parried.
Lighting: neutral, even, from upper left.
Readability over detail. The silhouette must read clearly at small size in pure side view.

THE CHARACTER (keep identical in every image): "The Top of the Class", the best student of the drowned academy. She erased every mistake she ever made, and so she never makes the same mistake twice. A young Oracle woman, tall and very straight, in a CLEAN student robe of aged off-white with a dark collar (the only robe in the marsh without fungus), hair pulled back tight, a calm face with no expression. A thick CLOSED BOOK is strapped to her LEFT forearm like a small shield, with a few white chalk tally marks on its cover. In her RIGHT hand a long iron RULER, used like a sword. Her posture is that of someone who always answers correctly. She must look like a specific person, not a generic enemy.

Using the attached reference image (same character, same scale, same ground line), create a horizontal sprite strip of 2 frames, pure side view facing RIGHT:
Frame 1: bringing the closed book in front of her body.
Frame 2: crouched behind the book-shield, its edges glowing ORANGE, ready to push forward.
FRAME RULES: exactly 2 frames, each 512x512 (strip total 1024x512), left to right with no gaps and no borders. She is about 430 px tall standing. Her feet stay on the SAME ground line in every frame, 40 px above the bottom edge, and the body stays horizontally centered. Same scale in every frame. Flat solid magenta (#FF00FF) background. No ground shadow, no text, no frame numbers, no motion lines, no sparks or effects (the game draws its own).
```

### P-8 Avanço com o livro: `pantano_primeira_charge_tira.png`

2 quadros, no jogo: **laço durante o avanço**. Anexe `pantano_primeira_referencia.png` + uma tira já aprovada deste personagem.

```
STYLE GUIDE — "Ecos do Abismo", a 2D side-scrolling dark fantasy metroidvania. Area: THE ROTTING MARSH, a drowned academy of Oracles sunk into a bog, where young Oracles learned to edit memories and the most devoted tried it on themselves: where a memory was taken out, fungus grew.
Mood: stifling and pitiful: everything is damp, slow and half alive, and every monster was a student who wanted to get it right. Ruin, melancholy, mystery. NOT clean medieval fantasy, NOT cartoonish, NOT anime, NOT a cute mushroom forest.
Rendering: stylized hand-painted 2D game art, crisp readable silhouette, soft cel-like shading, subtle texture, clean edges suitable for a game sprite. No photorealism, no 3D render look.
Palette (base): desaturated moss-olive and peat brown (the dominant color of the area), cold grey academy stone, faded black, aged off-white paper and robes, worn gold only on old fittings. Accents only where asked: a sickly pale yellow-green for spores, spectral TEAL for echoes and parryable attacks, igneous ORANGE only for attacks that cannot be parried.
Lighting: neutral, even, from upper left.
Readability over detail. The silhouette must read clearly at small size in pure side view.

THE CHARACTER (keep identical in every image): "The Top of the Class", the best student of the drowned academy. She erased every mistake she ever made, and so she never makes the same mistake twice. A young Oracle woman, tall and very straight, in a CLEAN student robe of aged off-white with a dark collar (the only robe in the marsh without fungus), hair pulled back tight, a calm face with no expression. A thick CLOSED BOOK is strapped to her LEFT forearm like a small shield, with a few white chalk tally marks on its cover. In her RIGHT hand a long iron RULER, used like a sword. Her posture is that of someone who always answers correctly. She must look like a specific person, not a generic enemy.

Using the attached reference image (same character, same scale, same ground line), create a horizontal sprite strip of 2 frames, pure side view facing RIGHT:
Frame 1: driving forward behind the book, long stride.
Frame 2: the same, the other foot forward.
FRAME RULES: exactly 2 frames, each 512x512 (strip total 1024x512), left to right with no gaps and no borders. She is about 430 px tall standing. Her feet stay on the SAME ground line in every frame, 40 px above the bottom edge, and the body stays horizontally centered. Same scale in every frame. Flat solid magenta (#FF00FF) background. No ground shadow, no text, no frame numbers, no motion lines, no sparks or effects (the game draws its own).
```

### P-9 Devolve o golpe repetido: `pantano_primeira_counter_tira.png`

3 quadros, no jogo: **uma vez**. Anexe `pantano_primeira_referencia.png` + uma tira já aprovada deste personagem.

```
STYLE GUIDE — "Ecos do Abismo", a 2D side-scrolling dark fantasy metroidvania. Area: THE ROTTING MARSH, a drowned academy of Oracles sunk into a bog, where young Oracles learned to edit memories and the most devoted tried it on themselves: where a memory was taken out, fungus grew.
Mood: stifling and pitiful: everything is damp, slow and half alive, and every monster was a student who wanted to get it right. Ruin, melancholy, mystery. NOT clean medieval fantasy, NOT cartoonish, NOT anime, NOT a cute mushroom forest.
Rendering: stylized hand-painted 2D game art, crisp readable silhouette, soft cel-like shading, subtle texture, clean edges suitable for a game sprite. No photorealism, no 3D render look.
Palette (base): desaturated moss-olive and peat brown (the dominant color of the area), cold grey academy stone, faded black, aged off-white paper and robes, worn gold only on old fittings. Accents only where asked: a sickly pale yellow-green for spores, spectral TEAL for echoes and parryable attacks, igneous ORANGE only for attacks that cannot be parried.
Lighting: neutral, even, from upper left.
Readability over detail. The silhouette must read clearly at small size in pure side view.

THE CHARACTER (keep identical in every image): "The Top of the Class", the best student of the drowned academy. She erased every mistake she ever made, and so she never makes the same mistake twice. A young Oracle woman, tall and very straight, in a CLEAN student robe of aged off-white with a dark collar (the only robe in the marsh without fungus), hair pulled back tight, a calm face with no expression. A thick CLOSED BOOK is strapped to her LEFT forearm like a small shield, with a few white chalk tally marks on its cover. In her RIGHT hand a long iron RULER, used like a sword. Her posture is that of someone who always answers correctly. She must look like a specific person, not a generic enemy.

Using the attached reference image (same character, same scale, same ground line), create a horizontal sprite strip of 3 frames, pure side view facing RIGHT:
Frame 1: the book-shield turned sharply to meet a blow, its cover flashing WHITE.
Frame 2: pushing the blow back, the book open like a fan.
Frame 3: back in guard, one more chalk mark on the cover.
FRAME RULES: exactly 3 frames, each 512x512 (strip total 1536x512), left to right with no gaps and no borders. She is about 430 px tall standing. Her feet stay on the SAME ground line in every frame, 40 px above the bottom edge, and the body stays horizontally centered. Same scale in every frame. Flat solid magenta (#FF00FF) background. No ground shadow, no text, no frame numbers, no motion lines, no sparks or effects (the game draws its own).
```

### P-10 Larga o livro (abaixo de 50%): `pantano_primeira_drop_book_tira.png`

3 quadros, no jogo: **uma vez**. Anexe `pantano_primeira_referencia.png` + uma tira já aprovada deste personagem.

```
STYLE GUIDE — "Ecos do Abismo", a 2D side-scrolling dark fantasy metroidvania. Area: THE ROTTING MARSH, a drowned academy of Oracles sunk into a bog, where young Oracles learned to edit memories and the most devoted tried it on themselves: where a memory was taken out, fungus grew.
Mood: stifling and pitiful: everything is damp, slow and half alive, and every monster was a student who wanted to get it right. Ruin, melancholy, mystery. NOT clean medieval fantasy, NOT cartoonish, NOT anime, NOT a cute mushroom forest.
Rendering: stylized hand-painted 2D game art, crisp readable silhouette, soft cel-like shading, subtle texture, clean edges suitable for a game sprite. No photorealism, no 3D render look.
Palette (base): desaturated moss-olive and peat brown (the dominant color of the area), cold grey academy stone, faded black, aged off-white paper and robes, worn gold only on old fittings. Accents only where asked: a sickly pale yellow-green for spores, spectral TEAL for echoes and parryable attacks, igneous ORANGE only for attacks that cannot be parried.
Lighting: neutral, even, from upper left.
Readability over detail. The silhouette must read clearly at small size in pure side view.

THE CHARACTER (keep identical in every image): "The Top of the Class", the best student of the drowned academy. She erased every mistake she ever made, and so she never makes the same mistake twice. A young Oracle woman, tall and very straight, in a CLEAN student robe of aged off-white with a dark collar (the only robe in the marsh without fungus), hair pulled back tight, a calm face with no expression. A thick CLOSED BOOK is strapped to her LEFT forearm like a small shield, with a few white chalk tally marks on its cover. In her RIGHT hand a long iron RULER, used like a sword. Her posture is that of someone who always answers correctly. She must look like a specific person, not a generic enemy.

Using the attached reference image (same character, same scale, same ground line), create a horizontal sprite strip of 3 frames, pure side view facing RIGHT:
Frame 1: the strap snaps, the book slipping off her arm.
Frame 2: the book falling to the ground, her face finally showing doubt.
Frame 3: standing without the book, the ruler in both hands, less straight than before.
FRAME RULES: exactly 3 frames, each 512x512 (strip total 1536x512), left to right with no gaps and no borders. She is about 430 px tall standing. Her feet stay on the SAME ground line in every frame, 40 px above the bottom edge, and the body stays horizontally centered. Same scale in every frame. Flat solid magenta (#FF00FF) background. No ground shadow, no text, no frame numbers, no motion lines, no sparks or effects (the game draws its own).
```

### P-11 Tropeça (depois do avanço, sem o livro): `pantano_primeira_trip_tira.png`

2 quadros, no jogo: **laço (0,8 s)**. Anexe `pantano_primeira_referencia.png` + uma tira já aprovada deste personagem.

```
STYLE GUIDE — "Ecos do Abismo", a 2D side-scrolling dark fantasy metroidvania. Area: THE ROTTING MARSH, a drowned academy of Oracles sunk into a bog, where young Oracles learned to edit memories and the most devoted tried it on themselves: where a memory was taken out, fungus grew.
Mood: stifling and pitiful: everything is damp, slow and half alive, and every monster was a student who wanted to get it right. Ruin, melancholy, mystery. NOT clean medieval fantasy, NOT cartoonish, NOT anime, NOT a cute mushroom forest.
Rendering: stylized hand-painted 2D game art, crisp readable silhouette, soft cel-like shading, subtle texture, clean edges suitable for a game sprite. No photorealism, no 3D render look.
Palette (base): desaturated moss-olive and peat brown (the dominant color of the area), cold grey academy stone, faded black, aged off-white paper and robes, worn gold only on old fittings. Accents only where asked: a sickly pale yellow-green for spores, spectral TEAL for echoes and parryable attacks, igneous ORANGE only for attacks that cannot be parried.
Lighting: neutral, even, from upper left.
Readability over detail. The silhouette must read clearly at small size in pure side view.

THE CHARACTER (keep identical in every image): "The Top of the Class", the best student of the drowned academy. She erased every mistake she ever made, and so she never makes the same mistake twice. A young Oracle woman, tall and very straight, in a CLEAN student robe of aged off-white with a dark collar (the only robe in the marsh without fungus), hair pulled back tight, a calm face with no expression. A thick CLOSED BOOK is strapped to her LEFT forearm like a small shield, with a few white chalk tally marks on its cover. In her RIGHT hand a long iron RULER, used like a sword. Her posture is that of someone who always answers correctly. She must look like a specific person, not a generic enemy.

Using the attached reference image (same character, same scale, same ground line), create a horizontal sprite strip of 2 frames, pure side view facing RIGHT:
Frame 1: stumbling forward, off balance, one hand reaching down.
Frame 2: catching herself on one knee (loops with frame 1).
FRAME RULES: exactly 2 frames, each 512x512 (strip total 1024x512), left to right with no gaps and no borders. She is about 430 px tall standing. Her feet stay on the SAME ground line in every frame, 40 px above the bottom edge, and the body stays horizontally centered. Same scale in every frame. Flat solid magenta (#FF00FF) background. No ground shadow, no text, no frame numbers, no motion lines, no sparks or effects (the game draws its own).
```

### P-12 Levou golpe: `pantano_primeira_hurt_tira.png`

2 quadros, no jogo: **uma vez**. Anexe `pantano_primeira_referencia.png` + uma tira já aprovada deste personagem.

```
STYLE GUIDE — "Ecos do Abismo", a 2D side-scrolling dark fantasy metroidvania. Area: THE ROTTING MARSH, a drowned academy of Oracles sunk into a bog, where young Oracles learned to edit memories and the most devoted tried it on themselves: where a memory was taken out, fungus grew.
Mood: stifling and pitiful: everything is damp, slow and half alive, and every monster was a student who wanted to get it right. Ruin, melancholy, mystery. NOT clean medieval fantasy, NOT cartoonish, NOT anime, NOT a cute mushroom forest.
Rendering: stylized hand-painted 2D game art, crisp readable silhouette, soft cel-like shading, subtle texture, clean edges suitable for a game sprite. No photorealism, no 3D render look.
Palette (base): desaturated moss-olive and peat brown (the dominant color of the area), cold grey academy stone, faded black, aged off-white paper and robes, worn gold only on old fittings. Accents only where asked: a sickly pale yellow-green for spores, spectral TEAL for echoes and parryable attacks, igneous ORANGE only for attacks that cannot be parried.
Lighting: neutral, even, from upper left.
Readability over detail. The silhouette must read clearly at small size in pure side view.

THE CHARACTER (keep identical in every image): "The Top of the Class", the best student of the drowned academy. She erased every mistake she ever made, and so she never makes the same mistake twice. A young Oracle woman, tall and very straight, in a CLEAN student robe of aged off-white with a dark collar (the only robe in the marsh without fungus), hair pulled back tight, a calm face with no expression. A thick CLOSED BOOK is strapped to her LEFT forearm like a small shield, with a few white chalk tally marks on its cover. In her RIGHT hand a long iron RULER, used like a sword. Her posture is that of someone who always answers correctly. She must look like a specific person, not a generic enemy.

Using the attached reference image (same character, same scale, same ground line), create a horizontal sprite strip of 2 frames, pure side view facing RIGHT:
Frame 1: a small recoil, the book-shield pushed aside.
Frame 2: back to guard.
FRAME RULES: exactly 2 frames, each 512x512 (strip total 1024x512), left to right with no gaps and no borders. She is about 430 px tall standing. Her feet stay on the SAME ground line in every frame, 40 px above the bottom edge, and the body stays horizontally centered. Same scale in every frame. Flat solid magenta (#FF00FF) background. No ground shadow, no text, no frame numbers, no motion lines, no sparks or effects (the game draws its own).
```

### P-13 Postura quebrada (atordoada): `pantano_primeira_stun_tira.png`

4 quadros, no jogo: **1–2 uma vez, 3–4 em laço**. Anexe `pantano_primeira_referencia.png` + uma tira já aprovada deste personagem.

```
STYLE GUIDE — "Ecos do Abismo", a 2D side-scrolling dark fantasy metroidvania. Area: THE ROTTING MARSH, a drowned academy of Oracles sunk into a bog, where young Oracles learned to edit memories and the most devoted tried it on themselves: where a memory was taken out, fungus grew.
Mood: stifling and pitiful: everything is damp, slow and half alive, and every monster was a student who wanted to get it right. Ruin, melancholy, mystery. NOT clean medieval fantasy, NOT cartoonish, NOT anime, NOT a cute mushroom forest.
Rendering: stylized hand-painted 2D game art, crisp readable silhouette, soft cel-like shading, subtle texture, clean edges suitable for a game sprite. No photorealism, no 3D render look.
Palette (base): desaturated moss-olive and peat brown (the dominant color of the area), cold grey academy stone, faded black, aged off-white paper and robes, worn gold only on old fittings. Accents only where asked: a sickly pale yellow-green for spores, spectral TEAL for echoes and parryable attacks, igneous ORANGE only for attacks that cannot be parried.
Lighting: neutral, even, from upper left.
Readability over detail. The silhouette must read clearly at small size in pure side view.

THE CHARACTER (keep identical in every image): "The Top of the Class", the best student of the drowned academy. She erased every mistake she ever made, and so she never makes the same mistake twice. A young Oracle woman, tall and very straight, in a CLEAN student robe of aged off-white with a dark collar (the only robe in the marsh without fungus), hair pulled back tight, a calm face with no expression. A thick CLOSED BOOK is strapped to her LEFT forearm like a small shield, with a few white chalk tally marks on its cover. In her RIGHT hand a long iron RULER, used like a sword. Her posture is that of someone who always answers correctly. She must look like a specific person, not a generic enemy.

Using the attached reference image (same character, same scale, same ground line), create a horizontal sprite strip of 4 frames, pure side view facing RIGHT:
Frame 1: the guard breaks: the ruler knocked out wide.
Frame 2: on one knee, head down.
Frame 3: dazed: on one knee, swaying slightly to the left.
Frame 4: dazed: on one knee, swaying slightly to the right.
FRAME RULES: exactly 4 frames, each 512x512 (strip total 2048x512), left to right with no gaps and no borders. She is about 430 px tall standing. Her feet stay on the SAME ground line in every frame, 40 px above the bottom edge, and the body stays horizontally centered. Same scale in every frame. Flat solid magenta (#FF00FF) background. No ground shadow, no text, no frame numbers, no motion lines, no sparks or effects (the game draws its own).
```

### P-14 Morte: `pantano_primeira_death_tira.png`

4 quadros, no jogo: **uma vez**. Anexe `pantano_primeira_referencia.png` + uma tira já aprovada deste personagem.

```
STYLE GUIDE — "Ecos do Abismo", a 2D side-scrolling dark fantasy metroidvania. Area: THE ROTTING MARSH, a drowned academy of Oracles sunk into a bog, where young Oracles learned to edit memories and the most devoted tried it on themselves: where a memory was taken out, fungus grew.
Mood: stifling and pitiful: everything is damp, slow and half alive, and every monster was a student who wanted to get it right. Ruin, melancholy, mystery. NOT clean medieval fantasy, NOT cartoonish, NOT anime, NOT a cute mushroom forest.
Rendering: stylized hand-painted 2D game art, crisp readable silhouette, soft cel-like shading, subtle texture, clean edges suitable for a game sprite. No photorealism, no 3D render look.
Palette (base): desaturated moss-olive and peat brown (the dominant color of the area), cold grey academy stone, faded black, aged off-white paper and robes, worn gold only on old fittings. Accents only where asked: a sickly pale yellow-green for spores, spectral TEAL for echoes and parryable attacks, igneous ORANGE only for attacks that cannot be parried.
Lighting: neutral, even, from upper left.
Readability over detail. The silhouette must read clearly at small size in pure side view.

THE CHARACTER (keep identical in every image): "The Top of the Class", the best student of the drowned academy. She erased every mistake she ever made, and so she never makes the same mistake twice. A young Oracle woman, tall and very straight, in a CLEAN student robe of aged off-white with a dark collar (the only robe in the marsh without fungus), hair pulled back tight, a calm face with no expression. A thick CLOSED BOOK is strapped to her LEFT forearm like a small shield, with a few white chalk tally marks on its cover. In her RIGHT hand a long iron RULER, used like a sword. Her posture is that of someone who always answers correctly. She must look like a specific person, not a generic enemy.

Using the attached reference image (same character, same scale, same ground line), create a horizontal sprite strip of 4 frames, pure side view facing RIGHT:
Frame 1: she stops, looking at her own hand as if she had made a mistake.
Frame 2: sinking to her knees, the ruler falling.
Frame 3: sitting on the ground, her robe at last stained by the mud.
Frame 4: lying still, a single loose page settling on her.
FRAME RULES: exactly 4 frames, each 512x512 (strip total 2048x512), left to right with no gaps and no borders. She is about 430 px tall standing. Her feet stay on the SAME ground line in every frame, 40 px above the bottom edge, and the body stays horizontally centered. Same scale in every frame. Flat solid magenta (#FF00FF) background. No ground shadow, no text, no frame numbers, no motion lines, no sparks or effects (the game draws its own).
```

## Rei dos Esporos (R1–R23)

Chefe em duas fases: **sentado e fundido ao trono** (fase 1) e **de pé** (fase 2). O trono é a peça P4 (separado):
nas tiras da fase 1, desenhe **só o Rei sentado, sem o trono**, com as raízes descendo até a linha do chão (o jogo põe
o trono atrás). Aparáveis em **teal** (esporo teal, raiz, cetro); não aparáveis em **laranja** (chuva, pisão, salto,
sacudida). O lampejo branco antes do cetro e da raiz o jogo desenha. Células de **768 × 768**.

### R1 Referência: `pantano_rei_referencia.png`

Gere esta primeiro. Nada para anexar. Peça uma 4ª vista: ele sentado, de lado, com as raízes (gere de novo pedindo só essa vista, `pantano_rei_referencia_sentado.png`).

```
STYLE GUIDE — "Ecos do Abismo", a 2D side-scrolling dark fantasy metroidvania. Area: THE ROTTING MARSH, a drowned academy of Oracles sunk into a bog, where young Oracles learned to edit memories and the most devoted tried it on themselves: where a memory was taken out, fungus grew.
Mood: stifling and pitiful: everything is damp, slow and half alive, and every monster was a student who wanted to get it right. Ruin, melancholy, mystery. NOT clean medieval fantasy, NOT cartoonish, NOT anime, NOT a cute mushroom forest.
Rendering: stylized hand-painted 2D game art, crisp readable silhouette, soft cel-like shading, subtle texture, clean edges suitable for a game sprite. No photorealism, no 3D render look.
Palette (base): desaturated moss-olive and peat brown (the dominant color of the area), cold grey academy stone, faded black, aged off-white paper and robes, worn gold only on old fittings. Accents only where asked: a sickly pale yellow-green for spores, spectral TEAL for echoes and parryable attacks, igneous ORANGE only for attacks that cannot be parried.
Lighting: neutral, even, from upper left.
Readability over detail. The silhouette must read clearly at small size in pure side view.

THE CHARACTER (keep identical in every image): "the Spore King", once the Rector of the drowned academy, the first Oracle to erase his own memory; his students copied him. A large, heavy, stooped figure in the rotten remains of a long dark academic gown with a worn gold chain of office. His head is lost under a huge WIDE, JAGGED MUSHROOM CAP that reads as a CROWN: peat-brown on top with pale yellow-green gills, its rim cut in points. Under the cap only darkness and two faint pale eyes. Pale fungus grows over his shoulders and back. In his right hand, the Rector's long STAFF of office, overgrown with fungus (his scepter). When seated, thick ROOTS run from his legs and back into the throne. He breathes the whole marsh: his chest and cap swell and shrink slowly.

Create a reference sheet: the SAME character three times, same scale, on the same ground line: 1) pure side view facing RIGHT, standing still; 2) the same pose as a flat dark silhouette; 3) three-quarter view facing right. Canvas 2304x768, each view in its own 768x768 cell, left to right. Standing, he is about 700 px tall (seated, about 520 px). His feet (or the base of the throne roots) stay on the SAME ground line in every frame, 60 px above the bottom edge, and the body stays horizontally centered. Flat solid magenta (#FF00FF) background. No ground shadow, no text, no labels, no borders.
```

### R2 Sentado, respirando (fase 1): `pantano_rei_seated_idle_tira.png`

4 quadros, no jogo: **laço**. Anexe `pantano_rei_referencia.png`.

```
STYLE GUIDE — "Ecos do Abismo", a 2D side-scrolling dark fantasy metroidvania. Area: THE ROTTING MARSH, a drowned academy of Oracles sunk into a bog, where young Oracles learned to edit memories and the most devoted tried it on themselves: where a memory was taken out, fungus grew.
Mood: stifling and pitiful: everything is damp, slow and half alive, and every monster was a student who wanted to get it right. Ruin, melancholy, mystery. NOT clean medieval fantasy, NOT cartoonish, NOT anime, NOT a cute mushroom forest.
Rendering: stylized hand-painted 2D game art, crisp readable silhouette, soft cel-like shading, subtle texture, clean edges suitable for a game sprite. No photorealism, no 3D render look.
Palette (base): desaturated moss-olive and peat brown (the dominant color of the area), cold grey academy stone, faded black, aged off-white paper and robes, worn gold only on old fittings. Accents only where asked: a sickly pale yellow-green for spores, spectral TEAL for echoes and parryable attacks, igneous ORANGE only for attacks that cannot be parried.
Lighting: neutral, even, from upper left.
Readability over detail. The silhouette must read clearly at small size in pure side view.

THE CHARACTER (keep identical in every image): "the Spore King", once the Rector of the drowned academy, the first Oracle to erase his own memory; his students copied him. A large, heavy, stooped figure in the rotten remains of a long dark academic gown with a worn gold chain of office. His head is lost under a huge WIDE, JAGGED MUSHROOM CAP that reads as a CROWN: peat-brown on top with pale yellow-green gills, its rim cut in points. Under the cap only darkness and two faint pale eyes. Pale fungus grows over his shoulders and back. In his right hand, the Rector's long STAFF of office, overgrown with fungus (his scepter). When seated, thick ROOTS run from his legs and back into the throne. He breathes the whole marsh: his chest and cap swell and shrink slowly.

Using the attached reference image (same character, same scale, same ground line), create a horizontal sprite strip of 4 frames, pure side view facing RIGHT:
Frame 1: seated (no throne drawn), roots from his legs and back going down to the ground line, the cap relaxed.
Frame 2: chest and cap swelling slowly.
Frame 3: at the fullest breath, a few spores drifting up.
Frame 4: breathing out (loops with frame 1).
FRAME RULES: exactly 4 frames, each 768x768 (strip total 3072x768), left to right with no gaps and no borders. Standing, he is about 700 px tall (seated, about 520 px). His feet (or the base of the throne roots) stay on the SAME ground line in every frame, 60 px above the bottom edge, and the body stays horizontally centered. Same scale in every frame. Flat solid magenta (#FF00FF) background. No ground shadow, no text, no frame numbers, no motion lines, no sparks or effects (the game draws its own).
```

### R3 Incha (aviso da chuva, 0,6 s): `pantano_rei_swell_tira.png`

2 quadros, no jogo: **uma vez, segura o quadro 2**. Anexe `pantano_rei_referencia.png` + uma tira já aprovada deste personagem.

```
STYLE GUIDE — "Ecos do Abismo", a 2D side-scrolling dark fantasy metroidvania. Area: THE ROTTING MARSH, a drowned academy of Oracles sunk into a bog, where young Oracles learned to edit memories and the most devoted tried it on themselves: where a memory was taken out, fungus grew.
Mood: stifling and pitiful: everything is damp, slow and half alive, and every monster was a student who wanted to get it right. Ruin, melancholy, mystery. NOT clean medieval fantasy, NOT cartoonish, NOT anime, NOT a cute mushroom forest.
Rendering: stylized hand-painted 2D game art, crisp readable silhouette, soft cel-like shading, subtle texture, clean edges suitable for a game sprite. No photorealism, no 3D render look.
Palette (base): desaturated moss-olive and peat brown (the dominant color of the area), cold grey academy stone, faded black, aged off-white paper and robes, worn gold only on old fittings. Accents only where asked: a sickly pale yellow-green for spores, spectral TEAL for echoes and parryable attacks, igneous ORANGE only for attacks that cannot be parried.
Lighting: neutral, even, from upper left.
Readability over detail. The silhouette must read clearly at small size in pure side view.

THE CHARACTER (keep identical in every image): "the Spore King", once the Rector of the drowned academy, the first Oracle to erase his own memory; his students copied him. A large, heavy, stooped figure in the rotten remains of a long dark academic gown with a worn gold chain of office. His head is lost under a huge WIDE, JAGGED MUSHROOM CAP that reads as a CROWN: peat-brown on top with pale yellow-green gills, its rim cut in points. Under the cap only darkness and two faint pale eyes. Pale fungus grows over his shoulders and back. In his right hand, the Rector's long STAFF of office, overgrown with fungus (his scepter). When seated, thick ROOTS run from his legs and back into the throne. He breathes the whole marsh: his chest and cap swell and shrink slowly.

Using the attached reference image (same character, same scale, same ground line), create a horizontal sprite strip of 2 frames, pure side view facing RIGHT:
Frame 1: seated, the cap starting to swell, head tilting back.
Frame 2: the cap HUGELY swollen, the gills glowing ORANGE.
FRAME RULES: exactly 2 frames, each 768x768 (strip total 1536x768), left to right with no gaps and no borders. Standing, he is about 700 px tall (seated, about 520 px). His feet (or the base of the throne roots) stay on the SAME ground line in every frame, 60 px above the bottom edge, and the body stays horizontally centered. Same scale in every frame. Flat solid magenta (#FF00FF) background. No ground shadow, no text, no frame numbers, no motion lines, no sparks or effects (the game draws its own).
```

### R4 Lança a chuva: `pantano_rei_rain_tira.png`

3 quadros, no jogo: **uma vez**. Anexe `pantano_rei_referencia.png` + uma tira já aprovada deste personagem.

```
STYLE GUIDE — "Ecos do Abismo", a 2D side-scrolling dark fantasy metroidvania. Area: THE ROTTING MARSH, a drowned academy of Oracles sunk into a bog, where young Oracles learned to edit memories and the most devoted tried it on themselves: where a memory was taken out, fungus grew.
Mood: stifling and pitiful: everything is damp, slow and half alive, and every monster was a student who wanted to get it right. Ruin, melancholy, mystery. NOT clean medieval fantasy, NOT cartoonish, NOT anime, NOT a cute mushroom forest.
Rendering: stylized hand-painted 2D game art, crisp readable silhouette, soft cel-like shading, subtle texture, clean edges suitable for a game sprite. No photorealism, no 3D render look.
Palette (base): desaturated moss-olive and peat brown (the dominant color of the area), cold grey academy stone, faded black, aged off-white paper and robes, worn gold only on old fittings. Accents only where asked: a sickly pale yellow-green for spores, spectral TEAL for echoes and parryable attacks, igneous ORANGE only for attacks that cannot be parried.
Lighting: neutral, even, from upper left.
Readability over detail. The silhouette must read clearly at small size in pure side view.

THE CHARACTER (keep identical in every image): "the Spore King", once the Rector of the drowned academy, the first Oracle to erase his own memory; his students copied him. A large, heavy, stooped figure in the rotten remains of a long dark academic gown with a worn gold chain of office. His head is lost under a huge WIDE, JAGGED MUSHROOM CAP that reads as a CROWN: peat-brown on top with pale yellow-green gills, its rim cut in points. Under the cap only darkness and two faint pale eyes. Pale fungus grows over his shoulders and back. In his right hand, the Rector's long STAFF of office, overgrown with fungus (his scepter). When seated, thick ROOTS run from his legs and back into the throne. He breathes the whole marsh: his chest and cap swell and shrink slowly.

Using the attached reference image (same character, same scale, same ground line), create a horizontal sprite strip of 3 frames, pure side view facing RIGHT:
Frame 1: seated, the cap snapping forward and up.
Frame 2: the cap flattened, spores bursting upward from the gills (the balls leave here; do not draw them).
Frame 3: settling back.
FRAME RULES: exactly 3 frames, each 768x768 (strip total 2304x768), left to right with no gaps and no borders. Standing, he is about 700 px tall (seated, about 520 px). His feet (or the base of the throne roots) stay on the SAME ground line in every frame, 60 px above the bottom edge, and the body stays horizontally centered. Same scale in every frame. Flat solid magenta (#FF00FF) background. No ground shadow, no text, no frame numbers, no motion lines, no sparks or effects (the game draws its own).
```

### R5 Esporo teal (aviso 0,5 s e lançamento): `pantano_rei_teal_tira.png`

3 quadros, no jogo: **1–2 aviso (segura o 2), 3 lança**. Anexe `pantano_rei_referencia.png` + uma tira já aprovada deste personagem.

```
STYLE GUIDE — "Ecos do Abismo", a 2D side-scrolling dark fantasy metroidvania. Area: THE ROTTING MARSH, a drowned academy of Oracles sunk into a bog, where young Oracles learned to edit memories and the most devoted tried it on themselves: where a memory was taken out, fungus grew.
Mood: stifling and pitiful: everything is damp, slow and half alive, and every monster was a student who wanted to get it right. Ruin, melancholy, mystery. NOT clean medieval fantasy, NOT cartoonish, NOT anime, NOT a cute mushroom forest.
Rendering: stylized hand-painted 2D game art, crisp readable silhouette, soft cel-like shading, subtle texture, clean edges suitable for a game sprite. No photorealism, no 3D render look.
Palette (base): desaturated moss-olive and peat brown (the dominant color of the area), cold grey academy stone, faded black, aged off-white paper and robes, worn gold only on old fittings. Accents only where asked: a sickly pale yellow-green for spores, spectral TEAL for echoes and parryable attacks, igneous ORANGE only for attacks that cannot be parried.
Lighting: neutral, even, from upper left.
Readability over detail. The silhouette must read clearly at small size in pure side view.

THE CHARACTER (keep identical in every image): "the Spore King", once the Rector of the drowned academy, the first Oracle to erase his own memory; his students copied him. A large, heavy, stooped figure in the rotten remains of a long dark academic gown with a worn gold chain of office. His head is lost under a huge WIDE, JAGGED MUSHROOM CAP that reads as a CROWN: peat-brown on top with pale yellow-green gills, its rim cut in points. Under the cap only darkness and two faint pale eyes. Pale fungus grows over his shoulders and back. In his right hand, the Rector's long STAFF of office, overgrown with fungus (his scepter). When seated, thick ROOTS run from his legs and back into the throne. He breathes the whole marsh: his chest and cap swell and shrink slowly.

Using the attached reference image (same character, same scale, same ground line), create a horizontal sprite strip of 3 frames, pure side view facing RIGHT:
Frame 1: seated, raising the staff, the cap glowing faintly TEAL.
Frame 2: the cap glowing bright TEAL, a single spore forming at the gills.
Frame 3: the staff pointing forward (the spore leaves here; do not draw it).
FRAME RULES: exactly 3 frames, each 768x768 (strip total 2304x768), left to right with no gaps and no borders. Standing, he is about 700 px tall (seated, about 520 px). His feet (or the base of the throne roots) stay on the SAME ground line in every frame, 60 px above the bottom edge, and the body stays horizontally centered. Same scale in every frame. Flat solid magenta (#FF00FF) background. No ground shadow, no text, no frame numbers, no motion lines, no sparks or effects (the game draws its own).
```

### R6 Inspira (2 s, a respiração da área): `pantano_rei_inhale_tira.png`

2 quadros, no jogo: **laço durante a inspiração**. Anexe `pantano_rei_referencia.png` + uma tira já aprovada deste personagem.

```
STYLE GUIDE — "Ecos do Abismo", a 2D side-scrolling dark fantasy metroidvania. Area: THE ROTTING MARSH, a drowned academy of Oracles sunk into a bog, where young Oracles learned to edit memories and the most devoted tried it on themselves: where a memory was taken out, fungus grew.
Mood: stifling and pitiful: everything is damp, slow and half alive, and every monster was a student who wanted to get it right. Ruin, melancholy, mystery. NOT clean medieval fantasy, NOT cartoonish, NOT anime, NOT a cute mushroom forest.
Rendering: stylized hand-painted 2D game art, crisp readable silhouette, soft cel-like shading, subtle texture, clean edges suitable for a game sprite. No photorealism, no 3D render look.
Palette (base): desaturated moss-olive and peat brown (the dominant color of the area), cold grey academy stone, faded black, aged off-white paper and robes, worn gold only on old fittings. Accents only where asked: a sickly pale yellow-green for spores, spectral TEAL for echoes and parryable attacks, igneous ORANGE only for attacks that cannot be parried.
Lighting: neutral, even, from upper left.
Readability over detail. The silhouette must read clearly at small size in pure side view.

THE CHARACTER (keep identical in every image): "the Spore King", once the Rector of the drowned academy, the first Oracle to erase his own memory; his students copied him. A large, heavy, stooped figure in the rotten remains of a long dark academic gown with a worn gold chain of office. His head is lost under a huge WIDE, JAGGED MUSHROOM CAP that reads as a CROWN: peat-brown on top with pale yellow-green gills, its rim cut in points. Under the cap only darkness and two faint pale eyes. Pale fungus grows over his shoulders and back. In his right hand, the Rector's long STAFF of office, overgrown with fungus (his scepter). When seated, thick ROOTS run from his legs and back into the throne. He breathes the whole marsh: his chest and cap swell and shrink slowly.

Using the attached reference image (same character, same scale, same ground line), create a horizontal sprite strip of 2 frames, pure side view facing RIGHT:
Frame 1: seated, the cap CLOSING down over his head, chest swelling enormously, roots tense.
Frame 2: the same, swollen a little more (loops with frame 1).
FRAME RULES: exactly 2 frames, each 768x768 (strip total 1536x768), left to right with no gaps and no borders. Standing, he is about 700 px tall (seated, about 520 px). His feet (or the base of the throne roots) stay on the SAME ground line in every frame, 60 px above the bottom edge, and the body stays horizontally centered. Same scale in every frame. Flat solid magenta (#FF00FF) background. No ground shadow, no text, no frame numbers, no motion lines, no sparks or effects (the game draws its own).
```

### R7 Expira (a névoa): `pantano_rei_exhale_tira.png`

3 quadros, no jogo: **uma vez, depois segura o 3**. Anexe `pantano_rei_referencia.png` + uma tira já aprovada deste personagem.

```
STYLE GUIDE — "Ecos do Abismo", a 2D side-scrolling dark fantasy metroidvania. Area: THE ROTTING MARSH, a drowned academy of Oracles sunk into a bog, where young Oracles learned to edit memories and the most devoted tried it on themselves: where a memory was taken out, fungus grew.
Mood: stifling and pitiful: everything is damp, slow and half alive, and every monster was a student who wanted to get it right. Ruin, melancholy, mystery. NOT clean medieval fantasy, NOT cartoonish, NOT anime, NOT a cute mushroom forest.
Rendering: stylized hand-painted 2D game art, crisp readable silhouette, soft cel-like shading, subtle texture, clean edges suitable for a game sprite. No photorealism, no 3D render look.
Palette (base): desaturated moss-olive and peat brown (the dominant color of the area), cold grey academy stone, faded black, aged off-white paper and robes, worn gold only on old fittings. Accents only where asked: a sickly pale yellow-green for spores, spectral TEAL for echoes and parryable attacks, igneous ORANGE only for attacks that cannot be parried.
Lighting: neutral, even, from upper left.
Readability over detail. The silhouette must read clearly at small size in pure side view.

THE CHARACTER (keep identical in every image): "the Spore King", once the Rector of the drowned academy, the first Oracle to erase his own memory; his students copied him. A large, heavy, stooped figure in the rotten remains of a long dark academic gown with a worn gold chain of office. His head is lost under a huge WIDE, JAGGED MUSHROOM CAP that reads as a CROWN: peat-brown on top with pale yellow-green gills, its rim cut in points. Under the cap only darkness and two faint pale eyes. Pale fungus grows over his shoulders and back. In his right hand, the Rector's long STAFF of office, overgrown with fungus (his scepter). When seated, thick ROOTS run from his legs and back into the throne. He breathes the whole marsh: his chest and cap swell and shrink slowly.

Using the attached reference image (same character, same scale, same ground line), create a horizontal sprite strip of 3 frames, pure side view facing RIGHT:
Frame 1: seated, the cap bursting open.
Frame 2: leaning forward, a heavy breath pouring out from under the cap (do not draw the mist).
Frame 3: slumped forward, emptied, slowly breathing.
FRAME RULES: exactly 3 frames, each 768x768 (strip total 2304x768), left to right with no gaps and no borders. Standing, he is about 700 px tall (seated, about 520 px). His feet (or the base of the throne roots) stay on the SAME ground line in every frame, 60 px above the bottom edge, and the body stays horizontally centered. Same scale in every frame. Flat solid magenta (#FF00FF) background. No ground shadow, no text, no frame numbers, no motion lines, no sparks or effects (the game draws its own).
```

### R8 Chama a raiz (aviso, segura): `pantano_rei_root_call_tira.png`

2 quadros, no jogo: **uma vez, segura o quadro 2 (0,4–1,0 s, tremendo)**. Anexe `pantano_rei_referencia.png` + uma tira já aprovada deste personagem.

```
STYLE GUIDE — "Ecos do Abismo", a 2D side-scrolling dark fantasy metroidvania. Area: THE ROTTING MARSH, a drowned academy of Oracles sunk into a bog, where young Oracles learned to edit memories and the most devoted tried it on themselves: where a memory was taken out, fungus grew.
Mood: stifling and pitiful: everything is damp, slow and half alive, and every monster was a student who wanted to get it right. Ruin, melancholy, mystery. NOT clean medieval fantasy, NOT cartoonish, NOT anime, NOT a cute mushroom forest.
Rendering: stylized hand-painted 2D game art, crisp readable silhouette, soft cel-like shading, subtle texture, clean edges suitable for a game sprite. No photorealism, no 3D render look.
Palette (base): desaturated moss-olive and peat brown (the dominant color of the area), cold grey academy stone, faded black, aged off-white paper and robes, worn gold only on old fittings. Accents only where asked: a sickly pale yellow-green for spores, spectral TEAL for echoes and parryable attacks, igneous ORANGE only for attacks that cannot be parried.
Lighting: neutral, even, from upper left.
Readability over detail. The silhouette must read clearly at small size in pure side view.

THE CHARACTER (keep identical in every image): "the Spore King", once the Rector of the drowned academy, the first Oracle to erase his own memory; his students copied him. A large, heavy, stooped figure in the rotten remains of a long dark academic gown with a worn gold chain of office. His head is lost under a huge WIDE, JAGGED MUSHROOM CAP that reads as a CROWN: peat-brown on top with pale yellow-green gills, its rim cut in points. Under the cap only darkness and two faint pale eyes. Pale fungus grows over his shoulders and back. In his right hand, the Rector's long STAFF of office, overgrown with fungus (his scepter). When seated, thick ROOTS run from his legs and back into the throne. He breathes the whole marsh: his chest and cap swell and shrink slowly.

Using the attached reference image (same character, same scale, same ground line), create a horizontal sprite strip of 2 frames, pure side view facing RIGHT:
Frame 1: seated, one hand pressing down on his knee, roots tightening.
Frame 2: gripping hard, the roots in his legs glowing TEAL, the whole body trembling still.
FRAME RULES: exactly 2 frames, each 768x768 (strip total 1536x768), left to right with no gaps and no borders. Standing, he is about 700 px tall (seated, about 520 px). His feet (or the base of the throne roots) stay on the SAME ground line in every frame, 60 px above the bottom edge, and the body stays horizontally centered. Same scale in every frame. Flat solid magenta (#FF00FF) background. No ground shadow, no text, no frame numbers, no motion lines, no sparks or effects (the game draws its own).
```

### R9 Sacudida (perto do trono): `pantano_rei_shake_tira.png`

3 quadros, no jogo: **uma vez**. Anexe `pantano_rei_referencia.png` + uma tira já aprovada deste personagem.

```
STYLE GUIDE — "Ecos do Abismo", a 2D side-scrolling dark fantasy metroidvania. Area: THE ROTTING MARSH, a drowned academy of Oracles sunk into a bog, where young Oracles learned to edit memories and the most devoted tried it on themselves: where a memory was taken out, fungus grew.
Mood: stifling and pitiful: everything is damp, slow and half alive, and every monster was a student who wanted to get it right. Ruin, melancholy, mystery. NOT clean medieval fantasy, NOT cartoonish, NOT anime, NOT a cute mushroom forest.
Rendering: stylized hand-painted 2D game art, crisp readable silhouette, soft cel-like shading, subtle texture, clean edges suitable for a game sprite. No photorealism, no 3D render look.
Palette (base): desaturated moss-olive and peat brown (the dominant color of the area), cold grey academy stone, faded black, aged off-white paper and robes, worn gold only on old fittings. Accents only where asked: a sickly pale yellow-green for spores, spectral TEAL for echoes and parryable attacks, igneous ORANGE only for attacks that cannot be parried.
Lighting: neutral, even, from upper left.
Readability over detail. The silhouette must read clearly at small size in pure side view.

THE CHARACTER (keep identical in every image): "the Spore King", once the Rector of the drowned academy, the first Oracle to erase his own memory; his students copied him. A large, heavy, stooped figure in the rotten remains of a long dark academic gown with a worn gold chain of office. His head is lost under a huge WIDE, JAGGED MUSHROOM CAP that reads as a CROWN: peat-brown on top with pale yellow-green gills, its rim cut in points. Under the cap only darkness and two faint pale eyes. Pale fungus grows over his shoulders and back. In his right hand, the Rector's long STAFF of office, overgrown with fungus (his scepter). When seated, thick ROOTS run from his legs and back into the throne. He breathes the whole marsh: his chest and cap swell and shrink slowly.

Using the attached reference image (same character, same scale, same ground line), create a horizontal sprite strip of 3 frames, pure side view facing RIGHT:
Frame 1: seated, hunching down, the cap rim glowing ORANGE.
Frame 2: shaking violently, spores bursting off his shoulders.
Frame 3: settling back.
FRAME RULES: exactly 3 frames, each 768x768 (strip total 2304x768), left to right with no gaps and no borders. Standing, he is about 700 px tall (seated, about 520 px). His feet (or the base of the throne roots) stay on the SAME ground line in every frame, 60 px above the bottom edge, and the body stays horizontally centered. Same scale in every frame. Flat solid magenta (#FF00FF) background. No ground shadow, no text, no frame numbers, no motion lines, no sparks or effects (the game draws its own).
```

### R10 Troca de fase: arranca as raízes: `pantano_rei_rise_tira.png`

4 quadros, no jogo: **uma vez (2 s)**. Anexe `pantano_rei_referencia.png` + uma tira já aprovada deste personagem.

```
STYLE GUIDE — "Ecos do Abismo", a 2D side-scrolling dark fantasy metroidvania. Area: THE ROTTING MARSH, a drowned academy of Oracles sunk into a bog, where young Oracles learned to edit memories and the most devoted tried it on themselves: where a memory was taken out, fungus grew.
Mood: stifling and pitiful: everything is damp, slow and half alive, and every monster was a student who wanted to get it right. Ruin, melancholy, mystery. NOT clean medieval fantasy, NOT cartoonish, NOT anime, NOT a cute mushroom forest.
Rendering: stylized hand-painted 2D game art, crisp readable silhouette, soft cel-like shading, subtle texture, clean edges suitable for a game sprite. No photorealism, no 3D render look.
Palette (base): desaturated moss-olive and peat brown (the dominant color of the area), cold grey academy stone, faded black, aged off-white paper and robes, worn gold only on old fittings. Accents only where asked: a sickly pale yellow-green for spores, spectral TEAL for echoes and parryable attacks, igneous ORANGE only for attacks that cannot be parried.
Lighting: neutral, even, from upper left.
Readability over detail. The silhouette must read clearly at small size in pure side view.

THE CHARACTER (keep identical in every image): "the Spore King", once the Rector of the drowned academy, the first Oracle to erase his own memory; his students copied him. A large, heavy, stooped figure in the rotten remains of a long dark academic gown with a worn gold chain of office. His head is lost under a huge WIDE, JAGGED MUSHROOM CAP that reads as a CROWN: peat-brown on top with pale yellow-green gills, its rim cut in points. Under the cap only darkness and two faint pale eyes. Pale fungus grows over his shoulders and back. In his right hand, the Rector's long STAFF of office, overgrown with fungus (his scepter). When seated, thick ROOTS run from his legs and back into the throne. He breathes the whole marsh: his chest and cap swell and shrink slowly.

Using the attached reference image (same character, same scale, same ground line), create a horizontal sprite strip of 4 frames, pure side view facing RIGHT:
Frame 1: seated, gripping the armrests (not drawn), roots straining.
Frame 2: tearing his legs free, roots snapping.
Frame 3: half standing, torn roots hanging from his back and legs.
Frame 4: standing at full height for the first time, the staff planted.
FRAME RULES: exactly 4 frames, each 768x768 (strip total 3072x768), left to right with no gaps and no borders. Standing, he is about 700 px tall (seated, about 520 px). His feet (or the base of the throne roots) stay on the SAME ground line in every frame, 60 px above the bottom edge, and the body stays horizontally centered. Same scale in every frame. Flat solid magenta (#FF00FF) background. No ground shadow, no text, no frame numbers, no motion lines, no sparks or effects (the game draws its own).
```

### R11 De pé, parado (fase 2): `pantano_rei_stand_idle_tira.png`

4 quadros, no jogo: **laço**. Anexe `pantano_rei_referencia.png` + uma tira já aprovada deste personagem.

```
STYLE GUIDE — "Ecos do Abismo", a 2D side-scrolling dark fantasy metroidvania. Area: THE ROTTING MARSH, a drowned academy of Oracles sunk into a bog, where young Oracles learned to edit memories and the most devoted tried it on themselves: where a memory was taken out, fungus grew.
Mood: stifling and pitiful: everything is damp, slow and half alive, and every monster was a student who wanted to get it right. Ruin, melancholy, mystery. NOT clean medieval fantasy, NOT cartoonish, NOT anime, NOT a cute mushroom forest.
Rendering: stylized hand-painted 2D game art, crisp readable silhouette, soft cel-like shading, subtle texture, clean edges suitable for a game sprite. No photorealism, no 3D render look.
Palette (base): desaturated moss-olive and peat brown (the dominant color of the area), cold grey academy stone, faded black, aged off-white paper and robes, worn gold only on old fittings. Accents only where asked: a sickly pale yellow-green for spores, spectral TEAL for echoes and parryable attacks, igneous ORANGE only for attacks that cannot be parried.
Lighting: neutral, even, from upper left.
Readability over detail. The silhouette must read clearly at small size in pure side view.

THE CHARACTER (keep identical in every image): "the Spore King", once the Rector of the drowned academy, the first Oracle to erase his own memory; his students copied him. A large, heavy, stooped figure in the rotten remains of a long dark academic gown with a worn gold chain of office. His head is lost under a huge WIDE, JAGGED MUSHROOM CAP that reads as a CROWN: peat-brown on top with pale yellow-green gills, its rim cut in points. Under the cap only darkness and two faint pale eyes. Pale fungus grows over his shoulders and back. In his right hand, the Rector's long STAFF of office, overgrown with fungus (his scepter). When seated, thick ROOTS run from his legs and back into the throne. He breathes the whole marsh: his chest and cap swell and shrink slowly.

Using the attached reference image (same character, same scale, same ground line), create a horizontal sprite strip of 4 frames, pure side view facing RIGHT:
Frame 1: standing, torn roots hanging, breathing heavily.
Frame 2: the cap rising with the breath.
Frame 3: at the fullest breath.
Frame 4: breathing out.
FRAME RULES: exactly 4 frames, each 768x768 (strip total 3072x768), left to right with no gaps and no borders. Standing, he is about 700 px tall (seated, about 520 px). His feet (or the base of the throne roots) stay on the SAME ground line in every frame, 60 px above the bottom edge, and the body stays horizontally centered. Same scale in every frame. Flat solid magenta (#FF00FF) background. No ground shadow, no text, no frame numbers, no motion lines, no sparks or effects (the game draws its own).
```

### R12 Andando: `pantano_rei_walk_tira.png`

4 quadros, no jogo: **laço**. Anexe `pantano_rei_referencia.png` + uma tira já aprovada deste personagem.

```
STYLE GUIDE — "Ecos do Abismo", a 2D side-scrolling dark fantasy metroidvania. Area: THE ROTTING MARSH, a drowned academy of Oracles sunk into a bog, where young Oracles learned to edit memories and the most devoted tried it on themselves: where a memory was taken out, fungus grew.
Mood: stifling and pitiful: everything is damp, slow and half alive, and every monster was a student who wanted to get it right. Ruin, melancholy, mystery. NOT clean medieval fantasy, NOT cartoonish, NOT anime, NOT a cute mushroom forest.
Rendering: stylized hand-painted 2D game art, crisp readable silhouette, soft cel-like shading, subtle texture, clean edges suitable for a game sprite. No photorealism, no 3D render look.
Palette (base): desaturated moss-olive and peat brown (the dominant color of the area), cold grey academy stone, faded black, aged off-white paper and robes, worn gold only on old fittings. Accents only where asked: a sickly pale yellow-green for spores, spectral TEAL for echoes and parryable attacks, igneous ORANGE only for attacks that cannot be parried.
Lighting: neutral, even, from upper left.
Readability over detail. The silhouette must read clearly at small size in pure side view.

THE CHARACTER (keep identical in every image): "the Spore King", once the Rector of the drowned academy, the first Oracle to erase his own memory; his students copied him. A large, heavy, stooped figure in the rotten remains of a long dark academic gown with a worn gold chain of office. His head is lost under a huge WIDE, JAGGED MUSHROOM CAP that reads as a CROWN: peat-brown on top with pale yellow-green gills, its rim cut in points. Under the cap only darkness and two faint pale eyes. Pale fungus grows over his shoulders and back. In his right hand, the Rector's long STAFF of office, overgrown with fungus (his scepter). When seated, thick ROOTS run from his legs and back into the throne. He breathes the whole marsh: his chest and cap swell and shrink slowly.

Using the attached reference image (same character, same scale, same ground line), create a horizontal sprite strip of 4 frames, pure side view facing RIGHT:
Frame 1: a slow heavy step with the left foot, the staff as a cane.
Frame 2: passing pose.
Frame 3: a slow heavy step with the right foot.
Frame 4: passing pose again.
FRAME RULES: exactly 4 frames, each 768x768 (strip total 3072x768), left to right with no gaps and no borders. Standing, he is about 700 px tall (seated, about 520 px). His feet (or the base of the throne roots) stay on the SAME ground line in every frame, 60 px above the bottom edge, and the body stays horizontally centered. Same scale in every frame. Flat solid magenta (#FF00FF) background. No ground shadow, no text, no frame numbers, no motion lines, no sparks or effects (the game draws its own).
```

### R13 Ergue o cetro (segura): `pantano_rei_scepter_raise_tira.png`

2 quadros, no jogo: **uma vez, segura o quadro 2 (0,4–1,1 s)**. Anexe `pantano_rei_referencia.png` + uma tira já aprovada deste personagem.

```
STYLE GUIDE — "Ecos do Abismo", a 2D side-scrolling dark fantasy metroidvania. Area: THE ROTTING MARSH, a drowned academy of Oracles sunk into a bog, where young Oracles learned to edit memories and the most devoted tried it on themselves: where a memory was taken out, fungus grew.
Mood: stifling and pitiful: everything is damp, slow and half alive, and every monster was a student who wanted to get it right. Ruin, melancholy, mystery. NOT clean medieval fantasy, NOT cartoonish, NOT anime, NOT a cute mushroom forest.
Rendering: stylized hand-painted 2D game art, crisp readable silhouette, soft cel-like shading, subtle texture, clean edges suitable for a game sprite. No photorealism, no 3D render look.
Palette (base): desaturated moss-olive and peat brown (the dominant color of the area), cold grey academy stone, faded black, aged off-white paper and robes, worn gold only on old fittings. Accents only where asked: a sickly pale yellow-green for spores, spectral TEAL for echoes and parryable attacks, igneous ORANGE only for attacks that cannot be parried.
Lighting: neutral, even, from upper left.
Readability over detail. The silhouette must read clearly at small size in pure side view.

THE CHARACTER (keep identical in every image): "the Spore King", once the Rector of the drowned academy, the first Oracle to erase his own memory; his students copied him. A large, heavy, stooped figure in the rotten remains of a long dark academic gown with a worn gold chain of office. His head is lost under a huge WIDE, JAGGED MUSHROOM CAP that reads as a CROWN: peat-brown on top with pale yellow-green gills, its rim cut in points. Under the cap only darkness and two faint pale eyes. Pale fungus grows over his shoulders and back. In his right hand, the Rector's long STAFF of office, overgrown with fungus (his scepter). When seated, thick ROOTS run from his legs and back into the throne. He breathes the whole marsh: his chest and cap swell and shrink slowly.

Using the attached reference image (same character, same scale, same ground line), create a horizontal sprite strip of 2 frames, pure side view facing RIGHT:
Frame 1: lifting the staff with both hands.
Frame 2: the staff HIGH above his head, its fungus glowing TEAL, the body trembling still.
FRAME RULES: exactly 2 frames, each 768x768 (strip total 1536x768), left to right with no gaps and no borders. Standing, he is about 700 px tall (seated, about 520 px). His feet (or the base of the throne roots) stay on the SAME ground line in every frame, 60 px above the bottom edge, and the body stays horizontally centered. Same scale in every frame. Flat solid magenta (#FF00FF) background. No ground shadow, no text, no frame numbers, no motion lines, no sparks or effects (the game draws its own).
```

### R14 O cetro desce: `pantano_rei_scepter_strike_tira.png`

3 quadros, no jogo: **uma vez**. Anexe `pantano_rei_referencia.png` + uma tira já aprovada deste personagem.

```
STYLE GUIDE — "Ecos do Abismo", a 2D side-scrolling dark fantasy metroidvania. Area: THE ROTTING MARSH, a drowned academy of Oracles sunk into a bog, where young Oracles learned to edit memories and the most devoted tried it on themselves: where a memory was taken out, fungus grew.
Mood: stifling and pitiful: everything is damp, slow and half alive, and every monster was a student who wanted to get it right. Ruin, melancholy, mystery. NOT clean medieval fantasy, NOT cartoonish, NOT anime, NOT a cute mushroom forest.
Rendering: stylized hand-painted 2D game art, crisp readable silhouette, soft cel-like shading, subtle texture, clean edges suitable for a game sprite. No photorealism, no 3D render look.
Palette (base): desaturated moss-olive and peat brown (the dominant color of the area), cold grey academy stone, faded black, aged off-white paper and robes, worn gold only on old fittings. Accents only where asked: a sickly pale yellow-green for spores, spectral TEAL for echoes and parryable attacks, igneous ORANGE only for attacks that cannot be parried.
Lighting: neutral, even, from upper left.
Readability over detail. The silhouette must read clearly at small size in pure side view.

THE CHARACTER (keep identical in every image): "the Spore King", once the Rector of the drowned academy, the first Oracle to erase his own memory; his students copied him. A large, heavy, stooped figure in the rotten remains of a long dark academic gown with a worn gold chain of office. His head is lost under a huge WIDE, JAGGED MUSHROOM CAP that reads as a CROWN: peat-brown on top with pale yellow-green gills, its rim cut in points. Under the cap only darkness and two faint pale eyes. Pale fungus grows over his shoulders and back. In his right hand, the Rector's long STAFF of office, overgrown with fungus (his scepter). When seated, thick ROOTS run from his legs and back into the throne. He breathes the whole marsh: his chest and cap swell and shrink slowly.

Using the attached reference image (same character, same scale, same ground line), create a horizontal sprite strip of 3 frames, pure side view facing RIGHT:
Frame 1: the staff coming down in a wide arc in front of him.
Frame 2: the staff hitting the ground far in front.
Frame 3: pulling the staff back up.
FRAME RULES: exactly 3 frames, each 768x768 (strip total 2304x768), left to right with no gaps and no borders. Standing, he is about 700 px tall (seated, about 520 px). His feet (or the base of the throne roots) stay on the SAME ground line in every frame, 60 px above the bottom edge, and the body stays horizontally centered. Same scale in every frame. Flat solid magenta (#FF00FF) background. No ground shadow, no text, no frame numbers, no motion lines, no sparks or effects (the game draws its own).
```

### R15 Aviso do pisão (0,45 s): `pantano_rei_stomp_windup_tira.png`

2 quadros, no jogo: **uma vez, segura o quadro 2**. Anexe `pantano_rei_referencia.png` + uma tira já aprovada deste personagem.

```
STYLE GUIDE — "Ecos do Abismo", a 2D side-scrolling dark fantasy metroidvania. Area: THE ROTTING MARSH, a drowned academy of Oracles sunk into a bog, where young Oracles learned to edit memories and the most devoted tried it on themselves: where a memory was taken out, fungus grew.
Mood: stifling and pitiful: everything is damp, slow and half alive, and every monster was a student who wanted to get it right. Ruin, melancholy, mystery. NOT clean medieval fantasy, NOT cartoonish, NOT anime, NOT a cute mushroom forest.
Rendering: stylized hand-painted 2D game art, crisp readable silhouette, soft cel-like shading, subtle texture, clean edges suitable for a game sprite. No photorealism, no 3D render look.
Palette (base): desaturated moss-olive and peat brown (the dominant color of the area), cold grey academy stone, faded black, aged off-white paper and robes, worn gold only on old fittings. Accents only where asked: a sickly pale yellow-green for spores, spectral TEAL for echoes and parryable attacks, igneous ORANGE only for attacks that cannot be parried.
Lighting: neutral, even, from upper left.
Readability over detail. The silhouette must read clearly at small size in pure side view.

THE CHARACTER (keep identical in every image): "the Spore King", once the Rector of the drowned academy, the first Oracle to erase his own memory; his students copied him. A large, heavy, stooped figure in the rotten remains of a long dark academic gown with a worn gold chain of office. His head is lost under a huge WIDE, JAGGED MUSHROOM CAP that reads as a CROWN: peat-brown on top with pale yellow-green gills, its rim cut in points. Under the cap only darkness and two faint pale eyes. Pale fungus grows over his shoulders and back. In his right hand, the Rector's long STAFF of office, overgrown with fungus (his scepter). When seated, thick ROOTS run from his legs and back into the throne. He breathes the whole marsh: his chest and cap swell and shrink slowly.

Using the attached reference image (same character, same scale, same ground line), create a horizontal sprite strip of 2 frames, pure side view facing RIGHT:
Frame 1: slowly lifting one huge foot.
Frame 2: the foot HIGH, the cap rim flashing ORANGE, leaning back.
FRAME RULES: exactly 2 frames, each 768x768 (strip total 1536x768), left to right with no gaps and no borders. Standing, he is about 700 px tall (seated, about 520 px). His feet (or the base of the throne roots) stay on the SAME ground line in every frame, 60 px above the bottom edge, and the body stays horizontally centered. Same scale in every frame. Flat solid magenta (#FF00FF) background. No ground shadow, no text, no frame numbers, no motion lines, no sparks or effects (the game draws its own).
```

### R16 Pisão: `pantano_rei_stomp_tira.png`

3 quadros, no jogo: **uma vez, depois segura o 3 (a janela, 1,2 s)**. Anexe `pantano_rei_referencia.png` + uma tira já aprovada deste personagem.

```
STYLE GUIDE — "Ecos do Abismo", a 2D side-scrolling dark fantasy metroidvania. Area: THE ROTTING MARSH, a drowned academy of Oracles sunk into a bog, where young Oracles learned to edit memories and the most devoted tried it on themselves: where a memory was taken out, fungus grew.
Mood: stifling and pitiful: everything is damp, slow and half alive, and every monster was a student who wanted to get it right. Ruin, melancholy, mystery. NOT clean medieval fantasy, NOT cartoonish, NOT anime, NOT a cute mushroom forest.
Rendering: stylized hand-painted 2D game art, crisp readable silhouette, soft cel-like shading, subtle texture, clean edges suitable for a game sprite. No photorealism, no 3D render look.
Palette (base): desaturated moss-olive and peat brown (the dominant color of the area), cold grey academy stone, faded black, aged off-white paper and robes, worn gold only on old fittings. Accents only where asked: a sickly pale yellow-green for spores, spectral TEAL for echoes and parryable attacks, igneous ORANGE only for attacks that cannot be parried.
Lighting: neutral, even, from upper left.
Readability over detail. The silhouette must read clearly at small size in pure side view.

THE CHARACTER (keep identical in every image): "the Spore King", once the Rector of the drowned academy, the first Oracle to erase his own memory; his students copied him. A large, heavy, stooped figure in the rotten remains of a long dark academic gown with a worn gold chain of office. His head is lost under a huge WIDE, JAGGED MUSHROOM CAP that reads as a CROWN: peat-brown on top with pale yellow-green gills, its rim cut in points. Under the cap only darkness and two faint pale eyes. Pale fungus grows over his shoulders and back. In his right hand, the Rector's long STAFF of office, overgrown with fungus (his scepter). When seated, thick ROOTS run from his legs and back into the throne. He breathes the whole marsh: his chest and cap swell and shrink slowly.

Using the attached reference image (same character, same scale, same ground line), create a horizontal sprite strip of 3 frames, pure side view facing RIGHT:
Frame 1: the foot slamming down, mud bursting out to both sides.
Frame 2: both feet planted, body shaking.
Frame 3: stuck in place, panting, head low.
FRAME RULES: exactly 3 frames, each 768x768 (strip total 2304x768), left to right with no gaps and no borders. Standing, he is about 700 px tall (seated, about 520 px). His feet (or the base of the throne roots) stay on the SAME ground line in every frame, 60 px above the bottom edge, and the body stays horizontally centered. Same scale in every frame. Flat solid magenta (#FF00FF) background. No ground shadow, no text, no frame numbers, no motion lines, no sparks or effects (the game draws its own).
```

### R17 Agacha e salta (até a galeria): `pantano_rei_jump_tira.png`

4 quadros, no jogo: **1 segura 0,5 s, 2–3 no ar, 4 pousa**. Anexe `pantano_rei_referencia.png` + uma tira já aprovada deste personagem.

```
STYLE GUIDE — "Ecos do Abismo", a 2D side-scrolling dark fantasy metroidvania. Area: THE ROTTING MARSH, a drowned academy of Oracles sunk into a bog, where young Oracles learned to edit memories and the most devoted tried it on themselves: where a memory was taken out, fungus grew.
Mood: stifling and pitiful: everything is damp, slow and half alive, and every monster was a student who wanted to get it right. Ruin, melancholy, mystery. NOT clean medieval fantasy, NOT cartoonish, NOT anime, NOT a cute mushroom forest.
Rendering: stylized hand-painted 2D game art, crisp readable silhouette, soft cel-like shading, subtle texture, clean edges suitable for a game sprite. No photorealism, no 3D render look.
Palette (base): desaturated moss-olive and peat brown (the dominant color of the area), cold grey academy stone, faded black, aged off-white paper and robes, worn gold only on old fittings. Accents only where asked: a sickly pale yellow-green for spores, spectral TEAL for echoes and parryable attacks, igneous ORANGE only for attacks that cannot be parried.
Lighting: neutral, even, from upper left.
Readability over detail. The silhouette must read clearly at small size in pure side view.

THE CHARACTER (keep identical in every image): "the Spore King", once the Rector of the drowned academy, the first Oracle to erase his own memory; his students copied him. A large, heavy, stooped figure in the rotten remains of a long dark academic gown with a worn gold chain of office. His head is lost under a huge WIDE, JAGGED MUSHROOM CAP that reads as a CROWN: peat-brown on top with pale yellow-green gills, its rim cut in points. Under the cap only darkness and two faint pale eyes. Pale fungus grows over his shoulders and back. In his right hand, the Rector's long STAFF of office, overgrown with fungus (his scepter). When seated, thick ROOTS run from his legs and back into the throne. He breathes the whole marsh: his chest and cap swell and shrink slowly.

Using the attached reference image (same character, same scale, same ground line), create a horizontal sprite strip of 4 frames, pure side view facing RIGHT:
Frame 1: crouching low, legs loaded, the cap glowing ORANGE.
Frame 2: leaping up, torn roots trailing.
Frame 3: at the top of the leap, about to fall.
Frame 4: landing heavily, knees bent.
FRAME RULES: exactly 4 frames, each 768x768 (strip total 3072x768), left to right with no gaps and no borders. Standing, he is about 700 px tall (seated, about 520 px). His feet (or the base of the throne roots) stay on the SAME ground line in every frame, 60 px above the bottom edge, and the body stays horizontally centered. Same scale in every frame. Flat solid magenta (#FF00FF) background. No ground shadow, no text, no frame numbers, no motion lines, no sparks or effects (the game draws its own).
```

### R18 Levou golpe: `pantano_rei_hurt_tira.png`

2 quadros, no jogo: **uma vez**. Anexe `pantano_rei_referencia.png` + uma tira já aprovada deste personagem.

```
STYLE GUIDE — "Ecos do Abismo", a 2D side-scrolling dark fantasy metroidvania. Area: THE ROTTING MARSH, a drowned academy of Oracles sunk into a bog, where young Oracles learned to edit memories and the most devoted tried it on themselves: where a memory was taken out, fungus grew.
Mood: stifling and pitiful: everything is damp, slow and half alive, and every monster was a student who wanted to get it right. Ruin, melancholy, mystery. NOT clean medieval fantasy, NOT cartoonish, NOT anime, NOT a cute mushroom forest.
Rendering: stylized hand-painted 2D game art, crisp readable silhouette, soft cel-like shading, subtle texture, clean edges suitable for a game sprite. No photorealism, no 3D render look.
Palette (base): desaturated moss-olive and peat brown (the dominant color of the area), cold grey academy stone, faded black, aged off-white paper and robes, worn gold only on old fittings. Accents only where asked: a sickly pale yellow-green for spores, spectral TEAL for echoes and parryable attacks, igneous ORANGE only for attacks that cannot be parried.
Lighting: neutral, even, from upper left.
Readability over detail. The silhouette must read clearly at small size in pure side view.

THE CHARACTER (keep identical in every image): "the Spore King", once the Rector of the drowned academy, the first Oracle to erase his own memory; his students copied him. A large, heavy, stooped figure in the rotten remains of a long dark academic gown with a worn gold chain of office. His head is lost under a huge WIDE, JAGGED MUSHROOM CAP that reads as a CROWN: peat-brown on top with pale yellow-green gills, its rim cut in points. Under the cap only darkness and two faint pale eyes. Pale fungus grows over his shoulders and back. In his right hand, the Rector's long STAFF of office, overgrown with fungus (his scepter). When seated, thick ROOTS run from his legs and back into the throne. He breathes the whole marsh: his chest and cap swell and shrink slowly.

Using the attached reference image (same character, same scale, same ground line), create a horizontal sprite strip of 2 frames, pure side view facing RIGHT:
Frame 1: standing, a recoil, the cap jolting back, spores puffing.
Frame 2: back to almost the normal pose.
FRAME RULES: exactly 2 frames, each 768x768 (strip total 1536x768), left to right with no gaps and no borders. Standing, he is about 700 px tall (seated, about 520 px). His feet (or the base of the throne roots) stay on the SAME ground line in every frame, 60 px above the bottom edge, and the body stays horizontally centered. Same scale in every frame. Flat solid magenta (#FF00FF) background. No ground shadow, no text, no frame numbers, no motion lines, no sparks or effects (the game draws its own).
```

### R19 Postura quebrada (de joelhos): `pantano_rei_stun_tira.png`

4 quadros, no jogo: **1–2 uma vez, 3–4 em laço**. Anexe `pantano_rei_referencia.png` + uma tira já aprovada deste personagem.

```
STYLE GUIDE — "Ecos do Abismo", a 2D side-scrolling dark fantasy metroidvania. Area: THE ROTTING MARSH, a drowned academy of Oracles sunk into a bog, where young Oracles learned to edit memories and the most devoted tried it on themselves: where a memory was taken out, fungus grew.
Mood: stifling and pitiful: everything is damp, slow and half alive, and every monster was a student who wanted to get it right. Ruin, melancholy, mystery. NOT clean medieval fantasy, NOT cartoonish, NOT anime, NOT a cute mushroom forest.
Rendering: stylized hand-painted 2D game art, crisp readable silhouette, soft cel-like shading, subtle texture, clean edges suitable for a game sprite. No photorealism, no 3D render look.
Palette (base): desaturated moss-olive and peat brown (the dominant color of the area), cold grey academy stone, faded black, aged off-white paper and robes, worn gold only on old fittings. Accents only where asked: a sickly pale yellow-green for spores, spectral TEAL for echoes and parryable attacks, igneous ORANGE only for attacks that cannot be parried.
Lighting: neutral, even, from upper left.
Readability over detail. The silhouette must read clearly at small size in pure side view.

THE CHARACTER (keep identical in every image): "the Spore King", once the Rector of the drowned academy, the first Oracle to erase his own memory; his students copied him. A large, heavy, stooped figure in the rotten remains of a long dark academic gown with a worn gold chain of office. His head is lost under a huge WIDE, JAGGED MUSHROOM CAP that reads as a CROWN: peat-brown on top with pale yellow-green gills, its rim cut in points. Under the cap only darkness and two faint pale eyes. Pale fungus grows over his shoulders and back. In his right hand, the Rector's long STAFF of office, overgrown with fungus (his scepter). When seated, thick ROOTS run from his legs and back into the throne. He breathes the whole marsh: his chest and cap swell and shrink slowly.

Using the attached reference image (same character, same scale, same ground line), create a horizontal sprite strip of 4 frames, pure side view facing RIGHT:
Frame 1: the guard breaks: the staff knocked aside.
Frame 2: falling to his knees, the cap drooping.
Frame 3: dazed: on his knees, swaying slightly to the left.
Frame 4: dazed: on his knees, swaying slightly to the right.
FRAME RULES: exactly 4 frames, each 768x768 (strip total 3072x768), left to right with no gaps and no borders. Standing, he is about 700 px tall (seated, about 520 px). His feet (or the base of the throne roots) stay on the SAME ground line in every frame, 60 px above the bottom edge, and the body stays horizontally centered. Same scale in every frame. Flat solid magenta (#FF00FF) background. No ground shadow, no text, no frame numbers, no motion lines, no sparks or effects (the game draws its own).
```

### R20 Atordoado no trono (fase 1, esporos devolvidos): `pantano_rei_seated_stun_tira.png`

2 quadros, no jogo: **laço**. Anexe `pantano_rei_referencia.png` + uma tira já aprovada deste personagem.

```
STYLE GUIDE — "Ecos do Abismo", a 2D side-scrolling dark fantasy metroidvania. Area: THE ROTTING MARSH, a drowned academy of Oracles sunk into a bog, where young Oracles learned to edit memories and the most devoted tried it on themselves: where a memory was taken out, fungus grew.
Mood: stifling and pitiful: everything is damp, slow and half alive, and every monster was a student who wanted to get it right. Ruin, melancholy, mystery. NOT clean medieval fantasy, NOT cartoonish, NOT anime, NOT a cute mushroom forest.
Rendering: stylized hand-painted 2D game art, crisp readable silhouette, soft cel-like shading, subtle texture, clean edges suitable for a game sprite. No photorealism, no 3D render look.
Palette (base): desaturated moss-olive and peat brown (the dominant color of the area), cold grey academy stone, faded black, aged off-white paper and robes, worn gold only on old fittings. Accents only where asked: a sickly pale yellow-green for spores, spectral TEAL for echoes and parryable attacks, igneous ORANGE only for attacks that cannot be parried.
Lighting: neutral, even, from upper left.
Readability over detail. The silhouette must read clearly at small size in pure side view.

THE CHARACTER (keep identical in every image): "the Spore King", once the Rector of the drowned academy, the first Oracle to erase his own memory; his students copied him. A large, heavy, stooped figure in the rotten remains of a long dark academic gown with a worn gold chain of office. His head is lost under a huge WIDE, JAGGED MUSHROOM CAP that reads as a CROWN: peat-brown on top with pale yellow-green gills, its rim cut in points. Under the cap only darkness and two faint pale eyes. Pale fungus grows over his shoulders and back. In his right hand, the Rector's long STAFF of office, overgrown with fungus (his scepter). When seated, thick ROOTS run from his legs and back into the throne. He breathes the whole marsh: his chest and cap swell and shrink slowly.

Using the attached reference image (same character, same scale, same ground line), create a horizontal sprite strip of 2 frames, pure side view facing RIGHT:
Frame 1: seated, slumped sideways, the cap tilted, dazed.
Frame 2: the same, swaying the other way.
FRAME RULES: exactly 2 frames, each 768x768 (strip total 1536x768), left to right with no gaps and no borders. Standing, he is about 700 px tall (seated, about 520 px). His feet (or the base of the throne roots) stay on the SAME ground line in every frame, 60 px above the bottom edge, and the body stays horizontally centered. Same scale in every frame. Flat solid magenta (#FF00FF) background. No ground shadow, no text, no frame numbers, no motion lines, no sparks or effects (the game draws its own).
```

### R21 Morte, parte 1: `pantano_rei_death1_tira.png`

4 quadros, no jogo: **uma vez**. Anexe `pantano_rei_referencia.png` + uma tira já aprovada deste personagem.

```
STYLE GUIDE — "Ecos do Abismo", a 2D side-scrolling dark fantasy metroidvania. Area: THE ROTTING MARSH, a drowned academy of Oracles sunk into a bog, where young Oracles learned to edit memories and the most devoted tried it on themselves: where a memory was taken out, fungus grew.
Mood: stifling and pitiful: everything is damp, slow and half alive, and every monster was a student who wanted to get it right. Ruin, melancholy, mystery. NOT clean medieval fantasy, NOT cartoonish, NOT anime, NOT a cute mushroom forest.
Rendering: stylized hand-painted 2D game art, crisp readable silhouette, soft cel-like shading, subtle texture, clean edges suitable for a game sprite. No photorealism, no 3D render look.
Palette (base): desaturated moss-olive and peat brown (the dominant color of the area), cold grey academy stone, faded black, aged off-white paper and robes, worn gold only on old fittings. Accents only where asked: a sickly pale yellow-green for spores, spectral TEAL for echoes and parryable attacks, igneous ORANGE only for attacks that cannot be parried.
Lighting: neutral, even, from upper left.
Readability over detail. The silhouette must read clearly at small size in pure side view.

THE CHARACTER (keep identical in every image): "the Spore King", once the Rector of the drowned academy, the first Oracle to erase his own memory; his students copied him. A large, heavy, stooped figure in the rotten remains of a long dark academic gown with a worn gold chain of office. His head is lost under a huge WIDE, JAGGED MUSHROOM CAP that reads as a CROWN: peat-brown on top with pale yellow-green gills, its rim cut in points. Under the cap only darkness and two faint pale eyes. Pale fungus grows over his shoulders and back. In his right hand, the Rector's long STAFF of office, overgrown with fungus (his scepter). When seated, thick ROOTS run from his legs and back into the throne. He breathes the whole marsh: his chest and cap swell and shrink slowly.

Using the attached reference image (same character, same scale, same ground line), create a horizontal sprite strip of 4 frames, pure side view facing RIGHT:
Frame 1: on his knees, he stops breathing: the cap freezes.
Frame 2: the cap cracking along its rim.
Frame 3: his hands open, the staff falling.
Frame 4: he lifts his head as if trying to remember something.
FRAME RULES: exactly 4 frames, each 768x768 (strip total 3072x768), left to right with no gaps and no borders. Standing, he is about 700 px tall (seated, about 520 px). His feet (or the base of the throne roots) stay on the SAME ground line in every frame, 60 px above the bottom edge, and the body stays horizontally centered. Same scale in every frame. Flat solid magenta (#FF00FF) background. No ground shadow, no text, no frame numbers, no motion lines, no sparks or effects (the game draws its own).
```

### R22 Morte, parte 2 (o fungo cai como neve): `pantano_rei_death2_tira.png`

4 quadros, no jogo: **uma vez**. Anexe `pantano_rei_referencia.png` + uma tira já aprovada deste personagem.

```
STYLE GUIDE — "Ecos do Abismo", a 2D side-scrolling dark fantasy metroidvania. Area: THE ROTTING MARSH, a drowned academy of Oracles sunk into a bog, where young Oracles learned to edit memories and the most devoted tried it on themselves: where a memory was taken out, fungus grew.
Mood: stifling and pitiful: everything is damp, slow and half alive, and every monster was a student who wanted to get it right. Ruin, melancholy, mystery. NOT clean medieval fantasy, NOT cartoonish, NOT anime, NOT a cute mushroom forest.
Rendering: stylized hand-painted 2D game art, crisp readable silhouette, soft cel-like shading, subtle texture, clean edges suitable for a game sprite. No photorealism, no 3D render look.
Palette (base): desaturated moss-olive and peat brown (the dominant color of the area), cold grey academy stone, faded black, aged off-white paper and robes, worn gold only on old fittings. Accents only where asked: a sickly pale yellow-green for spores, spectral TEAL for echoes and parryable attacks, igneous ORANGE only for attacks that cannot be parried.
Lighting: neutral, even, from upper left.
Readability over detail. The silhouette must read clearly at small size in pure side view.

THE CHARACTER (keep identical in every image): "the Spore King", once the Rector of the drowned academy, the first Oracle to erase his own memory; his students copied him. A large, heavy, stooped figure in the rotten remains of a long dark academic gown with a worn gold chain of office. His head is lost under a huge WIDE, JAGGED MUSHROOM CAP that reads as a CROWN: peat-brown on top with pale yellow-green gills, its rim cut in points. Under the cap only darkness and two faint pale eyes. Pale fungus grows over his shoulders and back. In his right hand, the Rector's long STAFF of office, overgrown with fungus (his scepter). When seated, thick ROOTS run from his legs and back into the throne. He breathes the whole marsh: his chest and cap swell and shrink slowly.

Using the attached reference image (same character, same scale, same ground line), create a horizontal sprite strip of 4 frames, pure side view facing RIGHT:
Frame 1: the cap drying out, turning grey.
Frame 2: the whole body crumbling into pale flakes.
Frame 3: the flakes falling slowly like snow, the gown collapsing.
Frame 4: only the empty gown, the gold chain and the staff on the ground (the cap is NOT drawn: it is a separate piece).
FRAME RULES: exactly 4 frames, each 768x768 (strip total 3072x768), left to right with no gaps and no borders. Standing, he is about 700 px tall (seated, about 520 px). His feet (or the base of the throne roots) stay on the SAME ground line in every frame, 60 px above the bottom edge, and the body stays horizontally centered. Same scale in every frame. Flat solid magenta (#FF00FF) background. No ground shadow, no text, no frame numbers, no motion lines, no sparks or effects (the game draws its own).
```

### R23 A coroa solta: `pantano_rei_coroa.png`

Peça separada (o jogo a deixa cair na morte e ela fica no chão da M8 para sempre). Anexe `pantano_rei_referencia.png` + uma tira já aprovada deste personagem.

```
STYLE GUIDE — "Ecos do Abismo", a 2D side-scrolling dark fantasy metroidvania. Area: THE ROTTING MARSH, a drowned academy of Oracles sunk into a bog, where young Oracles learned to edit memories and the most devoted tried it on themselves: where a memory was taken out, fungus grew.
Mood: stifling and pitiful: everything is damp, slow and half alive, and every monster was a student who wanted to get it right. Ruin, melancholy, mystery. NOT clean medieval fantasy, NOT cartoonish, NOT anime, NOT a cute mushroom forest.
Rendering: stylized hand-painted 2D game art, crisp readable silhouette, soft cel-like shading, subtle texture, clean edges suitable for a game sprite. No photorealism, no 3D render look.
Palette (base): desaturated moss-olive and peat brown (the dominant color of the area), cold grey academy stone, faded black, aged off-white paper and robes, worn gold only on old fittings. Accents only where asked: a sickly pale yellow-green for spores, spectral TEAL for echoes and parryable attacks, igneous ORANGE only for attacks that cannot be parried.
Lighting: neutral, even, from upper left.
Readability over detail. The silhouette must read clearly at small size in pure side view.

THE CHARACTER (keep identical in every image): "the Spore King", once the Rector of the drowned academy, the first Oracle to erase his own memory; his students copied him. A large, heavy, stooped figure in the rotten remains of a long dark academic gown with a worn gold chain of office. His head is lost under a huge WIDE, JAGGED MUSHROOM CAP that reads as a CROWN: peat-brown on top with pale yellow-green gills, its rim cut in points. Under the cap only darkness and two faint pale eyes. Pale fungus grows over his shoulders and back. In his right hand, the Rector's long STAFF of office, overgrown with fungus (his scepter). When seated, thick ROOTS run from his legs and back into the throne. He breathes the whole marsh: his chest and cap swell and shrink slowly.

Using the attached reference image, paint ONLY the King's mushroom CAP-CROWN, without the King, in two cells of 768x768 side by side (total 1536x768), pure side view: 1) the cap as he wears it, alive, peat-brown with pale yellow-green gills, its rim cut in points, upright and centered; 2) the SAME cap after his death, dried out and grey, lying tilted on the ground line 60 px above the bottom edge, one point of the rim broken off. Same scale as the reference. Flat solid magenta (#FF00FF) background. No text, no shadow.
```

---

## Pulo Duplo do Vagante (D1–D3)

O segundo pulo no ar: **uma pirueta curta** (o primeiro gesto da habilidade). 3 quadros, no jogo: **uma vez**, depois
volta à tira de pulo que já existe. O anel de esporos sob os pés o jogo desenha. Ordem: **D1** primeiro (espada); **D2**
e **D3** editando a D1 (só troca a arma, como as tiras da Garra).

Regras: vista lateral pura, olhando para a **direita**, a mesma escala das tiras antigas (em pé teria ~400 px); no ar,
sem chão nem sombra; sem faíscas, poeira ou rastro; fundo magenta liso; quadros 512 × 512 lado a lado (total 1536 × 512).

### D1 Pulo Duplo, com a espada: `ecovagante_pulo_duplo_tira.jpg`

Anexe `assets/source/ecovagante_referencia_01.jpg` e `assets/source/ecovagante_jump_tira.jpg`.

```
STYLE GUIDE — "Ecos do Abismo", a 2D side-scrolling dark fantasy metroidvania.
Mood: ruin, melancholy, mystery, corrupted spirituality. NOT clean medieval fantasy, NOT cartoonish, NOT anime.
Rendering: stylized hand-painted 2D game art, crisp readable silhouette, soft cel-like shading, subtle texture, clean edges suitable for a game sprite. No photorealism, no 3D render look.
Palette (base): cold greys, faded black, aged off-white, worn gold, dark mineral brown.
Accent: spectral teal for the eyes, chest rune and weapon glow.
Lighting: neutral, even, from upper left. Readability over detail. Pure side view.

Using the attached character reference and the attached jump strip (same character, same scale, same sword; teal glow on the eyes, chest rune and weapon), create a horizontal sprite strip of 3 frames of the Echo-Wanderer doing a DOUBLE JUMP in mid-air, pure side view facing RIGHT:
Frame 1: at the top of the first jump, knees pulled up tight to the chest, body curled, the cloak flung up.
Frame 2: a quick forward SOMERSAULT, half way: the body upside down and tucked, the sword held close to the body.
Frame 3: coming out of the somersault upright and stretching UP, legs extending downward, arms rising, the cloak swirling below him.
Frames 512x512 each, left to right, no gaps (total 1536x512). The character, if he stood up straight, would be about 400 px tall; keep the whole body inside each frame. No sparks, no dust, no rings, no motion lines. Flat solid magenta (#FF00FF) background. No shadow, no text, no frame borders.
```

### D2 Pulo Duplo, com o Machado de Ásper: `ecovagante_machado_pulo_duplo_tira.jpg`

Anexe a D1 aprovada e `assets/source/ecovagante_machado_jump_tira.jpg`.

```
STYLE GUIDE — "Ecos do Abismo", a 2D side-scrolling dark fantasy metroidvania.
Mood: ruin, melancholy, mystery, corrupted spirituality. NOT clean medieval fantasy, NOT cartoonish, NOT anime.
Rendering: stylized hand-painted 2D game art, crisp readable silhouette, soft cel-like shading, subtle texture, clean edges suitable for a game sprite. No photorealism, no 3D render look.
Palette (base): cold greys, faded black, aged off-white, worn gold, dark mineral brown.
Accent: spectral teal for the eyes, chest rune and weapon glow.
Lighting: neutral, even, from upper left. Readability over detail. Pure side view.

Using the attached character reference and the attached jump strip (same character, same scale, same heavy hero's axe; teal glow on the eyes, chest rune and weapon), create a horizontal sprite strip of 3 frames of the Echo-Wanderer doing a DOUBLE JUMP in mid-air, pure side view facing RIGHT:
Frame 1: at the top of the first jump, knees pulled up tight to the chest, body curled, the cloak flung up.
Frame 2: a quick forward SOMERSAULT, half way: the body upside down and tucked, the heavy hero's axe held close to the body.
Frame 3: coming out of the somersault upright and stretching UP, legs extending downward, arms rising, the cloak swirling below him.
Frames 512x512 each, left to right, no gaps (total 1536x512). The character, if he stood up straight, would be about 400 px tall; keep the whole body inside each frame. No sparks, no dust, no rings, no motion lines. Flat solid magenta (#FF00FF) background. No shadow, no text, no frame borders.
```

### D3 Pulo Duplo, com as Lâminas Gêmeas: `ecovagante_laminas_pulo_duplo_tira.jpg`

Anexe a D1 aprovada e `assets/source/ecovagante_laminas_jump_tira.jpg`.

```
STYLE GUIDE — "Ecos do Abismo", a 2D side-scrolling dark fantasy metroidvania.
Mood: ruin, melancholy, mystery, corrupted spirituality. NOT clean medieval fantasy, NOT cartoonish, NOT anime.
Rendering: stylized hand-painted 2D game art, crisp readable silhouette, soft cel-like shading, subtle texture, clean edges suitable for a game sprite. No photorealism, no 3D render look.
Palette (base): cold greys, faded black, aged off-white, worn gold, dark mineral brown.
Accent: spectral teal for the eyes, chest rune and weapon glow.
Lighting: neutral, even, from upper left. Readability over detail. Pure side view.

Using the attached character reference and the attached jump strip (same character, same scale, same twin crystal blades, one in each hand; teal glow on the eyes, chest rune and weapon), create a horizontal sprite strip of 3 frames of the Echo-Wanderer doing a DOUBLE JUMP in mid-air, pure side view facing RIGHT:
Frame 1: at the top of the first jump, knees pulled up tight to the chest, body curled, the cloak flung up.
Frame 2: a quick forward SOMERSAULT, half way: the body upside down and tucked, the twin crystal blades, one in each hand held close to the body.
Frame 3: coming out of the somersault upright and stretching UP, legs extending downward, arms rising, the cloak swirling below him.
Frames 512x512 each, left to right, no gaps (total 1536x512). The character, if he stood up straight, would be about 400 px tall; keep the whole body inside each frame. No sparks, no dust, no rings, no motion lines. Flat solid magenta (#FF00FF) background. No shadow, no text, no frame borders.
```

---

## Quando a IA errar (cole na mesma conversa)
- Personagem mudou: `Keep the character exactly as in the attached reference: same proportions, same colors, same weapon.`
- Pés subindo e descendo: `Keep the feet on exactly the same horizontal ground line in every frame.`
- Quadros de tamanhos diferentes: `All frames must be the same size, placed edge to edge, with the character at the same scale.`
- Fundo errado: `The background must be perfectly flat solid magenta #FF00FF, with no shadow, gradient or texture.`
- Ficou com cara de cogumelo fofo: `Less cute: damp, sad and half rotten, like a drowned school. No smiling faces.`
- A tira não sai: peça **um quadro por vez** (`Create only frame 2 of ...`, uma imagem do tamanho de um quadro) e salve
  como `<nome>_02.png`.

## Checklist antes de enviar
1. Fundo magenta liso, sem sombra (ícones e C0: o que o bloco pedir).
2. Inimigos olhando para a **direita**.
3. Mesmo tamanho e mesma linha do chão em todos os quadros.
4. Laranja **só** em golpe que não se apara e no lodo; teal **só** em golpe aparável e eco.
5. Nada de letra de verdade (livros, lousas e placas com linhas ilegíveis).
6. Nome do arquivo como indicado, em `assets/source/pantano/`.
