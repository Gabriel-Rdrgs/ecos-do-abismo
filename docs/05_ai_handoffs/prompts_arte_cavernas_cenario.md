# Prompts de arte: Cavernas de Cristal — cenário (terreno, travas, fundo e decoração)

**Status:** a gerar. Hoje o cenário das Cavernas é provisório (o tileset das Ruínas escurecido e peças desenhadas em
código: `scripts/world/cavernas_*.gd`). Inimigos e chefes: `prompts_arte_cavernas_inimigos.md`. A arma:
`prompts_arte_laminas.md`.

**Um prompt = uma imagem.** O gerador faz uma imagem (ou tira) por vez. Cada bloco já está **completo**
(guia de estilo + descrição + o que desenhar + regras de tamanho): copie o bloco inteiro e cole, sem montar nada.

**Se o gerador errar** o tamanho, o número de quadros ou a forma, gere de novo do zero numa conversa nova: pedir
"conserta" na mesma conversa costuma mudar o desenho.

Salve em `assets/source/cavernas/` com o nome indicado e me avise: eu corto, monto e ligo no jogo. Pode mandar aos
poucos: cada imagem entra sozinha, e o que faltar continua com o desenho provisório.

## Por que moldes novos
Nas Ruínas e no Santuário o terreno é **construído**: blocos retos, juntas, quinas a 90 graus. Na caverna a rocha é
**natural**: paredes e tetos tortos, saliências e gotejos. O jogo continua montando o chão com peças que se encaixam
(o "dual grid" das Ruínas), então os moldes novos são **irregulares por dentro de cada peça e exatos nas bordas
entre as peças**: qualquer peça encaixa com qualquer vizinha, sem costura. O **chão** quase não ondula (é onde o
player pisa); paredes e teto ondulam bastante.

Os moldes estão em `assets/source/moldes/cavernas/` (gerados por `tools/levels/cavernas/moldes_cavernas.py`). Os
arquivos `_guia` (grade azul, faixa amarela onde se pisa) são **só para você entender**: não anexe na IA.

## Ordem
1. **T0, a amostra do material** (sem molde): fixa o visual da rocha. Todo o resto anexa ela.
2. **T1** (todas as junções): sozinho já troca o terreno das 8 salas.
3. T2, T3, T4 (variações, plataformas, travas), depois o fundo e a decoração.

Confira antes de salvar cada terreno: o magenta continua no mesmo lugar (ponha lado a lado com o molde); os pisos
(amarelo no guia) estão retos; nada de tijolo ou bloco cortado.

---

## 1. Terreno

### T0 Amostra do material (sem molde): `cavernas_material_amostra.png`

Gere esta primeiro. Nada para anexar.

```
STYLE GUIDE — "Ecos do Abismo", a 2D side-scrolling dark fantasy metroidvania. Area: THE CRYSTAL CAVES, natural caves and old mines under the world, where an order of Oracles once cut memories out of people and turned them into crystal.
Mood: fascination and unease: everything glows beautifully, and everything that glows was taken from someone. Ruin, melancholy, mystery. NOT clean medieval fantasy, NOT cartoonish, NOT anime.
Rendering: stylized hand-painted 2D game art, soft cel-like shading, subtle texture, clean readable shapes, thin dark outline on the edges that touch the air. No photorealism, no 3D render look.
Palette (base): cold greys, faded black, dark mineral brown, aged off-white. Accent: pale spectral TEAL in the crystals (the light of the area). Igneous orange only for danger. Gold only as worn metal fittings.
Lighting: dim, cold; the light comes from the crystals (teal), from the lower parts of the image, never a sunlit look.

THE MATERIAL — NATURAL CAVE ROCK (not a building): no bricks, no blocks, no mortar lines, no carved or cut stone, no straight edges.
- FLOORS (the top of a shape, where the character walks): packed dark earth and flat worn rock with small pebbles and a few thin teal crystal veins; a slightly lighter walking surface, kept FLAT.
- WALLS (the sides of a shape): rough cold-grey rock in uneven natural layers (strata), cracks, mineral-brown stains, small crystal buds growing in the cracks.
- CEILINGS (the bottom of a shape, with air below): darker rock with small drip stones (short stalactites) that stay INSIDE the grey area.
- The INSIDE of big shapes: dark rock fading toward faded black, low detail.

Paint a MATERIAL SAMPLE: a wide cross-section of a cave, 1536x768: a flat rock floor along the bottom third, a rough rock wall rising on the left, a low overhanging rock ceiling across the top with a few short stalactites, a few small pale teal crystals growing in the cracks. Pure side view, like a slice of the cave seen from the side. Everything that is not rock is flat solid magenta (#FF00FF). No characters, no text.
```

### T1 Todas as junções (a principal): `cavernas_terreno_01.png`

Anexe, nesta ordem: 1) `assets/source/moldes/cavernas/molde_cavernas_terreno_01.png` 2) `cavernas_material_amostra.png`.

**Atenção (1ª tentativa, 18/12):** a IA desenhou uma cena nova (chão em bacia, blocos em outros lugares) em vez de pintar o molde, e isso não serve: o jogo corta a imagem em peças de 128 px. Se acontecer de novo, use o modo de **editar imagem** sobre o próprio molde (em vez de gerar uma imagem nova) e confira lado a lado com o molde antes de salvar.

```
STYLE GUIDE — "Ecos do Abismo", a 2D side-scrolling dark fantasy metroidvania. Area: THE CRYSTAL CAVES, natural caves and old mines under the world, where an order of Oracles once cut memories out of people and turned them into crystal.
Mood: fascination and unease: everything glows beautifully, and everything that glows was taken from someone. Ruin, melancholy, mystery. NOT clean medieval fantasy, NOT cartoonish, NOT anime.
Rendering: stylized hand-painted 2D game art, soft cel-like shading, subtle texture, clean readable shapes, thin dark outline on the edges that touch the air. No photorealism, no 3D render look.
Palette (base): cold greys, faded black, dark mineral brown, aged off-white. Accent: pale spectral TEAL in the crystals (the light of the area). Igneous orange only for danger. Gold only as worn metal fittings.
Lighting: dim, cold; the light comes from the crystals (teal), from the lower parts of the image, never a sunlit look.

THE MATERIAL — NATURAL CAVE ROCK (not a building): no bricks, no blocks, no mortar lines, no carved or cut stone, no straight edges.
- FLOORS (the top of a shape, where the character walks): packed dark earth and flat worn rock with small pebbles and a few thin teal crystal veins; a slightly lighter walking surface, kept FLAT.
- WALLS (the sides of a shape): rough cold-grey rock in uneven natural layers (strata), cracks, mineral-brown stains, small crystal buds growing in the cracks.
- CEILINGS (the bottom of a shape, with air below): darker rock with small drip stones (short stalactites) that stay INSIDE the grey area.
- The INSIDE of big shapes: dark rock fading toward faded black, low detail.

TEMPLATE RULES: the FIRST attached image is a template: GREY = solid rock, MAGENTA = empty air. Paint the rock over EVERY grey area following its outline EXACTLY. The outline is already irregular on purpose: do NOT straighten it, do NOT add, remove or move rock, do NOT paint anything on the magenta. The result must have exactly the same size as the template and the magenta must stay flat solid magenta (#FF00FF) in exactly the same places. No grid lines, no text, no shadow or glow on the magenta.
The SECOND attached image is the approved material sample: use the same rock, colors and brushwork. This is a TILESET SHEET, not a scene: the game cuts it into 128x128 pieces, so every grey shape must stay exactly where it is, even if the picture as a whole does not look like a natural cave. Image size 1536x1024.
```

