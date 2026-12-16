# Prompts de arte — Santuário das Almas

**Status (16/12):** salas S1–S5 construídas com arte **provisória** (tileset das Ruínas clareado, peças desenhadas em
código). Gere quando puder, na ordem que preferir; o agente de código integra (recorte do magenta, escala, cena).
Layout e mapas: `docs/01_game_design/layout_santuario.md`.

| Prompt | Onde entra | Peça provisória hoje |
|---|---|---|
| A1 Elevador | elevador da Torre (S5) e o parado da Fenda (S4); painéis e a trava | `MovingPlatform`, `ElevatorConsole`, `ElevatorLock` (`_draw`) |
| A2 Alçapão selado | teto da S4 (atalho da Fortaleza, só abre de cima) | `SealedHatch` (`_draw`) |
| A3 Sino | topo da Torre (S5), visível e inalcançável sem Pulo Duplo | `BellProp` (`_draw`) |
| A4 Lugares dos NPCs | Capela, Leitoril, banca do Cartógrafo (S2) e o 4º lugar sem dono | `NpcSpot` (`_draw`) |
| A5 Altar da Âncora principal | Âncora da Praça (S2) | `checkpoint.tscn` em escala 1,4 |
| A6 Fundo do Santuário (6 camadas, C0–C5) | parallax de todas as salas | parallax das Ruínas |
| A7 Tileset do Santuário (piso, parede, teto, beirais) | todas as salas | tileset das Ruínas clareado (`TINT` no gerador) |
| A8 Decoração do Santuário | todas as salas (no lugar das estátuas, colunas e cristais das Ruínas) | decoração das Ruínas |

**Regra de cenário (dev, 16/12):** cada área tem o **seu** piso, a **sua** parede e a **sua** decoração, mesmo quando
fica no mesmo lugar do mundo; e o fundo de cada área tem **6 camadas**, um prompt para cada uma.

O **Sopro do Eco** (coluna teal nos poços que dá para subir) é feito de partículas no jogo: não precisa de arte.

Todos começam pelo mesmo guia de estilo das Ruínas (copie antes de cada prompt):

```
STYLE GUIDE — "Ecos do Abismo", a 2D side-scrolling dark fantasy metroidvania.
Mood: ruin, melancholy, mystery, corrupted spirituality. NOT clean medieval fantasy, NOT cartoonish, NOT anime.
Rendering: stylized hand-painted 2D game art, soft cel-like shading, subtle texture, clean readable shapes. No photorealism, no 3D render look.
Palette: cold greys, faded black, aged off-white, worn dull gold, dark mineral brown. Accents only where asked: spectral teal (echo), white-gold (the Conclave), igneous orange (the Abyss).
Lighting: soft, from the upper left. Seen exactly from the side (no perspective, no top view).
Background: perfectly flat solid magenta #FF00FF, no shadow or glow on it. No text, no frame, no characters.
```

**A1 — Elevador** (salvar `assets/source/santuario/elevador_folha.png`)
```
A sprite sheet with 3 separate objects on the magenta background, side view, same scale:
1) A heavy elevator platform, 5 game tiles wide (about 5:1 width to height including its frame): a thick slab of dark
   iron and old stone, riveted, with two heavy chains rising from its ends and a worn gold Lotus emblem on the front edge.
   The top surface is perfectly flat and level (characters stand on it).
2) A control lectern for the elevator, about 1.5 tiles tall: carved stone post with an iron lever and a round lock
   plate with an empty keyhole; small dull-gold details.
3) The same lectern, but the keyhole glows faintly spectral teal (the key is in).
4) A heavy rusted iron clamp bolted to a stone wall, gripping a chain link (it holds an elevator in place), about
   1 tile wide and 1.5 tiles tall.
Leave generous magenta space between the objects.
```

