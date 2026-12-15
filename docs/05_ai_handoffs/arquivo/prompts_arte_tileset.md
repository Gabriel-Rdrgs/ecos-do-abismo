# Prompts de Arte — Tileset das Ruínas Cinzentas

Peças de cenário da 1ª fase (GDD 3.2: "pedra colossal rachada, estátuas quebradas, ecos flutuando").
**Status: T1–T6 substituídas pelo tileset v2 (`prompts_arte_tileset_v2.md`); D1 e D2 continuam em uso.** Antes: T1–T6, D1 e D2 geradas e integradas (`assets/tilesets/ruinas/`, `assets/sprites/world/ruinas/`;
`build_tileset()` e `build_decor()` no `process_art.py`). As imagens vieram em 2000 px (o dobro do pedido):
o script usa as medidas reais (constantes `TILE_SRC`, `FLOOR_TOP`, `CORNERS`...). Ao gerar de novo, confira essas linhas.

Os prompts estão em **inglês** porque os geradores de imagem seguem melhor instruções em inglês.
As explicações estão em português. Cada bloco já vem **completo**: copie a caixa cinza inteira e cole.

---

## 1. Como o tileset vai funcionar no jogo

- **Tile de 32 × 32 px no jogo.** O player tem 64 px (2 tiles) e pula ~110 px (3,5 tiles).
- As imagens são geradas **4× maiores** (128 px de imagem = 1 tile), como o `ruinas_chao_01` atual
  (que já é exibido na escala 0,25). Assim o detalhe pintado continua nítido.
- O gerador **não precisa** acertar a grade de tiles: ele pinta texturas e tiras contínuas;
  o script corta em tiles, faz as variações e monta as bordas internas (quinas "para dentro")
  combinando as peças.
- Colisão: tudo que é sólido fica na **Layer 5 (valor 16)**; a plataforma atravessável usa colisão
  one-way (pisa por cima, atravessa por baixo).

| Peça | Bloco | Arquivo (salvar em `assets/source/`) | Tamanho |
|---|---|---|---|
| Preenchimento (miolo da rocha) | T1 | `ruinas_tile_preenchimento_01.png` | 1024 × 1024 |
| Chão (borda de cima) | T2 | `ruinas_tile_chao_01.png` | 1024 × 256 |
| Parede (borda lateral) | T3 | `ruinas_tile_parede_01.png` | 256 × 1024 |
| Teto (borda de baixo) | T4 | `ruinas_tile_teto_01.png` | 1024 × 256 |
| Quinas externas | T5 | `ruinas_tile_quinas_01.png` | 1024 × 256 (4 células) |
| Plataforma atravessável | T6 | `ruinas_tile_plataforma_01.png` | 768 × 128 (3 células) |
| Decoração (adereços) | D1 | `ruinas_decoracao_01.png` | 1024 × 512 (8 células) |
| Estátua grande (opcional) | D2 | `ruinas_estatua_01.png` | 512 × 1024 |

---

## 2. Passo a passo

1. **Comece pelo T1 e pelo T2** (sozinhos já deixam o chão pronto para teste). Depois T3, T4, T5, T6 e D1.
2. Em **todos** os blocos, anexe como referência de cor:
   - `assets/source/ruinas_chao_01.jpg` (a pedra que já usamos);
   - `assets/source/ruinas_fundo_longe_01.jpg` (o fundo, para o cenário da frente combinar com ele).
3. Do T2 em diante, anexe também a imagem do **T1** que você aprovou: todas as bordas precisam
   "nascer" da mesma pedra do miolo.
4. Use uma **conversa nova** para cada bloco (o gerador mistura instruções antigas).
5. Fundos:
   - **T1**: não tem fundo (é textura que enche o quadro todo).
   - **T2–T6, D1, D2: magenta liso `#FF00FF`** (onde é "ar" / vazio).
6. Se puder, salve em **PNG**. JPG também serve (o script limpa a borda do magenta).

### Regras de leitura (valem para tudo)
- O cenário da frente precisa ser **mais escuro e mais contrastado que o fundo**, e **menos
  saturado que o player** (o Eco-Vagante e os inimigos têm que "saltar" do chão).
- O **miolo (T1) é escuro e calmo**, de pouco contraste: quem chama atenção é a **borda** onde se pisa.
- A luz vem sempre de **cima à esquerda**, igual ao personagem.
- **Teal só em detalhes pequenos** (rachaduras com brilho, runas): é a cor do eco, não pode virar regra.