### T2 Variações (chão, teto, paredes e miolo): `cavernas_terreno_02.png`

Anexe, nesta ordem: 1) `molde_cavernas_terreno_02.png` 2) `cavernas_material_amostra.png` 3) `cavernas_terreno_01.png` (já aprovado).

```
STYLE GUIDE — "Ecos do Abismo", a 2D side-scrolling dark fantasy metroidvania. Area: THE CRYSTAL CAVES, natural caves and old mines under the world, where an order of Oracles once cut memories out of people and turned them into crystal.
Mood: fascination and unease: everything glows beautifully, and everything that glows was taken from someone. Ruin, melancholy, mystery. NOT clean medieval fantasy, NOT cartoonish, NOT anime.
Rendering: stylized hand-painted 2D game art, soft cel-like shading, subtle texture, clean readable shapes, thin dark outline on the edges that touch the air. No photorealism, no 3D render look.
Palette (base): cold greys, faded black, dark mineral brown, aged off-white. Accent: pale spectral TEAL in the crystals (the light of the area). Igneous orange only for danger. Gold only as worn metal fittings.
Lighting: dim, cold; the light comes from the crystals (teal), from the lower parts of the image, never a sunlit look.

THE MATERIAL — NATURAL CAVE ROCK (not a building): no bricks, no blocks, no mortar lines, no carved or cut stone, no straight edges.
- FLOORS (the top of a shape, where the character walks): packed dark earth and flat worn rock with small pebbles and a few thin teal crystal veins; a slightly lighter walking surface, kept FLAT.
- WALLS (the sides of a shape): rough cold-grey rock in uneven natural layers (strata), cracks, mineral-brown stains, small crystal buds growing in the cracks.
- CEILINGS (the bottom of a shape, with air below): darker rock with small drip stones (short stalactites) that stay INSIDE the grey area.
- The INSIDE of big shapes: dark rock fading toward faded black, low detail.

TEMPLATE RULES: the FIRST attached image is a template: GREY = solid rock, MAGENTA = empty air. Paint the rock over EVERY grey area following its outline EXACTLY. The outline is already irregular on purpose: do NOT straighten it, do NOT add, remove or move rock, do NOT paint anything on the magenta. The result must have exactly the same size as the template and the magenta must stay flat solid magenta (#FF00FF) in exactly the same places. No grid lines, no text, no shadow or glow on the magenta.
The SECOND attached image is the material sample and the THIRD is an approved painted template: match them exactly in rock, colors and brushwork, but vary the details (different cracks, pebbles and crystal buds) so the repeated pieces do not look identical. This is a TILESET SHEET, not a scene: the game cuts it into 128x128 pieces, so every grey shape must stay exactly where it is, even if the picture as a whole does not look like a natural cave. Image size 1536x1024.
```

### T3 Plataformas: saliência de rocha, viga da mina e prancha: `cavernas_plataformas_01.png`

Anexe, nesta ordem: 1) `molde_cavernas_plataformas_01.png` 2) `cavernas_material_amostra.png`.

```
STYLE GUIDE — "Ecos do Abismo", a 2D side-scrolling dark fantasy metroidvania. Area: THE CRYSTAL CAVES, natural caves and old mines under the world, where an order of Oracles once cut memories out of people and turned them into crystal.
Mood: fascination and unease: everything glows beautifully, and everything that glows was taken from someone. Ruin, melancholy, mystery. NOT clean medieval fantasy, NOT cartoonish, NOT anime.
Rendering: stylized hand-painted 2D game art, soft cel-like shading, subtle texture, clean readable shapes, thin dark outline on the edges that touch the air. No photorealism, no 3D render look.
Palette (base): cold greys, faded black, dark mineral brown, aged off-white. Accent: pale spectral TEAL in the crystals (the light of the area). Igneous orange only for danger. Gold only as worn metal fittings.
Lighting: dim, cold; the light comes from the crystals (teal), from the lower parts of the image, never a sunlit look.

THE MATERIAL — NATURAL CAVE ROCK (not a building): no bricks, no blocks, no mortar lines, no carved or cut stone, no straight edges.
- FLOORS (the top of a shape, where the character walks): packed dark earth and flat worn rock with small pebbles and a few thin teal crystal veins; a slightly lighter walking surface, kept FLAT.
- WALLS (the sides of a shape): rough cold-grey rock in uneven natural layers (strata), cracks, mineral-brown stains, small crystal buds growing in the cracks.
- CEILINGS (the bottom of a shape, with air below): darker rock with small drip stones (short stalactites) that stay INSIDE the grey area.
- The INSIDE of big shapes: dark rock fading toward faded black, low detail.

TEMPLATE RULES: the FIRST attached image is a template: GREY = solid rock, MAGENTA = empty air. Paint the rock over EVERY grey area following its outline EXACTLY. The outline is already irregular on purpose: do NOT straighten it, do NOT add, remove or move rock, do NOT paint anything on the magenta. The result must have exactly the same size as the template and the magenta must stay flat solid magenta (#FF00FF) in exactly the same places. No grid lines, no text, no shadow or glow on the magenta.
What each grey shape is:
- the two tall shapes on the left and right edges: rough cave rock walls;
- the shape coming out of the LEFT wall (upper left): a natural ROCK LEDGE growing out of the wall, flat on top, its underside tapering irregularly back into the wall;
- the thin bar on the RIGHT (middle) with a diagonal under it: an old WOODEN MINE BEAM fixed into the right wall, flat on top, held by a diagonal wooden BRACE that goes down into the wall; dark weathered wood, rusty iron brackets and nails;
- the thin bar at the bottom with two vertical posts: a wooden mine PLANK walkway on two wooden POSTS that go down to the ground; same old wood.
The tops of the ledge, the beam and the plank are where the character walks: keep them flat. Image size 1536x1024.
```

