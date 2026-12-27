# Prompts de arte — Mapa pintado (Gemini)

> **Status: Ruínas, Santuário, Vila, Cavernas e Pântano no jogo.** O Pântano entrou em 27/12. Para uma área nova: gere o molde, faça M1 e M2 e rode `python3 tools/art/process_art.py mapa` (acrescente a área em `MAP_AREAS`).

> Pedido do dev (16/12/2026): um mapa **bonito e no estilo do jogo**, em duas versões por área:
> - **Mapa cru** (o que o Cartógrafo vende): só o traço a tinta, sem cor, com cara de inacabado.
> - **Mapa completo**: o mesmo desenho, **pintado**. O jogador libera sala por sala: explora a sala e,
>   quando **descansa numa Âncora**, ela fica "passada a limpo" (pintada).
> Mais duas folhas para todas as áreas: a **moldura** (cantos, cartela do título, rosa dos ventos) e os **ícones**.

## Como funciona no jogo (para entender o pedido)
Cada sala do mapa mostra o pedaço da pintura que fica **dentro dela**:

| Estado da sala | O que aparece |
|---|---|
| não visitada, mapa não comprado | nada |
| não visitada, mapa comprado | o pedaço do **mapa cru** (só nas salas que o Cartógrafo percorreu) |
| visitada, ainda sem descansar | o **rascunho** feito pelo jogo (traço fraco) ou o cru, se comprado |
| visitada **e** descansou numa Âncora | o pedaço do **mapa completo** |

Por isso as salas da pintura precisam ficar **exatamente onde estão no molde**. Se a IA entortar um pouco, não tem
problema grave: o jogo desenha por cima o traço exato das paredes; a pintura dá a cor, a textura e os enfeites.

## Os moldes (gerados do jogo)
`assets/source/moldes/mapa_ruinas_molde.png` (2199 × 1237) e `mapa_santuario_molde.png` (2034 × 1143).
Gerados por `tools/map/build_map_molds.gd` a partir das salas de verdade (rode de novo se uma sala mudar).
- **Branco** = papel (fora das salas). **Cinza claro** = o vão da sala (onde se anda).
- **Preto** = paredes. **Cinza escuro** (traços finos) = plataformas.
- Muito papel em volta: é para a moldura, a rosa dos ventos, ilustrações e anotações na margem.

## Passo a passo (por área)
1. Abra um chat novo no Gemini. Cole o **guia de estilo** (abaixo) e mande o **molde** da área com o prompt **M1**.
   Salve como `assets/source/mapa/mapa_<area>_cru.jpg`.
2. **No mesmo chat**, mande de volta a imagem cru que ele fez, com o prompt **M2** (pintar o mesmo desenho: assim as
   linhas ficam iguais). Salve como `assets/source/mapa/mapa_<area>_completo.jpg`.
3. Confira: a imagem tem o **mesmo formato** do molde (mesma proporção) e as salas estão no lugar. Se o Gemini mudou a
   proporção ou mexeu nas salas, peça de novo: "mantenha exatamente o tamanho da imagem e a posição de cada forma".
4. A moldura (M3) e os ícones (M4) são feitos uma vez só, para todas as áreas.

Comece pelo **Santuário** (é a área que estamos terminando).

---

## Guia de estilo (cole antes de cada prompt)
> Os prompts estão em **inglês**: o gerador de imagem responde melhor assim (dev, 16/12). As explicações continuam em português.

```
Style: a hand-drawn cartographer's map for a dark 2D metroidvania game (in the spirit of Hollow Knight and
Blasphemous), themed around ruin, melancholy and corrupted spirituality. Old parchment paper, yellowed off-white,
stained, with worn edges and small tears. Drawn in dark sepia ink (brown-black): firm strokes for walls, fine
hatching for shadows. Palette: cold greys, faded black, aged off-white, worn gold, mineral brown; rare accents of
spectral teal and fiery orange. No clean medieval fantasy look, no saturated colors. No readable text (only
scribbles that look like handwriting). Side view (cross-section), not a top-down view.
```

## M1 — Mapa cru (o que o Cartógrafo vende)
```
Use the attached image as an EXACT template. Keep the exact image size and aspect ratio, and the exact position of
every shape. Turn the template into a hand-drawn ink map on old parchment:
- the black areas of the template become the WALLS, drawn in ink with firm, slightly irregular hand-made strokes;
- the light grey areas are the inside of rooms and corridors: leave them paper-colored, NOT painted, with only a
  little light hatching near the walls;
- the thin dark grey lines become platforms (a thin double line);
- the white surrounding area becomes empty parchment.
It must look like an UNFINISHED map, drawn by someone who was afraid: a few pencil construction lines, some lines that
stop halfway, small ink blots, scribbled notes in the margins (no readable text), a drawn scale ruler and fold marks
on the paper. No color other than sepia ink and paper. No decorative frame, no compass rose, no icons.
```

## M2 — Mapa completo (pintado)
```
Paint THIS SAME map (the attached image) without moving or redrawing any wall. Keep the exact image size.
- Inside rooms and corridors: soft watercolor wash, darker near the walls and lighter in the middle.
  [RUINS: cold bluish grey, with a faint orange glow rising from the bottom, near the Abyss.]
  [SANCTUARY: warm off-white and worn gold, with a faint teal glow in the vertical shafts.]
- Walls: the same ink, now with hatched shadow on the outside.
- In the margins (on the empty paper, FAR from the rooms): small, subtle ink-and-wash illustrations tied to the area.
  [RUINS: the head of a fallen stone Colossus, chains, broken arches, the edge of the Abyss glowing orange.]
  [SANCTUARY: the bell tower, a lotus flower, the anchor altar with its flame, lanterns.]
- The paper looks cleaner and more "finished" than the raw map, but still old and stained.
No readable text. No frame, compass rose or icons (they come on a separate sheet).
```
(Apague o colchete da área que não é a sua.)

## M3 — Moldura do mapa (uma vez)
```
A sheet of decorative pieces for a game's map screen, on a flat solid magenta background (#FF00FF), every piece well
separated from the others, no drop shadow on the background:
1. four frame corners (top-left, top-right, bottom-left, bottom-right), in blackened iron and worn gold, each with a
   small lotus flower;
2. an empty title cartouche (a parchment banner with rolled ends), no text;
3. a compass rose in ink and worn gold, with the north point in soft teal;
4. a straight horizontal stretch of frame border that can be tiled side by side.
Same style as the map: sepia ink, worn gold, weathering.
```

## M4 — Ícones do mapa (uma vez)
```
A sheet of small icons for a game map, on a flat solid magenta background (#FF00FF), in a 4 x 3 grid, each icon
centered in its cell, well separated, no drop shadow on the background. Style: ink with a touch of color, readable at
a small size (32 px), clear silhouette:
1. lit anchor (small altar with a teal flame); 2. unlit anchor (the same, no flame, grey);
3. "you are here" (pin with a bright teal head); 4. door / passage (stone arch);
5. locked passage (iron padlock); 6. elevator (platform with chains);
7. sealed hatch (stone slab with a lotus seal); 8. gravestone (stone with a rune);
9. destination marker (golden eight-pointed star); 10. cartographer's note (small folded piece of paper);
11. secret (closed eye); 12. merchant (coin pouch / lantern).
```

---

## Depois que as imagens chegarem (trabalho do código)
- `process_art.py` corta as folhas M3/M4 e ajusta M1/M2 ao tamanho do molde (o `.json` do molde diz a escala).
- `MapPanel`: recorta a pintura pelo formato de cada sala, conforme a tabela "Como funciona no jogo".
