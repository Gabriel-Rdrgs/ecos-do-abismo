# Prompts de Arte — Tileset das Ruínas, versão 2 (junções pintadas)

**Status: M1, M2 e M3 gerados e integrados (14/12/2026)** (`build_tileset_v2()` no `process_art.py`).
Substitui as peças T1–T6 de `prompts_arte_tileset.md` (a decoração D1/D2 continua).
Observações do resultado: M1 bateu 99% com o molde; no M2 a IA escureceu o miolo (o script descarta essas variações);
no M3 ela alargou as paredes e pintou o suporte do beiral **por cima dos tijolos** da parede, então do M3 só entraram
a laje caída (plataforma) e a laje com correntes (decoração).

## Por que mudar
Na versão 1, a IA pintou **tiras separadas** (chão, parede, teto, quina) e o script colava uma na outra.
Por melhor que seja a cola, fica com cara de "peguei a parede e juntei com o piso": as quinas de dentro,
os degraus e as lajes finas nunca foram desenhados por ninguém.

Na versão 2 a IA pinta **um pedaço de ruína inteiro**, já com degraus, quinas de dentro e de fora,
laje fina e diagonal, a partir de um **molde** (uma imagem cinza e magenta que eu gerei).
Depois o script corta o desenho em **16 peças**, uma para cada combinação de vizinhos.

### Como isso vira tile no jogo ("dual grid")
- Você continua pintando no Godot **só "pedra" ou "ar"** no `TileMapLayer`, igual hoje.
- Cada peça de arte fica **centrada no canto entre 4 tiles** e olha quais dos 4 são pedra.
  São só 16 combinações, então 16 peças cobrem qualquer formato.
- Cada quina, degrau e encontro de parede com chão vem **pintado de propósito** pela IA, inteiro numa peça.
- O molde M2 dá **variações** das peças retas (chão, teto, parede, miolo), para o chão não repetir.
- O script também "costura" as bordas das peças (uma faixa estreita misturada), para não aparecer linha entre elas.

| Molde (anexar) | Bloco | Salvar como (em `assets/source/`) |
|---|---|---|
| `assets/source/moldes/molde_terreno_01.png` | M1 — todas as junções | `ruinas_terreno_01.png` |
| `assets/source/moldes/molde_terreno_02.png` | M2 — variações retas | `ruinas_terreno_02.png` |
| `assets/source/moldes/molde_plataformas_01.png` | M3 — beirais, laje com correntes, plataforma | `ruinas_plataformas_01.png` |

Os arquivos `*_guia.png` na mesma pasta são só para você entender o molde (grade azul, combinação de cada peça,
e em amarelo onde o player pisa). **Não anexe o guia na IA**: ela pintaria as linhas.

Os moldes são gerados por `tools/art/terrain_templates.py` (rodar de novo recria os mesmos arquivos).

---

## Passo a passo
1. Use o **Gemini** (ou o ChatGPT com edição de imagem). Abra uma conversa nova.
2. **Anexe o molde** (o arquivo sem `_guia`) e, junto, uma imagem que já aprovamos como referência de cor
   (por exemplo `assets/source/ruinas_tile_chao_01.jpg`).
3. Cole o bloco inteiro do prompt e envie.
4. Confira antes de salvar:
   - a pedra ficou **dentro** das áreas cinza e o fundo continua **magenta liso**;
   - os **topos** (onde o player pisa) estão **retos e na mesma altura** do molde;
   - as quinas de dentro e os degraus parecem **construídos**, não colados;
   - nada de linhas de grade, texto ou sombra no magenta.
5. Salve com o nome da tabela e me mande. Comece pelo **M1**: sozinho, ele já me deixa trocar o cenário todo.

Se a IA mudar o formato (encolher, deslocar ou inventar blocos), use as correções do fim do documento.

---

## M1 — Todas as junções (o mais importante)
Anexe: `molde_terreno_01.png` + referência de cor.
```
STYLE GUIDE — "Ecos do Abismo", a 2D side-scrolling dark fantasy metroidvania.
Mood: ruin, melancholy, mystery, corrupted spirituality. NOT clean medieval fantasy, NOT cartoonish, NOT anime.
Rendering: stylized hand-painted 2D game art, soft cel-like shading, subtle texture, clean readable shapes. No photorealism, no 3D render look.
Palette: cold greys, faded black, aged off-white, worn dull gold, dark mineral brown. No teal, no orange.
Lighting: soft, from the upper left.

The first attached image is a LAYOUT MASK for a side-view game terrain. Grey = solid ancient stone masonry. Magenta = empty air.
Paint the grey areas as the cracked, ruined masonry of a colossal ancient temple, seen exactly from the side, and keep EVERY grey shape exactly where it is, at exactly the same size. Do not add, remove, move or resize any block. Keep the magenta background perfectly flat #FF00FF, with no shadows, glow or texture on it.

How the stone must be built (this is a terrain tileset, so the joints matter most):
- Top surfaces (where a character walks): a thick, slightly worn cap of large flat slabs, light off-white grey, perfectly level and aligned with the top of the grey shape.
- Side walls: vertical faces of large cut blocks, with the blocks interlocking around the corners (like quoins on a real building), not a separate strip glued on.
- Outer corners: one big chipped corner block that wraps both faces; small broken chips are fine, but stay inside the grey shape.
- Inner corners (where a floor meets a wall going up, or a ceiling meets a wall going down): the masonry must continue naturally into the corner, with a bigger block or a bit of fallen rubble settled in the corner, as if it was built that way.
- Undersides (ceilings): darker, rougher stone, a few broken teeth hanging down slightly, still inside the grey shape.
- Thin parts and diagonal touches: treat them as broken stairs and cracked beams, still solid and readable.
- Inside the mass: the stone gets darker and darker the deeper it is from the surface, until it is almost black in the middle of the big areas; only the faces near the air are lit.
- Block size: each stone about half to one quarter of the height of the small squares in the mask; keep the size the same everywhere.
- Same stone style, same light, same block size over the whole image, so separate pieces of it can be placed next to each other.

Output: the same size and aspect ratio as the mask (1536x1024). No text, no grid lines, no border, no characters, no plants.
```
Salvar: `ruinas_terreno_01.png`

