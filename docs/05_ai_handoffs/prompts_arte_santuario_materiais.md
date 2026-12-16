# Prompts de arte — Materiais do Santuário (piso, parede, teto e beirais)

Substitui a parte A7 do `prompts_arte_santuario.md`. São **3 imagens**, uma por vez, cada uma com o seu prompt
completo (é só copiar e colar; não precisa trocar nada).

## O que é isso, em poucas palavras
O chão e as paredes do jogo não são uma imagem só: são **peças pequenas** que o jogo encaixa, como azulejo.
Para a IA pintar as peças já encaixando, ela recebe um **molde**: uma imagem com formas **cinza** (onde vai pedra) e
**magenta** (onde é ar). Ela pinta a pedra **por cima do cinza, sem mudar a forma**, e eu corto o resultado em peças.

Foi assim que as Ruínas foram feitas: compare `assets/source/moldes/molde_terreno_01.png` com
`assets/source/ruinas_terreno_01.jpg` (o resultado). Para o Santuário é **o mesmo molde**, só muda o material.

**O material do Santuário** (o seu alçapão, `assets/source/santuario/alcapao_selado.jpg`, já é exatamente ele):
calcário claro e bem cortado, juntas finas, detalhes em dourado gasto. Lugar cuidado, não ruína.
- **piso** (em cima, onde se pisa): lajes **quentes e claras**, gastas no meio pelos peregrinos, filete dourado na borda;
- **parede** (os lados): blocos **mais frios e um pouco mais escuros**, alguns com uma lótus entalhada;
- **teto** (embaixo das formas): uma moldura entalhada (cornija) na borda.

## Como fazer (para cada uma das 3)
1. **Conversa nova** no Gemini ou no ChatGPT (com edição de imagem).
2. Anexe **as 3 imagens da lista, nesta ordem** (a ordem importa: o prompt fala "1ª, 2ª, 3ª imagem").
3. Cole o prompt inteiro e envie.
4. Confira antes de salvar:
   - as formas de pedra estão **no mesmo lugar e do mesmo tamanho** do molde (ponha um do lado do outro);
   - os **topos estão retos**;
   - o fundo continua **magenta liso**, sem sombra nem brilho;
   - piso, parede e teto **dá para distinguir** de olho;
   - sem linhas de grade, texto ou plantas.
5. Se algo saiu errado, cole na mesma conversa a correção do fim deste arquivo.
6. Salve em `assets/source/santuario/` com o nome indicado e me mande.

**Comece pela T1.** Ela sozinha já troca o cenário inteiro; a T2 e a T3 só melhoram.

**Não anexe os arquivos `_guia`** (com a grade azul e os números): eles servem só para você entender o molde.

---

## T1 — Todas as junções (a principal)
Anexe, nesta ordem:
1. `assets/source/moldes/molde_terreno_01.png` (o molde)
2. `assets/source/ruinas_terreno_01.jpg` (como as Ruínas ficaram: o formato a seguir)
3. `assets/source/santuario/alcapao_selado.jpg` (o material a usar)

Salvar como: `santuario_terreno_01.png`
```
STYLE GUIDE — "Ecos do Abismo", a 2D side-scrolling dark fantasy metroidvania.
Mood: a high sanctuary of resting souls: quiet faith, relief, melancholy. NOT cartoonish, NOT anime.
Rendering: stylized hand-painted 2D game art, soft cel-like shading, subtle texture, clean readable shapes, thin dark outline like the second image. No photorealism, no 3D render look.
Lighting: soft, from the upper left.

I am attaching 3 images:
- IMAGE 1 is a LAYOUT MASK for a side-view game terrain. Grey = solid stone. Magenta = empty air.
- IMAGE 2 is a terrain that was already painted on this exact mask for another level. Copy HOW it is built: the same scale of blocks, the thick cap of slabs on every top, the blocks interlocking around the corners, every grey shape filled exactly. Do NOT copy its grey ruined stone.
- IMAGE 3 shows the MATERIAL to use instead: pale off-white limestone with thin joints and worn gold details.

Task: paint IMAGE 1 again, filling every grey area with the sanctuary limestone of IMAGE 3, built the same way as IMAGE 2.
Every grey shape must stay exactly where it is, with exactly the same size and outline. Do not add, remove, move or resize anything. The magenta stays perfectly flat #FF00FF, with no shadow, glow or texture on it.

Floor, wall and ceiling must look clearly DIFFERENT:
- FLOOR (the top surface of every shape, where a character walks): a thick cap of large flat flagstones, warm and light (aged off-white with a hint of cream), worn smooth in the middle, a thin worn gold line along the front edge of some slabs. Perfectly straight and level, exactly at the top of the grey shape.
- WALLS (the left and right sides of every shape): large carefully cut blocks, cooler and a little darker (light grey with a hint of blue), thin joints, a small carved lotus flower on a few blocks, a few fine cracks.
- CEILINGS (the underside of every shape): a carved decorative molding along the bottom edge, darker stone above it.
- OUTER CORNERS: one big corner block wrapping both faces, edge slightly rounded by age.
- INNER CORNERS (floor meeting a wall that goes up): a small carved base molding runs along the bottom of the wall.
- DEEP INSIDE the big shapes: the stone gets darker the farther it is from the air, down to a dark warm grey-brown in the middle. Only the faces next to the air are light.
- Same block size, same light and same style everywhere in the image.

Output: same size and proportions as IMAGE 1 (3:2). No text, no grid lines, no numbers, no border, no characters, no plants.
```