---

## 3. Os prompts

### T1. Preenchimento — miolo da rocha (textura contínua) — FAÇA PRIMEIRO
```
STYLE GUIDE — "Ecos do Abismo", a 2D side-scrolling dark fantasy metroidvania.
Mood: ruin, melancholy, mystery, corrupted spirituality. NOT clean medieval fantasy, NOT cartoonish, NOT anime.
Rendering: stylized hand-painted 2D game art, soft cel-like shading, subtle texture, clean shapes. No photorealism, no 3D render look.
Palette (base): cold greys, faded black, aged off-white, worn gold, dark mineral brown.
Accent: spectral teal (#3FE0D0-ish), used only in tiny details.
Lighting: soft and even, from upper left.
Readability over detail.

Using the attached stone floor and background images as style and color reference, create a SEAMLESS TILEABLE TEXTURE (it must repeat perfectly on all four sides) of the solid interior of an ancient colossal ruin wall, seen straight on, for a 2D side-view game.
Large old masonry blocks of cold grey stone, partly collapsed and fused with dark mineral rock, a few cracks, tiny pebbles in the gaps.
It is the INSIDE of the terrain, behind the walkable surface: keep it DARK (darker than the attached floor) and LOW CONTRAST, calm, with no big focal point, no bright highlights, no holes, no objects.
Even darkness across the whole image (no vignette, no gradient to black at the edges).
1024x1024 pixels. The texture fills the entire image. No text, no border.
```
Salvar: `ruinas_tile_preenchimento_01.png`

### T2. Chão — borda de cima (tira contínua na horizontal)
```
STYLE GUIDE — "Ecos do Abismo", a 2D side-scrolling dark fantasy metroidvania.
Mood: ruin, melancholy, mystery, corrupted spirituality. NOT clean medieval fantasy, NOT cartoonish, NOT anime.
Rendering: stylized hand-painted 2D game art, soft cel-like shading, subtle texture, clean shapes. No photorealism, no 3D render look.
Palette (base): cold greys, faded black, aged off-white, worn gold, dark mineral brown.
Accent: spectral teal (#3FE0D0-ish), used only in tiny details.
Lighting: soft and even, from upper left.
Readability over detail.

Using the attached images as reference (the dark rock texture is the terrain interior and MUST match), create a horizontal strip that is the WALKABLE TOP EDGE of the ground in a 2D side-view platformer, pure side view.
Top area: flat solid magenta (#FF00FF) — this is empty air.
Then the ground surface: a row of worn, cracked cap stones of an ancient ruined floor, with a FLAT and LEVEL walking line at about 32 pixels from the top of the image, running the full width. Only very small bumps above that line (tiny pebbles, a little dry grey lichen), never tall objects.
Under the cap stones, about 128 pixels down, the masonry blends smoothly into the attached dark rock texture, reaching the bottom of the image with the same darkness as that texture.
The cap stones are a bit lighter than the rock below, so the walkable edge reads clearly.
It must TILE SEAMLESSLY left-to-right (the left and right ends connect perfectly).
1024x256 pixels. No text, no border, no shadow on the magenta.
```
Salvar: `ruinas_tile_chao_01.png`

### T3. Parede — borda lateral (tira contínua na vertical)
```
STYLE GUIDE — "Ecos do Abismo", a 2D side-scrolling dark fantasy metroidvania.
Mood: ruin, melancholy, mystery, corrupted spirituality. NOT clean medieval fantasy, NOT cartoonish, NOT anime.
Rendering: stylized hand-painted 2D game art, soft cel-like shading, subtle texture, clean shapes. No photorealism, no 3D render look.
Palette (base): cold greys, faded black, aged off-white, worn gold, dark mineral brown.
Accent: spectral teal (#3FE0D0-ish), used only in tiny details.
Lighting: soft and even, from upper left.
Readability over detail.

Using the attached images as reference (the dark rock texture is the terrain interior and MUST match), create a vertical strip that is the SIDE FACE of a ruined stone wall in a 2D side-view platformer, pure side view.
The solid wall is on the LEFT and its face points to the RIGHT. Right area: flat solid magenta (#FF00FF) — empty air.
The wall face is a STRAIGHT VERTICAL line at about 32 pixels from the right edge of the image, running the full height: stacked edge blocks of old masonry, chipped and cracked, slightly lighter than the rock behind them, with no parts sticking out more than a few pixels.
About 128 pixels into the wall, the masonry blends smoothly into the attached dark rock texture, reaching the left edge with the same darkness as that texture.
It must TILE SEAMLESSLY top-to-bottom (the top and bottom ends connect perfectly).
256x1024 pixels. No text, no border, no shadow on the magenta.
```
Salvar: `ruinas_tile_parede_01.png`