### T4 Travas: parede lisa, cristal grosso, gelo negro e teto espelhado: `cavernas_travas_01.png`

Anexe, nesta ordem: 1) `molde_cavernas_travas_01.png` 2) `cavernas_material_amostra.png`. Estas quatro são blocos que o jogador precisa **reconhecer de longe** (cada uma pede uma habilidade).

```
STYLE GUIDE — "Ecos do Abismo", a 2D side-scrolling dark fantasy metroidvania. Area: THE CRYSTAL CAVES, natural caves and old mines under the world, where an order of Oracles once cut memories out of people and turned them into crystal.
Mood: fascination and unease: everything glows beautifully, and everything that glows was taken from someone. Ruin, melancholy, mystery. NOT clean medieval fantasy, NOT cartoonish, NOT anime.
Rendering: stylized hand-painted 2D game art, soft cel-like shading, subtle texture, clean readable shapes, thin dark outline on the edges that touch the air. No photorealism, no 3D render look.
Palette (base): cold greys, faded black, dark mineral brown, aged off-white. Accent: pale spectral TEAL in the crystals (the light of the area). Igneous orange only for danger. Gold only as worn metal fittings.
Lighting: dim, cold; the light comes from the crystals (teal), from the lower parts of the image, never a sunlit look.

TEMPLATE RULES: the FIRST attached image is a template: GREY = solid rock, MAGENTA = empty air. Paint the rock over EVERY grey area following its outline EXACTLY. The outline is already irregular on purpose: do NOT straighten it, do NOT add, remove or move rock, do NOT paint anything on the magenta. The result must have exactly the same size as the template and the magenta must stay flat solid magenta (#FF00FF) in exactly the same places. No grid lines, no text, no shadow or glow on the magenta.
Each grey rectangle is a special block that must look clearly DIFFERENT from the normal cave rock of the attached sample:
- the tall narrow one on the left (1 x 4 tiles): a POLISHED SMOOTH WALL: smooth pale-grey stone, slightly shiny, with three deep diagonal CLAW scratches every tile (the sign that it can be climbed with claws). It repeats vertically: its top and bottom edges must match so it can be stacked;
- the block in the middle (2 x 3 tiles): THICK CRYSTAL: a chunky, faceted, translucent pale teal crystal block with darker cracks inside, clearly breakable by a charge;
- the flat one at the bottom right (4 x 1 tiles): BLACK ICE floor: blue-white ice over dark stone, matte, NO teal; its top is flat (the character walks on it);
- the flat one at the top right (4 x 1 tiles): a MIRROR CEILING: strips of tarnished silver mirror set into dark rock, facing down, with faint reflections.
The flat ones repeat horizontally: their left and right edges must match. Image size 1536x640.
```

## 2. Fundo (parallax): 6 camadas

Seis camadas, como em todo cenário (`art_bible.md`), reinterpretadas para um lugar **fechado**: no lugar do céu, a
parede de rocha do fundo; no lugar do horizonte, o grande vazio da caverna. Gere na ordem da tabela, cada uma numa
conversa nova, anexando as que já estão prontas (o estilo e a luz ficam iguais).

| Camada | O que tem | Anda com a câmera |
|---|---|---|
| C0 | parede de rocha do fundo (faz o papel do céu) | quase parada |
| C1b | o grande vazio da caverna, brilho teal fraco lá no fundo | muito pouco |
| C1 | formações de cristal gigantes na névoa | pouco |
| C2 | andaimes da mina e bancadas do laboratório | médio |
| C3 | rochas e estalactites próximas, quase pretas | quase como o mundo |
| C4 | frente: estalactites e cristais passando na frente do player (opcional) | mais rápido que o mundo |

**Regra de ouro: o fundo não pode competir com o chão.** Quanto mais longe, mais claro, mais azulado e com menos
contraste; nada de superfície reta e horizontal nas C2 e C3 que pareça plataforma (rocha torta, andaime inclinado).
**Todas repetem na horizontal e na vertical** (as bordas de cima e de baixo também se encaixam): o Poço (K3) tem 4
telas de altura e a Descida (K8), 3,5, e sem céu o fundo aparece acima e abaixo do player.

### C0 Parede do fundo (o céu da caverna): `cavernas_fundo_c0_parede.png`

Gere esta primeiro. Nada para anexar.

```
STYLE GUIDE — "Ecos do Abismo", a 2D side-scrolling dark fantasy metroidvania. Area: THE CRYSTAL CAVES, natural caves and old mines under the world, where an order of Oracles once cut memories out of people and turned them into crystal.
Mood: fascination and unease: everything glows beautifully, and everything that glows was taken from someone. Ruin, melancholy, mystery. NOT clean medieval fantasy, NOT cartoonish, NOT anime.
Rendering: stylized hand-painted 2D game art, soft cel-like shading, subtle texture, clean readable shapes, thin dark outline on the edges that touch the air. No photorealism, no 3D render look.
Palette (base): cold greys, faded black, dark mineral brown, aged off-white. Accent: pale spectral TEAL in the crystals (the light of the area). Igneous orange only for danger. Gold only as worn metal fittings.
Lighting: dim, cold; the light comes from the crystals (teal), from the lower parts of the image, never a sunlit look.

Parallax background layer for a 2D side-scrolling game, 1920x1080, painterly. It must TILE SEAMLESSLY in both directions: the left edge continues into the right edge AND the top edge continues into the bottom edge (it repeats horizontally and vertically). Pure side view, no perspective floor. BACK WALL layer, the farthest: the far rock wall of an enormous cave, filling the WHOLE image: soft, very dark blue-grey rock with large vague natural shapes (folds, cracks, faint strata), almost no detail, very low contrast, a few tiny faint teal glints like distant crystals. It must stay calm behind everything. Full image, NO magenta. No characters, no text.
```

### C1b O grande vazio: `cavernas_fundo_c1b_vazio.png`

Anexe `cavernas_fundo_c0_parede.png`.