**A2 — Alçapão selado** (`assets/source/santuario/alcapao_selado.png`)
```
A sealed trapdoor seen from BELOW, set in a stone ceiling, side view: a 4-tile-wide slab of pale stone crossed by
two iron bands, a large circular seal of the Lotus of the Conclave in worn white-gold in the middle, and thin lines of
white-gold light leaking through the cracks around it. Width to height about 4:1. Only the trapdoor, no ceiling around it.
```

**A3 — Sino** (`assets/source/santuario/sino.png`)
```
A huge ancient bronze bell hanging from a thick wooden yoke with iron straps, side view, about 4 tiles wide and 5 tiles
tall including the yoke. Dark green-brown patina, worn gold rim, a crack running up from the lip, faded engraved runes.
Calm and heavy, no motion lines.
```

**A4 — Lugares dos NPCs** (`assets/source/santuario/lugares_npcs.png`)
```
A sprite sheet with 4 small scenes on the magenta background, side view, same scale (each 3 to 4 tiles wide, 2 to 3 tiles tall),
each standing on its own flat base line, empty of people, everything cold and unlit:
1) A humble shrine of the Conclave: a small white stone altar with a closed white lotus carving, two unlit candles, a folded cloth.
2) A scholar's reading lectern: an open heavy book, a stack of scrolls, a small glass jar with a faint memory mist inside (very subtle teal).
3) A cartographer's stall: a low wooden table with rolled maps, an unlit hanging lantern on a pole, a small stool.
4) A cold forge corner: an anvil on a stump, a quenching bucket, tools on a rack.
```

**A5 — Altar da Âncora principal** (`assets/source/santuario/altar_ancora_principal.png`)
```
A grand resting altar: a wide round stone base (about 3 tiles wide, 2 tiles tall) with three steps, carved rings of
runes and a central basin where a spectral teal flame will burn (draw the basin empty and dark). Older and larger than a
simple shrine, built at the feet of something enormous. Same style as the attached small altar.
```
(anexar `assets/sprites/world/altar_descanso.png` como referência)

**A6 — Fundo do Santuário: 6 camadas** (salvar em `assets/source/santuario/`)

O Santuário é a primeira vez que o jogador **sai do escuro**: as Ruínas eram cinza e fechadas; aqui é alto, aberto,
com a luz pálida de um amanhecer. Mesmo mundo das Ruínas (os colossos caídos estão lá embaixo, no vale), outro lugar.

| Camada | Anda com a câmera | O que tem |
|---|---|---|
| C0 Céu | não anda | amanhecer pálido, nuvens altas, luz dourada fraca rompendo |
| C1 Muito longe | 5% | cordilheira e o penhasco com a Fortaleza da Lótus, minúscula e branca |
| C2 Longe | 15% | o vale lá embaixo: colossos caídos e ruínas mergulhados num mar de névoa |
| C3 Meio | 30% | o resto do Santuário: telhados, cúpulas, escadarias e uma segunda torre, cinza-azulado |
| C4 Perto | 60% | claustro escuro: arcos, colunas com capitel de lótus, panos de oração e lanternas apagadas |
| C5 Frente | 125% | 3 silhuetas quase pretas que passam na frente do player |

(a névoa entre as camadas é feita por código, não precisa de imagem)

**Passo a passo** (igual ao das Ruínas, `prompts_arte_parallax.md`):
1. Gere na ordem **C1 → C2 → C3 → C4 → C0 → C5**, na **mesma conversa** (mesmo estilo e mesmo horizonte).
2. Anexe como referência de estilo: `assets/source/fundo_c1_longe.jpg` e `assets/source/fundo_c2_meio.jpg` (o fundo
   das Ruínas: mesmo mundo) e `assets/source/ruinas_estatua_01.jpg` (os colossos).
3. **C0 sem fundo** (é o céu). **C1 a C5: magenta liso `#FF00FF`**. Tamanho **1920 × 1080** em todas.
4. Regra de ouro: quanto mais longe, mais clara e menos contrastada; nada nas camadas C3 e C4 pode parecer chão que dá
   para pisar; C4 e C5 escuras e sem detalhe.

