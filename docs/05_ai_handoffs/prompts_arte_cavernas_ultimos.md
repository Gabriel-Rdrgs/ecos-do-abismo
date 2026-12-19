# Cavernas de Cristal — os últimos prompts (19/12) — ✅ os três chegaram e estão no jogo

Tudo o que ainda falta gerar das Cavernas, num lugar só. **Um prompt = uma imagem.** Copie o bloco inteiro (o texto
em inglês) e cole numa conversa nova do gerador, com os anexos pedidos. Se errar o tamanho, o número de quadros ou a
forma, gere de novo numa conversa nova. Salve em `assets/source/cavernas/` com o nome indicado (pode ser .jpg ou
.png) e me mande: eu recorto e ponho no jogo.

| Prioridade | O quê | Arquivo | Por quê |
|---|---|---|---|
| 1 (falta) | Eco Retido: o corte | `eco_retido_cut_tira.png` | hoje ele corta parado, só com o arco desenhado em código |
| 2 (opcional) | Bloco de gelo do K8 | `cavernas_bloco_gelo.png` | hoje é a faixa do T4 repetida e espelhada: dá para ver o padrão |
| 3 (opcional) | T2, variações do terreno | `cavernas_terreno_02.png` | mais variedade no chão, teto e paredes (o T1 se repete) |

---

## 1. Eco Retido 2.3 — o corte: `eco_retido_cut_tira.png`

3 quadros, no jogo: **uma vez**. Anexe `assets/source/cavernas/eco_retido_referencia.jpg` + uma tira já aprovada dele
(a melhor é `eco_retido_windup_tira.jpg`, que vem logo antes do corte).

O corte falso (o eco) não precisa de tira: o jogo desenha esta mesma tira de novo, mais transparente e com contorno teal.

```
STYLE GUIDE — "Ecos do Abismo", a 2D side-scrolling dark fantasy metroidvania.
Mood: ruin, melancholy, mystery, corrupted spirituality. NOT clean medieval fantasy, NOT cartoonish, NOT anime.
Rendering: stylized hand-painted 2D game art, crisp readable silhouette, soft cel-like shading, subtle texture, clean edges suitable for a game sprite. No photorealism, no 3D render look.
Palette (base): cold greys, faded black, aged off-white, worn gold, dark mineral brown.
Accents: spectral teal for echoes and crystal light; igneous orange ONLY for attacks that cannot be parried.
Lighting: neutral, even, from upper left.
Readability over detail. The silhouette must read clearly at small size in pure side view.

THE CHARACTER (keep identical in every image): an "Echo Retained", the ghost of a laboratory ASSISTANT whose memory was cut out and turned into crystal. A translucent, pale teal-white figure with NO face (a smooth hood-like blur where the face would be). It wears a long work APRON in aged off-white and LONG GLOVES up to the elbows, and holds a short crystal SCALPEL in its right hand. It floats a little above the ground, the lower robe fading into mist. Thin, slightly hunched, repeating the same gestures.

Using the attached reference image (same character, same scale, same ground line), create a horizontal sprite strip of 3 frames, pure side view facing RIGHT:
Frame 1: the arm sweeps down diagonally, mid-cut.
Frame 2: the cut ends low in front of the body, arm fully extended.
Frame 3: recovery: the arm comes back to the chest.
FRAME RULES: exactly 3 frames, each 512x512 (strip total 1536x512), left to right with no gaps and no borders. The figure is about 300 px tall from the top of the hood to the end of the mist. The end of the mist floats 60 px above the bottom edge in every frame, and the body stays horizontally centered. Same scale in every frame. Flat solid magenta (#FF00FF) background. No ground shadow, no text, no frame numbers, no motion lines, no sparks or effects (the game draws its own).
```

**Confira antes de mandar:** 3 quadros do mesmo tamanho; o vulto do mesmo tamanho da referência e virado para a
**direita**; o fim da névoa na mesma altura nos 3; o quadro 1 continua de onde o aviso (2.2) parou (bisturi no alto).