```
STYLE GUIDE — "Ecos do Abismo", a 2D side-scrolling dark fantasy metroidvania. Area: THE CRYSTAL CAVES, natural caves and old mines under the world, where an order of Oracles once cut memories out of people and turned them into crystal.
Mood: fascination and unease: everything glows beautifully, and everything that glows was taken from someone. Ruin, melancholy, mystery. NOT clean medieval fantasy, NOT cartoonish, NOT anime.
Rendering: stylized hand-painted 2D game art, soft cel-like shading, subtle texture, clean readable shapes, thin dark outline on the edges that touch the air. No photorealism, no 3D render look.
Palette (base): cold greys, faded black, dark mineral brown, aged off-white. Accent: pale spectral TEAL in the crystals (the light of the area). Igneous orange only for danger. Gold only as worn metal fittings.
Lighting: dim, cold; the light comes from the crystals (teal), from the lower parts of the image, never a sunlit look.

Parallax background layer for a 2D side-scrolling game, 1920x1080, painterly. It must TILE SEAMLESSLY in both directions: the left edge continues into the right edge AND the top edge continues into the bottom edge (it repeats horizontally and vertically). Pure side view, no perspective floor. VERY FAR layer, in front of the back wall: the great hollow of the cave: huge, very distant rock masses and columns framing a deep dark void; deep inside the void, a faint soft teal glow, as if a crystal heart were beating far below. Extremely pale and low contrast (lighter than everything in front of it), no black, no detail, softly blurred. Flat solid magenta (#FF00FF) where you can see the back wall through it (big gaps between the rock masses). No characters, no text.
```

### C1 Cristais ao longe: `cavernas_fundo_c1_cristais.png`

Anexe `cavernas_fundo_c0_parede.png` e `cavernas_fundo_c1b_vazio.png`.

```
STYLE GUIDE — "Ecos do Abismo", a 2D side-scrolling dark fantasy metroidvania. Area: THE CRYSTAL CAVES, natural caves and old mines under the world, where an order of Oracles once cut memories out of people and turned them into crystal.
Mood: fascination and unease: everything glows beautifully, and everything that glows was taken from someone. Ruin, melancholy, mystery. NOT clean medieval fantasy, NOT cartoonish, NOT anime.
Rendering: stylized hand-painted 2D game art, soft cel-like shading, subtle texture, clean readable shapes, thin dark outline on the edges that touch the air. No photorealism, no 3D render look.
Palette (base): cold greys, faded black, dark mineral brown, aged off-white. Accent: pale spectral TEAL in the crystals (the light of the area). Igneous orange only for danger. Gold only as worn metal fittings.
Lighting: dim, cold; the light comes from the crystals (teal), from the lower parts of the image, never a sunlit look.

Parallax background layer for a 2D side-scrolling game, 1920x1080, painterly. It must TILE SEAMLESSLY in both directions: the left edge continues into the right edge AND the top edge continues into the bottom edge (it repeats horizontally and vertically). Pure side view, no perspective floor. FAR layer: giant crystal formations seen through a thin mist: enormous pale teal crystal spires and clusters rising from below and hanging from above, some broken, at different heights, with large gaps between groups. Pale, bluish, low contrast, softly blurred, a soft inner teal glow. Flat solid magenta (#FF00FF) in the gaps. No characters, no text.
```

### C2 Mina e laboratório: `cavernas_fundo_c2_mina.png`

Anexe `cavernas_fundo_c0_parede.png`, `cavernas_fundo_c1_cristais.png`.

```
STYLE GUIDE — "Ecos do Abismo", a 2D side-scrolling dark fantasy metroidvania. Area: THE CRYSTAL CAVES, natural caves and old mines under the world, where an order of Oracles once cut memories out of people and turned them into crystal.
Mood: fascination and unease: everything glows beautifully, and everything that glows was taken from someone. Ruin, melancholy, mystery. NOT clean medieval fantasy, NOT cartoonish, NOT anime.
Rendering: stylized hand-painted 2D game art, soft cel-like shading, subtle texture, clean readable shapes, thin dark outline on the edges that touch the air. No photorealism, no 3D render look.
Palette (base): cold greys, faded black, dark mineral brown, aged off-white. Accent: pale spectral TEAL in the crystals (the light of the area). Igneous orange only for danger. Gold only as worn metal fittings.
Lighting: dim, cold; the light comes from the crystals (teal), from the lower parts of the image, never a sunlit look.

Parallax background layer for a 2D side-scrolling game, 1920x1080, painterly. It must TILE SEAMLESSLY in both directions: the left edge continues into the right edge AND the top edge continues into the bottom edge (it repeats horizontally and vertically). Pure side view, no perspective floor. MIDDLE layer: old mine scaffolding and the abandoned laboratories of the Oracles carved into the rock: leaning wooden scaffolds and ladders, rope pulleys, a stone balcony with worktables, glass vats with crystals, rock pillars. Medium cold grey with a blue tint, more detail than the far layers but still lighter and less contrasted than the game's ground. Nothing flat and horizontal that could look like a walkable platform: tilted beams, broken planks, crooked rock. Groups spread out with large gaps. Flat solid magenta (#FF00FF) where it is empty. No characters, no text.
```

### C3 Rochas de perto: `cavernas_fundo_c3_rochas.png`

Anexe `cavernas_fundo_c2_mina.png`.

```
STYLE GUIDE — "Ecos do Abismo", a 2D side-scrolling dark fantasy metroidvania. Area: THE CRYSTAL CAVES, natural caves and old mines under the world, where an order of Oracles once cut memories out of people and turned them into crystal.
Mood: fascination and unease: everything glows beautifully, and everything that glows was taken from someone. Ruin, melancholy, mystery. NOT clean medieval fantasy, NOT cartoonish, NOT anime.
Rendering: stylized hand-painted 2D game art, soft cel-like shading, subtle texture, clean readable shapes, thin dark outline on the edges that touch the air. No photorealism, no 3D render look.
Palette (base): cold greys, faded black, dark mineral brown, aged off-white. Accent: pale spectral TEAL in the crystals (the light of the area). Igneous orange only for danger. Gold only as worn metal fittings.
Lighting: dim, cold; the light comes from the crystals (teal), from the lower parts of the image, never a sunlit look.

Parallax background layer for a 2D side-scrolling game, 1920x1080, painterly. It must TILE SEAMLESSLY in both directions: the left edge continues into the right edge AND the top edge continues into the bottom edge (it repeats horizontally and vertically). Pure side view, no perspective floor. NEAR layer: big dark rock formations close to the viewer: stalactites hanging from above, rock spurs and crystal clusters rising from below, mostly along the top and bottom of the image, almost black (silhouettes) with thin pale teal rim light on the edges. The middle band of the image stays mostly empty. No flat horizontal surfaces. Flat solid magenta (#FF00FF) where it is empty. No characters, no text.
```