**C1 — Muito longe** (`fundo_c1_muito_longe.png`)
```
STYLE GUIDE — "Ecos do Abismo", a 2D side-scrolling dark fantasy metroidvania (Soulsvania).
Theme: a high sanctuary of resting souls above ruined lands: relief, quiet faith, melancholy. NOT clean medieval fantasy, NOT cartoonish, NOT anime.
Rendering: stylized hand-painted 2D illustration, soft painterly shading, clean readable silhouettes. No photorealism, no 3D render look, no pixel art.
Palette: aged off-white, pale warm limestone grey, cold grey-blue in the distance, worn dull gold, a little mineral brown. White-gold (the Conclave) only as small glints. Spectral teal only as tiny accents.

Using the attached images as style reference (same world, but now we are HIGH UP, out of the dark), paint the FARTHEST PARALLAX LAYER for a side-scrolling game: a long range of pale distant mountains and highland cliffs seen from the side. On one tall cliff, tiny at this distance, the white Fortress of the Lotus: slender white spires with small white-gold glints.
Atmospheric perspective: very pale, bluish-grey, almost the color of the sky, very low contrast, soft edges. No black, no strong shadows.
Composition: the mountains occupy only the lower 50% of the image, with a gentle varied skyline; the fortress cliff is the tallest point, at about one third of the width. The bottom 10% is a continuous pale band that touches both side edges.
SEAMLESS HORIZONTAL TILE: the left and right edges must continue each other exactly (same height, nothing cut at the edges).
No characters, no sky, no mist touching the background.
1920x1080. Flat solid magenta (#FF00FF) everywhere else (all the sky area is magenta). No text, no border.
```

**C2 — Longe: o vale** (`fundo_c2_vale.png`)
```
STYLE GUIDE — "Ecos do Abismo", a 2D side-scrolling dark fantasy metroidvania (Soulsvania).
Theme: a high sanctuary of resting souls above ruined lands: relief, quiet faith, melancholy. NOT clean medieval fantasy, NOT cartoonish, NOT anime.
Rendering: stylized hand-painted 2D illustration, soft painterly shading, clean readable silhouettes. No photorealism, no 3D render look, no pixel art.
Palette: aged off-white, pale warm limestone grey, cold grey-blue in the distance, worn dull gold, a little mineral brown. White-gold (the Conclave) only as small glints. Spectral teal only as tiny accents.

Same style and same horizon as the previous image. Paint the SECOND PARALLAX LAYER: the valley far BELOW the sanctuary, seen from above the clouds' level: a sea of soft pale mist with the tops of ruins rising out of it — broken temple towers, half-fallen arches, and two or three gigantic hooded colossal statues lying fallen or half-buried, like the ones in the attached reference, all small and soft.
Pale grey-blue, a little more contrast than the mountains but still light and hazy.
Composition: everything stays in the lower 40% of the image; the top edge of the mist is soft and uneven. The bottom 15% is a continuous band of mist and ruins touching both side edges.
SEAMLESS HORIZONTAL TILE: left and right edges must continue each other exactly.
Clean silhouettes, no glow around them. No characters, no sky.
1920x1080. Flat solid magenta (#FF00FF) everywhere else. No text, no border.
```