## T2 — Variações (para o chão e a parede não repetirem)
Anexe, nesta ordem:
1. `assets/source/moldes/molde_terreno_02.png` (o molde)
2. **a sua T1 aprovada** (`santuario_terreno_01.png`)

Salvar como: `santuario_terreno_02.png`
```
STYLE GUIDE — "Ecos do Abismo", a 2D side-scrolling dark fantasy metroidvania.
Mood: a high sanctuary of resting souls: quiet faith, relief, melancholy. NOT cartoonish, NOT anime.
Rendering: stylized hand-painted 2D game art, soft cel-like shading, subtle texture, clean readable shapes, thin dark outline. No photorealism, no 3D render look.
Lighting: soft, from the upper left.

I am attaching 2 images:
- IMAGE 1 is a LAYOUT MASK (grey = solid stone, magenta = air): a wide horizontal slab at the top and a U shape at the bottom.
- IMAGE 2 is the approved terrain painting of this level. Use EXACTLY its stone: same warm worn flagstones on the floor, same cooler cut blocks on the walls, same carved molding under the ceilings, same block size and colors.

Task: paint IMAGE 1, filling every grey area with that same sanctuary stone. Every grey shape stays exactly where it is, with the same size and outline. The magenta stays perfectly flat #FF00FF.
The long straight edges are the important part here. Along their length, make them VARIED, but always at the same height and thickness, so any piece fits next to any other:
- floors: slabs of different lengths, one more worn than the others, a worn gold inlay on some, a small chip;
- walls: a carved lotus on one block, a fine crack on another, a slightly different shade on a third;
- ceilings: the carved molding with a missing piece here and there.
Inner corners of the U: the carved base molding where floor meets wall. Deep inside the big shapes the stone fades to dark warm grey-brown.

Output: same size and proportions as IMAGE 1 (3:2). No text, no grid lines, no border, no characters, no plants.
```

## T3 — Beirais e lajes (as plataformas que se atravessa por baixo)
Anexe, nesta ordem:
1. `assets/source/moldes/molde_plataformas_01.png` (o molde)
2. **a sua T1 aprovada** (`santuario_terreno_01.png`)

Salvar como: `santuario_plataformas_01.png`

Atenção: aqui a IA das Ruínas errou: ela pintou o suporte do beiral **por cima** dos tijolos da parede. O prompt já
pede para não fazer isso; confira.
```
STYLE GUIDE — "Ecos do Abismo", a 2D side-scrolling dark fantasy metroidvania.
Mood: a high sanctuary of resting souls: quiet faith, relief, melancholy. NOT cartoonish, NOT anime.
Rendering: stylized hand-painted 2D game art, soft cel-like shading, subtle texture, clean readable shapes, thin dark outline. No photorealism, no 3D render look.
Lighting: soft, from the upper left.

I am attaching 2 images:
- IMAGE 1 is a LAYOUT MASK (grey = stone, magenta = air).
- IMAGE 2 is the approved terrain painting of this level: use exactly its stone, colors and block size.

Task: paint IMAGE 1, seen exactly from the side, keeping every grey shape exactly where it is and exactly the same size:
- The two tall grey columns at the left and right edges: plain sanctuary walls like IMAGE 2. Keep them exactly as wide as the mask.
- The two ledges sticking out of the walls (each one is a thin slab with a slanted part underneath): a carved limestone shelf whose slanted underside is a carved bracket shaped like a closed lotus bud. Paint the bracket ONLY inside the slanted grey part; never paint over the wall.
- The slab at the top center, with the two thin dark vertical bars above it: a carved stone lintel hanging from two old bronze chains (the two bars), with a small bronze bell tied to one chain.
- The slab at the bottom center: a fallen carved lintel with a faded gold band of engraving, chipped at both ends.
Every walkable top is perfectly straight and level, exactly at the top of its grey shape, with the same warm worn flagstone finish as the floors of IMAGE 2. The magenta stays perfectly flat #FF00FF.

Output: same size and proportions as IMAGE 1 (3:2). No text, no grid lines, no border, no characters, no plants.
```

---

## Correções (cole na mesma conversa, em inglês)
- A forma mudou: `Keep exactly the same silhouette as IMAGE 1: every stone edge must follow the grey area. Do not add, remove, move or resize anything.`
- Fundo sujo: `Make the background perfectly flat magenta #FF00FF, with no shadow, glow or texture.`
- Topo torto: `Make every top surface perfectly straight and level, exactly at the top of the grey shape.`
- Saiu cinza como as Ruínas: `The stone must be the pale off-white limestone of IMAGE 3, not the grey stone of IMAGE 2. Keep only the shapes and the way the corners are built.` (na T2 e T3: `...the stone of IMAGE 2`)
- Piso e parede iguais: `Make the floor slabs warmer and lighter (cream off-white) and the wall blocks cooler and darker (light blue-grey), so they are easy to tell apart.`
- Quinas coladas: `The corners look like separate pieces glued together. Make the blocks interlock around every corner, like one continuous construction.`
- Pedras de tamanhos diferentes: `Use the same stone block size everywhere in the image.`
- Interior claro demais: `Make the inside of the big stone masses fade to dark warm grey-brown; only the faces next to the air are light.`