### T4. Teto — borda de baixo (tira contínua na horizontal)
```
STYLE GUIDE — "Ecos do Abismo", a 2D side-scrolling dark fantasy metroidvania.
Mood: ruin, melancholy, mystery, corrupted spirituality. NOT clean medieval fantasy, NOT cartoonish, NOT anime.
Rendering: stylized hand-painted 2D game art, soft cel-like shading, subtle texture, clean shapes. No photorealism, no 3D render look.
Palette (base): cold greys, faded black, aged off-white, worn gold, dark mineral brown.
Accent: spectral teal (#3FE0D0-ish), used only in tiny details.
Lighting: soft and even, from upper left.
Readability over detail.

Using the attached images as reference (the dark rock texture is the terrain interior and MUST match), create a horizontal strip that is the UNDERSIDE of a ruined stone ceiling in a 2D side-view platformer, pure side view.
Top area: the attached dark rock texture, with the same darkness, blending down into old masonry.
The ceiling's bottom face is a mostly STRAIGHT HORIZONTAL line at about 32 pixels from the bottom of the image, running the full width: the underside of broken ceiling blocks, in shadow (light comes from above), with a few short cracks and only small chips hanging below the line (never more than 20 pixels).
Bottom area under that line: flat solid magenta (#FF00FF) — empty air.
It must TILE SEAMLESSLY left-to-right.
1024x256 pixels. No text, no border, no shadow on the magenta.
```
Salvar: `ruinas_tile_teto_01.png`

### T5. Quinas externas (4 células)
```
STYLE GUIDE — "Ecos do Abismo", a 2D side-scrolling dark fantasy metroidvania.
Mood: ruin, melancholy, mystery, corrupted spirituality. NOT clean medieval fantasy, NOT cartoonish, NOT anime.
Rendering: stylized hand-painted 2D game art, soft cel-like shading, subtle texture, clean shapes. No photorealism, no 3D render look.
Palette (base): cold greys, faded black, aged off-white, worn gold, dark mineral brown.
Lighting: soft and even, from upper left.
Readability over detail.

Using the attached images as reference (the dark rock texture, the ground top edge and the wall side edge MUST match), create a sheet of 4 OUTER CORNER pieces of the same ruined stone terrain, for a 2D side-view platformer, pure side view.
Four square cells of 256x256 in a single row, left to right, no gaps (total 1024x256). In every cell the solid rock fills one quarter-ish block whose corner points to the empty air; the rest of the cell is flat solid magenta (#FF00FF).
Cell 1 — TOP-LEFT outer corner: solid rock in the bottom-right of the cell; its top surface is a flat walking line 32 px from the top, and its left face is a vertical line 32 px from the left; a rounded, chipped cap stone on the corner.
Cell 2 — TOP-RIGHT outer corner: mirror of cell 1 (solid rock bottom-left, top line 32 px from the top, right face 32 px from the right).
Cell 3 — BOTTOM-LEFT outer corner: solid rock in the top-right; the ceiling underside is a line 32 px from the bottom, the left face 32 px from the left; a broken block on the corner, in shadow.
Cell 4 — BOTTOM-RIGHT outer corner: mirror of cell 3.
Where the rock touches the cell borders it must continue the dark rock texture so it joins the neighbor tiles.
No text, no borders, no shadow on the magenta.
```
Salvar: `ruinas_tile_quinas_01.png`