### C4 Frente (opcional): `cavernas_fundo_c4_frente.png`

Anexe `cavernas_fundo_c3_rochas.png`.

```
STYLE GUIDE — "Ecos do Abismo", a 2D side-scrolling dark fantasy metroidvania. Area: THE CRYSTAL CAVES, natural caves and old mines under the world, where an order of Oracles once cut memories out of people and turned them into crystal.
Mood: fascination and unease: everything glows beautifully, and everything that glows was taken from someone. Ruin, melancholy, mystery. NOT clean medieval fantasy, NOT cartoonish, NOT anime.
Rendering: stylized hand-painted 2D game art, soft cel-like shading, subtle texture, clean readable shapes, thin dark outline on the edges that touch the air. No photorealism, no 3D render look.
Palette (base): cold greys, faded black, dark mineral brown, aged off-white. Accent: pale spectral TEAL in the crystals (the light of the area). Igneous orange only for danger. Gold only as worn metal fittings.
Lighting: dim, cold; the light comes from the crystals (teal), from the lower parts of the image, never a sunlit look.

Parallax background layer for a 2D side-scrolling game, 1920x1080, painterly. It must TILE SEAMLESSLY in both directions: the left edge continues into the right edge AND the top edge continues into the bottom edge (it repeats horizontally and vertically). Pure side view, no perspective floor. FOREGROUND layer, passes IN FRONT of the character: only a few elements, far apart: two or three long dark stalactites hanging from the top edge and one or two dark crystal clusters at the bottom edge, pure near-black silhouettes with a very thin teal rim light, slightly blurred (very close to the camera). At least 80% of the image is empty: flat solid magenta (#FF00FF). No characters, no text.
```

## 3. Decoração

Cada folha tem 4 peças lado a lado, em células de 512 × 512, apoiadas numa linha de chão 40 px acima da borda de baixo (o que pende do teto encosta na borda de cima). Visão lateral pura.

### D1 Cristais: `cavernas_deco_cristais.png`

```
STYLE GUIDE — "Ecos do Abismo", a 2D side-scrolling dark fantasy metroidvania. Area: THE CRYSTAL CAVES, natural caves and old mines under the world, where an order of Oracles once cut memories out of people and turned them into crystal.
Mood: fascination and unease: everything glows beautifully, and everything that glows was taken from someone. Ruin, melancholy, mystery. NOT clean medieval fantasy, NOT cartoonish, NOT anime.
Rendering: stylized hand-painted 2D game art, soft cel-like shading, subtle texture, clean readable shapes, thin dark outline on the edges that touch the air. No photorealism, no 3D render look.
Palette (base): cold greys, faded black, dark mineral brown, aged off-white. Accent: pale spectral TEAL in the crystals (the light of the area). Igneous orange only for danger. Gold only as worn metal fittings.
Lighting: dim, cold; the light comes from the crystals (teal), from the lower parts of the image, never a sunlit look.

4 crystal clusters of pale teal crystal growing out of dark rock: small (about 120 px tall), medium (220 px), large (360 px), and one HANGING from the ceiling, pointing down. Each item in its own 512x512 cell, left to right, no gaps (total 2048x512), standing on a ground line 40 px above the bottom edge (hanging items touch the top edge instead). Pure side view, readable silhouettes. Flat solid magenta (#FF00FF) background. No shadow, no text.
```

### D2 Mina: `cavernas_deco_mina.png`

```
STYLE GUIDE — "Ecos do Abismo", a 2D side-scrolling dark fantasy metroidvania. Area: THE CRYSTAL CAVES, natural caves and old mines under the world, where an order of Oracles once cut memories out of people and turned them into crystal.
Mood: fascination and unease: everything glows beautifully, and everything that glows was taken from someone. Ruin, melancholy, mystery. NOT clean medieval fantasy, NOT cartoonish, NOT anime.
Rendering: stylized hand-painted 2D game art, soft cel-like shading, subtle texture, clean readable shapes, thin dark outline on the edges that touch the air. No photorealism, no 3D render look.
Palette (base): cold greys, faded black, dark mineral brown, aged off-white. Accent: pale spectral TEAL in the crystals (the light of the area). Igneous orange only for danger. Gold only as worn metal fittings.
Lighting: dim, cold; the light comes from the crystals (teal), from the lower parts of the image, never a sunlit look.

4 mine props: a small rusty ore CART on a short piece of rail, a wooden support FRAME (two posts and a beam across the top, about 380 px tall), a pile of broken crystal ore, an old LANTERN hanging from a hook (touching the top edge). Each item in its own 512x512 cell, left to right, no gaps (total 2048x512), standing on a ground line 40 px above the bottom edge (hanging items touch the top edge instead). Pure side view, readable silhouettes. Flat solid magenta (#FF00FF) background. No shadow, no text.
```

### D3 Laboratório: `cavernas_deco_laboratorio.png`

```
STYLE GUIDE — "Ecos do Abismo", a 2D side-scrolling dark fantasy metroidvania. Area: THE CRYSTAL CAVES, natural caves and old mines under the world, where an order of Oracles once cut memories out of people and turned them into crystal.
Mood: fascination and unease: everything glows beautifully, and everything that glows was taken from someone. Ruin, melancholy, mystery. NOT clean medieval fantasy, NOT cartoonish, NOT anime.
Rendering: stylized hand-painted 2D game art, soft cel-like shading, subtle texture, clean readable shapes, thin dark outline on the edges that touch the air. No photorealism, no 3D render look.
Palette (base): cold greys, faded black, dark mineral brown, aged off-white. Accent: pale spectral TEAL in the crystals (the light of the area). Igneous orange only for danger. Gold only as worn metal fittings.
Lighting: dim, cold; the light comes from the crystals (teal), from the lower parts of the image, never a sunlit look.

4 laboratory props of the Oracles: a toppled stone WORKBENCH, glass JARS with crystallized fog inside, a broken brass LENS on a tall stand, a VAT of dark stone with crystals growing around something you cannot quite see. Each item in its own 512x512 cell, left to right, no gaps (total 2048x512), standing on a ground line 40 px above the bottom edge (hanging items touch the top edge instead). Pure side view, readable silhouettes. Flat solid magenta (#FF00FF) background. No shadow, no text.
```

### D4 Criptas: `cavernas_deco_criptas.png`

