# Prompts de arte: Cavernas de Cristal (inimigos, chefes, cenário, itens, visão)

**Status:** a gerar. Hoje tudo nas Cavernas é **desenhado em código** (provisório, legível): os inimigos em
`scripts/enemy/cavernas_*_visuals.gd`, o cenário em `scripts/world/cavernas_*.gd`, os ícones em
`assets/sprites/world/cavernas/`. Cada arte que chegar substitui uma dessas peças.

**Como usar:** cole o prompt (em inglês: o gerador responde melhor) no ChatGPT/Gemini, gere, salve em
`assets/source/` com o nome indicado e me avise: eu corto, monto a folha e ligo no jogo.

**Regras comuns (da art_bible):**
- tom: ruína, melancolia, mistério, espiritualidade corrompida. Nada de fantasia medieval limpa, nada de anime;
- paleta base: cinzas frios, preto desbotado, off-white envelhecido, dourado gasto, marrom mineral;
- acentos: **teal espectral = eco e golpe aparável**; **laranja ígneo = golpe NÃO aparável**; branco-dourado = Chama/Conclave;
- legibilidade acima de detalhe: silhueta clara em visão lateral pura;
- fundo **liso** (magenta #FF00FF para personagens; preto liso para brilhos), sem sombra no chão, sem texto, sem molduras;
- quadros de **512 × 512**, da esquerda para a direita, sem espaço entre eles, pés na mesma linha de chão.

O bloco "STYLE GUIDE" abaixo vai no começo de **todo** prompt de personagem:

```
STYLE GUIDE — "Ecos do Abismo", a 2D side-scrolling dark fantasy metroidvania.
Mood: ruin, melancholy, mystery, corrupted spirituality. NOT clean medieval fantasy, NOT cartoonish, NOT anime.
Rendering: stylized hand-painted 2D game art, crisp readable silhouette, soft cel-like shading, subtle texture,
clean edges suitable for a game sprite. No photorealism, no 3D render look.
Palette (base): cold greys, faded black, aged off-white, worn gold, dark mineral brown.
Accents: spectral teal for echoes and crystal light; igneous orange ONLY for attacks that cannot be parried.
Lighting: neutral, even, from upper left. Readability over detail: the silhouette must read at small size in pure side view.
```

---

## 1. Golem de Cristal — `golem_cristal_referencia.png` e `golem_cristal_tiras.png`

Primeiro a referência (um quadro), depois as tiras com ela anexada.

```
[STYLE GUIDE]
Character reference sheet, single figure, pure side view facing RIGHT: a CRYSTAL GOLEM, an old stone hauler of a
ruined crystal laboratory. Wide and LOW silhouette (wider than tall), heavy dark mineral-brown and cold-grey rock body,
short thick legs, a small dim teal eye-slit. Pale teal crystals grow out of its BACK like a broken ridge, and its RIGHT
ARM ends in a huge club of crystal (a mace grown from the rock). Slow, patient, tool-like: it does not look angry,
it looks like it is still doing a job nobody asked for. 512x512, flat solid magenta (#FF00FF) background.
```

```
[STYLE GUIDE]
Using the attached golem reference (same character, same scale, same ground line), create a horizontal sprite strip,
pure side view facing RIGHT, 512x512 frames, flat magenta background, no shadow, no text:
Row "walk" (4 frames): heavy slow steps, body rocking.
Row "turn" (3 frames): it turns around VERY slowly, shoulders first.
Row "windup" (2 frames): the crystal arm jerks up; the crystal club flashes TEAL at the edges (a crack of light).
Row "slam" (2 frames): the club smashes down in front of it, sinking into the ground with shards flying.
Row "stuck" (2 frames, loop): the club stuck in the ground, the golem pulling at it, back exposed.
Row "shake" (3 frames): it hunches and SHAKES the back crystals, which glow ORANGE, shards bursting upward.
Row "hurt" (2 frames), "stun" (4 frames: jolt, slump, sway left, sway right), "death" (4 frames: cracks, crumbles to rubble).
Total: one row per action, same order, empty cells left transparent magenta.
```

## 2. Eco Retido — `eco_retido_referencia.png` e `eco_retido_tiras.png`

```
[STYLE GUIDE]
Character reference, pure side view facing RIGHT: an "ECHO RETAINED", the ghost of a laboratory ASSISTANT whose
memory was cut out and crystallized. Translucent pale teal-white figure, no face (a smooth hood-like blur), a long
work APRON in aged off-white and LONG GLOVES up to the elbows, holding a short crystal SCALPEL. Floats a little above
the ground, the lower robe fading to mist. Thin, slightly hunched, repeating gestures. 512x512, flat magenta background.
```

```
[STYLE GUIDE]
Using the attached reference, horizontal strips, pure side view facing RIGHT, 512x512 frames, flat magenta background:
"float" (4, loop): gentle hovering bob. "windup" (2): scalpel raised high, its edge glowing TEAL.
"cut" (3): a quick diagonal slash, a thin teal arc. "echo" (3): THE SAME slash drawn as a fainter, more transparent
copy (50% opacity) with a soft teal outline. "fade" (3): the figure dissolves into mist. "appear" (3): reverse of fade.
"stun" (4), "death" (4: the figure unravels into drifting teal threads).
```

## 3. Prisma Vigia — `prisma_vigia_tiras.png`

```
[STYLE GUIDE]
Sprite strip, pure side view: a "PRISM SENTINEL", a tall guardian crystal of a ruined laboratory, set on a small base
of worn grey stone with dull gold fittings. A slim six-sided prism of pale teal crystal, about three times as tall as
wide, with a round LENS in the middle (like a big eye of glass). Rows, 512x512 frames, flat magenta background:
"idle" (2: the lens glints softly). "charge" (4: the lens fills with ORANGE light, brighter each frame).
"fire" (2: the lens flares white-orange; the beam itself is drawn by the game, do NOT draw it).
"pulse" (3: the lens blinks and a ring of orange light bursts around the prism). "break" (4: cracks, the lens shatters,
the prism falls in pieces).
```

## 4. Lapidário (mini-chefe) — `lapidario_folha.png`

Uma folha só, como a da Mariposa.

```
[STYLE GUIDE]
Mini-boss sprite sheet, pure side view facing RIGHT: "THE LAPIDARY", an old Oracle who cut memories out of people
with two blades, like someone cutting a gem. Tall and THIN, a long workshop robe in dark mineral brown with the sleeves
tied back, a jeweler's LENS (loupe) strapped over one eye glinting worn gold, grey skin, calm and precise. He holds
TWO SHORT CRYSTAL BLADES, pale teal. Rows (512x512 frames, flat magenta background):
"idle" (2), "walk" (4), "cut_windup" (2: blades raised, edges flashing teal), "cut" (3: fast precise slashes),
"thrust_windup" (2: steps back, blades pointing forward, glowing ORANGE), "thrust" (2: a long lunge, body almost
horizontal), "back_turned" (2: standing with his back to the viewer side, after the lunge),
"x_hold" (3: blades crossed in front of his face, trembling, teal glow; this pose is held for a variable time),
"x_cut" (2: an X-shaped slash), "carve" (3: he slashes UPWARD at the ceiling), "backstep" (2), "stun" (4), "death" (4: kneels,
the blades slip from his hands).
```

## 5. Cristal Vivo (chefe) — `cristal_vivo_corpo.png`, `cristal_vivo_mao.png`, `cristal_vivo_nucleo.png`

```
[STYLE GUIDE]
Boss background body, front-facing 2D game art, 1536x1024, flat solid magenta background: "THE LIVING CRYSTAL",
a colossal mass of pale teal crystal growing from the floor of a round crystal chamber, a fan of huge jagged crystal
spires (tallest in the middle), dark veins of trapped memories inside. In the middle, a socket where a glowing core
sits (leave the socket EMPTY; the core is a separate image). Two versions side by side: LEFT intact; RIGHT cracked
open, with ORANGE light leaking through long cracks (phase 2). No characters.
```

```
[STYLE GUIDE]
Boss hand, side view, flat magenta background, frames 512x512: a GIANT HAND of crystal coming down from above (the
arm leaves the top of the frame): palm and four long crystal fingers pointing DOWN. Frames: "hover" (2), "warn" (2:
the fingers glow ORANGE), "slam" (2: hitting the ground, shards flying), "stuck" (2: fingers sunk into the floor, cracked).
```

```
Glowing core, flat BLACK background (it will be added as light), 512x512: a round core of spectral TEAL light, like a
heart of glass with memories swirling inside. Three frames: "closed" (dim, covered by crystal plates), "open" (bright,
plates pulled back), "stunned" (white-gold glow). No text.
```

O **reflexo do Vagante** não precisa de arte nova: proponho usar a folha do Eco-Vagante com um shader de cristal
(translúcido, contorno teal). Fica para quando a luta estiver aprovada.

## 6. Cenário — `cavernas_tiles.png`, `cavernas_fundo_*.png`, `cavernas_decoracao.png`

```
Tileset for a 2D side-scrolling game, 32x32 px tiles drawn at 4x (128x128 per tile), flat magenta background, no
text. Underground crystal caves inside ruined laboratories of an ancient order of Oracles. Tiles: (a) cave rock in cold
grey and mineral brown with thin pale teal crystal veins (top, sides, inner, corners); (b) "POLISHED WALL": smooth dark
stone with three diagonal CLAW scratches, slightly shiny (it marks a wall that can be climbed); (c) "THICK CRYSTAL":
a translucent pale teal block, chunky, clearly breakable by a charge; (d) "BLACK ICE": blue-white ice, matte, NO teal;
(e) "MIRROR CEILING": a strip of tarnished silver mirror set in stone, with faint reflections.
```

```
Parallax background layers for a 2D side-scroller, 1920x1080 each, painterly, dark: (1) far: a deep cave darkness with
huge faint silhouettes of crystal spires in dark teal; (2) middle: dark stone pillars and abandoned laboratory
scaffolding, worktables and hanging chains, in cold grey; (3) near: hanging crystal stalactites, dark, with pale teal
edges. Each layer on flat magenta, except the far one (full background, no magenta).
```

```
Decoration sheet, flat magenta background, side view, 512x512 cells: crystal clusters (small, medium, large; growing up
from the floor and hanging from the ceiling), a toppled laboratory workbench, glass jars with crystallized fog inside,
a broken brass lens on a stand, piles of crystal shards, a stone lectern with an engraved rune (lore stone).
```

## 7. Itens — `garra_medalhao.png`, `fragmento_chama_2.png`

Os provisórios estão em `assets/sprites/world/cavernas/` (desenhados por mim): a arte final só troca o arquivo.

```
Round medallion icon for an ability, 512x512, flat black background: "THE CLAW", three deep diagonal claw marks of
spectral teal light carved into a polished dark stone disc, with a thin worn-gold rim. Stylized hand-painted, readable
at small size, no text.
```

```
Key item icon, 512x512, flat black background: "FRAGMENT OF THE WHITE FLAME II", a jagged shard of pale teal crystal
with a small WHITE-GOLD flame burning inside it, as if trapped. Soft glow, hand-painted, readable at small size, no text.
```

## 8. Visão das Cavernas (4 quadros) — `assets/cutscenes/visao/visao_cavernas_*.png`

Mesmo jeito da visão das Ruínas: cada quadro é uma pintura 1920x1080 que **cobre a tela** (sem magenta). Os nomes
são os que o jogo já procura; enquanto não existem, aparece o provisório.

```
Painterly cinematic frame, 1920x1080, dark and melancholic, muted cold palette with spectral teal light:
1) visao_cavernas_1_bancadas: an underground laboratory of Oracles in robes bent over long stone workbenches, carefully
   cutting glowing threads of memory out of sleeping people and sealing them into small crystals. Quiet, clinical, sad.
2) visao_cavernas_2_pedra: shelves upon shelves of small memory crystals, thousands of them, each with a faint scene
   trapped inside; a single Oracle's hand placing one more.
3) visao_cavernas_3_crescendo: the crystals have grown together into one huge living mass that fills the hall, swallowing
   the shelves and benches; its teal core pulsing like a heart.
4) visao_cavernas_4_o_que_nao_para: one lone Oracle, alone in the dark at a bench, still cutting and storing, unable to
   stop, the crystal mass creeping over his shoulders.
No text, no logos.
```