**C3 — Meio: o resto do Santuário** (`fundo_c3_santuario.png`)
```
STYLE GUIDE — "Ecos do Abismo", a 2D side-scrolling dark fantasy metroidvania (Soulsvania).
Theme: a high sanctuary of resting souls above ruined lands: relief, quiet faith, melancholy. NOT clean medieval fantasy, NOT cartoonish, NOT anime.
Rendering: stylized hand-painted 2D illustration, soft painterly shading, clean readable silhouettes. No photorealism, no 3D render look, no pixel art.
Palette: aged off-white, pale warm limestone grey, cold grey-blue in the distance, worn dull gold, a little mineral brown. White-gold (the Conclave) only as small glints. Spectral teal only as tiny accents.

Same style and horizon. Paint the MIDDLE PARALLAX LAYER: the other buildings of the sanctuary, closer than the valley: pale limestone rooftops and small domes, a long flight of pilgrim stairs climbing between them, a second slender bell tower (smaller, with an empty bell frame), covered walkways with arches, a few thin white prayer banners with a faded gold lotus. Some roofs are broken, but the place is cared for, not a ruin.
Light cold grey-blue with warm pale highlights from the upper left; medium contrast, less than the game's foreground.
Composition: the buildings rise from the bottom edge and reach at most 70% of the image height, in 3 or 4 groups with wide gaps between them (we must see the valley through the gaps). The top 30% is empty.
No long flat horizontal surfaces that look like walkable platforms: roofs are sloped, domes are round, stairs are diagonal.
SEAMLESS HORIZONTAL TILE: left and right edges must continue each other exactly; nothing cut at the edges.
Clean hard edges, no mist or glow around them. No characters, no sky.
1920x1080. Flat solid magenta (#FF00FF) everywhere else. No text, no border.
```

**C4 — Perto: o claustro** (`fundo_c4_claustro.png`)
```
STYLE GUIDE — "Ecos do Abismo", a 2D side-scrolling dark fantasy metroidvania (Soulsvania).
Theme: a high sanctuary of resting souls above ruined lands: relief, quiet faith, melancholy. NOT clean medieval fantasy, NOT cartoonish, NOT anime.
Rendering: stylized hand-painted 2D illustration, soft painterly shading, clean readable silhouettes. No photorealism, no 3D render look, no pixel art.
Palette: aged off-white, pale warm limestone grey, cold grey-blue in the distance, worn dull gold, a little mineral brown. White-gold (the Conclave) only as small glints. Spectral teal only as tiny accents.

Same style and horizon. Paint the NEAR PARALLAX LAYER, just behind the playable area: a few large DARK, almost-silhouette shapes of a cloister — the bases of two or three big arches, thick columns with carved lotus capitals, long strips of torn prayer cloth hanging between them, two unlit iron lanterns on chains.
Dark warm grey and faded black, low detail, only a faint rim of pale gold light on the upper-left edges, so it never competes with the game's platforms.
Composition: everything stands on the bottom edge and stays in the lower 55% of the image; only 2-3 columns may reach 85% height. At least half of the width is empty.
No flat horizontal tops that look like platforms: arches are curved, column tops are broken or carved.
SEAMLESS HORIZONTAL TILE: left and right edges must continue each other exactly.
Clean hard edges, no mist, no glow around the shapes. No characters, no sky.
1920x1080. Flat solid magenta (#FF00FF) everywhere else. No text, no border.
```

**C0 — Céu** (`fundo_c0_ceu_amanhecer.png`)
```
STYLE GUIDE — "Ecos do Abismo", a 2D dark fantasy metroidvania. Theme: relief after a long darkness, quiet melancholy.
Rendering: stylized hand-painted 2D illustration, soft painterly brushwork. No photorealism.
Palette: pale cold grey-blue at the top, aged off-white and a faint worn gold near the horizon. No saturated colors.

Same style as the previous images. Paint ONLY THE SKY: a pale dawn sky seen from a high place, long thin layers of high clouds, a soft diffuse golden light breaking through the clouds low on the left, the top edge a little darker grey-blue. The lower third is a hazy pale off-white (it will be covered by mountains and mist). Very low contrast, calm.
SEAMLESS HORIZONTAL TILE if possible.
No mountains, no buildings, no birds, no sun disk, no moon, no characters.
1920x1080, filled edge to edge. No text, no border.
```