### T6. Plataforma atravessável (3 células)
```
STYLE GUIDE — "Ecos do Abismo", a 2D side-scrolling dark fantasy metroidvania.
Mood: ruin, melancholy, mystery, corrupted spirituality. NOT clean medieval fantasy, NOT cartoonish, NOT anime.
Rendering: stylized hand-painted 2D game art, soft cel-like shading, subtle texture, clean shapes. No photorealism, no 3D render look.
Palette (base): cold greys, faded black, aged off-white, worn gold, dark mineral brown.
Lighting: soft and even, from upper left.
Readability over detail.

Using the attached stone images as color reference, create a thin floating LEDGE that the player can jump onto from below, for a 2D side-view platformer, pure side view: a narrow ancient stone lintel (a long carved beam from a collapsed doorway) with a worn gold-leaf trim line along its face, cracked and chipped.
Three cells of 256x128, in a single row, no gaps (total 768x128):
Cell 1 — LEFT END of the ledge (a broken, chipped end on the left).
Cell 2 — MIDDLE piece; it must TILE SEAMLESSLY left-to-right with itself and connect to both ends.
Cell 3 — RIGHT END (a broken end on the right).
In every cell: the ledge's flat top walking line is 8 pixels from the top; the ledge is about 64 pixels thick (the top half of the cell); below it only a few small crumbling bits; everything else is flat solid magenta (#FF00FF).
The top of the ledge is slightly lighter so it reads as a place to stand.
No text, no borders, no shadow on the magenta.
```
Salvar: `ruinas_tile_plataforma_01.png`

### D1. Decoração — adereços (8 células)
```
STYLE GUIDE — "Ecos do Abismo", a 2D side-scrolling dark fantasy metroidvania.
Mood: ruin, melancholy, mystery, corrupted spirituality. NOT clean medieval fantasy, NOT cartoonish, NOT anime.
Rendering: stylized hand-painted 2D game art, crisp readable silhouette, soft cel-like shading, subtle texture, clean edges. No photorealism, no 3D render look.
Palette (base): cold greys, faded black, aged off-white, worn gold, dark mineral brown.
Accent: spectral teal (#3FE0D0-ish), used only where noted.
Lighting: soft and even, from upper left.
Readability over detail.

Using the attached images as style and color reference, create a sheet of 8 DECORATION PROPS for the ruins of a fallen civilization of giants, for a 2D side-view game, pure side view.
Grid of 4 columns x 2 rows, each cell 256x256, no gaps (total 1024x512). Each prop is centered in its cell and STANDS ON THE BOTTOM EDGE of its cell (except the hanging ones), with empty space around it.
1. A broken standing column, cracked, top snapped off.
2. A fallen column drum lying on its side.
3. A low pile of rubble and broken bricks.
4. The cracked stone face of a giant statue, half buried, eyes closed.
5. A short iron chain HANGING from the TOP edge of the cell, rusted.
6. A tattered grey banner with a faded worn-gold symbol, HANGING from the TOP edge of the cell.
7. A small grave stele with a faintly glowing teal rune.
8. A cluster of small pale teal crystals growing from a crack in a stone (soft glow).
Props are decorative (the player walks in front of them), slightly less contrasted than the characters.
Flat solid magenta (#FF00FF) background in every cell. No text, no borders, no ground shadows.
```
Salvar: `ruinas_decoracao_01.png`

### D2. Estátua grande do Colosso (opcional, para o fundo das salas)
```
STYLE GUIDE — "Ecos do Abismo", a 2D side-scrolling dark fantasy metroidvania.
Mood: ruin, melancholy, mystery, corrupted spirituality. NOT clean medieval fantasy, NOT cartoonish, NOT anime.
Rendering: stylized hand-painted 2D game art, crisp readable silhouette, soft cel-like shading, subtle texture. No photorealism, no 3D render look.
Palette (base): cold greys, faded black, aged off-white, worn gold, dark mineral brown.
Lighting: soft and even, from upper left.

Using the attached background image as reference (the hooded statues holding swords), create ONE tall hooded colossus statue holding a sword point-down in front of it, seen from the front, weathered and cracked, a piece of the shoulder broken off, for the middle background of a 2D side-view game.
The statue stands on the bottom edge of the image and fills most of its height.
Muted and a little hazy (it is behind the playable area), never brighter than the ground.
512x1024 pixels. Flat solid magenta (#FF00FF) background. No text, no border, no ground shadow.
```
Salvar: `ruinas_estatua_01.png`

---

## 4. Frases de correção
- "Make it tile seamlessly: the left and right edges must connect perfectly." (T1 também: "and the top and bottom edges")
- "Keep the walking line perfectly flat and level, at the same height across the whole width."
- "The rock interior is too bright/too busy: make it darker and calmer, with less contrast."
- "Make the empty area a single flat #FF00FF magenta, with no gradient, glow or shadow."
- "Do not add objects on top of the floor; keep only tiny pebbles."
- "Keep the same stone colors as the attached dark rock texture."
