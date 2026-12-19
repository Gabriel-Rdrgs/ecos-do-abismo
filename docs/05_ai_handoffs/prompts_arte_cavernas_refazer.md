# Cavernas de Cristal — artes para refazer (1ª rodada, 18/12)

Só **2 imagens** precisam ser feitas de novo. Todo o resto da 1ª rodada foi aproveitado e já está salvo em
`assets/source/cavernas/` (originais, como chegaram): o túmulo nos 3 estados (D8–D10), as decorações D1–D6, a
amostra do material (T0), as plataformas (T3), as travas (T4) e as 6 camadas do fundo (C0–C4).

Os problemas dos fundos (nenhum repete na vertical; a C2 tem passarelas que parecem plataformas) se resolvem no
jogo, sem refazer: cada camada repete só na horizontal, as bordas de cima e de baixo se estendem com a própria cor, e a
C2 fica mais escura e desfocada.

| # | Arte | Arquivo | Por que refazer |
|---|---|---|---|
| 1 | T1 Terreno, todas as junções | `cavernas_terreno_01.png` | A IA desenhou uma cena nova (chão em bacia, blocos em outros lugares) em vez de pintar o molde. O jogo corta essa imagem em peças de 128 px que precisam estar exatamente onde o molde manda. |
| 2 | D7 Portão de cristal | `cavernas_portao_de_cristal.png` | Veio com teto e chão de rocha pintados (quase 20% da altura). O jogo já tem teto e chão: a imagem precisa ser só o cristal, de borda a borda. |

Se puder, **salve em PNG** (os JPG deixam uma franja borrada em volta do magenta).

---

## 1. T1 Todas as junções (a principal): `cavernas_terreno_01.png`

Anexe, nesta ordem: 1) `assets/source/moldes/cavernas/molde_cavernas_terreno_01.png` 2) `assets/source/cavernas/cavernas_material_amostra.jpg` (a amostra aprovada).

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

**Dicas para a IA seguir o molde desta vez:**
- Use o modo **editar imagem** sobre o próprio molde, em vez de gerar uma imagem nova.
- Antes de salvar, ponha o resultado lado a lado com `molde_cavernas_terreno_01_guia.png`: cada bloco cinza tem de
  estar no mesmo lugar, e as linhas amarelas (onde se pisa) têm de continuar retas.
- Depois do T1 aprovado, siga para o **T2** (`prompts_arte_cavernas_cenario.md`), que usa o T1 como referência.

---

## 2. D7 Portão de cristal (Mina): `cavernas_portao_de_cristal.png`

2 quadros: fechado e se desfazendo (quando o Lapidário cai). Serve também para a tranca da arena.

```
STYLE GUIDE — "Ecos do Abismo", a 2D side-scrolling dark fantasy metroidvania. Area: THE CRYSTAL CAVES, natural caves and old mines under the world, where an order of Oracles once cut memories out of people and turned them into crystal.
Mood: fascination and unease: everything glows beautifully, and everything that glows was taken from someone. Ruin, melancholy, mystery. NOT clean medieval fantasy, NOT cartoonish, NOT anime.
Rendering: stylized hand-painted 2D game art, soft cel-like shading, subtle texture, clean readable shapes, thin dark outline on the edges that touch the air. No photorealism, no 3D render look.
Palette (base): cold greys, faded black, dark mineral brown, aged off-white. Accent: pale spectral TEAL in the crystals (the light of the area). Igneous orange only for danger. Gold only as worn metal fittings.
Lighting: dim, cold; the light comes from the crystals (teal), from the lower parts of the image, never a sunlit look.

A GATE made of raw crystal that grew across a narrow rock passage: a vertical wall of jagged pale teal crystal, 1 tile wide and 4 tiles tall (about 128 x 512 px), filling the opening from floor to ceiling. Draw ONLY the crystal: NO rock ceiling, NO floor, NO walls (the game already has them): the crystal touches the top and the bottom edges of each frame. Two frames side by side, each 256x512 (total 512x512): Frame 1: CLOSED, solid. Frame 2: CRUMBLING: cracking apart into falling shards, half transparent. Flat solid magenta (#FF00FF) everywhere else. No text.
```