**C5 — Frente** (`fundo_c5_frente.png`)
```
STYLE GUIDE — "Ecos do Abismo", a 2D dark fantasy metroidvania. Theme: quiet faith, melancholy.
Rendering: stylized hand-painted 2D illustration, clean silhouettes. No photorealism, no pixel art.
Palette: near-black warm grey, a hint of mineral brown; a faint pale-gold rim light only.

Same style. Paint THREE SEPARATE FOREGROUND SILHOUETTES, side by side with wide magenta gaps between them: (1) a thick carved column with a lotus capital, standing on the bottom edge; (2) an iron lantern hanging on a chain that comes down from the top edge; (3) two long strips of torn prayer cloth hanging from the top edge.
They are VERY close to the camera: almost black, slightly out of focus, simple shapes, little detail.
1920x1080. Flat solid magenta (#FF00FF) everywhere else. No text, no border.
```

**A7 — Tileset do Santuário** (piso, parede e teto próprios)

Mesmo procedimento e **mesmos moldes** do `prompts_arte_tileset_v2.md` (leia o passo a passo de lá). Muda o material:
nas Ruínas é pedra quebrada e escura; aqui é um lugar **cuidado e vivido**, e piso e parede são claramente diferentes:
- **piso:** lajes de calcário claro, mais quentes, **gastas no meio** pelos pés dos peregrinos, com uma faixa fina de
  dourado embutida na borda de algumas lajes;
- **parede:** blocos grandes bem cortados, mais frios, com uma **roseta de lótus** entalhada em alguns blocos e linhas
  de dourado nas juntas;
- **teto:** uma moldura entalhada (cornija) na borda, pedra mais escura em cima;
- **canto de dentro** (piso encontrando parede): um rodapé entalhado, como num templo.

Salve em `assets/source/santuario/`: `santuario_terreno_01.png` (M1), `santuario_terreno_02.png` (M2),
`santuario_plataformas_01.png` (M3).

M1 — anexe `assets/source/moldes/molde_terreno_01.png` + `assets/source/ruinas_terreno_01.jpg` **só como referência de
formato** (o material muda):
```
STYLE GUIDE — "Ecos do Abismo", a 2D side-scrolling dark fantasy metroidvania.
Mood: a high sanctuary of resting souls: quiet faith, relief, melancholy. NOT clean medieval fantasy, NOT cartoonish, NOT anime.
Rendering: stylized hand-painted 2D game art, soft cel-like shading, subtle texture, clean readable shapes. No photorealism, no 3D render look.
Palette: aged off-white, pale warm limestone, cool light grey, worn dull gold, a little mineral brown. No teal, no orange.
Lighting: soft, from the upper left.

The first attached image is a LAYOUT MASK for a side-view game terrain. Grey = solid masonry. Magenta = empty air. The second image shows how a previous terrain was built on this mask: copy only HOW the corners and joints are built, NOT its material or colors.
Paint the grey areas as the well-kept pale limestone masonry of a sanctuary, seen exactly from the side, and keep EVERY grey shape exactly where it is, at exactly the same size. Do not add, remove, move or resize any block. Keep the magenta background perfectly flat #FF00FF, with no shadows, glow or texture on it.

The floor and the walls must look clearly DIFFERENT, but built together:
- Top surfaces (where a character walks): large flat flagstones of warm pale limestone, worn smooth and slightly lighter in the middle by centuries of pilgrims' feet, a thin inlaid band of worn dull gold along the front edge of some slabs. Perfectly level and aligned with the top of the grey shape.
- Side walls: big, carefully cut ashlar blocks of cooler grey limestone, thin worn gold lines in some joints, a small carved lotus rosette on a few blocks, a few hairline cracks. The blocks interlock around the corners (quoins), not a separate strip glued on.
- Outer corners: one big corner block that wraps both faces, its edge slightly rounded by age.
- Inner corners where a floor meets a wall going up: a carved base molding (plinth) runs along the bottom of the wall, as in a temple.
- Undersides (ceilings): a carved cornice band along the edge, darker stone above it.
- Thin parts and diagonal touches: carved steps and stone beams, solid and readable.
- Inside the mass: the stone gets darker the deeper it is from the surface, down to a dark warm grey-brown in the middle of big areas; only the faces near the air are lit.
- Block size: each stone about half to one quarter of the height of the small squares in the mask; same size everywhere.
- Same stone style, same light, same block size over the whole image, so separate pieces can be placed next to each other.

Output: the same size and aspect ratio as the mask (1536x1024). No text, no grid lines, no border, no characters, no plants.
```