---

## 2. Bloco de gelo do K8 (opcional): `cavernas_bloco_gelo.png`

Anexe, **nesta ordem**: 1) `assets/source/cavernas/cavernas_material_amostra.jpg` (para casar com a rocha em volta) e 2)
`assets/source/cavernas/cavernas_travas_01.jpg` (o gelo de lá é a referência de cor).

No fundo da Descida Fria (K8) há um bloco de gelo de 8 × 6 tiles que fecha a passagem para a Cidade Afundada. Hoje o
jogo monta esse bloco repetindo a faixa de gelo do T4; com uma imagem própria, ele vira uma peça só, esticada no
lugar (como o cristal grosso do Laboratório).

```
STYLE GUIDE — "Ecos do Abismo", a 2D side-scrolling dark fantasy metroidvania. Area: THE CRYSTAL CAVES, natural caves and old mines under the world, where an order of Oracles once cut memories out of people and turned them into crystal.
Mood: fascination and unease: everything glows beautifully, and everything that glows was taken from someone. Ruin, melancholy, mystery. NOT clean medieval fantasy, NOT cartoonish, NOT anime.
Rendering: stylized hand-painted 2D game art, soft cel-like shading, subtle texture, clean readable shapes, thin dark outline on the edges that touch the air. No photorealism, no 3D render look.
Palette (base): cold greys, faded black, dark mineral brown, aged off-white. Accent: pale spectral TEAL in the crystals (the light of the area). Igneous orange only for danger. Gold only as worn metal fittings.
Lighting: dim, cold; the light comes from the crystals (teal), from the lower parts of the image, never a sunlit look.

Paint ONE single block, seen in pure side view: a thick PLUG OF BLACK ICE that seals a vertical shaft going down into the dark, 8 tiles wide and 6 tiles tall (a wide rectangle, about 1024 px wide and 768 px tall, centered in the image, its four sides straight, filling the rectangle completely).
- Its TOP is a flat, walkable surface of blue-white ice with a thin frosted rim and a few fine cracks (the character walks on it).
- Below the surface, the ice gets thicker and darker: deep blue-grey to faded black, with large irregular fracture planes, trapped air bubbles and dark stone shadows visible deep inside. It must read as ONE solid mass, not as rows or bricks: no horizontal bands, no repeated pattern.
- Matte and cold: NO teal, no glow, no crystals (it must look clearly different from the teal crystals of the area; it is NOT breakable by a charge).
- The left and right sides are where the ice meets the rock walls of the shaft: let the ice end in a straight edge with a thin dark outline (the game puts the rock around it).
The FIRST attached image is the cave rock sample (the ice will sit between walls of that rock: same brushwork and lighting). The SECOND attached image shows the approved black ice floor strip at the bottom right: use the same ice colors, but paint a much bigger, deeper block.
Everything outside the block is flat solid magenta (#FF00FF). No characters, no text, no shadow or glow on the magenta. Image size 1280x896.
```

**Confira antes de mandar:** um retângulo só, de lados retos, sem faixas horizontais repetidas; nada de teal; o
topo reto e mais claro (é chão).

---

## 3. T2 — variações do terreno (opcional): `cavernas_terreno_02.png`

Anexe, **nesta ordem**: 1) `assets/source/moldes/cavernas/molde_cavernas_terreno_02.png` 2)
`assets/source/cavernas/cavernas_material_amostra.jpg` 3) `assets/source/cavernas/cavernas_terreno_01.jpg` (já
aprovado). O molde tem o guia ao lado (`molde_cavernas_terreno_02_guia.png`): é só para você conferir, **não anexe**.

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

**Confira antes de mandar:** mesmo tamanho do molde (1536 × 1024); o magenta continua exatamente onde estava; a rocha
tem a mesma cor e pincelada do T1, mas com detalhes diferentes (rachaduras, pedrinhas e brotos de cristal).
