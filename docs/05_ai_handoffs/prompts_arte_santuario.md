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
| A6 Fundo do Santuário | parallax de todas as salas | parallax das Ruínas |
| A7 Tileset do Santuário | todas as salas | tileset das Ruínas clareado (`TINT` no gerador) |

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

**A6 — Fundo do Santuário** (3 camadas, como o parallax das Ruínas; `assets/source/santuario/fundo_*.png`)
```
Layer 1 (far): a pale overcast dawn sky over a ruined highland; a tall cliff on the right with the white Fortress of the
Lotus on top (spires, white-gold glints, tiny at this distance). Wide panorama, 3:1.
Layer 2 (middle): silhouettes of the Sanctuary's own rooftops, a bell tower and broken arches, in cold grey-blue, flat
colour with soft edges, magenta sky so it can be cut out.
Layer 3 (near haze): a horizontal band of soft pale mist, on magenta.
```

**A7 — Tileset do Santuário**: o mesmo procedimento do `prompts_arte_tileset_v2.md` (molde M1), trocando no prompt
"ruined masonry of a colossal ancient temple" por "well-kept pale limestone masonry of a sanctuary, with thin worn gold
inlays in the joints, a few cracks". Só depois de jogar as salas.