```
STYLE GUIDE — "Ecos do Abismo", a 2D side-scrolling dark fantasy metroidvania. Area: THE CRYSTAL CAVES, natural caves and old mines under the world, where an order of Oracles once cut memories out of people and turned them into crystal.
Mood: fascination and unease: everything glows beautifully, and everything that glows was taken from someone. Ruin, melancholy, mystery. NOT clean medieval fantasy, NOT cartoonish, NOT anime.
Rendering: stylized hand-painted 2D game art, soft cel-like shading, subtle texture, clean readable shapes, thin dark outline on the edges that touch the air. No photorealism, no 3D render look.
Palette (base): cold greys, faded black, dark mineral brown, aged off-white. Accent: pale spectral TEAL in the crystals (the light of the area). Igneous orange only for danger. Gold only as worn metal fittings.
Lighting: dim, cold; the light comes from the crystals (teal), from the lower parts of the image, never a sunlit look.

4 crypt props: an upright crystal COFFIN in a stone niche with a blurred human silhouette inside (no face), the same coffin CRACKED and empty, a small stone offering BOWL with dried flowers, a stone LECTERN with an open book turned to crystal. Each item in its own 512x512 cell, left to right, no gaps (total 2048x512), standing on a ground line 40 px above the bottom edge (hanging items touch the top edge instead). Pure side view, readable silhouettes. Flat solid magenta (#FF00FF) background. No shadow, no text.
```

### D5 Cristal que repete vozes: `cavernas_cristal_que_fala.png`

2 quadros: calado e falando (o jogo troca quando o player chega perto e mostra a frase).

```
STYLE GUIDE — "Ecos do Abismo", a 2D side-scrolling dark fantasy metroidvania. Area: THE CRYSTAL CAVES, natural caves and old mines under the world, where an order of Oracles once cut memories out of people and turned them into crystal.
Mood: fascination and unease: everything glows beautifully, and everything that glows was taken from someone. Ruin, melancholy, mystery. NOT clean medieval fantasy, NOT cartoonish, NOT anime.
Rendering: stylized hand-painted 2D game art, soft cel-like shading, subtle texture, clean readable shapes, thin dark outline on the edges that touch the air. No photorealism, no 3D render look.
Palette (base): cold greys, faded black, dark mineral brown, aged off-white. Accent: pale spectral TEAL in the crystals (the light of the area). Igneous orange only for danger. Gold only as worn metal fittings.
Lighting: dim, cold; the light comes from the crystals (teal), from the lower parts of the image, never a sunlit look.

A single "ECHO CRYSTAL": a slim cluster of three pale teal crystals, about 220 px tall, growing from a small mound of dark rock; inside the biggest crystal a faint blurred human shape, like a memory trapped in glass. Two frames side by side, each 512x512 (total 1024x512), standing on a ground line 40 px above the bottom edge, same position in both: Frame 1: QUIET: the crystal dim, the shape inside barely visible. Frame 2: SPEAKING: the crystal glowing bright teal from inside, the shape inside clearer, as if it were saying something. Flat solid magenta (#FF00FF) background. No text, no sound waves.
```

### D6 Pilar de cristal (arena do Cristal Vivo): `cavernas_pilar.png`

3 quadros: inteiro, rachado (a mão bateu) e quebrado (só a base). O jogador se esconde atrás dele do feixe.

```
STYLE GUIDE — "Ecos do Abismo", a 2D side-scrolling dark fantasy metroidvania. Area: THE CRYSTAL CAVES, natural caves and old mines under the world, where an order of Oracles once cut memories out of people and turned them into crystal.
Mood: fascination and unease: everything glows beautifully, and everything that glows was taken from someone. Ruin, melancholy, mystery. NOT clean medieval fantasy, NOT cartoonish, NOT anime.
Rendering: stylized hand-painted 2D game art, soft cel-like shading, subtle texture, clean readable shapes, thin dark outline on the edges that touch the air. No photorealism, no 3D render look.
Palette (base): cold greys, faded black, dark mineral brown, aged off-white. Accent: pale spectral TEAL in the crystals (the light of the area). Igneous orange only for danger. Gold only as worn metal fittings.
Lighting: dim, cold; the light comes from the crystals (teal), from the lower parts of the image, never a sunlit look.

A thick PILLAR of pale teal crystal growing from the floor, about 1.5 times as tall as a man (about 420 px) and 120 px wide, faceted, solid-looking. Three frames side by side, each 512x512 (total 1536x512), the base on a ground line 40 px above the bottom edge in all three: Frame 1: INTACT. Frame 2: CRACKED: big cracks, a few chips missing. Frame 3: BROKEN: only a jagged stump about 100 px tall and shards on the ground. Flat solid magenta (#FF00FF) background. No text.
```

### D7 Portão de cristal (Mina): `cavernas_portao_de_cristal.png`

2 quadros: fechado e se desfazendo (quando o Lapidário cai). Serve também para a tranca da arena.

```
STYLE GUIDE — "Ecos do Abismo", a 2D side-scrolling dark fantasy metroidvania. Area: THE CRYSTAL CAVES, natural caves and old mines under the world, where an order of Oracles once cut memories out of people and turned them into crystal.
Mood: fascination and unease: everything glows beautifully, and everything that glows was taken from someone. Ruin, melancholy, mystery. NOT clean medieval fantasy, NOT cartoonish, NOT anime.
Rendering: stylized hand-painted 2D game art, soft cel-like shading, subtle texture, clean readable shapes, thin dark outline on the edges that touch the air. No photorealism, no 3D render look.
Palette (base): cold greys, faded black, dark mineral brown, aged off-white. Accent: pale spectral TEAL in the crystals (the light of the area). Igneous orange only for danger. Gold only as worn metal fittings.
Lighting: dim, cold; the light comes from the crystals (teal), from the lower parts of the image, never a sunlit look.

A GATE made of raw crystal that grew across a narrow rock passage: a vertical wall of jagged pale teal crystal, 1 tile wide and 4 tiles tall (about 128 x 512 px), filling the opening from floor to ceiling. Draw ONLY the crystal: NO rock ceiling, NO floor, NO walls (the game already has them): the crystal touches the top and the bottom edges of each frame. Two frames side by side, each 256x512 (total 512x512): Frame 1: CLOSED, solid. Frame 2: CRUMBLING: cracking apart into falling shards, half transparent. Flat solid magenta (#FF00FF) everywhere else. No text.
```

### D8 Túmulo da aprendiz: Coberto de cristal (Lapidário vivo): `tumulo_coberto.png`

Gere esta primeiro.