M2 — anexe `molde_terreno_02.png` + **o M1 do Santuário aprovado**. Use o prompt M2 do `prompts_arte_tileset_v2.md`
trocando a frase do meio por: `Paint the grey areas as that same sanctuary limestone masonry (warm worn flagstones on
top, cooler carved ashlar walls, carved cornice under the ceilings), seen exactly from the side.` e, na lista de
variações, `an old carved line in worn dull gold` por `a worn gold inlay, a carved lotus rosette, a pilgrim's worn step`.

M3 — anexe `molde_plataformas_01.png` + o M1 do Santuário aprovado. Use o prompt M3 do `prompts_arte_tileset_v2.md`
trocando as três peças por:
- os beirais: `a carved limestone shelf resting on a corbel shaped like a closed lotus bud, growing out of the wall blocks`;
- a laje de cima: `a carved stone lintel hanging from two old bronze chains, with a small bronze bell tied to one chain`;
- a laje de baixo: `a fallen carved lintel with a faded gold inscription band, chipped at both ends`.

**A8 — Decoração do Santuário** (`assets/source/santuario/deco_santuario_folha.png`)

As peças que fazem o Santuário parecer **outro lugar**, no lugar das estátuas quebradas, colunas e cristais das Ruínas.
```
STYLE GUIDE — "Ecos do Abismo", a 2D side-scrolling dark fantasy metroidvania (Soulsvania).
Theme: a high sanctuary of resting souls above ruined lands: relief, quiet faith, melancholy. NOT clean medieval fantasy, NOT cartoonish, NOT anime.
Rendering: stylized hand-painted 2D illustration, soft painterly shading, clean readable silhouettes. No photorealism, no 3D render look, no pixel art.
Palette: aged off-white, pale warm limestone grey, cold grey-blue in the distance, worn dull gold, a little mineral brown. White-gold (the Conclave) only as small glints. Spectral teal only as tiny accents.
Lighting: soft, from the upper left. Seen exactly from the side (no perspective, no top view).
Background: perfectly flat solid magenta #FF00FF, no shadow or glow on it. No text, no frame, no characters.

A sprite sheet of 8 SEPARATE decoration objects on the magenta background, side view, same scale (one game tile = a 64 px square on this sheet), with wide magenta gaps between them. Objects 1-6 stand on a flat base (their bottom edge is a straight horizontal line, so they sit on the floor); 7 and 8 hang (their top edge is a straight horizontal line, so they hang from a ceiling).
1) A cluster of melted votive candles on a low stone step, unlit, wax drips (1.5 tiles wide, 1 tall).
2) A tall standing iron lantern on a carved stone foot, unlit (1 tile wide, 3 tiles tall).
3) A kneeling pilgrim statue in a hooded robe, hands joined, worn pale stone (2 tiles wide, 3 tall).
4) A dry lotus-shaped stone basin on a short pedestal, faint gold rim (2 tiles wide, 1.5 tall).
5) A bundle of old pilgrim staffs leaning against a small stone marker with a carved lotus (1.5 tiles wide, 2.5 tall).
6) A low pile of fallen roof tiles and a broken bronze bell fragment (2 tiles wide, 1 tall).
7) A long hanging prayer banner of aged white cloth with a faded gold lotus, torn at the bottom (1.5 tiles wide, 4 tall).
8) A small hanging bronze bell on a short chain, green patina (1 tile wide, 2 tall).
```