**Confira antes de salvar:** nada de rocha em cima ou embaixo; o cristal encosta nas duas bordas; a coluna ocupa a
metade do meio de cada quadro (1 tile de largura em 2).

---

# 2ª rodada (18/12): amostras de rocha para o terreno

O T1 e o portão já chegaram e estão no jogo. O terreno agora é pintado por um shader com recortes da amostra T0,
mas a amostra é pequena demais para o miolo da rocha: a faixa de estratos tem só uns 50 px do jogo de altura (em chão
grosso as fileiras aparecem como linhas repetidas) e a rocha da parede foi espelhada (fica simétrica). Por isso, **duas
texturas soltas, que repetem sozinhas**. A 3 é a principal; a 4 melhora as paredes e o teto.

Para as duas:
- Anexe `assets/source/cavernas/cavernas_material_amostra.jpg` (a T0) como **referência de estilo e cor**, não de
  composição: a imagem nova é só o material, sem cena.
- **Quadrada, 2048 x 2048**, em PNG. Nada de magenta: a imagem é toda rocha, de borda a borda.
- Antes de salvar, teste se repete: no editor, coloque duas cópias lado a lado e uma em cima da outra. A emenda não
  pode aparecer (se aparecer pouco, tudo bem: eu misturo as bordas no processamento).
- Se o gerador puser um "chão", um horizonte, uma luz forte de um lado ou bordas escurecidas (vinheta), peça de novo:
  a luz tem que ser igual na imagem toda.

## 3. Rocha em camadas (miolo do chão): `cavernas_rocha_camadas.png`

```
Seamless tileable texture, 2048x2048, square. A flat, straight-on side view of a cut cliff face of layered sedimentary rock, filling the ENTIRE image edge to edge: NO floor, NO sky, NO horizon, NO cave opening, NO scene, NO perspective, NO vignette. Hand-painted 2D game art in the exact style of the attached reference image: clean dark ink outlines, flat painted shading, slightly cel-shaded, the same brushwork and level of detail as the cliff below the floor in the reference.

Horizontal rock strata of VARIED thickness (from thin 40 px seams to thick 300 px bands), slightly wavy and uneven, never perfectly straight or evenly spaced. The bands are broken into irregular blocks by vertical and diagonal cracks, with a few small pebbles and chipped edges. Palette: cold desaturated greys, faded black, muted mineral brown and dusty umber, like the reference; alternate grey and brown bands. A few thin glowing spectral teal veins (#3fd6c8, used sparingly, maybe 4 to 6 small veins in the whole image) running through the cracks. No large crystals, no gems, no moss, no plants, no bones, no text.

Even, soft, frontal lighting across the whole image: no light source, no strong shadow on one side, no dark corners. Medium-dark overall value (the rock sits behind the bright player character and must not compete with it). The left edge must continue seamlessly into the right edge, and the top edge into the bottom edge.
```

## 4. Rocha da parede (paredes e teto): `cavernas_rocha_parede.png` (opcional)

```
Seamless tileable texture, 2048x2048, square. A flat, straight-on view of a natural cave wall made of large angular rock slabs and boulders packed together, filling the ENTIRE image edge to edge: NO floor, NO ceiling edge, NO cave opening, NO scene, NO perspective, NO vignette. Hand-painted 2D game art in the exact style of the attached reference image: clean dark ink outlines, flat painted shading, slightly cel-shaded, the same look as the rock wall on the left side of the reference.

Irregular blocky rock plates of different sizes (from 120 px to 500 px), separated by dark cracks, with chipped edges and faint rust-brown stains. No symmetry, no repeating shapes. Palette: cold desaturated greys, faded black, muted mineral brown, like the reference. Only 3 or 4 SMALL clusters of glowing spectral teal crystals (#3fd6c8), each no bigger than 120 px, spread far apart. No large crystals, no moss, no plants, no bones, no text.

Even, soft, frontal lighting across the whole image: no light source, no strong shadow on one side, no dark corners. Medium-dark overall value. The left edge must continue seamlessly into the right edge, and the top edge into the bottom edge.
```