```
STYLE GUIDE — "Ecos do Abismo", a 2D side-scrolling dark fantasy metroidvania. Area: THE CRYSTAL CAVES, natural caves and old mines under the world, where an order of Oracles once cut memories out of people and turned them into crystal.
Mood: fascination and unease: everything glows beautifully, and everything that glows was taken from someone. Ruin, melancholy, mystery. NOT clean medieval fantasy, NOT cartoonish, NOT anime.
Rendering: stylized hand-painted 2D game art, soft cel-like shading, subtle texture, clean readable shapes, thin dark outline on the edges that touch the air. No photorealism, no 3D render look.
Palette (base): cold greys, faded black, dark mineral brown, aged off-white. Accent: pale spectral TEAL in the crystals (the light of the area). Igneous orange only for danger. Gold only as worn metal fittings.
Lighting: dim, cold; the light comes from the crystals (teal), from the lower parts of the image, never a sunlit look.

THE TOMB (keep identical in every image): the grave of a young apprentice in an abandoned crystal mine. A low rectangular stone coffin-box of worn grey stone, about 3 tiles long and knee-high, with a plain heavy lid. Simple, humble, cared for: no skulls, no ornaments. (The headstone is a separate image already in the game.)

The whole coffin is buried under a jagged mass of raw pale teal crystal that grew over it; its outline can only be guessed through the translucent crystal. The crystal mass is a bit larger than the coffin (about 420 px wide). Pure side view. The coffin is about 300 px wide; centered in a 512x256 image, standing on a ground line 20 px above the bottom edge. Flat solid magenta (#FF00FF) background. No characters, no shadow, no text.
```

### D9 Túmulo da aprendiz: Aberto (Lapidário vencido): `tumulo_aberto.png`

Anexe `tumulo_coberto.png`.

```
STYLE GUIDE — "Ecos do Abismo", a 2D side-scrolling dark fantasy metroidvania. Area: THE CRYSTAL CAVES, natural caves and old mines under the world, where an order of Oracles once cut memories out of people and turned them into crystal.
Mood: fascination and unease: everything glows beautifully, and everything that glows was taken from someone. Ruin, melancholy, mystery. NOT clean medieval fantasy, NOT cartoonish, NOT anime.
Rendering: stylized hand-painted 2D game art, soft cel-like shading, subtle texture, clean readable shapes, thin dark outline on the edges that touch the air. No photorealism, no 3D render look.
Palette (base): cold greys, faded black, dark mineral brown, aged off-white. Accent: pale spectral TEAL in the crystals (the light of the area). Igneous orange only for danger. Gold only as worn metal fittings.
Lighting: dim, cold; the light comes from the crystals (teal), from the lower parts of the image, never a sunlit look.

THE TOMB (keep identical in every image): the grave of a young apprentice in an abandoned crystal mine. A low rectangular stone coffin-box of worn grey stone, about 3 tiles long and knee-high, with a plain heavy lid. Simple, humble, cared for: no skulls, no ornaments. (The headstone is a separate image already in the game.)

The crystal has shattered away: a few broken teal shards on the ground around it. The lid is closed. Leave the top of the lid EMPTY (the blades are a separate image placed on top by the game). Pure side view. The coffin is about 300 px wide; centered in a 512x256 image, standing on a ground line 20 px above the bottom edge. Flat solid magenta (#FF00FF) background. No characters, no shadow, no text.
```

### D10 Túmulo da aprendiz: Vazio (lâminas tomadas): `tumulo_vazio.png`

Anexe `tumulo_aberto.png`.

```
STYLE GUIDE — "Ecos do Abismo", a 2D side-scrolling dark fantasy metroidvania. Area: THE CRYSTAL CAVES, natural caves and old mines under the world, where an order of Oracles once cut memories out of people and turned them into crystal.
Mood: fascination and unease: everything glows beautifully, and everything that glows was taken from someone. Ruin, melancholy, mystery. NOT clean medieval fantasy, NOT cartoonish, NOT anime.
Rendering: stylized hand-painted 2D game art, soft cel-like shading, subtle texture, clean readable shapes, thin dark outline on the edges that touch the air. No photorealism, no 3D render look.
Palette (base): cold greys, faded black, dark mineral brown, aged off-white. Accent: pale spectral TEAL in the crystals (the light of the area). Igneous orange only for danger. Gold only as worn metal fittings.
Lighting: dim, cold; the light comes from the crystals (teal), from the lower parts of the image, never a sunlit look.

THE TOMB (keep identical in every image): the grave of a young apprentice in an abandoned crystal mine. A low rectangular stone coffin-box of worn grey stone, about 3 tiles long and knee-high, with a plain heavy lid. Simple, humble, cared for: no skulls, no ornaments. (The headstone is a separate image already in the game.)

No crystal. The heavy lid has slid off to the RIGHT and rests tilted, one end on the edge of the box and the other end on the ground, showing the dark empty inside of the box. Pure side view. The coffin is about 300 px wide; centered in a 512x256 image, standing on a ground line 20 px above the bottom edge. Flat solid magenta (#FF00FF) background. No characters, no shadow, no text.
```

## 4. Ícones e a visão da área

Os ícones provisórios estão em `assets/sprites/world/cavernas/`. A visão: cada quadro cobre a tela (sem magenta); os nomes são os que o jogo já procura em `assets/cutscenes/visao/`.

### I1 Garra (medalhão da habilidade): `garra_medalhao.png`

```
STYLE GUIDE — "Ecos do Abismo", a 2D side-scrolling dark fantasy metroidvania. Area: THE CRYSTAL CAVES, natural caves and old mines under the world, where an order of Oracles once cut memories out of people and turned them into crystal.
Mood: fascination and unease: everything glows beautifully, and everything that glows was taken from someone. Ruin, melancholy, mystery. NOT clean medieval fantasy, NOT cartoonish, NOT anime.
Rendering: stylized hand-painted 2D game art, soft cel-like shading, subtle texture, clean readable shapes, thin dark outline on the edges that touch the air. No photorealism, no 3D render look.
Palette (base): cold greys, faded black, dark mineral brown, aged off-white. Accent: pale spectral TEAL in the crystals (the light of the area). Igneous orange only for danger. Gold only as worn metal fittings.
Lighting: dim, cold; the light comes from the crystals (teal), from the lower parts of the image, never a sunlit look.

Round medallion icon for an ability, 512x512: "THE CLAW", three deep diagonal claw marks of spectral teal light carved into a polished dark stone disc, with a thin worn-gold rim. Readable at small size. Flat solid BLACK background. No text.
```