## M2 — Variações retas
Anexe: `molde_terreno_02.png` + **o M1 aprovado** como referência (para ficar o mesmo material).
```
STYLE GUIDE — "Ecos do Abismo", a 2D side-scrolling dark fantasy metroidvania.
Mood: ruin, melancholy, mystery, corrupted spirituality. NOT clean medieval fantasy, NOT cartoonish, NOT anime.
Rendering: stylized hand-painted 2D game art, soft cel-like shading, subtle texture, clean readable shapes. No photorealism, no 3D render look.
Palette: cold greys, faded black, aged off-white, worn dull gold, dark mineral brown. No teal, no orange.
Lighting: soft, from the upper left.

The first attached image is a LAYOUT MASK (grey = solid stone, magenta = air). The second attached image is an approved terrain painting: use EXACTLY the same stone, the same block size, the same colors and the same way of building corners.
Paint the grey areas as that same ruined temple masonry, seen exactly from the side. Keep every grey shape exactly where it is, at the same size; keep the magenta background perfectly flat #FF00FF.
The long straight edges are the important part here: make the top surfaces, the ceilings and the walls VARIED along their length (different slab lengths, a few cracks, a missing chip, a worn step, an old carved line in worn dull gold here and there), but always at the same height and thickness, so any piece fits next to any other.
Top surfaces level and light; walls with interlocking blocks; inner corners of the U shape built naturally, with a corner block or a bit of rubble; deep inside the mass the stone fades to almost black.

Output: the same size and aspect ratio as the mask (1536x1024). No text, no grid lines, no border, no characters, no plants.
```
Salvar: `ruinas_terreno_02.png`

## M3 — Beirais, laje com correntes e plataforma
Anexe: `molde_plataformas_01.png` + o M1 aprovado.
Aqui são as plataformas que o player **atravessa por baixo** e pisa por cima. No guia, a faixa amarela é a linha onde ele pisa.
```
STYLE GUIDE — "Ecos do Abismo", a 2D side-scrolling dark fantasy metroidvania.
Mood: ruin, melancholy, mystery, corrupted spirituality. NOT clean medieval fantasy, NOT cartoonish, NOT anime.
Rendering: stylized hand-painted 2D game art, soft cel-like shading, subtle texture, clean readable shapes. No photorealism, no 3D render look.
Palette: cold greys, faded black, aged off-white, worn dull gold, dark mineral brown. No teal, no orange.
Lighting: soft, from the upper left.

The first attached image is a LAYOUT MASK (grey = stone, magenta = air). The second attached image is the approved terrain painting: use exactly the same stone and block size.
Paint, seen exactly from the side, keeping every shape where it is:
- The two tall grey columns at the left and right edges: plain ruined masonry walls, like the approved painting.
- The two ledges sticking out of the walls: a stone shelf built INTO the wall, its slab resting on a carved stone corbel (bracket) that grows out of the wall blocks. The shelf and the wall must look like one construction, with the wall blocks continuing around the bracket.
- The slab at the top center: a heavy broken stone slab hanging from two old rusted iron chains (the two thin dark bars), with iron rings fixed into the slab.
- The slab at the bottom center: a free-standing broken stone slab, as if it fell and got stuck, chipped at both ends.
All walkable tops perfectly level and aligned with the top of their grey shape. The magenta background stays perfectly flat #FF00FF.

Output: the same size and aspect ratio as the mask (1536x1024). No text, no grid lines, no border, no characters, no plants.
```
Salvar: `ruinas_plataformas_01.png`

---

## Correções (cole na mesma conversa)
- A forma mudou: `Keep exactly the same silhouette as the mask: every stone edge must follow the grey area. Do not add or remove blocks.`
- Fundo sujo: `Make the background perfectly flat magenta #FF00FF, with no shadow, glow or texture.`
- Topo torto: `Make every top surface perfectly straight and level, exactly at the top of the grey shape.`
- Quinas coladas: `The corners look like separate pieces glued together. Make the blocks interlock around every corner, like one continuous construction.`
- Pedras de tamanhos diferentes: `Use the same stone block size everywhere in the image.`
- Interior claro demais: `Make the inside of the big stone masses fade to almost black; only the faces near the air are lit.`