### I2 Fragmento da Chama II: `fragmento_chama_2.png`

```
STYLE GUIDE — "Ecos do Abismo", a 2D side-scrolling dark fantasy metroidvania. Area: THE CRYSTAL CAVES, natural caves and old mines under the world, where an order of Oracles once cut memories out of people and turned them into crystal.
Mood: fascination and unease: everything glows beautifully, and everything that glows was taken from someone. Ruin, melancholy, mystery. NOT clean medieval fantasy, NOT cartoonish, NOT anime.
Rendering: stylized hand-painted 2D game art, soft cel-like shading, subtle texture, clean readable shapes, thin dark outline on the edges that touch the air. No photorealism, no 3D render look.
Palette (base): cold greys, faded black, dark mineral brown, aged off-white. Accent: pale spectral TEAL in the crystals (the light of the area). Igneous orange only for danger. Gold only as worn metal fittings.
Lighting: dim, cold; the light comes from the crystals (teal), from the lower parts of the image, never a sunlit look.

Key item icon, 512x512: "FRAGMENT OF THE WHITE FLAME", a jagged shard of pale teal crystal with a small WHITE-GOLD flame burning inside it, as if trapped. Soft glow, readable at small size. Flat solid BLACK background. No text.
```

### V1 Visão, quadro 1: `visao_cavernas_1_bancadas.png`

```
STYLE GUIDE — "Ecos do Abismo", a 2D side-scrolling dark fantasy metroidvania. Area: THE CRYSTAL CAVES, natural caves and old mines under the world, where an order of Oracles once cut memories out of people and turned them into crystal.
Mood: fascination and unease: everything glows beautifully, and everything that glows was taken from someone. Ruin, melancholy, mystery. NOT clean medieval fantasy, NOT cartoonish, NOT anime.
Rendering: stylized hand-painted 2D game art, soft cel-like shading, subtle texture, clean readable shapes, thin dark outline on the edges that touch the air. No photorealism, no 3D render look.
Palette (base): cold greys, faded black, dark mineral brown, aged off-white. Accent: pale spectral TEAL in the crystals (the light of the area). Igneous orange only for danger. Gold only as worn metal fittings.
Lighting: dim, cold; the light comes from the crystals (teal), from the lower parts of the image, never a sunlit look.

Painterly cinematic frame, 1920x1080, soft focus at the edges, lit by spectral teal crystal light. An underground laboratory of Oracles in long robes, bent over stone workbenches, carefully drawing glowing threads of memory out of sleeping people and sealing them into small crystals. Quiet, clinical, sad. No text, no logos.
```

### V2 Visão, quadro 2: `visao_cavernas_2_pedra.png`

A partir do 2º, anexe o 1º (mesmo estilo).

```
STYLE GUIDE — "Ecos do Abismo", a 2D side-scrolling dark fantasy metroidvania. Area: THE CRYSTAL CAVES, natural caves and old mines under the world, where an order of Oracles once cut memories out of people and turned them into crystal.
Mood: fascination and unease: everything glows beautifully, and everything that glows was taken from someone. Ruin, melancholy, mystery. NOT clean medieval fantasy, NOT cartoonish, NOT anime.
Rendering: stylized hand-painted 2D game art, soft cel-like shading, subtle texture, clean readable shapes, thin dark outline on the edges that touch the air. No photorealism, no 3D render look.
Palette (base): cold greys, faded black, dark mineral brown, aged off-white. Accent: pale spectral TEAL in the crystals (the light of the area). Igneous orange only for danger. Gold only as worn metal fittings.
Lighting: dim, cold; the light comes from the crystals (teal), from the lower parts of the image, never a sunlit look.

Painterly cinematic frame, 1920x1080, soft focus at the edges, lit by spectral teal crystal light. Shelves upon shelves of small memory crystals, thousands of them, each with a faint scene trapped inside; a single Oracle's gloved hand placing one more on the shelf. No text, no logos.
```

### V3 Visão, quadro 3: `visao_cavernas_3_crescendo.png`

A partir do 2º, anexe o 1º (mesmo estilo).

```
STYLE GUIDE — "Ecos do Abismo", a 2D side-scrolling dark fantasy metroidvania. Area: THE CRYSTAL CAVES, natural caves and old mines under the world, where an order of Oracles once cut memories out of people and turned them into crystal.
Mood: fascination and unease: everything glows beautifully, and everything that glows was taken from someone. Ruin, melancholy, mystery. NOT clean medieval fantasy, NOT cartoonish, NOT anime.
Rendering: stylized hand-painted 2D game art, soft cel-like shading, subtle texture, clean readable shapes, thin dark outline on the edges that touch the air. No photorealism, no 3D render look.
Palette (base): cold greys, faded black, dark mineral brown, aged off-white. Accent: pale spectral TEAL in the crystals (the light of the area). Igneous orange only for danger. Gold only as worn metal fittings.
Lighting: dim, cold; the light comes from the crystals (teal), from the lower parts of the image, never a sunlit look.

Painterly cinematic frame, 1920x1080, soft focus at the edges, lit by spectral teal crystal light. The crystals have grown together into one huge living mass that fills the hall, swallowing the shelves and the benches; its teal core pulsing like a heart. No text, no logos.
```

### V4 Visão, quadro 4: `visao_cavernas_4_o_que_nao_para.png`

A partir do 2º, anexe o 1º (mesmo estilo).

```
STYLE GUIDE — "Ecos do Abismo", a 2D side-scrolling dark fantasy metroidvania. Area: THE CRYSTAL CAVES, natural caves and old mines under the world, where an order of Oracles once cut memories out of people and turned them into crystal.
Mood: fascination and unease: everything glows beautifully, and everything that glows was taken from someone. Ruin, melancholy, mystery. NOT clean medieval fantasy, NOT cartoonish, NOT anime.
Rendering: stylized hand-painted 2D game art, soft cel-like shading, subtle texture, clean readable shapes, thin dark outline on the edges that touch the air. No photorealism, no 3D render look.
Palette (base): cold greys, faded black, dark mineral brown, aged off-white. Accent: pale spectral TEAL in the crystals (the light of the area). Igneous orange only for danger. Gold only as worn metal fittings.
Lighting: dim, cold; the light comes from the crystals (teal), from the lower parts of the image, never a sunlit look.

Painterly cinematic frame, 1920x1080, soft focus at the edges, lit by spectral teal crystal light. One lone Oracle, alone in the dark at a bench, still cutting and storing memories, unable to stop, the crystal mass creeping over his shoulders. No text, no logos.
```
