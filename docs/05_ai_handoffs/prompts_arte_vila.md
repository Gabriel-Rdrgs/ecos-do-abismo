# Prompts de arte — Vila Cerrada (cenário, peças, inimigos e efeitos)

**Status (18/12):** as 5 salas da Vila já estão construídas e jogáveis com arte **provisória** (peças desenhadas em
código e o tileset das Ruínas tingido). Cada asset daqui substitui algo que já existe no jogo. Gere quando puder, na ordem que preferir; o agente de código integra (recorte do magenta, escala,
cena). Layout e mapas: `docs/01_game_design/layout_vila.md` (veja também `layout_vila_salas.png`).
O **Machado de Ásper** cravado na pedra (P7b) está aqui, porque é peça do cenário. O resto do machado (o ícone, a folha
do player com ele e a tela de "nova arma") fica em `docs/05_ai_handoffs/prompts_arte_machado.md`, na Tarefa 4.

**Lore que guia a arte (decidido em 18/12):** o Carrasco **é Ásper**, o herói, antes de virar casca. Ásper cravou o
próprio machado na pedra para nunca mais usá-lo e ficou de guarda ao lado dela. Por isso são **dois machados
diferentes**: o do Carrasco é um machado de carrasco (lâmina em meia-lua, corrente) e o **Machado de Ásper**, na pedra,
é a arma de um herói (barbado, de uma lâmina, cabo enfaixado). A única ligação visível entre os dois é um **anel de
pequenas figuras gravado**: na pedra, na cabeça do machado de Ásper e, gasto, na braçadeira direita do Carrasco. Quem
prestar atenção liga as duas coisas; ninguém conta. (É uma sugestão de arte: se não quiser a pista, apague a frase da
braçadeira nos prompts K.)

Os prompts estão em **inglês** (o gerador segue melhor); as explicações, em português. Cada bloco já vem
**completo**: copie o bloco inteiro e cole. Salve tudo em `assets/source/vila/` com o nome indicado.

## Ordem recomendada
1. **Inimigos** (são o que o jogador mais olha): Partido (I1–I12), Lanterneiro (L1–L11), Carrasco (K1–K20). Com a
   referência + aviso + golpe de cada um já dá para começar.
2. **Peças-chave do cenário:** P1 fachadas (as portas que fecham são o momento da área), P2 muralha e portão.
3. **Materiais** (T1–T3) e **fundo** (C0–C5).
4. O resto das peças e a decoração.

## Lista

| # | Asset | Onde entra |
|---|---|---|
| T1–T3 | Materiais da Vila: rua, parede, beirais | skin `"vila"` do terreno (todas as salas) |
| C0–C5 | Fundo de fora (6 camadas), com a **Ponte Partida** ao longe | V1, V2, V5 |
| CC4, CC5 | Camadas de perto da **capela** (por dentro) | V3 |
| CP0–CP5 | Fundo do **porão** (6 camadas) | V4 |
| P1 | Fachadas: porta aberta/fechada, janela acesa/apagada, porta da Dália | V1, V2 (`VilaShutters`) |
| P1b | Janela solta em 4 estados (acesa, fechando, fechada, apagada) para a onda de venezianas | V1, V2 (`VilaShutters`) |
| P1c | **Porta entreaberta da Dália** com luz quente e duas xícaras em pé (desfecho) | V2 (`VilaDaliaDoor`) |
| P2 | Muralha, portão fechado/aberto, postigo, **arco do portão nos dois pilares**, **adarve** | V1 |
| P2b | **Adarve com poterna** (passarela de 2 tiles sobre arco aberto de 4 tiles) | V1 (`VilaPoternaArch`) |
| P3 | Torre de vigia caída | V1 |
| P4 | Capela: altar apagado, bancos virados, confessionário, sino pequeno | V3 |
| P5 | Ponte: guarita, ponta quebrada, lampião apagado | V5 |
| P6 | Porão: boca com grade, caixas numeradas, correntes e ganchos, portão da arena | V2, V4 |
| P7 | A pedra **vazia** (depois que o machado sai) | V4 |
| P7b | A pedra **com o Machado de Ásper** cravado | V4 (antes de puxar) |
| P8 | Decoração da Vila (8 peças) | todas |
| P9 | Ícone da Chave do Elevador | inventário, tela de item |
| I1–I12 | Vagante Partido | V1, V2, V3, V5 |
| L1–L11 | Lanterneiro Oco + frasco, quebra e fogo no chão | V2, V5 |
| K1–K20 | Carrasco (mini-chefe) | V4 |
| M1 | Misericórdia do player contra o Carrasco (espada) | V4 |

---

## Materiais (T1–T3)

Mesmo processo do Santuário (`prompts_arte_santuario_materiais.md`, leia a seção "Como fazer"): a IA recebe o **molde**
e pinta as peças já encaixando. Mesmos moldes; só muda o material. **Não anexe os arquivos `_guia`.**

### T1 — Todas as junções (a principal)
Anexe, nesta ordem: 1. `assets/source/moldes/molde_terreno_01.png` · 2. `assets/source/ruinas_terreno_01.jpg`.
Salvar como: `vila_terreno_01.png`
```
STYLE GUIDE — "Ecos do Abismo", a 2D side-scrolling dark fantasy metroidvania.
Mood: a closed village of the living on a windy highland: fear, shut doors, quiet grief. NOT cozy, NOT cartoonish, NOT anime.
Rendering: stylized hand-painted 2D game art, soft cel-like shading, subtle texture, clean readable shapes, thin dark outline like the second image. No photorealism, no 3D render look.
Lighting: soft, overcast, from the upper left.

I am attaching 2 images:
- IMAGE 1 is a LAYOUT MASK for a side-view game terrain. Grey = solid ground. Magenta = empty air.
- IMAGE 2 is a terrain that was already painted on this exact mask for another level. Copy HOW it is built: the same scale of blocks, the thick cap on every top, the blocks interlocking around the corners, every grey shape filled exactly. Do NOT copy its grey ruined stone.

Task: paint IMAGE 1 again, filling every grey area with the material of a poor highland village, built the same way as IMAGE 2.
Every grey shape must stay exactly where it is, with exactly the same size and outline. Do not add, remove, move or resize anything. The magenta stays perfectly flat #FF00FF, with no shadow, glow or texture on it.

Floor, wall and ceiling must look clearly DIFFERENT:
- FLOOR (the top surface of every shape, where a character walks): a thick cap of worn dark cobblestones, rounded and uneven, packed mud between them, a few flat stepping slabs. Dark mineral brown and grey. The top line is perfectly straight and level, exactly at the top of the grey shape.
- WALLS (the left and right sides of every shape): rough dry-stacked fieldstone of mixed sizes, brown-grey, with a horizontal timber beam crossing the stones every few blocks, a few iron nails and rust stains.
- CEILINGS (the underside of every shape): old dark wooden planks and joists, a little damp, with stone behind them.
- OUTER CORNERS: one big cornerstone wrapping both faces, edge worn round.
- INNER CORNERS (floor meeting a wall that goes up): a line of packed mud and small pebbles along the bottom of the wall.
- DEEP INSIDE the big shapes: the stone gets darker the farther it is from the air, down to a dark brown-black in the middle. Only the faces next to the air are light.
- Same block size, same light and same style everywhere in the image.

Output: same size and proportions as IMAGE 1 (3:2). No text, no grid lines, no numbers, no border, no characters, no plants.
```

### T2 — Variações
Anexe: 1. `assets/source/moldes/molde_terreno_02.png` · 2. a sua T1 aprovada (`vila_terreno_01.png`).
Salvar como: `vila_terreno_02.png`
```
STYLE GUIDE — "Ecos do Abismo", a 2D side-scrolling dark fantasy metroidvania.
Mood: a closed village of the living: fear, shut doors, quiet grief. NOT cozy, NOT cartoonish, NOT anime.
Rendering: stylized hand-painted 2D game art, soft cel-like shading, subtle texture, clean readable shapes, thin dark outline. No photorealism, no 3D render look.
Lighting: soft, overcast, from the upper left.

I am attaching 2 images:
- IMAGE 1 is a LAYOUT MASK (grey = solid ground, magenta = air): a wide horizontal slab at the top and a U shape at the bottom.
- IMAGE 2 is the approved terrain painting of this level. Use EXACTLY its material: same dark cobblestones on the floor, same fieldstone with timber beams on the walls, same wooden planks under the ceilings, same block size and colors.

Task: paint IMAGE 1, filling every grey area with that same village material. Every grey shape stays exactly where it is, with the same size and outline. The magenta stays perfectly flat #FF00FF.
The long straight edges are the important part here. Along their length, make them VARIED, but always at the same height and thickness, so any piece fits next to any other:
- floors: a missing cobblestone filled with mud, a flat slab, a wheel rut, a small puddle stain;
- walls: a timber beam with an old iron ring, a patch of white plaster, a stone with a scratched protective sign;
- ceilings: a broken plank, a hanging rusty nail.
Deep inside the big shapes the stone fades to dark brown-black.

Output: same size and proportions as IMAGE 1 (3:2). No text, no grid lines, no border, no characters, no plants.
```

### T3 — Beirais e lajes
Anexe: 1. `assets/source/moldes/molde_plataformas_01.png` · 2. a sua T1 aprovada.
Salvar como: `vila_plataformas_01.png`. Confira que o suporte do beiral **não** foi pintado por cima da parede.
```
STYLE GUIDE — "Ecos do Abismo", a 2D side-scrolling dark fantasy metroidvania.
Mood: a closed village of the living: fear, shut doors, quiet grief. NOT cozy, NOT cartoonish, NOT anime.
Rendering: stylized hand-painted 2D game art, soft cel-like shading, subtle texture, clean readable shapes, thin dark outline. No photorealism, no 3D render look.
Lighting: soft, overcast, from the upper left.

I am attaching 2 images:
- IMAGE 1 is a LAYOUT MASK (grey = solid, magenta = air).
- IMAGE 2 is the approved terrain painting of this level: use exactly its material, colors and block size.

Task: paint IMAGE 1, seen exactly from the side, keeping every grey shape exactly where it is and exactly the same size:
- The two tall grey columns at the left and right edges: plain village walls like IMAGE 2. Keep them exactly as wide as the mask.
- The two ledges sticking out of the walls (each one is a thin slab with a slanted part underneath): a thick wooden balcony beam whose slanted underside is a diagonal timber brace nailed with iron. Paint the brace ONLY inside the slanted grey part; never paint over the wall.
- The slab at the top center, with the two thin dark vertical bars above it: a heavy wooden plank platform hanging from two rusted iron chains (the two bars).
- The slab at the bottom center: a fallen wooden beam on a stone lintel, broken at one end.
Every walkable top is perfectly straight and level, exactly at the top of its grey shape. The magenta stays perfectly flat #FF00FF.

Output: same size and proportions as IMAGE 1 (3:2). No text, no grid lines, no border, no characters, no plants.
```

---

## Fundo de fora: 6 camadas (V1, V2, V5)

A Vila fica no alto, ao ar livre, num dia nublado de vento: mais escura e fria que o amanhecer do Santuário. **A Ponte
Partida tem que aparecer ao longe** (C1 e C2): é a promessa da Investida.

| Camada | Anda com a câmera | O que tem |
|---|---|---|
| C0 Céu | não anda | céu fechado, cinza-chumbo, fim de tarde |
| C1 Muito longe | 5% | o planalto e, do outro lado de um vale fundo, o **Vale dos Colossos**: corpos gigantes deitados |
| C2 Longe | 15% | a **Ponte Partida**: uma ponte de pedra longa sobre o vale, quebrada no meio |
| C3 Meio | 30% | o resto da Vila: telhados, chaminés frias, a torre da capela, muros |
| C4 Perto | 60% | cercas, varal com roupa, postes, uma carroça virada (escuro) |
| C5 Frente | 125% | 3 silhuetas quase pretas |

**Passo a passo:** gere na ordem **C1 → C2 → C3 → C4 → C0 → C5**, na **mesma conversa**. Anexe como referência
`assets/source/santuario/fundo_c1_muito_longe.jpg` (o mesmo mundo, visto de perto dali). **C0 sem fundo**; **C1 a
C5 em magenta** `#FF00FF`. Tamanho **1920 × 1080**. Quanto mais longe, mais clara e menos contrastada; nada em C3 e C4
pode parecer chão que dá para pisar.

**C1 — Muito longe (`vila_fundo_c1_muito_longe.png`)**
```
STYLE GUIDE — "Ecos do Abismo", a 2D side-scrolling dark fantasy metroidvania (Soulsvania).
Theme: a closed village of the living on a windy highland, ruled by fear of the Conclave: shut doors, extinguished windows, quiet grief. NOT clean medieval fantasy, NOT cozy, NOT cartoonish, NOT anime.
Rendering: stylized hand-painted 2D illustration, soft painterly shading, clean readable silhouettes, thin dark outline. No photorealism, no 3D render look, no pixel art.
Palette: dark mineral brown, weathered timber brown, cold greys, faded black, aged off-white plaster. Accents only where asked: white-gold (the Conclave's lotus seals), igneous orange (lantern fire), spectral teal (echo, very rare).
Lighting: soft, overcast, from the upper left. Seen exactly from the side (no perspective, no top view).

Paint the FARTHEST PARALLAX LAYER for a side-scrolling game: across a deep misty valley, a distant highland where two or three GIGANTIC hooded stone colossi lie fallen on their backs and sides, like mountains (the Valley of the Fallen Colossi). Very pale grey-blue, almost the color of the sky, very low contrast, soft edges.
Composition: everything in the lower 45% of the image, a gentle varied skyline. The bottom 10% is a continuous pale band touching both side edges.
SEAMLESS HORIZONTAL TILE: the left and right edges must continue each other exactly.
No characters, no sky. 1920x1080. Flat solid magenta (#FF00FF) everywhere else. No text, no border.
```

**C2 — Longe: a Ponte Partida (`vila_fundo_c2_ponte.png`)**
```
STYLE GUIDE — "Ecos do Abismo", a 2D side-scrolling dark fantasy metroidvania (Soulsvania).
Theme: a closed village of the living on a windy highland, ruled by fear of the Conclave: shut doors, extinguished windows, quiet grief. NOT clean medieval fantasy, NOT cozy, NOT cartoonish, NOT anime.
Rendering: stylized hand-painted 2D illustration, soft painterly shading, clean readable silhouettes, thin dark outline. No photorealism, no 3D render look, no pixel art.
Palette: dark mineral brown, weathered timber brown, cold greys, faded black, aged off-white plaster. Accents only where asked: white-gold (the Conclave's lotus seals), igneous orange (lantern fire), spectral teal (echo, very rare).
Lighting: soft, overcast, from the upper left. Seen exactly from the side (no perspective, no top view).

Same style and same horizon as the previous image. Paint the SECOND PARALLAX LAYER: a long, old stone bridge on tall slender arches crossing the misty valley from left to right, BROKEN in the middle: one wide span has fallen, leaving a clear gap with jagged ends; on the far side the road continues toward the colossi. Pale grey-brown, a little more contrast than the far layer, still hazy.
Composition: the bridge crosses the whole width at about 35% from the bottom; its arches stand on the bottom edge in mist. The gap is near the left third of the image.
Make it SEAMLESS HORIZONTALLY only along the intact parts (the left and right edges must continue each other).
Clean silhouettes, no glow. No characters, no sky. 1920x1080. Flat solid magenta (#FF00FF) everywhere else. No text, no border.
```

**C3 — Meio: a Vila (`vila_fundo_c3_vila.png`)**
```
STYLE GUIDE — "Ecos do Abismo", a 2D side-scrolling dark fantasy metroidvania (Soulsvania).
Theme: a closed village of the living on a windy highland, ruled by fear of the Conclave: shut doors, extinguished windows, quiet grief. NOT clean medieval fantasy, NOT cozy, NOT cartoonish, NOT anime.
Rendering: stylized hand-painted 2D illustration, soft painterly shading, clean readable silhouettes, thin dark outline. No photorealism, no 3D render look, no pixel art.
Palette: dark mineral brown, weathered timber brown, cold greys, faded black, aged off-white plaster. Accents only where asked: white-gold (the Conclave's lotus seals), igneous orange (lantern fire), spectral teal (echo, very rare).
Lighting: soft, overcast, from the upper left. Seen exactly from the side (no perspective, no top view).

Same style and horizon. Paint the MIDDLE PARALLAX LAYER: the rest of the village, closer: steep slate and timber roofs, cold chimneys without smoke, small houses with every shutter closed, a stone wall, and the slender bell tower of a small lotus chapel. One single small window still faintly lit warm orange; all the others dark.
Light cold grey-brown, medium contrast, less than the game's foreground.
Composition: the buildings rise from the bottom edge and reach at most 65% of the image height, in 3 or 4 groups with gaps between them. The top 35% is empty.
No long flat horizontal surfaces that look like walkable platforms: roofs are sloped.
SEAMLESS HORIZONTAL TILE: left and right edges must continue each other exactly.
No mist or glow around the shapes. No characters, no sky. 1920x1080. Flat solid magenta (#FF00FF) everywhere else. No text, no border.
```

**C4 — Perto (`vila_fundo_c4_perto.png`)**
```
STYLE GUIDE — "Ecos do Abismo", a 2D side-scrolling dark fantasy metroidvania (Soulsvania).
Theme: a closed village of the living on a windy highland, ruled by fear of the Conclave: shut doors, extinguished windows, quiet grief. NOT clean medieval fantasy, NOT cozy, NOT cartoonish, NOT anime.
Rendering: stylized hand-painted 2D illustration, soft painterly shading, clean readable silhouettes, thin dark outline. No photorealism, no 3D render look, no pixel art.
Palette: dark mineral brown, weathered timber brown, cold greys, faded black, aged off-white plaster. Accents only where asked: white-gold (the Conclave's lotus seals), igneous orange (lantern fire), spectral teal (echo, very rare).
Lighting: soft, overcast, from the upper left. Seen exactly from the side (no perspective, no top view).

Same style and horizon. Paint the NEAR PARALLAX LAYER, just behind the playable area: a few large DARK, almost-silhouette shapes: a crooked wooden fence, a clothesline with a few pieces of old clothing hanging still, two tall wooden posts with an unlit lantern hook, an overturned handcart with a broken wheel.
Dark warm brown and faded black, low detail, only a faint pale rim of light on the upper-left edges.
Composition: everything stands on the bottom edge and stays in the lower 50% of the image; only the posts may reach 80%. At least half of the width is empty.
No flat horizontal tops that look like platforms.
SEAMLESS HORIZONTAL TILE. No mist, no glow. No characters, no sky. 1920x1080. Flat solid magenta (#FF00FF) everywhere else. No text, no border.
```

**C0 — Céu** (`vila_fundo_c0_ceu.png`)
```
STYLE GUIDE — "Ecos do Abismo", a 2D dark fantasy metroidvania. Theme: a closed village, wind, fear.
Rendering: stylized hand-painted 2D illustration, soft painterly brushwork. No photorealism.
Palette: heavy lead grey, cold blue-grey, a faint dull warm band near the horizon.

Same style as the previous images. Paint ONLY THE SKY: a heavy overcast late-afternoon sky over a highland, low layers of grey clouds moving with the wind, a thin dull warm light near the horizon on the left. The lower third is a hazy pale grey (it will be covered). Low contrast, oppressive but calm.
SEAMLESS HORIZONTAL TILE if possible. No sun, no moon, no birds, no mountains, no buildings, no characters.
1920x1080, filled edge to edge. No text, no border.
```

**C5 — Frente** (`vila_fundo_c5_frente.png`)
```
STYLE GUIDE — "Ecos do Abismo", a 2D side-scrolling dark fantasy metroidvania (Soulsvania).
Theme: a closed village of the living on a windy highland, ruled by fear of the Conclave: shut doors, extinguished windows, quiet grief. NOT clean medieval fantasy, NOT cozy, NOT cartoonish, NOT anime.
Rendering: stylized hand-painted 2D illustration, soft painterly shading, clean readable silhouettes, thin dark outline. No photorealism, no 3D render look, no pixel art.
Palette: dark mineral brown, weathered timber brown, cold greys, faded black, aged off-white plaster. Accents only where asked: white-gold (the Conclave's lotus seals), igneous orange (lantern fire), spectral teal (echo, very rare).
Lighting: soft, overcast, from the upper left. Seen exactly from the side (no perspective, no top view).

Same style. Paint THREE SEPARATE FOREGROUND SILHOUETTES, side by side with wide magenta gaps between them: (1) a wooden shutter hanging from one hinge on a post, standing on the bottom edge; (2) an iron lantern hook with an empty broken lantern, coming down from the top edge on a chain; (3) a few strands of dry tall grass and a leaning fence post on the bottom edge.
They are VERY close to the camera: almost black, slightly out of focus, simple shapes, little detail.
1920x1080. Flat solid magenta (#FF00FF) everywhere else. No text, no border.
```

### Capela por dentro (V3): CC4 e CC5
A capela usa C0–C3 de fora (vistos pelas janelas altas) e troca as duas camadas de perto.

**CC4 — Perto: a nave** (`vila_capela_c4.png`)
```
STYLE GUIDE — "Ecos do Abismo", a 2D side-scrolling dark fantasy metroidvania (Soulsvania).
Theme: a closed village of the living on a windy highland, ruled by fear of the Conclave: shut doors, extinguished windows, quiet grief. NOT clean medieval fantasy, NOT cozy, NOT cartoonish, NOT anime.
Rendering: stylized hand-painted 2D illustration, soft painterly shading, clean readable silhouettes, thin dark outline. No photorealism, no 3D render look, no pixel art.
Palette: dark mineral brown, weathered timber brown, cold greys, faded black, aged off-white plaster. Accents only where asked: white-gold (the Conclave's lotus seals), igneous orange (lantern fire), spectral teal (echo, very rare).
Lighting: soft, overcast, from the upper left. Seen exactly from the side (no perspective, no top view).

Paint a NEAR PARALLAX LAYER seen from inside a small village chapel of the Lotus: two or three tall narrow pointed windows (empty, we see magenta through them), thick plain columns, a faded painted lotus on the wall, long strips of grey cloth hanging. Dark warm grey and faded black, low detail, a faint cold light on the window edges.
Composition: the columns stand on the bottom edge; windows in the upper half; at least 40% of the width is empty. No flat horizontal tops that look like platforms.
SEAMLESS HORIZONTAL TILE. No characters. 1920x1080. Flat solid magenta (#FF00FF) everywhere else (including inside the windows). No text, no border.
```

**CC5 — Frente** (`vila_capela_c5.png`)
```
STYLE GUIDE — "Ecos do Abismo", a 2D side-scrolling dark fantasy metroidvania (Soulsvania).
Theme: a closed village of the living on a windy highland, ruled by fear of the Conclave: shut doors, extinguished windows, quiet grief. NOT clean medieval fantasy, NOT cozy, NOT cartoonish, NOT anime.
Rendering: stylized hand-painted 2D illustration, soft painterly shading, clean readable silhouettes, thin dark outline. No photorealism, no 3D render look, no pixel art.
Palette: dark mineral brown, weathered timber brown, cold greys, faded black, aged off-white plaster. Accents only where asked: white-gold (the Conclave's lotus seals), igneous orange (lantern fire), spectral teal (echo, very rare).
Lighting: soft, overcast, from the upper left. Seen exactly from the side (no perspective, no top view).

Paint THREE SEPARATE FOREGROUND SILHOUETTES with wide magenta gaps: (1) the back of a tall wooden pew standing on the bottom edge; (2) a hanging censer on a chain from the top edge; (3) a column base with a fallen candle stand on the bottom edge. Almost black, slightly out of focus, simple shapes.
1920x1080. Flat solid magenta (#FF00FF) everywhere else. No text, no border.
```

### Fundo do porão (V4): CP0–CP5
O porão do Coletor: úmido, escuro, cheio de caixas. Mesmo passo a passo (CP1 → CP4, depois CP0 e CP5).

| Camada | O que tem |
|---|---|
| CP0 | a parede de rocha do fundo, quase preta, com um pouco de umidade brilhando |
| CP1 | arcos de tijolo antigos ao longe, na escuridão |
| CP2 | prateleiras altas cheias de caixas de madeira numeradas |
| CP3 | colunas de pedra, correntes penduradas, uma escada de pedra subindo para o escuro |
| CP4 | pilhas de caixas e sacos perto (escuras) |
| CP5 | silhuetas: corrente, gancho, uma caixa aberta |

**CP0 (`vila_porao_c0.png`)**
```
STYLE GUIDE — "Ecos do Abismo", a 2D side-scrolling dark fantasy metroidvania (Soulsvania).
Theme: a closed village of the living on a windy highland, ruled by fear of the Conclave: shut doors, extinguished windows, quiet grief. NOT clean medieval fantasy, NOT cozy, NOT cartoonish, NOT anime.
Rendering: stylized hand-painted 2D illustration, soft painterly shading, clean readable silhouettes, thin dark outline. No photorealism, no 3D render look, no pixel art.
Palette: dark mineral brown, weathered timber brown, cold greys, faded black, aged off-white plaster. Accents only where asked: white-gold (the Conclave's lotus seals), igneous orange (lantern fire), spectral teal (echo, very rare).
Lighting: soft, overcast, from the upper left. Seen exactly from the side (no perspective, no top view).

Paint ONLY the far back wall of a deep cellar: rough dark rock and old mortar, almost black, a few wet streaks catching a faint cold light. Filled edge to edge, very low contrast. SEAMLESS HORIZONTAL TILE. 1920x1080. No text, no border.
```

**CP1 (`vila_porao_c1.png`)**
```
STYLE GUIDE — "Ecos do Abismo", a 2D side-scrolling dark fantasy metroidvania (Soulsvania).
Theme: a closed village of the living on a windy highland, ruled by fear of the Conclave: shut doors, extinguished windows, quiet grief. NOT clean medieval fantasy, NOT cozy, NOT cartoonish, NOT anime.
Rendering: stylized hand-painted 2D illustration, soft painterly shading, clean readable silhouettes, thin dark outline. No photorealism, no 3D render look, no pixel art.
Palette: dark mineral brown, weathered timber brown, cold greys, faded black, aged off-white plaster. Accents only where asked: white-gold (the Conclave's lotus seals), igneous orange (lantern fire), spectral teal (echo, very rare).
Lighting: soft, overcast, from the upper left. Seen exactly from the side (no perspective, no top view).

Paint the FARTHEST PARALLAX LAYER of a deep cellar: a row of old brick arches receding into darkness, very dark brown-grey, very low contrast, soft edges. Everything in the lower 70%. SEAMLESS HORIZONTAL TILE. No characters. 1920x1080. Flat solid magenta (#FF00FF) everywhere else. No text, no border.
```

**CP2 (`vila_porao_c2.png`)**
```
STYLE GUIDE — "Ecos do Abismo", a 2D side-scrolling dark fantasy metroidvania (Soulsvania).
Theme: a closed village of the living on a windy highland, ruled by fear of the Conclave: shut doors, extinguished windows, quiet grief. NOT clean medieval fantasy, NOT cozy, NOT cartoonish, NOT anime.
Rendering: stylized hand-painted 2D illustration, soft painterly shading, clean readable silhouettes, thin dark outline. No photorealism, no 3D render look, no pixel art.
Palette: dark mineral brown, weathered timber brown, cold greys, faded black, aged off-white plaster. Accents only where asked: white-gold (the Conclave's lotus seals), igneous orange (lantern fire), spectral teal (echo, very rare).
Lighting: soft, overcast, from the upper left. Seen exactly from the side (no perspective, no top view).

Same style. Paint the SECOND PARALLAX LAYER: tall wooden shelves crammed with small wooden boxes, each box with a number painted in white (4, 9, 12, 17, 21...), some boxes with a piece of cloth or a child's shoe sticking out. Dark brown, low contrast. Everything in the lower 75%, in 2 or 3 groups. SEAMLESS HORIZONTAL TILE. No characters. 1920x1080. Flat solid magenta (#FF00FF) everywhere else. No text, no border.
```

**CP3 (`vila_porao_c3.png`)**
```
STYLE GUIDE — "Ecos do Abismo", a 2D side-scrolling dark fantasy metroidvania (Soulsvania).
Theme: a closed village of the living on a windy highland, ruled by fear of the Conclave: shut doors, extinguished windows, quiet grief. NOT clean medieval fantasy, NOT cozy, NOT cartoonish, NOT anime.
Rendering: stylized hand-painted 2D illustration, soft painterly shading, clean readable silhouettes, thin dark outline. No photorealism, no 3D render look, no pixel art.
Palette: dark mineral brown, weathered timber brown, cold greys, faded black, aged off-white plaster. Accents only where asked: white-gold (the Conclave's lotus seals), igneous orange (lantern fire), spectral teal (echo, very rare).
Lighting: soft, overcast, from the upper left. Seen exactly from the side (no perspective, no top view).

Same style. Paint the MIDDLE PARALLAX LAYER: thick stone columns, heavy chains hanging from the dark ceiling with iron hooks, a narrow stone stair climbing diagonally into darkness. Dark grey-brown, medium-low contrast. No flat horizontal tops that look like platforms. SEAMLESS HORIZONTAL TILE. No characters. 1920x1080. Flat solid magenta (#FF00FF) everywhere else. No text, no border.
```

**CP4 (`vila_porao_c4.png`)**
```
STYLE GUIDE — "Ecos do Abismo", a 2D side-scrolling dark fantasy metroidvania (Soulsvania).
Theme: a closed village of the living on a windy highland, ruled by fear of the Conclave: shut doors, extinguished windows, quiet grief. NOT clean medieval fantasy, NOT cozy, NOT cartoonish, NOT anime.
Rendering: stylized hand-painted 2D illustration, soft painterly shading, clean readable silhouettes, thin dark outline. No photorealism, no 3D render look, no pixel art.
Palette: dark mineral brown, weathered timber brown, cold greys, faded black, aged off-white plaster. Accents only where asked: white-gold (the Conclave's lotus seals), igneous orange (lantern fire), spectral teal (echo, very rare).
Lighting: soft, overcast, from the upper left. Seen exactly from the side (no perspective, no top view).

Same style. Paint the NEAR PARALLAX LAYER: dark piles of wooden boxes and tied sacks on the bottom edge, a broken crate spilling old clothes. Almost silhouettes, faded black and dark brown, a faint rim of cold light. Lower 45% only; half of the width empty. No flat tops that look like platforms. SEAMLESS HORIZONTAL TILE. 1920x1080. Flat solid magenta (#FF00FF) everywhere else. No text, no border.
```

**CP5 (`vila_porao_c5.png`)**
```
STYLE GUIDE — "Ecos do Abismo", a 2D side-scrolling dark fantasy metroidvania (Soulsvania).
Theme: a closed village of the living on a windy highland, ruled by fear of the Conclave: shut doors, extinguished windows, quiet grief. NOT clean medieval fantasy, NOT cozy, NOT cartoonish, NOT anime.
Rendering: stylized hand-painted 2D illustration, soft painterly shading, clean readable silhouettes, thin dark outline. No photorealism, no 3D render look, no pixel art.
Palette: dark mineral brown, weathered timber brown, cold greys, faded black, aged off-white plaster. Accents only where asked: white-gold (the Conclave's lotus seals), igneous orange (lantern fire), spectral teal (echo, very rare).
Lighting: soft, overcast, from the upper left. Seen exactly from the side (no perspective, no top view).

Same style. Paint THREE SEPARATE FOREGROUND SILHOUETTES with wide magenta gaps: (1) a heavy chain with a hook from the top edge; (2) an open box on the bottom edge; (3) a wooden post with an iron ring on the bottom edge. Almost black, slightly out of focus. 1920x1080. Flat solid magenta (#FF00FF) everywhere else. No text, no border.
```

---

## Peças do cenário (P1–P9)
Escala: **um tile do jogo = um quadrado de 64 px** nas folhas. Objetos que ficam no chão têm a base reta (pé numa linha
horizontal); os pendurados, o topo reto.

**P1 — Fachadas** (`vila_fachadas_folha.png`) ⭐ as portas que fecham
```
STYLE GUIDE — "Ecos do Abismo", a 2D side-scrolling dark fantasy metroidvania (Soulsvania).
Theme: a closed village of the living on a windy highland, ruled by fear of the Conclave: shut doors, extinguished windows, quiet grief. NOT clean medieval fantasy, NOT cozy, NOT cartoonish, NOT anime.
Rendering: stylized hand-painted 2D illustration, soft painterly shading, clean readable silhouettes, thin dark outline. No photorealism, no 3D render look, no pixel art.
Palette: dark mineral brown, weathered timber brown, cold greys, faded black, aged off-white plaster. Accents only where asked: white-gold (the Conclave's lotus seals), igneous orange (lantern fire), spectral teal (echo, very rare).
Lighting: soft, overcast, from the upper left. Seen exactly from the side (no perspective, no top view).

Background: perfectly flat solid magenta #FF00FF, no shadow or glow on it. No text, no frame, no characters.

A sprite sheet of SEPARATE objects on the magenta background, side view, same scale (one game tile = 64 px), wide magenta gaps between them. Each object stands on a flat base line.
1) A narrow two-story village house FACADE (4 tiles wide, 6 tiles tall): fieldstone ground floor, timber and pale plaster upper floor, a steep slate roof edge at the top, a wooden door on the ground floor and one window with shutters upstairs. The door is OPEN (dark inside), the shutters OPEN, the window glass lit with a warm orange candle glow.
2) The SAME facade, exactly the same size and position of every element, but the door is SHUT and barred, the shutters CLOSED, the window dark. Nothing else changes.
3) A second, wider facade (6 tiles wide, 5 tall): a lower house with two doors and two windows, a wooden bench outside. Doors and shutters OPEN, windows lit.
4) The SAME second facade, everything SHUT and dark.
5) A single wooden door, closed, with an iron knocker and a small window grille, and on the stone sill beside it a single tea cup turned upside down (Dália's door), 2 tiles wide, 3 tall.
6) A large broken-in house front (the Collector's house, 6 tiles wide, 6 tall): a heavy door torn off its hinges lying on the ground, a faded white-gold lotus seal painted above the door frame, scratches on the wood.
```

**P1b — Janelas da onda** (`vila_janelas_folha.png`)

No jogo, quando o player chega perto, as janelas de uma fachada **fecham uma por vez**, em onda (`VilaShutters`). Para
isso a janela precisa vir **solta**, em estados que o código troca; a fachada de P1 fica de fundo e a janela vai por
cima. Uma janela da casa da Dália, em V2, **fica acesa** depois que o Carrasco morre: é o estado 1, só que não fecha.
```
STYLE GUIDE — "Ecos do Abismo", a 2D side-scrolling dark fantasy metroidvania (Soulsvania).
Theme: a closed village of the living on a windy highland, ruled by fear of the Conclave: shut doors, extinguished windows, quiet grief. NOT clean medieval fantasy, NOT cozy, NOT cartoonish, NOT anime.
Rendering: stylized hand-painted 2D illustration, soft painterly shading, clean readable silhouettes, thin dark outline. No photorealism, no 3D render look, no pixel art.
Palette: dark mineral brown, weathered timber brown, cold greys, faded black, aged off-white plaster. Accents only where asked: white-gold (the Conclave's lotus seals), igneous orange (lantern fire), spectral teal (echo, very rare).
Lighting: soft, overcast, from the upper left. Seen exactly from the side (no perspective, no top view).

Background: perfectly flat solid magenta #FF00FF, no shadow or glow on it. No text, no frame, no characters.

A sprite sheet of 4 SEPARATE window pieces, side view, all EXACTLY the same size (1 tile wide, 1.5 tiles tall, one game tile = 64 px) and the same frame position, wide magenta gaps between them, a flat base line:
1) A small village window in a timber and plaster wall frame, both wooden shutters OPEN to the sides, the glass lit with a warm orange candle glow from inside.
2) The SAME window, the shutters HALF CLOSED (swinging in), the glow narrowing to a thin warm strip between them.
3) The SAME window, the shutters fully CLOSED and latched, a faint warm line of light leaking at the bottom edge only.
4) The SAME window, shutters closed, completely dark, no light at all.
```

**P1c — Porta entreaberta da Dália (desfecho)** (`vila_porta_dalia_aberta.png`)
Anexe `assets/sprites/world/vila/porta_dalia.png` como referência (mesmo tamanho e moldura de pedra).
```
STYLE GUIDE — "Ecos do Abismo", a 2D side-scrolling dark fantasy metroidvania (Soulsvania).
Theme: a closed village of the living on a windy highland, ruled by fear of the Conclave: shut doors, extinguished windows, quiet grief. NOT clean medieval fantasy, NOT cozy, NOT cartoonish, NOT anime.
Rendering: stylized hand-painted 2D illustration, soft painterly shading, clean readable silhouettes, thin dark outline. No photorealism, no 3D render look, no pixel art.
Palette: dark mineral brown, weathered timber brown, cold greys, faded black, aged off-white plaster. Accents only where asked: warm candle amber-orange inside the doorway.
Lighting: soft, overcast, from the upper left, plus warm interior candlelight spilling out of the doorway. Seen exactly from the side / front-facing facade (same angle as the reference image).

Background: perfectly flat solid magenta #FF00FF, no shadow or glow on it. No text, no frame, no characters.

One object: the EXACT SAME stone doorframe and wooden village door with iron bands, small window grille, and iron ring knocker as the attached reference image (same proportions, 2.5 tiles wide, 2.7 tiles tall, flat stone threshold at the bottom), EXCEPT:
- The wooden door leaf is now AJAR (cracked open inward on the right side by a few inches), letting a vertical strip of warm amber-orange interior candlelight shine out through the gap and softly illuminate the right edge of the stone threshold.
- On the stone threshold on the right side, there are now TWO small ceramic tea cups sitting UPRIGHT side by side (warm off-white/cream clay, simple, quiet, ready for someone to come in).
No person visible inside (only warm golden-orange interior glow). Flat base on the ground.
```

**P2 — Muralha e portão** (`vila_portao_folha.png`)
```
STYLE GUIDE — "Ecos do Abismo", a 2D side-scrolling dark fantasy metroidvania (Soulsvania).
Theme: a closed village of the living on a windy highland, ruled by fear of the Conclave: shut doors, extinguished windows, quiet grief. NOT clean medieval fantasy, NOT cozy, NOT cartoonish, NOT anime.
Rendering: stylized hand-painted 2D illustration, soft painterly shading, clean readable silhouettes, thin dark outline. No photorealism, no 3D render look, no pixel art.
Palette: dark mineral brown, weathered timber brown, cold greys, faded black, aged off-white plaster. Accents only where asked: white-gold (the Conclave's lotus seals), igneous orange (lantern fire), spectral teal (echo, very rare).
Lighting: soft, overcast, from the upper left. Seen exactly from the side (no perspective, no top view).

Background: perfectly flat solid magenta #FF00FF, no shadow or glow on it. No text, no frame, no characters.

A sprite sheet of SEPARATE objects, side view, same scale (one game tile = 64 px), wide magenta gaps:
1) A massive village GATE seen from the side, closed: two heavy timber doors bound with iron, 4 tiles tall and 1 tile thick as seen from the side, a big white-gold lotus seal painted across it, a small sliding peephole hatch at eye height (closed), a nailed paper edict.
2) The SAME gate OPEN: the door leaves folded to the sides (thin), the passage free.
3) A small peephole hatch, open, with two frightened eyes in the dark behind it (just the eyes catching light, no face), 1 tile square.
4) A crenellated stone wall top piece, 6 tiles wide, 1 tile tall, flat on top (to sit on the wall), weathered.
5) The GATE ARCH: two square stone pillars, each 1 tile wide and 4 tiles tall, standing 5 tiles apart, carrying a thick stone lintel (1 tile tall) across their tops, with a carved closed lotus in the middle of the lintel. The space under the arch between the pillars is EMPTY magenta (the gate hangs there). The lintel top is flat (characters stand on it).
6) A RAMPART WALKWAY piece: a thick section of stone wall 5 tiles wide and 6 tiles tall, its top a flat walkway of worn flagstones with a low parapet on the far side, a narrow arrow slit in the face, moss in the joints. Flat base and flat top.
```

No jogo (V1), o portão fica **entre dois pilares** que sustentam a passagem de cima (item 5), e logo depois da torre de
vigia vem o **adarve**, o caminho no alto da muralha, por onde o player sobe da torre até o topo (item 6). Com a
correção da volta (18/12), a base do adarve virou uma **poterna** (arco livre de 4 tiles) para quem abre o portão
poder sair para a estrada da Torre do Sino.

**P2b — Adarve com poterna** (`vila_adarve_poterna.png`)
```
STYLE GUIDE — "Ecos do Abismo", a 2D side-scrolling dark fantasy metroidvania (Soulsvania).
Theme: a closed village of the living on a windy highland, ruled by fear of the Conclave: shut doors, extinguished windows, quiet grief. NOT clean medieval fantasy, NOT cozy, NOT cartoonish, NOT anime.
Rendering: stylized hand-painted 2D illustration, soft painterly shading, clean readable silhouettes, thin dark outline. No photorealism, no 3D render look, no pixel art.
Palette: dark mineral brown, weathered timber brown, cold greys, faded black, aged off-white plaster. Accents only where asked: white-gold (the Conclave's lotus seals), igneous orange (lantern fire), spectral teal (echo, very rare).
Lighting: soft, overcast, from the upper left. Seen exactly from the side (no perspective, no top view).

Background: perfectly flat solid magenta #FF00FF, no shadow or glow on it. No text, no frame, no characters.

One object, side view, same scale (one game tile = 64 px): a stone RAMPART WALKWAY over a POSTERN ARCH, 5 tiles wide and 6 tiles tall in total.
- TOP 2 TILES: a solid stone bridge-like walkway with worn flat flagstones on top (characters walk on it), rough weathered fieldstone face, moss in the joints, low dark parapet on the far side.
- BOTTOM 4 TILES: a wide rounded stone arch (postern passage, 4 tiles tall and about 3.5 tiles wide inside) carried by two sturdy stone piers on the left and right edges, resting flat on the ground. The arched opening inside is completely dark deep shadow (or empty dark archway tunnel), so a character walking horizontally through the bottom 4 tiles passes cleanly under the walkway.
Flat base on the ground, flat walkable top. No gate, no characters, no glow.
```

**P3 — Torre de vigia caída** (`vila_torre_vigia.png`)
```
STYLE GUIDE — "Ecos do Abismo", a 2D side-scrolling dark fantasy metroidvania (Soulsvania).
Theme: a closed village of the living on a windy highland, ruled by fear of the Conclave: shut doors, extinguished windows, quiet grief. NOT clean medieval fantasy, NOT cozy, NOT cartoonish, NOT anime.
Rendering: stylized hand-painted 2D illustration, soft painterly shading, clean readable silhouettes, thin dark outline. No photorealism, no 3D render look, no pixel art.
Palette: dark mineral brown, weathered timber brown, cold greys, faded black, aged off-white plaster. Accents only where asked: white-gold (the Conclave's lotus seals), igneous orange (lantern fire), spectral teal (echo, very rare).
Lighting: soft, overcast, from the upper left. Seen exactly from the side (no perspective, no top view).

Background: perfectly flat solid magenta #FF00FF, no shadow or glow on it. No text, no frame, no characters.

One object: an old wooden watchtower beside a village wall, partly collapsed, side view, 4 tiles wide and 10 tiles tall: a stone base, four thick timber legs, crossed braces, a broken roof on top, a ladder hanging loose by one side. Its TOP is a flat wooden platform (characters stand on it). Three short wooden planks stick out on its RIGHT side at different heights (characters climb on them). Flat base on the ground.
```

**P4 — Capela** (`vila_capela_folha.png`)
```
STYLE GUIDE — "Ecos do Abismo", a 2D side-scrolling dark fantasy metroidvania (Soulsvania).
Theme: a closed village of the living on a windy highland, ruled by fear of the Conclave: shut doors, extinguished windows, quiet grief. NOT clean medieval fantasy, NOT cozy, NOT cartoonish, NOT anime.
Rendering: stylized hand-painted 2D illustration, soft painterly shading, clean readable silhouettes, thin dark outline. No photorealism, no 3D render look, no pixel art.
Palette: dark mineral brown, weathered timber brown, cold greys, faded black, aged off-white plaster. Accents only where asked: white-gold (the Conclave's lotus seals), igneous orange (lantern fire), spectral teal (echo, very rare).
Lighting: soft, overcast, from the upper left. Seen exactly from the side (no perspective, no top view).

Background: perfectly flat solid magenta #FF00FF, no shadow or glow on it. No text, no frame, no characters.

A sprite sheet of SEPARATE objects, side view, same scale (one game tile = 64 px), wide magenta gaps, each on a flat base unless said:
1) A small chapel altar of the Lotus, cold and unlit: pale stone block, a carved closed lotus, dead candle stubs, an empty censer (3 tiles wide, 2 tall).
2) Two wooden pews, one standing, one overturned on its back (4 tiles wide, 1.5 tall each).
3) A wooden confessional booth with a small grille window and a closed curtain (2 tiles wide, 4 tall).
4) A small bronze chapel bell on a wooden beam, green patina (2 tiles wide, 2 tall), hanging: its TOP edge is flat.
5) A tall narrow chapel window frame, empty, pointed arch (2 tiles wide, 5 tall).
```

**P5 — Ponte** (`vila_ponte_folha.png`)
```
STYLE GUIDE — "Ecos do Abismo", a 2D side-scrolling dark fantasy metroidvania (Soulsvania).
Theme: a closed village of the living on a windy highland, ruled by fear of the Conclave: shut doors, extinguished windows, quiet grief. NOT clean medieval fantasy, NOT cozy, NOT cartoonish, NOT anime.
Rendering: stylized hand-painted 2D illustration, soft painterly shading, clean readable silhouettes, thin dark outline. No photorealism, no 3D render look, no pixel art.
Palette: dark mineral brown, weathered timber brown, cold greys, faded black, aged off-white plaster. Accents only where asked: white-gold (the Conclave's lotus seals), igneous orange (lantern fire), spectral teal (echo, very rare).
Lighting: soft, overcast, from the upper left. Seen exactly from the side (no perspective, no top view).

Background: perfectly flat solid magenta #FF00FF, no shadow or glow on it. No text, no frame, no characters.

A sprite sheet of SEPARATE objects, side view, same scale (one game tile = 64 px), wide magenta gaps:
1) A small stone guardhouse built ON a bridge deck (8 tiles wide, 7 tiles tall): thick walls, a tiny barred window, a flat stone roof (characters stand on the roof). Flat base.
2) The BROKEN END of a stone bridge deck, seen from the side: the deck (2 tiles thick) ends in jagged broken stones, with a few stones hanging and the iron reinforcement bars sticking out, 4 tiles wide. Two versions: one breaking toward the LEFT, one toward the RIGHT.
3) A tall bridge pillar (2 tiles wide, 8 tiles tall) whose top is flat and broken (characters jump on it), the bottom fading into mist.
4) An old iron road lantern on a stone post, unlit, rusted (1 tile wide, 3 tall).
```

**P6 — Porão** (`vila_porao_folha.png`)
```
STYLE GUIDE — "Ecos do Abismo", a 2D side-scrolling dark fantasy metroidvania (Soulsvania).
Theme: a closed village of the living on a windy highland, ruled by fear of the Conclave: shut doors, extinguished windows, quiet grief. NOT clean medieval fantasy, NOT cozy, NOT cartoonish, NOT anime.
Rendering: stylized hand-painted 2D illustration, soft painterly shading, clean readable silhouettes, thin dark outline. No photorealism, no 3D render look, no pixel art.
Palette: dark mineral brown, weathered timber brown, cold greys, faded black, aged off-white plaster. Accents only where asked: white-gold (the Conclave's lotus seals), igneous orange (lantern fire), spectral teal (echo, very rare).
Lighting: soft, overcast, from the upper left. Seen exactly from the side (no perspective, no top view).

Background: perfectly flat solid magenta #FF00FF, no shadow or glow on it. No text, no frame, no characters.

A sprite sheet of SEPARATE objects, side view, same scale (one game tile = 64 px), wide magenta gaps:
1) A cellar mouth in a cobbled street, seen from the side: an iron grate lifted open and leaning back, stone steps going down into darkness (4 tiles wide, 2 tall, its TOP edge level with the street).
2) A stack of small wooden boxes with white painted numbers (4, 9, 12), one lid open with a folded wool cap inside (2 tiles wide, 2 tall).
3) A single larger box marked 17 with a child's wooden toy horse on top (1.5 tiles wide, 1 tall).
4) Iron hooks and heavy chains hanging from a beam (3 tiles wide, 3 tall), its TOP edge flat.
5) A heavy iron portcullis gate, 1 tile thick seen from the side, 4 tiles tall (the arena gate): CLOSED, and a second frame of the same gate RAISED (only the bottom spikes visible at the top).
```

**P7 — A pedra** (`vila_pedra_vazia.png`)

A pedra onde Ásper cravou o machado, atrás da arena do Carrasco. Esta é a **pedra vazia** (com a fenda), que fica no
lugar depois que o player puxa o machado. Faça a P7b **na mesma conversa**, anexando esta imagem, para as duas pedras
saírem iguais.
```
STYLE GUIDE — "Ecos do Abismo", a 2D side-scrolling dark fantasy metroidvania (Soulsvania).
Theme: a closed village of the living on a windy highland, ruled by fear of the Conclave: shut doors, extinguished windows, quiet grief. NOT clean medieval fantasy, NOT cozy, NOT cartoonish, NOT anime.
Rendering: stylized hand-painted 2D illustration, soft painterly shading, clean readable silhouettes, thin dark outline. No photorealism, no 3D render look, no pixel art.
Palette: dark mineral brown, weathered timber brown, cold greys, faded black, aged off-white plaster. Accents only where asked: white-gold (the Conclave's lotus seals), igneous orange (lantern fire), spectral teal (echo, very rare).
Lighting: soft, overcast, from the upper left. Seen exactly from the side (no perspective, no top view).

Background: perfectly flat solid magenta #FF00FF, no shadow or glow on it. No text, no frame, no characters.

One object: a large weathered boulder of dark grey stone, 3 tiles wide and 2 tiles tall, flat base, standing alone in a dark cellar. A deep narrow vertical SLIT cut into its top, as if a great blade had been driven into it and pulled out. Old carvings worn almost smooth around the slit: a ring of small figures. A few dry flowers left at its foot. Quiet, solemn, nothing glowing.
```

**P7b — A pedra com o Machado de Ásper** (`vila_pedra_machado.png`)

A **mesma** pedra, com o machado cravado. Anexe a `vila_pedra_vazia.png`. O machado aqui **não brilha**: o brilho teal
só aparece quando o eco "aprende a forma" da arma, na mão do player. Este desenho vira a referência do machado para o
`prompts_arte_machado.md`, então guarde a melhor versão.
```
STYLE GUIDE — "Ecos do Abismo", a 2D side-scrolling dark fantasy metroidvania (Soulsvania).
Theme: a closed village of the living on a windy highland, ruled by fear of the Conclave: shut doors, extinguished windows, quiet grief. NOT clean medieval fantasy, NOT cozy, NOT cartoonish, NOT anime.
Rendering: stylized hand-painted 2D illustration, soft painterly shading, clean readable silhouettes, thin dark outline. No photorealism, no 3D render look, no pixel art.
Palette: dark mineral brown, weathered timber brown, cold greys, faded black, aged off-white plaster. Accents only where asked: white-gold (the Conclave's lotus seals), igneous orange (lantern fire), spectral teal (echo, very rare).
Lighting: soft, overcast, from the upper left. Seen exactly from the side (no perspective, no top view).

Background: perfectly flat solid magenta #FF00FF, no shadow or glow on it. No text, no frame, no characters.

Using the attached boulder image, draw EXACTLY the same boulder (same size, shape, carvings, dry flowers), now with a great AXE driven deep into the slit on its top, blade first, the handle standing up and slightly tilted. Canvas 640x640, the boulder on a flat base at the bottom.
THE AXE (keep identical in future images): "the Axe of Asper", a hero's weapon, not an executioner's. A single-bit BEARDED battle axe: the dark iron head has a long lower "beard" curving down, a worn but honest cutting edge, and on the flat cheek of the head a small engraved ring of tiny figures (the same motif as the boulder carvings). A long straight ash-wood handle, about 2 tiles tall, wrapped with strips of faded off-white cloth near the grip, a simple iron cap at the end. Only half of the blade is visible; the rest is buried in the stone. Dust and a little moss where blade and stone meet, as if it has not moved in years. A few old faded cloth ribbons tied to the handle. Quiet, solemn, nothing glowing.
```

**P8 — Decoração da Vila** (`vila_deco_folha.png`)
```
STYLE GUIDE — "Ecos do Abismo", a 2D side-scrolling dark fantasy metroidvania (Soulsvania).
Theme: a closed village of the living on a windy highland, ruled by fear of the Conclave: shut doors, extinguished windows, quiet grief. NOT clean medieval fantasy, NOT cozy, NOT cartoonish, NOT anime.
Rendering: stylized hand-painted 2D illustration, soft painterly shading, clean readable silhouettes, thin dark outline. No photorealism, no 3D render look, no pixel art.
Palette: dark mineral brown, weathered timber brown, cold greys, faded black, aged off-white plaster. Accents only where asked: white-gold (the Conclave's lotus seals), igneous orange (lantern fire), spectral teal (echo, very rare).
Lighting: soft, overcast, from the upper left. Seen exactly from the side (no perspective, no top view).

Background: perfectly flat solid magenta #FF00FF, no shadow or glow on it. No text, no frame, no characters.

A sprite sheet of 8 SEPARATE decoration objects, side view, same scale (one game tile = 64 px), wide magenta gaps. Objects 1-6 stand on a flat base; 7 and 8 hang (flat top edge).
1) A wooden water barrel with a dented iron band (1 tile wide, 1.5 tall).
2) A small handcart with sacks (3 tiles wide, 2 tall).
3) A stack of firewood against nothing, neat (2 tiles wide, 1 tall).
4) A stone well with a wooden roof and a bucket, rope cut (2 tiles wide, 3 tall).
5) A wayside lotus shrine: a small stone pillar with a niche, a dried flower wreath (1 tile wide, 2.5 tall).
6) A pile of broken roof slates and a fallen shutter (2 tiles wide, 1 tall).
7) A vigil lantern hanging from a window bracket, UNLIT, glass cracked (1 tile wide, 2 tall).
8) A string of faded cloth prayer ribbons hanging in a curve (3 tiles wide, 1.5 tall).
```

**P9 — Ícone da Chave do Elevador** (`icone_chave_elevador.png`)
```
STYLE GUIDE — "Ecos do Abismo", a 2D side-scrolling dark fantasy metroidvania.
Mood: ruin, melancholy, mystery, corrupted spirituality. NOT clean medieval fantasy, NOT cartoonish, NOT anime.
Rendering: stylized hand-painted 2D game art, crisp readable silhouette, soft cel-like shading, subtle texture, clean edges suitable for a game sprite. No photorealism, no 3D render look.
Lighting: neutral, even, from upper left. No dramatic background lighting.
Readability over detail. The silhouette must read clearly at small size in pure side view.

Palette: dark iron, worn dull gold, a tiny touch of spectral teal in the bow.
A single inventory icon: a heavy old iron key with a long shaft and complex teeth, its round bow shaped like a gear with a small carved lotus, a worn gold band near the bow, a thin chain loop. Seen flat from the side, centered, slightly diagonal.
512x512. Flat solid magenta (#FF00FF) background. No text, no border, no shadow.
```

---

## Vagante Partido (I1–I12)
Comportamento: `inimigos_vila.md` 1. **Anexe em todos:** a folha do player (`assets/sprites/player/ecovagante_sheet.png`)
e, a partir do I2, a sua referência aprovada (`partido_referencia_01.png`). O **aviso segurado** é o mais importante:
o jogador lê o atraso por ele.

### I1. Folha de referência (FAÇA PRIMEIRO)
Salvar: `partido_referencia_01.png`
```
STYLE GUIDE — "Ecos do Abismo", a 2D side-scrolling dark fantasy metroidvania.
Mood: ruin, melancholy, mystery, corrupted spirituality. NOT clean medieval fantasy, NOT cartoonish, NOT anime.
Rendering: stylized hand-painted 2D game art, crisp readable silhouette, soft cel-like shading, subtle texture, clean edges suitable for a game sprite. No photorealism, no 3D render look.
Lighting: neutral, even, from upper left. No dramatic background lighting.
Readability over detail. The silhouette must read clearly at small size in pure side view.

Palette (base): cold greys, faded black, aged off-white, dark mineral brown. NO teal anywhere, no glow at all: he is an echo that went out.
THE CHARACTER (keep identical in every image): "the Broken Wanderer", another Echo-Wanderer who lost all his memories and became a husk. EXACTLY the same body, height and proportions as the attached player character (slim, upright, hooded, long torn cloak, longsword), but: the hood is ripped open on one side, the cloak is shorter and shredded into strips, the sword is the same longsword shape but dull grey and chipped (no teal edge), the eyes under the hood are two dark empty holes (no light), the chest rune is a dead grey scar. He looks like the player's mirror, faded to ash.

Using the attached player sheet as the base body, create a 2D game character reference sheet of "the Broken Wanderer". Show the SAME character three times side by side, same scale, feet on the same baseline: 1) pure side view facing RIGHT, guard stance, sword low; 2) the same pose as a flat dark silhouette only; 3) three-quarter view facing right.
Canvas 1536x512, character about 400 px tall. Flat solid magenta (#FF00FF) background. No ground shadow, no text, no labels, no borders.
```

### I2. Andar (6 quadros, loop)
Salvar: `partido_walk_tira.png`
```
STYLE GUIDE — "Ecos do Abismo", a 2D side-scrolling dark fantasy metroidvania.
Mood: ruin, melancholy, mystery, corrupted spirituality. NOT clean medieval fantasy, NOT cartoonish, NOT anime.
Rendering: stylized hand-painted 2D game art, crisp readable silhouette, soft cel-like shading, subtle texture, clean edges suitable for a game sprite. No photorealism, no 3D render look.
Lighting: neutral, even, from upper left. No dramatic background lighting.
Readability over detail. The silhouette must read clearly at small size in pure side view.

Palette (base): cold greys, faded black, aged off-white, dark mineral brown. NO teal anywhere, no glow at all: he is an echo that went out.
THE CHARACTER (keep identical in every image): "the Broken Wanderer", another Echo-Wanderer who lost all his memories and became a husk. EXACTLY the same body, height and proportions as the attached player character (slim, upright, hooded, long torn cloak, longsword), but: the hood is ripped open on one side, the cloak is shorter and shredded into strips, the sword is the same longsword shape but dull grey and chipped (no teal edge), the eyes under the hood are two dark empty holes (no light), the chest rune is a dead grey scar. He looks like the player's mirror, faded to ash.

Using the attached reference sheet (side view facing right), create a horizontal sprite strip. A WALK cycle loop: a tired, dragging walk, head low, the shredded cloak swinging, sword held low in the right hand.
Frames 512x512 each, 6 frames placed left to right with no gaps (total 3072x512). Same character, same scale, same proportions, same colors in every frame; pure side view facing RIGHT; the feet stay on the same ground line in every frame. Flat solid magenta (#FF00FF) background. No ground shadow, no text, no frame borders, no motion lines, no slash effects.
```

### I3. Aviso — levantar (3 quadros) ⭐
Salvar: `partido_windup_tira.png`
```
STYLE GUIDE — "Ecos do Abismo", a 2D side-scrolling dark fantasy metroidvania.
Mood: ruin, melancholy, mystery, corrupted spirituality. NOT clean medieval fantasy, NOT cartoonish, NOT anime.
Rendering: stylized hand-painted 2D game art, crisp readable silhouette, soft cel-like shading, subtle texture, clean edges suitable for a game sprite. No photorealism, no 3D render look.
Lighting: neutral, even, from upper left. No dramatic background lighting.
Readability over detail. The silhouette must read clearly at small size in pure side view.

Palette (base): cold greys, faded black, aged off-white, dark mineral brown. NO teal anywhere, no glow at all: he is an echo that went out.
THE CHARACTER (keep identical in every image): "the Broken Wanderer", another Echo-Wanderer who lost all his memories and became a husk. EXACTLY the same body, height and proportions as the attached player character (slim, upright, hooded, long torn cloak, longsword), but: the hood is ripped open on one side, the cloak is shorter and shredded into strips, the sword is the same longsword shape but dull grey and chipped (no teal edge), the eyes under the hood are two dark empty holes (no light), the chest rune is a dead grey scar. He looks like the player's mirror, faded to ash.

Using the attached reference sheet (side view facing right), create a horizontal sprite strip. The WIND-UP of an overhead cut: frame 1 he plants his feet; frame 2 the sword rises above the head with both hands; frame 3 fully raised and pulled back behind the head, body arched, frozen in tension.
Frames 512x512 each, 3 frames placed left to right with no gaps (total 1536x512). Same character, same scale, same proportions, same colors in every frame; pure side view facing RIGHT; the feet stay on the same ground line in every frame. Flat solid magenta (#FF00FF) background. No ground shadow, no text, no frame borders, no motion lines, no slash effects.
```

### I4. Aviso segurado — tremor (2 quadros, loop) ⭐
Salvar: `partido_hold_tira.png`
```
STYLE GUIDE — "Ecos do Abismo", a 2D side-scrolling dark fantasy metroidvania.
Mood: ruin, melancholy, mystery, corrupted spirituality. NOT clean medieval fantasy, NOT cartoonish, NOT anime.
Rendering: stylized hand-painted 2D game art, crisp readable silhouette, soft cel-like shading, subtle texture, clean edges suitable for a game sprite. No photorealism, no 3D render look.
Lighting: neutral, even, from upper left. No dramatic background lighting.
Readability over detail. The silhouette must read clearly at small size in pure side view.

Palette (base): cold greys, faded black, aged off-white, dark mineral brown. NO teal anywhere, no glow at all: he is an echo that went out.
THE CHARACTER (keep identical in every image): "the Broken Wanderer", another Echo-Wanderer who lost all his memories and became a husk. EXACTLY the same body, height and proportions as the attached player character (slim, upright, hooded, long torn cloak, longsword), but: the hood is ripped open on one side, the cloak is shorter and shredded into strips, the sword is the same longsword shape but dull grey and chipped (no teal edge), the eyes under the hood are two dark empty holes (no light), the chest rune is a dead grey scar. He looks like the player's mirror, faded to ash.

Using the attached reference sheet (side view facing right), create a horizontal sprite strip. HOLDING the raised sword (same pose as the last wind-up frame): two almost identical frames where the arms and the blade shake slightly, as if he could strike at any instant. Only a tiny difference between the two frames.
Frames 512x512 each, 2 frames placed left to right with no gaps (total 1024x512). Same character, same scale, same proportions, same colors in every frame; pure side view facing RIGHT; the feet stay on the same ground line in every frame. Flat solid magenta (#FF00FF) background. No ground shadow, no text, no frame borders, no motion lines, no slash effects.
```

### I5. Golpe (3 quadros) ⭐
Salvar: `partido_attack_tira.png`
```
STYLE GUIDE — "Ecos do Abismo", a 2D side-scrolling dark fantasy metroidvania.
Mood: ruin, melancholy, mystery, corrupted spirituality. NOT clean medieval fantasy, NOT cartoonish, NOT anime.
Rendering: stylized hand-painted 2D game art, crisp readable silhouette, soft cel-like shading, subtle texture, clean edges suitable for a game sprite. No photorealism, no 3D render look.
Lighting: neutral, even, from upper left. No dramatic background lighting.
Readability over detail. The silhouette must read clearly at small size in pure side view.

Palette (base): cold greys, faded black, aged off-white, dark mineral brown. NO teal anywhere, no glow at all: he is an echo that went out.
THE CHARACTER (keep identical in every image): "the Broken Wanderer", another Echo-Wanderer who lost all his memories and became a husk. EXACTLY the same body, height and proportions as the attached player character (slim, upright, hooded, long torn cloak, longsword), but: the hood is ripped open on one side, the cloak is shorter and shredded into strips, the sword is the same longsword shape but dull grey and chipped (no teal edge), the eyes under the hood are two dark empty holes (no light), the chest rune is a dead grey scar. He looks like the player's mirror, faded to ash.

Using the attached reference sheet (side view facing right), create a horizontal sprite strip. The overhead CUT coming down fast: frame 1 the sword halfway down; frame 2 the blade fully down in front of him at knee height, body leaning forward; frame 3 the follow-through, blade touching the ground.
Frames 512x512 each, 3 frames placed left to right with no gaps (total 1536x512). Same character, same scale, same proportions, same colors in every frame; pure side view facing RIGHT; the feet stay on the same ground line in every frame. Flat solid magenta (#FF00FF) background. No ground shadow, no text, no frame borders, no motion lines, no slash effects.
```

### I6. Segundo corte (3 quadros)
Salvar: `partido_attack2_tira.png`
```
STYLE GUIDE — "Ecos do Abismo", a 2D side-scrolling dark fantasy metroidvania.
Mood: ruin, melancholy, mystery, corrupted spirituality. NOT clean medieval fantasy, NOT cartoonish, NOT anime.
Rendering: stylized hand-painted 2D game art, crisp readable silhouette, soft cel-like shading, subtle texture, clean edges suitable for a game sprite. No photorealism, no 3D render look.
Lighting: neutral, even, from upper left. No dramatic background lighting.
Readability over detail. The silhouette must read clearly at small size in pure side view.

Palette (base): cold greys, faded black, aged off-white, dark mineral brown. NO teal anywhere, no glow at all: he is an echo that went out.
THE CHARACTER (keep identical in every image): "the Broken Wanderer", another Echo-Wanderer who lost all his memories and became a husk. EXACTLY the same body, height and proportions as the attached player character (slim, upright, hooded, long torn cloak, longsword), but: the hood is ripped open on one side, the cloak is shorter and shredded into strips, the sword is the same longsword shape but dull grey and chipped (no teal edge), the eyes under the hood are two dark empty holes (no light), the chest rune is a dead grey scar. He looks like the player's mirror, faded to ash.

Using the attached reference sheet (side view facing right), create a horizontal sprite strip. A quick SECOND CUT right after the first, without holding: frame 1 he pulls the sword up from the ground; frame 2 a rising diagonal slash forward; frame 3 the blade high in front, body turned.
Frames 512x512 each, 3 frames placed left to right with no gaps (total 1536x512). Same character, same scale, same proportions, same colors in every frame; pure side view facing RIGHT; the feet stay on the same ground line in every frame. Flat solid magenta (#FF00FF) background. No ground shadow, no text, no frame borders, no motion lines, no slash effects.
```

### I7. Recuperar (2 quadros)
Salvar: `partido_recover_tira.png`
```
STYLE GUIDE — "Ecos do Abismo", a 2D side-scrolling dark fantasy metroidvania.
Mood: ruin, melancholy, mystery, corrupted spirituality. NOT clean medieval fantasy, NOT cartoonish, NOT anime.
Rendering: stylized hand-painted 2D game art, crisp readable silhouette, soft cel-like shading, subtle texture, clean edges suitable for a game sprite. No photorealism, no 3D render look.
Lighting: neutral, even, from upper left. No dramatic background lighting.
Readability over detail. The silhouette must read clearly at small size in pure side view.

Palette (base): cold greys, faded black, aged off-white, dark mineral brown. NO teal anywhere, no glow at all: he is an echo that went out.
THE CHARACTER (keep identical in every image): "the Broken Wanderer", another Echo-Wanderer who lost all his memories and became a husk. EXACTLY the same body, height and proportions as the attached player character (slim, upright, hooded, long torn cloak, longsword), but: the hood is ripped open on one side, the cloak is shorter and shredded into strips, the sword is the same longsword shape but dull grey and chipped (no teal edge), the eyes under the hood are two dark empty holes (no light), the chest rune is a dead grey scar. He looks like the player's mirror, faded to ash.

Using the attached reference sheet (side view facing right), create a horizontal sprite strip. RECOVERY after the attack: frame 1 slumped forward, sword dragging; frame 2 slowly straightening back to guard.
Frames 512x512 each, 2 frames placed left to right with no gaps (total 1024x512). Same character, same scale, same proportions, same colors in every frame; pure side view facing RIGHT; the feet stay on the same ground line in every frame. Flat solid magenta (#FF00FF) background. No ground shadow, no text, no frame borders, no motion lines, no slash effects.
```

### I8. Recuo — dash para trás (3 quadros)
Salvar: `partido_backstep_tira.png`
```
STYLE GUIDE — "Ecos do Abismo", a 2D side-scrolling dark fantasy metroidvania.
Mood: ruin, melancholy, mystery, corrupted spirituality. NOT clean medieval fantasy, NOT cartoonish, NOT anime.
Rendering: stylized hand-painted 2D game art, crisp readable silhouette, soft cel-like shading, subtle texture, clean edges suitable for a game sprite. No photorealism, no 3D render look.
Lighting: neutral, even, from upper left. No dramatic background lighting.
Readability over detail. The silhouette must read clearly at small size in pure side view.

Palette (base): cold greys, faded black, aged off-white, dark mineral brown. NO teal anywhere, no glow at all: he is an echo that went out.
THE CHARACTER (keep identical in every image): "the Broken Wanderer", another Echo-Wanderer who lost all his memories and became a husk. EXACTLY the same body, height and proportions as the attached player character (slim, upright, hooded, long torn cloak, longsword), but: the hood is ripped open on one side, the cloak is shorter and shredded into strips, the sword is the same longsword shape but dull grey and chipped (no teal edge), the eyes under the hood are two dark empty holes (no light), the chest rune is a dead grey scar. He looks like the player's mirror, faded to ash.

Using the attached reference sheet (side view facing right), create a horizontal sprite strip. A quick BACKSTEP DASH away from the enemy in front of him (still facing RIGHT, moving to the left): frame 1 crouch; frame 2 a long low leap backward, cloak streaming forward; frame 3 landing in guard. Add thin grey smoke wisps at the feet (grey, not teal).
Frames 512x512 each, 3 frames placed left to right with no gaps (total 1536x512). Same character, same scale, same proportions, same colors in every frame; pure side view facing RIGHT; the feet stay on the same ground line in every frame. Flat solid magenta (#FF00FF) background. No ground shadow, no text, no frame borders, no motion lines, no slash effects.
```

### I9. Dano (2 quadros)
Salvar: `partido_hurt_tira.png`
```
STYLE GUIDE — "Ecos do Abismo", a 2D side-scrolling dark fantasy metroidvania.
Mood: ruin, melancholy, mystery, corrupted spirituality. NOT clean medieval fantasy, NOT cartoonish, NOT anime.
Rendering: stylized hand-painted 2D game art, crisp readable silhouette, soft cel-like shading, subtle texture, clean edges suitable for a game sprite. No photorealism, no 3D render look.
Lighting: neutral, even, from upper left. No dramatic background lighting.
Readability over detail. The silhouette must read clearly at small size in pure side view.

Palette (base): cold greys, faded black, aged off-white, dark mineral brown. NO teal anywhere, no glow at all: he is an echo that went out.
THE CHARACTER (keep identical in every image): "the Broken Wanderer", another Echo-Wanderer who lost all his memories and became a husk. EXACTLY the same body, height and proportions as the attached player character (slim, upright, hooded, long torn cloak, longsword), but: the hood is ripped open on one side, the cloak is shorter and shredded into strips, the sword is the same longsword shape but dull grey and chipped (no teal edge), the eyes under the hood are two dark empty holes (no light), the chest rune is a dead grey scar. He looks like the player's mirror, faded to ash.

Using the attached reference sheet (side view facing right), create a horizontal sprite strip. Getting HIT: frame 1 the head snaps back, body jolted backward; frame 2 staggering, sword arm out to the side.
Frames 512x512 each, 2 frames placed left to right with no gaps (total 1024x512). Same character, same scale, same proportions, same colors in every frame; pure side view facing RIGHT; the feet stay on the same ground line in every frame. Flat solid magenta (#FF00FF) background. No ground shadow, no text, no frame borders, no motion lines, no slash effects.
```

### I10. Morte (5 quadros)
Salvar: `partido_death_tira.png`
```
STYLE GUIDE — "Ecos do Abismo", a 2D side-scrolling dark fantasy metroidvania.
Mood: ruin, melancholy, mystery, corrupted spirituality. NOT clean medieval fantasy, NOT cartoonish, NOT anime.
Rendering: stylized hand-painted 2D game art, crisp readable silhouette, soft cel-like shading, subtle texture, clean edges suitable for a game sprite. No photorealism, no 3D render look.
Lighting: neutral, even, from upper left. No dramatic background lighting.
Readability over detail. The silhouette must read clearly at small size in pure side view.

Palette (base): cold greys, faded black, aged off-white, dark mineral brown. NO teal anywhere, no glow at all: he is an echo that went out.
THE CHARACTER (keep identical in every image): "the Broken Wanderer", another Echo-Wanderer who lost all his memories and became a husk. EXACTLY the same body, height and proportions as the attached player character (slim, upright, hooded, long torn cloak, longsword), but: the hood is ripped open on one side, the cloak is shorter and shredded into strips, the sword is the same longsword shape but dull grey and chipped (no teal edge), the eyes under the hood are two dark empty holes (no light), the chest rune is a dead grey scar. He looks like the player's mirror, faded to ash.

Using the attached reference sheet (side view facing right), create a horizontal sprite strip. DEATH: he drops to his knees, the sword falls, he collapses forward, and his body breaks into grey ash flakes that drift up (frames 4-5 mostly ash). No teal, no blood.
Frames 512x512 each, 5 frames placed left to right with no gaps (total 2560x512). Same character, same scale, same proportions, same colors in every frame; pure side view facing RIGHT; the feet stay on the same ground line in every frame. Flat solid magenta (#FF00FF) background. No ground shadow, no text, no frame borders, no motion lines, no slash effects.
```

### I11. Atordoado (4 quadros, loop)
Salvar: `partido_atordoado_tira.png`
```
STYLE GUIDE — "Ecos do Abismo", a 2D side-scrolling dark fantasy metroidvania.
Mood: ruin, melancholy, mystery, corrupted spirituality. NOT clean medieval fantasy, NOT cartoonish, NOT anime.
Rendering: stylized hand-painted 2D game art, crisp readable silhouette, soft cel-like shading, subtle texture, clean edges suitable for a game sprite. No photorealism, no 3D render look.
Lighting: neutral, even, from upper left. No dramatic background lighting.
Readability over detail. The silhouette must read clearly at small size in pure side view.

Palette (base): cold greys, faded black, aged off-white, dark mineral brown. NO teal anywhere, no glow at all: he is an echo that went out.
THE CHARACTER (keep identical in every image): "the Broken Wanderer", another Echo-Wanderer who lost all his memories and became a husk. EXACTLY the same body, height and proportions as the attached player character (slim, upright, hooded, long torn cloak, longsword), but: the hood is ripped open on one side, the cloak is shorter and shredded into strips, the sword is the same longsword shape but dull grey and chipped (no teal edge), the eyes under the hood are two dark empty holes (no light), the chest rune is a dead grey scar. He looks like the player's mirror, faded to ash.

Using the attached reference sheet (side view facing right), create a horizontal sprite strip. STUNNED (posture broken), a loop: bent over, sword tip on the ground, swaying, one hand on the knee. Small differences between frames.
Frames 512x512 each, 4 frames placed left to right with no gaps (total 2048x512). Same character, same scale, same proportions, same colors in every frame; pure side view facing RIGHT; the feet stay on the same ground line in every frame. Flat solid magenta (#FF00FF) background. No ground shadow, no text, no frame borders, no motion lines, no slash effects.
```

### I12. Misericórdia — queda (5) e levanta (4)
Salvar: `partido_misericordia_queda_tira.png e partido_misericordia_levanta_tira.png`
```
STYLE GUIDE — "Ecos do Abismo", a 2D side-scrolling dark fantasy metroidvania.
Mood: ruin, melancholy, mystery, corrupted spirituality. NOT clean medieval fantasy, NOT cartoonish, NOT anime.
Rendering: stylized hand-painted 2D game art, crisp readable silhouette, soft cel-like shading, subtle texture, clean edges suitable for a game sprite. No photorealism, no 3D render look.
Lighting: neutral, even, from upper left. No dramatic background lighting.
Readability over detail. The silhouette must read clearly at small size in pure side view.

Palette (base): cold greys, faded black, aged off-white, dark mineral brown. NO teal anywhere, no glow at all: he is an echo that went out.
THE CHARACTER (keep identical in every image): "the Broken Wanderer", another Echo-Wanderer who lost all his memories and became a husk. EXACTLY the same body, height and proportions as the attached player character (slim, upright, hooded, long torn cloak, longsword), but: the hood is ripped open on one side, the cloak is shorter and shredded into strips, the sword is the same longsword shape but dull grey and chipped (no teal edge), the eyes under the hood are two dark empty holes (no light), the chest rune is a dead grey scar. He looks like the player's mirror, faded to ash.

Using the attached reference sheet (side view facing right), create a horizontal sprite strip. FIRST STRIP (5 frames): receiving a finishing blow from someone in front of him (not drawn): jolted, run through, thrown back and falling flat on his back. Then make a SECOND STRIP of 4 frames: getting up from the ground to his feet, slow and broken.
Frames 512x512 each, 5 frames placed left to right with no gaps (total 2560x512). Same character, same scale, same proportions, same colors in every frame; pure side view facing RIGHT; the feet stay on the same ground line in every frame. Flat solid magenta (#FF00FF) background. No ground shadow, no text, no frame borders, no motion lines, no slash effects.
```

---

## Lanterneiro Oco (L1–L11)
Comportamento: `inimigos_vila.md` 2. Anexe a referência aprovada (`lanterneiro_referencia_01.png`) a partir do L2. O
**aviso do arremesso** é a lanterna ficando mais forte: tem que se ver de longe. A fuga usa a tira de andar tocada ao
contrário (não precisa de outra).

### L1. Folha de referência (FAÇA PRIMEIRO)
Salvar: `lanterneiro_referencia_01.png`
```
STYLE GUIDE — "Ecos do Abismo", a 2D side-scrolling dark fantasy metroidvania.
Mood: ruin, melancholy, mystery, corrupted spirituality. NOT clean medieval fantasy, NOT cartoonish, NOT anime.
Rendering: stylized hand-painted 2D game art, crisp readable silhouette, soft cel-like shading, subtle texture, clean edges suitable for a game sprite. No photorealism, no 3D render look.
Lighting: neutral, even, from upper left. No dramatic background lighting.
Readability over detail. The silhouette must read clearly at small size in pure side view.

Palette (base): cold greys, faded black, aged off-white, dark mineral brown. Accent: igneous orange ONLY for the flame inside the lantern and its glass. No teal.
THE CHARACTER (keep identical in every image): "the Hollow Lantern-Bearer", a broken echo who still carries the vigil lantern of his old house. Hunched and slow, bent almost double, thin legs, a long ragged dark coat with a hood pulled low (no face visible, only darkness), a wide brimmed rain cape on the shoulders. In his LEFT hand, held forward on a short iron pole, an old iron vigil lantern with a warm orange flame; hanging from his belt, three or four small corked clay flasks of oil. Shorter than the player, about 4 heads tall.

Create a 2D game character reference sheet of "the Hollow Lantern-Bearer". Show the SAME character three times, same scale, feet on the same baseline: 1) pure side view facing RIGHT, lantern held forward; 2) the same pose as a flat dark silhouette (lantern included); 3) three-quarter view facing right.
Canvas 1536x512, character about 300 px tall. Flat solid magenta (#FF00FF) background. No ground shadow, no text, no labels, no borders.
```

### L2. Andar (6 quadros, loop)
Salvar: `lanterneiro_walk_tira.png`
```
STYLE GUIDE — "Ecos do Abismo", a 2D side-scrolling dark fantasy metroidvania.
Mood: ruin, melancholy, mystery, corrupted spirituality. NOT clean medieval fantasy, NOT cartoonish, NOT anime.
Rendering: stylized hand-painted 2D game art, crisp readable silhouette, soft cel-like shading, subtle texture, clean edges suitable for a game sprite. No photorealism, no 3D render look.
Lighting: neutral, even, from upper left. No dramatic background lighting.
Readability over detail. The silhouette must read clearly at small size in pure side view.

Palette (base): cold greys, faded black, aged off-white, dark mineral brown. Accent: igneous orange ONLY for the flame inside the lantern and its glass. No teal.
THE CHARACTER (keep identical in every image): "the Hollow Lantern-Bearer", a broken echo who still carries the vigil lantern of his old house. Hunched and slow, bent almost double, thin legs, a long ragged dark coat with a hood pulled low (no face visible, only darkness), a wide brimmed rain cape on the shoulders. In his LEFT hand, held forward on a short iron pole, an old iron vigil lantern with a warm orange flame; hanging from his belt, three or four small corked clay flasks of oil. Shorter than the player, about 4 heads tall.

Using the attached reference sheet (side view facing right), create a horizontal sprite strip. A slow, shuffling WALK loop, bent over, the lantern swinging gently on its pole, the flasks bouncing at the belt.
Frames 512x512 each, 6 frames placed left to right with no gaps (total 3072x512). Same character, same scale, same proportions, same colors in every frame; pure side view facing RIGHT; the feet stay on the same ground line in every frame. Flat solid magenta (#FF00FF) background. No ground shadow, no text, no frame borders, no motion lines, no slash effects.
```

### L3. Aviso do arremesso (3 quadros) ⭐
Salvar: `lanterneiro_throw_windup_tira.png`
```
STYLE GUIDE — "Ecos do Abismo", a 2D side-scrolling dark fantasy metroidvania.
Mood: ruin, melancholy, mystery, corrupted spirituality. NOT clean medieval fantasy, NOT cartoonish, NOT anime.
Rendering: stylized hand-painted 2D game art, crisp readable silhouette, soft cel-like shading, subtle texture, clean edges suitable for a game sprite. No photorealism, no 3D render look.
Lighting: neutral, even, from upper left. No dramatic background lighting.
Readability over detail. The silhouette must read clearly at small size in pure side view.

Palette (base): cold greys, faded black, aged off-white, dark mineral brown. Accent: igneous orange ONLY for the flame inside the lantern and its glass. No teal.
THE CHARACTER (keep identical in every image): "the Hollow Lantern-Bearer", a broken echo who still carries the vigil lantern of his old house. Hunched and slow, bent almost double, thin legs, a long ragged dark coat with a hood pulled low (no face visible, only darkness), a wide brimmed rain cape on the shoulders. In his LEFT hand, held forward on a short iron pole, an old iron vigil lantern with a warm orange flame; hanging from his belt, three or four small corked clay flasks of oil. Shorter than the player, about 4 heads tall.

Using the attached reference sheet (side view facing right), create a horizontal sprite strip. The WIND-UP of a throw: frame 1 he lifts the lantern high and its orange flame flares brighter; frame 2 his right hand takes a clay flask from the belt and holds it to the lantern (the wick catches fire); frame 3 the right arm pulled far back with the burning flask, the lantern blazing.
Frames 512x512 each, 3 frames placed left to right with no gaps (total 1536x512). Same character, same scale, same proportions, same colors in every frame; pure side view facing RIGHT; the feet stay on the same ground line in every frame. Flat solid magenta (#FF00FF) background. No ground shadow, no text, no frame borders, no motion lines, no slash effects.
```

### L4. Arremesso (3 quadros)
Salvar: `lanterneiro_throw_tira.png`
```
STYLE GUIDE — "Ecos do Abismo", a 2D side-scrolling dark fantasy metroidvania.
Mood: ruin, melancholy, mystery, corrupted spirituality. NOT clean medieval fantasy, NOT cartoonish, NOT anime.
Rendering: stylized hand-painted 2D game art, crisp readable silhouette, soft cel-like shading, subtle texture, clean edges suitable for a game sprite. No photorealism, no 3D render look.
Lighting: neutral, even, from upper left. No dramatic background lighting.
Readability over detail. The silhouette must read clearly at small size in pure side view.

Palette (base): cold greys, faded black, aged off-white, dark mineral brown. Accent: igneous orange ONLY for the flame inside the lantern and its glass. No teal.
THE CHARACTER (keep identical in every image): "the Hollow Lantern-Bearer", a broken echo who still carries the vigil lantern of his old house. Hunched and slow, bent almost double, thin legs, a long ragged dark coat with a hood pulled low (no face visible, only darkness), a wide brimmed rain cape on the shoulders. In his LEFT hand, held forward on a short iron pole, an old iron vigil lantern with a warm orange flame; hanging from his belt, three or four small corked clay flasks of oil. Shorter than the player, about 4 heads tall.

Using the attached reference sheet (side view facing right), create a horizontal sprite strip. The THROW: frame 1 the arm whips forward and up; frame 2 the hand opens high in front (the flask has left, not drawn); frame 3 follow-through, body bent forward.
Frames 512x512 each, 3 frames placed left to right with no gaps (total 1536x512). Same character, same scale, same proportions, same colors in every frame; pure side view facing RIGHT; the feet stay on the same ground line in every frame. Flat solid magenta (#FF00FF) background. No ground shadow, no text, no frame borders, no motion lines, no slash effects.
```

### L5. Golpe de lanterna — aviso (2 quadros)
Salvar: `lanterneiro_swing_windup_tira.png`
```
STYLE GUIDE — "Ecos do Abismo", a 2D side-scrolling dark fantasy metroidvania.
Mood: ruin, melancholy, mystery, corrupted spirituality. NOT clean medieval fantasy, NOT cartoonish, NOT anime.
Rendering: stylized hand-painted 2D game art, crisp readable silhouette, soft cel-like shading, subtle texture, clean edges suitable for a game sprite. No photorealism, no 3D render look.
Lighting: neutral, even, from upper left. No dramatic background lighting.
Readability over detail. The silhouette must read clearly at small size in pure side view.

Palette (base): cold greys, faded black, aged off-white, dark mineral brown. Accent: igneous orange ONLY for the flame inside the lantern and its glass. No teal.
THE CHARACTER (keep identical in every image): "the Hollow Lantern-Bearer", a broken echo who still carries the vigil lantern of his old house. Hunched and slow, bent almost double, thin legs, a long ragged dark coat with a hood pulled low (no face visible, only darkness), a wide brimmed rain cape on the shoulders. In his LEFT hand, held forward on a short iron pole, an old iron vigil lantern with a warm orange flame; hanging from his belt, three or four small corked clay flasks of oil. Shorter than the player, about 4 heads tall.

Using the attached reference sheet (side view facing right), create a horizontal sprite strip. A weak desperate swing: frame 1 he pulls the lantern pole back over his shoulder; frame 2 holds it there, trembling.
Frames 512x512 each, 2 frames placed left to right with no gaps (total 1024x512). Same character, same scale, same proportions, same colors in every frame; pure side view facing RIGHT; the feet stay on the same ground line in every frame. Flat solid magenta (#FF00FF) background. No ground shadow, no text, no frame borders, no motion lines, no slash effects.
```

### L6. Golpe de lanterna (3 quadros)
Salvar: `lanterneiro_swing_tira.png`
```
STYLE GUIDE — "Ecos do Abismo", a 2D side-scrolling dark fantasy metroidvania.
Mood: ruin, melancholy, mystery, corrupted spirituality. NOT clean medieval fantasy, NOT cartoonish, NOT anime.
Rendering: stylized hand-painted 2D game art, crisp readable silhouette, soft cel-like shading, subtle texture, clean edges suitable for a game sprite. No photorealism, no 3D render look.
Lighting: neutral, even, from upper left. No dramatic background lighting.
Readability over detail. The silhouette must read clearly at small size in pure side view.

Palette (base): cold greys, faded black, aged off-white, dark mineral brown. Accent: igneous orange ONLY for the flame inside the lantern and its glass. No teal.
THE CHARACTER (keep identical in every image): "the Hollow Lantern-Bearer", a broken echo who still carries the vigil lantern of his old house. Hunched and slow, bent almost double, thin legs, a long ragged dark coat with a hood pulled low (no face visible, only darkness), a wide brimmed rain cape on the shoulders. In his LEFT hand, held forward on a short iron pole, an old iron vigil lantern with a warm orange flame; hanging from his belt, three or four small corked clay flasks of oil. Shorter than the player, about 4 heads tall.

Using the attached reference sheet (side view facing right), create a horizontal sprite strip. The lantern pole SWINGS forward in a short low arc: frame 1 halfway; frame 2 lantern fully forward at chest height, sparks of orange; frame 3 he stumbles after it.
Frames 512x512 each, 3 frames placed left to right with no gaps (total 1536x512). Same character, same scale, same proportions, same colors in every frame; pure side view facing RIGHT; the feet stay on the same ground line in every frame. Flat solid magenta (#FF00FF) background. No ground shadow, no text, no frame borders, no motion lines, no slash effects.
```

### L7. Recuperar (2 quadros)
Salvar: `lanterneiro_recover_tira.png`
```
STYLE GUIDE — "Ecos do Abismo", a 2D side-scrolling dark fantasy metroidvania.
Mood: ruin, melancholy, mystery, corrupted spirituality. NOT clean medieval fantasy, NOT cartoonish, NOT anime.
Rendering: stylized hand-painted 2D game art, crisp readable silhouette, soft cel-like shading, subtle texture, clean edges suitable for a game sprite. No photorealism, no 3D render look.
Lighting: neutral, even, from upper left. No dramatic background lighting.
Readability over detail. The silhouette must read clearly at small size in pure side view.

Palette (base): cold greys, faded black, aged off-white, dark mineral brown. Accent: igneous orange ONLY for the flame inside the lantern and its glass. No teal.
THE CHARACTER (keep identical in every image): "the Hollow Lantern-Bearer", a broken echo who still carries the vigil lantern of his old house. Hunched and slow, bent almost double, thin legs, a long ragged dark coat with a hood pulled low (no face visible, only darkness), a wide brimmed rain cape on the shoulders. In his LEFT hand, held forward on a short iron pole, an old iron vigil lantern with a warm orange flame; hanging from his belt, three or four small corked clay flasks of oil. Shorter than the player, about 4 heads tall.

Using the attached reference sheet (side view facing right), create a horizontal sprite strip. RECOVERY: frame 1 off-balance, lantern hanging low; frame 2 back to the hunched stance.
Frames 512x512 each, 2 frames placed left to right with no gaps (total 1024x512). Same character, same scale, same proportions, same colors in every frame; pure side view facing RIGHT; the feet stay on the same ground line in every frame. Flat solid magenta (#FF00FF) background. No ground shadow, no text, no frame borders, no motion lines, no slash effects.
```

### L8. Dano (2 quadros)
Salvar: `lanterneiro_hurt_tira.png`
```
STYLE GUIDE — "Ecos do Abismo", a 2D side-scrolling dark fantasy metroidvania.
Mood: ruin, melancholy, mystery, corrupted spirituality. NOT clean medieval fantasy, NOT cartoonish, NOT anime.
Rendering: stylized hand-painted 2D game art, crisp readable silhouette, soft cel-like shading, subtle texture, clean edges suitable for a game sprite. No photorealism, no 3D render look.
Lighting: neutral, even, from upper left. No dramatic background lighting.
Readability over detail. The silhouette must read clearly at small size in pure side view.

Palette (base): cold greys, faded black, aged off-white, dark mineral brown. Accent: igneous orange ONLY for the flame inside the lantern and its glass. No teal.
THE CHARACTER (keep identical in every image): "the Hollow Lantern-Bearer", a broken echo who still carries the vigil lantern of his old house. Hunched and slow, bent almost double, thin legs, a long ragged dark coat with a hood pulled low (no face visible, only darkness), a wide brimmed rain cape on the shoulders. In his LEFT hand, held forward on a short iron pole, an old iron vigil lantern with a warm orange flame; hanging from his belt, three or four small corked clay flasks of oil. Shorter than the player, about 4 heads tall.

Using the attached reference sheet (side view facing right), create a horizontal sprite strip. Getting HIT: frame 1 jolted backward, the lantern swinging wildly; frame 2 cowering, lantern pulled close to the chest.
Frames 512x512 each, 2 frames placed left to right with no gaps (total 1024x512). Same character, same scale, same proportions, same colors in every frame; pure side view facing RIGHT; the feet stay on the same ground line in every frame. Flat solid magenta (#FF00FF) background. No ground shadow, no text, no frame borders, no motion lines, no slash effects.
```

### L9. Morte (5 quadros)
Salvar: `lanterneiro_death_tira.png`
```
STYLE GUIDE — "Ecos do Abismo", a 2D side-scrolling dark fantasy metroidvania.
Mood: ruin, melancholy, mystery, corrupted spirituality. NOT clean medieval fantasy, NOT cartoonish, NOT anime.
Rendering: stylized hand-painted 2D game art, crisp readable silhouette, soft cel-like shading, subtle texture, clean edges suitable for a game sprite. No photorealism, no 3D render look.
Lighting: neutral, even, from upper left. No dramatic background lighting.
Readability over detail. The silhouette must read clearly at small size in pure side view.

Palette (base): cold greys, faded black, aged off-white, dark mineral brown. Accent: igneous orange ONLY for the flame inside the lantern and its glass. No teal.
THE CHARACTER (keep identical in every image): "the Hollow Lantern-Bearer", a broken echo who still carries the vigil lantern of his old house. Hunched and slow, bent almost double, thin legs, a long ragged dark coat with a hood pulled low (no face visible, only darkness), a wide brimmed rain cape on the shoulders. In his LEFT hand, held forward on a short iron pole, an old iron vigil lantern with a warm orange flame; hanging from his belt, three or four small corked clay flasks of oil. Shorter than the player, about 4 heads tall.

Using the attached reference sheet (side view facing right), create a horizontal sprite strip. DEATH: he sinks to his knees, the lantern is set down on the ground in front of him, still lit; his body breaks into grey ash; in the last frame only the lantern remains on the ground, its flame going out.
Frames 512x512 each, 5 frames placed left to right with no gaps (total 2560x512). Same character, same scale, same proportions, same colors in every frame; pure side view facing RIGHT; the feet stay on the same ground line in every frame. Flat solid magenta (#FF00FF) background. No ground shadow, no text, no frame borders, no motion lines, no slash effects.
```

### L10. Atordoado (4 quadros, loop)
Salvar: `lanterneiro_atordoado_tira.png`
```
STYLE GUIDE — "Ecos do Abismo", a 2D side-scrolling dark fantasy metroidvania.
Mood: ruin, melancholy, mystery, corrupted spirituality. NOT clean medieval fantasy, NOT cartoonish, NOT anime.
Rendering: stylized hand-painted 2D game art, crisp readable silhouette, soft cel-like shading, subtle texture, clean edges suitable for a game sprite. No photorealism, no 3D render look.
Lighting: neutral, even, from upper left. No dramatic background lighting.
Readability over detail. The silhouette must read clearly at small size in pure side view.

Palette (base): cold greys, faded black, aged off-white, dark mineral brown. Accent: igneous orange ONLY for the flame inside the lantern and its glass. No teal.
THE CHARACTER (keep identical in every image): "the Hollow Lantern-Bearer", a broken echo who still carries the vigil lantern of his old house. Hunched and slow, bent almost double, thin legs, a long ragged dark coat with a hood pulled low (no face visible, only darkness), a wide brimmed rain cape on the shoulders. In his LEFT hand, held forward on a short iron pole, an old iron vigil lantern with a warm orange flame; hanging from his belt, three or four small corked clay flasks of oil. Shorter than the player, about 4 heads tall.

Using the attached reference sheet (side view facing right), create a horizontal sprite strip. STUNNED loop: sitting back on his heels, the lantern hanging limp, head lolling. Small differences between frames.
Frames 512x512 each, 4 frames placed left to right with no gaps (total 2048x512). Same character, same scale, same proportions, same colors in every frame; pure side view facing RIGHT; the feet stay on the same ground line in every frame. Flat solid magenta (#FF00FF) background. No ground shadow, no text, no frame borders, no motion lines, no slash effects.
```

### L11. Misericórdia — queda (5) e levanta (4)
Salvar: `lanterneiro_misericordia_queda_tira.png e lanterneiro_misericordia_levanta_tira.png`
```
STYLE GUIDE — "Ecos do Abismo", a 2D side-scrolling dark fantasy metroidvania.
Mood: ruin, melancholy, mystery, corrupted spirituality. NOT clean medieval fantasy, NOT cartoonish, NOT anime.
Rendering: stylized hand-painted 2D game art, crisp readable silhouette, soft cel-like shading, subtle texture, clean edges suitable for a game sprite. No photorealism, no 3D render look.
Lighting: neutral, even, from upper left. No dramatic background lighting.
Readability over detail. The silhouette must read clearly at small size in pure side view.

Palette (base): cold greys, faded black, aged off-white, dark mineral brown. Accent: igneous orange ONLY for the flame inside the lantern and its glass. No teal.
THE CHARACTER (keep identical in every image): "the Hollow Lantern-Bearer", a broken echo who still carries the vigil lantern of his old house. Hunched and slow, bent almost double, thin legs, a long ragged dark coat with a hood pulled low (no face visible, only darkness), a wide brimmed rain cape on the shoulders. In his LEFT hand, held forward on a short iron pole, an old iron vigil lantern with a warm orange flame; hanging from his belt, three or four small corked clay flasks of oil. Shorter than the player, about 4 heads tall.

Using the attached reference sheet (side view facing right), create a horizontal sprite strip. FIRST STRIP (5 frames): receiving a finishing blow from someone in front of him (not drawn): jolted, falling on his back, the lantern rolling away. SECOND STRIP of 4 frames: crawling to the lantern and getting up with it.
Frames 512x512 each, 5 frames placed left to right with no gaps (total 2560x512). Same character, same scale, same proportions, same colors in every frame; pure side view facing RIGHT; the feet stay on the same ground line in every frame. Flat solid magenta (#FF00FF) background. No ground shadow, no text, no frame borders, no motion lines, no slash effects.
```

### L12. Efeitos: frasco, quebra e fogo no chão
Salvar: `vila_frasco_vfx.png`
```
STYLE GUIDE — "Ecos do Abismo", a 2D side-scrolling dark fantasy metroidvania.
Mood: ruin, melancholy, mystery, corrupted spirituality. NOT clean medieval fantasy, NOT cartoonish, NOT anime.
Rendering: stylized hand-painted 2D game art, crisp readable silhouette, soft cel-like shading, subtle texture, clean edges suitable for a game sprite. No photorealism, no 3D render look.
Lighting: neutral, even, from upper left. No dramatic background lighting.
Readability over detail. The silhouette must read clearly at small size in pure side view.

Palette: dark red-brown clay, igneous orange and yellow fire, a little black smoke. Nothing else.

A sprite sheet with THREE separate horizontal strips on the magenta background, one above the other with wide gaps:
1) A small corked clay oil flask with a burning rag in its neck, spinning in the air: 4 frames, each 128x128.
2) The flask SHATTERING on the ground: clay shards and a splash of burning oil spreading sideways: 5 frames, each 256x128, the ground line at the bottom of each frame.
3) A strip of FIRE BURNING ON THE GROUND, 2 game tiles wide (about 128 px wide in a 256x128 frame), low licking orange flames and black smoke, a LOOP of 6 frames; the flames stay inside the same width; the ground line at the bottom.
Flat solid magenta (#FF00FF) background. No text, no borders.
```

---

## Carrasco (K1–K20) — mini-chefe
Comportamento: `inimigos_vila.md` 3. Como no Guardião: antecipação longa, golpe curto, recuperação longa; tiras de no
máximo 5 quadros; quadros **640 × 640**. Anexe a referência aprovada (`carrasco_referencia_01.png`) a partir do K2.
Os golpes **laranja** (agarrão, arremesso) são marcados no jogo por um brilho laranja feito em código: não pinte.

### K1. Folha de referência (FAÇA PRIMEIRO)
Salvar: `carrasco_referencia_01.png`
```
STYLE GUIDE — "Ecos do Abismo", a 2D side-scrolling dark fantasy metroidvania.
Mood: ruin, melancholy, mystery, corrupted spirituality. NOT clean medieval fantasy, NOT cartoonish, NOT anime.
Rendering: stylized hand-painted 2D game art, crisp readable silhouette, soft cel-like shading, subtle texture, clean edges suitable for a game sprite. No photorealism, no 3D render look.
Lighting: neutral, even, from upper left. No dramatic background lighting.
Readability over detail. The silhouette must read clearly at small size in pure side view.

Palette (base): faded black, dark mineral brown, cold greys, rusted iron, aged off-white cloth. Accent: a little dull white-gold ONLY on the Conclave lotus seal on his chest strap. No teal, no orange glow.
THE CHARACTER (keep identical in every image): "the Executioner", once a hero, now a hollow husk the Conclave left to guard a cellar. A huge, heavy figure about 1.6 times the height of the player, broad shoulders, thick arms, slightly stooped. A tall pointed executioner's hood of stiff dark cloth with two narrow eye holes (dark inside), a long stained leather apron over a dark tunic, heavy boots, thick iron bracers. A single leather strap crosses his chest with a small white-gold lotus seal. On his RIGHT iron bracer, a small engraved ring of tiny figures, worn almost smooth (subtle, never glowing). Weapon: a long-handled executioner's AXE, the handle as tall as he is, a wide crescent blade of dark iron; a heavy iron CHAIN is fixed to the end of the handle and coiled around his left forearm (he can throw the axe and pull it back by the chain). The silhouette must be unmistakable: pointed hood, wide apron, long axe, coiled chain.

Create a 2D game boss reference sheet of "the Executioner". Show the SAME character three times, same scale, feet on the same baseline: 1) pure side view facing RIGHT, axe resting on the shoulder, chain coiled on the left forearm; 2) the same pose as a flat dark silhouette; 3) three-quarter view facing right.
Canvas 1920x640, character about 560 px tall. Flat solid magenta (#FF00FF) background. No ground shadow, no text, no labels, no borders.
```

### K2. Parado (5 quadros, loop)
Salvar: `carrasco_idle_tira.png`
```
STYLE GUIDE — "Ecos do Abismo", a 2D side-scrolling dark fantasy metroidvania.
Mood: ruin, melancholy, mystery, corrupted spirituality. NOT clean medieval fantasy, NOT cartoonish, NOT anime.
Rendering: stylized hand-painted 2D game art, crisp readable silhouette, soft cel-like shading, subtle texture, clean edges suitable for a game sprite. No photorealism, no 3D render look.
Lighting: neutral, even, from upper left. No dramatic background lighting.
Readability over detail. The silhouette must read clearly at small size in pure side view.

Palette (base): faded black, dark mineral brown, cold greys, rusted iron, aged off-white cloth. Accent: a little dull white-gold ONLY on the Conclave lotus seal on his chest strap. No teal, no orange glow.
THE CHARACTER (keep identical in every image): "the Executioner", once a hero, now a hollow husk the Conclave left to guard a cellar. A huge, heavy figure about 1.6 times the height of the player, broad shoulders, thick arms, slightly stooped. A tall pointed executioner's hood of stiff dark cloth with two narrow eye holes (dark inside), a long stained leather apron over a dark tunic, heavy boots, thick iron bracers. A single leather strap crosses his chest with a small white-gold lotus seal. On his RIGHT iron bracer, a small engraved ring of tiny figures, worn almost smooth (subtle, never glowing). Weapon: a long-handled executioner's AXE, the handle as tall as he is, a wide crescent blade of dark iron; a heavy iron CHAIN is fixed to the end of the handle and coiled around his left forearm (he can throw the axe and pull it back by the chain). The silhouette must be unmistakable: pointed hood, wide apron, long axe, coiled chain.

Using the attached reference sheet (side view facing right), create a horizontal sprite strip. A heavy IDLE loop: slow breathing, axe resting on the shoulder, the chain swaying slightly.
Frames 640x640 each, 5 frames placed left to right with no gaps (total 3200x640). Same character, same scale, same proportions, same colors in every frame; pure side view facing RIGHT; the feet stay on the same ground line in every frame. Flat solid magenta (#FF00FF) background. No ground shadow, no text, no frame borders, no motion lines, no slash effects.
```

### K3. Andar (5 quadros, loop)
Salvar: `carrasco_walk_tira.png`
```
STYLE GUIDE — "Ecos do Abismo", a 2D side-scrolling dark fantasy metroidvania.
Mood: ruin, melancholy, mystery, corrupted spirituality. NOT clean medieval fantasy, NOT cartoonish, NOT anime.
Rendering: stylized hand-painted 2D game art, crisp readable silhouette, soft cel-like shading, subtle texture, clean edges suitable for a game sprite. No photorealism, no 3D render look.
Lighting: neutral, even, from upper left. No dramatic background lighting.
Readability over detail. The silhouette must read clearly at small size in pure side view.

Palette (base): faded black, dark mineral brown, cold greys, rusted iron, aged off-white cloth. Accent: a little dull white-gold ONLY on the Conclave lotus seal on his chest strap. No teal, no orange glow.
THE CHARACTER (keep identical in every image): "the Executioner", once a hero, now a hollow husk the Conclave left to guard a cellar. A huge, heavy figure about 1.6 times the height of the player, broad shoulders, thick arms, slightly stooped. A tall pointed executioner's hood of stiff dark cloth with two narrow eye holes (dark inside), a long stained leather apron over a dark tunic, heavy boots, thick iron bracers. A single leather strap crosses his chest with a small white-gold lotus seal. On his RIGHT iron bracer, a small engraved ring of tiny figures, worn almost smooth (subtle, never glowing). Weapon: a long-handled executioner's AXE, the handle as tall as he is, a wide crescent blade of dark iron; a heavy iron CHAIN is fixed to the end of the handle and coiled around his left forearm (he can throw the axe and pull it back by the chain). The silhouette must be unmistakable: pointed hood, wide apron, long axe, coiled chain.

Using the attached reference sheet (side view facing right), create a horizontal sprite strip. A slow, heavy WALK loop, axe on the shoulder, apron swinging, each step heavy.
Frames 640x640 each, 5 frames placed left to right with no gaps (total 3200x640). Same character, same scale, same proportions, same colors in every frame; pure side view facing RIGHT; the feet stay on the same ground line in every frame. Flat solid magenta (#FF00FF) background. No ground shadow, no text, no frame borders, no motion lines, no slash effects.
```

### K4. Virar (3 quadros)
Salvar: `carrasco_turn_tira.png`
```
STYLE GUIDE — "Ecos do Abismo", a 2D side-scrolling dark fantasy metroidvania.
Mood: ruin, melancholy, mystery, corrupted spirituality. NOT clean medieval fantasy, NOT cartoonish, NOT anime.
Rendering: stylized hand-painted 2D game art, crisp readable silhouette, soft cel-like shading, subtle texture, clean edges suitable for a game sprite. No photorealism, no 3D render look.
Lighting: neutral, even, from upper left. No dramatic background lighting.
Readability over detail. The silhouette must read clearly at small size in pure side view.

Palette (base): faded black, dark mineral brown, cold greys, rusted iron, aged off-white cloth. Accent: a little dull white-gold ONLY on the Conclave lotus seal on his chest strap. No teal, no orange glow.
THE CHARACTER (keep identical in every image): "the Executioner", once a hero, now a hollow husk the Conclave left to guard a cellar. A huge, heavy figure about 1.6 times the height of the player, broad shoulders, thick arms, slightly stooped. A tall pointed executioner's hood of stiff dark cloth with two narrow eye holes (dark inside), a long stained leather apron over a dark tunic, heavy boots, thick iron bracers. A single leather strap crosses his chest with a small white-gold lotus seal. On his RIGHT iron bracer, a small engraved ring of tiny figures, worn almost smooth (subtle, never glowing). Weapon: a long-handled executioner's AXE, the handle as tall as he is, a wide crescent blade of dark iron; a heavy iron CHAIN is fixed to the end of the handle and coiled around his left forearm (he can throw the axe and pull it back by the chain). The silhouette must be unmistakable: pointed hood, wide apron, long axe, coiled chain.

Using the attached reference sheet (side view facing right), create a horizontal sprite strip. TURNING AROUND from facing RIGHT to facing LEFT: frame 1 starting to turn, frame 2 seen from the front, frame 3 facing left.
Frames 640x640 each, 3 frames placed left to right with no gaps (total 1920x640). Same character, same scale, same proportions, same colors in every frame; pure side view facing RIGHT; the feet stay on the same ground line in every frame. Flat solid magenta (#FF00FF) background. No ground shadow, no text, no frame borders, no motion lines, no slash effects.
```

### K5. Machado por cima — levantar (4 quadros) ⭐
Salvar: `carrasco_overhead_windup_tira.png`
```
STYLE GUIDE — "Ecos do Abismo", a 2D side-scrolling dark fantasy metroidvania.
Mood: ruin, melancholy, mystery, corrupted spirituality. NOT clean medieval fantasy, NOT cartoonish, NOT anime.
Rendering: stylized hand-painted 2D game art, crisp readable silhouette, soft cel-like shading, subtle texture, clean edges suitable for a game sprite. No photorealism, no 3D render look.
Lighting: neutral, even, from upper left. No dramatic background lighting.
Readability over detail. The silhouette must read clearly at small size in pure side view.

Palette (base): faded black, dark mineral brown, cold greys, rusted iron, aged off-white cloth. Accent: a little dull white-gold ONLY on the Conclave lotus seal on his chest strap. No teal, no orange glow.
THE CHARACTER (keep identical in every image): "the Executioner", once a hero, now a hollow husk the Conclave left to guard a cellar. A huge, heavy figure about 1.6 times the height of the player, broad shoulders, thick arms, slightly stooped. A tall pointed executioner's hood of stiff dark cloth with two narrow eye holes (dark inside), a long stained leather apron over a dark tunic, heavy boots, thick iron bracers. A single leather strap crosses his chest with a small white-gold lotus seal. On his RIGHT iron bracer, a small engraved ring of tiny figures, worn almost smooth (subtle, never glowing). Weapon: a long-handled executioner's AXE, the handle as tall as he is, a wide crescent blade of dark iron; a heavy iron CHAIN is fixed to the end of the handle and coiled around his left forearm (he can throw the axe and pull it back by the chain). The silhouette must be unmistakable: pointed hood, wide apron, long axe, coiled chain.

Using the attached reference sheet (side view facing right), create a horizontal sprite strip. The WIND-UP of an overhead axe chop: he lifts the axe with both hands high above the hood, the blade behind his back, body arched, the chain hanging.
Frames 640x640 each, 4 frames placed left to right with no gaps (total 2560x640). Same character, same scale, same proportions, same colors in every frame; pure side view facing RIGHT; the feet stay on the same ground line in every frame. Flat solid magenta (#FF00FF) background. No ground shadow, no text, no frame borders, no motion lines, no slash effects.
```

### K6. Machado por cima — segurar (2 quadros, loop) ⭐
Salvar: `carrasco_overhead_hold_tira.png`
```
STYLE GUIDE — "Ecos do Abismo", a 2D side-scrolling dark fantasy metroidvania.
Mood: ruin, melancholy, mystery, corrupted spirituality. NOT clean medieval fantasy, NOT cartoonish, NOT anime.
Rendering: stylized hand-painted 2D game art, crisp readable silhouette, soft cel-like shading, subtle texture, clean edges suitable for a game sprite. No photorealism, no 3D render look.
Lighting: neutral, even, from upper left. No dramatic background lighting.
Readability over detail. The silhouette must read clearly at small size in pure side view.

Palette (base): faded black, dark mineral brown, cold greys, rusted iron, aged off-white cloth. Accent: a little dull white-gold ONLY on the Conclave lotus seal on his chest strap. No teal, no orange glow.
THE CHARACTER (keep identical in every image): "the Executioner", once a hero, now a hollow husk the Conclave left to guard a cellar. A huge, heavy figure about 1.6 times the height of the player, broad shoulders, thick arms, slightly stooped. A tall pointed executioner's hood of stiff dark cloth with two narrow eye holes (dark inside), a long stained leather apron over a dark tunic, heavy boots, thick iron bracers. A single leather strap crosses his chest with a small white-gold lotus seal. On his RIGHT iron bracer, a small engraved ring of tiny figures, worn almost smooth (subtle, never glowing). Weapon: a long-handled executioner's AXE, the handle as tall as he is, a wide crescent blade of dark iron; a heavy iron CHAIN is fixed to the end of the handle and coiled around his left forearm (he can throw the axe and pull it back by the chain). The silhouette must be unmistakable: pointed hood, wide apron, long axe, coiled chain.

Using the attached reference sheet (side view facing right), create a horizontal sprite strip. HOLDING the raised axe (same as the last wind-up frame), two almost identical frames, the arms trembling with the weight.
Frames 640x640 each, 2 frames placed left to right with no gaps (total 1280x640). Same character, same scale, same proportions, same colors in every frame; pure side view facing RIGHT; the feet stay on the same ground line in every frame. Flat solid magenta (#FF00FF) background. No ground shadow, no text, no frame borders, no motion lines, no slash effects.
```

### K7. Machado por cima — golpe que afunda (4 quadros)
Salvar: `carrasco_overhead_strike_tira.png`
```
STYLE GUIDE — "Ecos do Abismo", a 2D side-scrolling dark fantasy metroidvania.
Mood: ruin, melancholy, mystery, corrupted spirituality. NOT clean medieval fantasy, NOT cartoonish, NOT anime.
Rendering: stylized hand-painted 2D game art, crisp readable silhouette, soft cel-like shading, subtle texture, clean edges suitable for a game sprite. No photorealism, no 3D render look.
Lighting: neutral, even, from upper left. No dramatic background lighting.
Readability over detail. The silhouette must read clearly at small size in pure side view.

Palette (base): faded black, dark mineral brown, cold greys, rusted iron, aged off-white cloth. Accent: a little dull white-gold ONLY on the Conclave lotus seal on his chest strap. No teal, no orange glow.
THE CHARACTER (keep identical in every image): "the Executioner", once a hero, now a hollow husk the Conclave left to guard a cellar. A huge, heavy figure about 1.6 times the height of the player, broad shoulders, thick arms, slightly stooped. A tall pointed executioner's hood of stiff dark cloth with two narrow eye holes (dark inside), a long stained leather apron over a dark tunic, heavy boots, thick iron bracers. A single leather strap crosses his chest with a small white-gold lotus seal. On his RIGHT iron bracer, a small engraved ring of tiny figures, worn almost smooth (subtle, never glowing). Weapon: a long-handled executioner's AXE, the handle as tall as he is, a wide crescent blade of dark iron; a heavy iron CHAIN is fixed to the end of the handle and coiled around his left forearm (he can throw the axe and pull it back by the chain). The silhouette must be unmistakable: pointed hood, wide apron, long axe, coiled chain.

Using the attached reference sheet (side view facing right), create a horizontal sprite strip. The axe COMES DOWN and SINKS into the ground in front of him: frame 1 halfway down; frame 2 impact, the blade buried in the ground, stones and dust bursting up; frame 3 he leans on the handle; frame 4 still stuck.
Frames 640x640 each, 4 frames placed left to right with no gaps (total 2560x640). Same character, same scale, same proportions, same colors in every frame; pure side view facing RIGHT; the feet stay on the same ground line in every frame. Flat solid magenta (#FF00FF) background. No ground shadow, no text, no frame borders, no motion lines, no slash effects.
```

### K8. Machado — arrancar do chão (3 quadros)
Salvar: `carrasco_overhead_pull_tira.png`
```
STYLE GUIDE — "Ecos do Abismo", a 2D side-scrolling dark fantasy metroidvania.
Mood: ruin, melancholy, mystery, corrupted spirituality. NOT clean medieval fantasy, NOT cartoonish, NOT anime.
Rendering: stylized hand-painted 2D game art, crisp readable silhouette, soft cel-like shading, subtle texture, clean edges suitable for a game sprite. No photorealism, no 3D render look.
Lighting: neutral, even, from upper left. No dramatic background lighting.
Readability over detail. The silhouette must read clearly at small size in pure side view.

Palette (base): faded black, dark mineral brown, cold greys, rusted iron, aged off-white cloth. Accent: a little dull white-gold ONLY on the Conclave lotus seal on his chest strap. No teal, no orange glow.
THE CHARACTER (keep identical in every image): "the Executioner", once a hero, now a hollow husk the Conclave left to guard a cellar. A huge, heavy figure about 1.6 times the height of the player, broad shoulders, thick arms, slightly stooped. A tall pointed executioner's hood of stiff dark cloth with two narrow eye holes (dark inside), a long stained leather apron over a dark tunic, heavy boots, thick iron bracers. A single leather strap crosses his chest with a small white-gold lotus seal. On his RIGHT iron bracer, a small engraved ring of tiny figures, worn almost smooth (subtle, never glowing). Weapon: a long-handled executioner's AXE, the handle as tall as he is, a wide crescent blade of dark iron; a heavy iron CHAIN is fixed to the end of the handle and coiled around his left forearm (he can throw the axe and pull it back by the chain). The silhouette must be unmistakable: pointed hood, wide apron, long axe, coiled chain.

Using the attached reference sheet (side view facing right), create a horizontal sprite strip. Pulling the stuck axe OUT of the ground with effort, then back on the shoulder.
Frames 640x640 each, 3 frames placed left to right with no gaps (total 1920x640). Same character, same scale, same proportions, same colors in every frame; pure side view facing RIGHT; the feet stay on the same ground line in every frame. Flat solid magenta (#FF00FF) background. No ground shadow, no text, no frame borders, no motion lines, no slash effects.
```

### K9. Varredura — aviso curtíssimo (2 quadros) ⭐
Salvar: `carrasco_sweep_windup_tira.png`
```
STYLE GUIDE — "Ecos do Abismo", a 2D side-scrolling dark fantasy metroidvania.
Mood: ruin, melancholy, mystery, corrupted spirituality. NOT clean medieval fantasy, NOT cartoonish, NOT anime.
Rendering: stylized hand-painted 2D game art, crisp readable silhouette, soft cel-like shading, subtle texture, clean edges suitable for a game sprite. No photorealism, no 3D render look.
Lighting: neutral, even, from upper left. No dramatic background lighting.
Readability over detail. The silhouette must read clearly at small size in pure side view.

Palette (base): faded black, dark mineral brown, cold greys, rusted iron, aged off-white cloth. Accent: a little dull white-gold ONLY on the Conclave lotus seal on his chest strap. No teal, no orange glow.
THE CHARACTER (keep identical in every image): "the Executioner", once a hero, now a hollow husk the Conclave left to guard a cellar. A huge, heavy figure about 1.6 times the height of the player, broad shoulders, thick arms, slightly stooped. A tall pointed executioner's hood of stiff dark cloth with two narrow eye holes (dark inside), a long stained leather apron over a dark tunic, heavy boots, thick iron bracers. A single leather strap crosses his chest with a small white-gold lotus seal. On his RIGHT iron bracer, a small engraved ring of tiny figures, worn almost smooth (subtle, never glowing). Weapon: a long-handled executioner's AXE, the handle as tall as he is, a wide crescent blade of dark iron; a heavy iron CHAIN is fixed to the end of the handle and coiled around his left forearm (he can throw the axe and pull it back by the chain). The silhouette must be unmistakable: pointed hood, wide apron, long axe, coiled chain.

Using the attached reference sheet (side view facing right), create a horizontal sprite strip. A very short WIND-UP of a low sweep: frame 1 he drops low on bent knees, axe held low behind him near the ground; frame 2 the body twisted, ready to whip.
Frames 640x640 each, 2 frames placed left to right with no gaps (total 1280x640). Same character, same scale, same proportions, same colors in every frame; pure side view facing RIGHT; the feet stay on the same ground line in every frame. Flat solid magenta (#FF00FF) background. No ground shadow, no text, no frame borders, no motion lines, no slash effects.
```

### K10. Varredura (4 quadros)
Salvar: `carrasco_sweep_tira.png`
```
STYLE GUIDE — "Ecos do Abismo", a 2D side-scrolling dark fantasy metroidvania.
Mood: ruin, melancholy, mystery, corrupted spirituality. NOT clean medieval fantasy, NOT cartoonish, NOT anime.
Rendering: stylized hand-painted 2D game art, crisp readable silhouette, soft cel-like shading, subtle texture, clean edges suitable for a game sprite. No photorealism, no 3D render look.
Lighting: neutral, even, from upper left. No dramatic background lighting.
Readability over detail. The silhouette must read clearly at small size in pure side view.

Palette (base): faded black, dark mineral brown, cold greys, rusted iron, aged off-white cloth. Accent: a little dull white-gold ONLY on the Conclave lotus seal on his chest strap. No teal, no orange glow.
THE CHARACTER (keep identical in every image): "the Executioner", once a hero, now a hollow husk the Conclave left to guard a cellar. A huge, heavy figure about 1.6 times the height of the player, broad shoulders, thick arms, slightly stooped. A tall pointed executioner's hood of stiff dark cloth with two narrow eye holes (dark inside), a long stained leather apron over a dark tunic, heavy boots, thick iron bracers. A single leather strap crosses his chest with a small white-gold lotus seal. On his RIGHT iron bracer, a small engraved ring of tiny figures, worn almost smooth (subtle, never glowing). Weapon: a long-handled executioner's AXE, the handle as tall as he is, a wide crescent blade of dark iron; a heavy iron CHAIN is fixed to the end of the handle and coiled around his left forearm (he can throw the axe and pull it back by the chain). The silhouette must be unmistakable: pointed hood, wide apron, long axe, coiled chain.

Using the attached reference sheet (side view facing right), create a horizontal sprite strip. A fast LOW SWEEP along the ground: the axe blade passes in front of him at ankle height in a wide flat arc; dust kicked up; body fully rotated in frame 3; frame 4 the axe out at the other side.
Frames 640x640 each, 4 frames placed left to right with no gaps (total 2560x640). Same character, same scale, same proportions, same colors in every frame; pure side view facing RIGHT; the feet stay on the same ground line in every frame. Flat solid magenta (#FF00FF) background. No ground shadow, no text, no frame borders, no motion lines, no slash effects.
```

### K11. Recuperar (4 quadros)
Salvar: `carrasco_recover_tira.png`
```
STYLE GUIDE — "Ecos do Abismo", a 2D side-scrolling dark fantasy metroidvania.
Mood: ruin, melancholy, mystery, corrupted spirituality. NOT clean medieval fantasy, NOT cartoonish, NOT anime.
Rendering: stylized hand-painted 2D game art, crisp readable silhouette, soft cel-like shading, subtle texture, clean edges suitable for a game sprite. No photorealism, no 3D render look.
Lighting: neutral, even, from upper left. No dramatic background lighting.
Readability over detail. The silhouette must read clearly at small size in pure side view.

Palette (base): faded black, dark mineral brown, cold greys, rusted iron, aged off-white cloth. Accent: a little dull white-gold ONLY on the Conclave lotus seal on his chest strap. No teal, no orange glow.
THE CHARACTER (keep identical in every image): "the Executioner", once a hero, now a hollow husk the Conclave left to guard a cellar. A huge, heavy figure about 1.6 times the height of the player, broad shoulders, thick arms, slightly stooped. A tall pointed executioner's hood of stiff dark cloth with two narrow eye holes (dark inside), a long stained leather apron over a dark tunic, heavy boots, thick iron bracers. A single leather strap crosses his chest with a small white-gold lotus seal. On his RIGHT iron bracer, a small engraved ring of tiny figures, worn almost smooth (subtle, never glowing). Weapon: a long-handled executioner's AXE, the handle as tall as he is, a wide crescent blade of dark iron; a heavy iron CHAIN is fixed to the end of the handle and coiled around his left forearm (he can throw the axe and pull it back by the chain). The silhouette must be unmistakable: pointed hood, wide apron, long axe, coiled chain.

Using the attached reference sheet (side view facing right), create a horizontal sprite strip. A long, exhausted RECOVERY after the sweep: bent over, breathing heavily, axe head resting on the ground; slowly straightening.
Frames 640x640 each, 4 frames placed left to right with no gaps (total 2560x640). Same character, same scale, same proportions, same colors in every frame; pure side view facing RIGHT; the feet stay on the same ground line in every frame. Flat solid magenta (#FF00FF) background. No ground shadow, no text, no frame borders, no motion lines, no slash effects.
```

### K12. Agarrão — estender (3 quadros)
Salvar: `carrasco_grab_tira.png`
```
STYLE GUIDE — "Ecos do Abismo", a 2D side-scrolling dark fantasy metroidvania.
Mood: ruin, melancholy, mystery, corrupted spirituality. NOT clean medieval fantasy, NOT cartoonish, NOT anime.
Rendering: stylized hand-painted 2D game art, crisp readable silhouette, soft cel-like shading, subtle texture, clean edges suitable for a game sprite. No photorealism, no 3D render look.
Lighting: neutral, even, from upper left. No dramatic background lighting.
Readability over detail. The silhouette must read clearly at small size in pure side view.

Palette (base): faded black, dark mineral brown, cold greys, rusted iron, aged off-white cloth. Accent: a little dull white-gold ONLY on the Conclave lotus seal on his chest strap. No teal, no orange glow.
THE CHARACTER (keep identical in every image): "the Executioner", once a hero, now a hollow husk the Conclave left to guard a cellar. A huge, heavy figure about 1.6 times the height of the player, broad shoulders, thick arms, slightly stooped. A tall pointed executioner's hood of stiff dark cloth with two narrow eye holes (dark inside), a long stained leather apron over a dark tunic, heavy boots, thick iron bracers. A single leather strap crosses his chest with a small white-gold lotus seal. On his RIGHT iron bracer, a small engraved ring of tiny figures, worn almost smooth (subtle, never glowing). Weapon: a long-handled executioner's AXE, the handle as tall as he is, a wide crescent blade of dark iron; a heavy iron CHAIN is fixed to the end of the handle and coiled around his left forearm (he can throw the axe and pull it back by the chain). The silhouette must be unmistakable: pointed hood, wide apron, long axe, coiled chain.

Using the attached reference sheet (side view facing right), create a horizontal sprite strip. A GRAB: the huge left hand (chain around the forearm) shoots forward and up at chest height, fingers open, the axe held back in the right hand.
Frames 640x640 each, 3 frames placed left to right with no gaps (total 1920x640). Same character, same scale, same proportions, same colors in every frame; pure side view facing RIGHT; the feet stay on the same ground line in every frame. Flat solid magenta (#FF00FF) background. No ground shadow, no text, no frame borders, no motion lines, no slash effects.
```

### K13. Agarrão — erguer e jogar (4 quadros)
Salvar: `carrasco_grab_lift_tira.png`
```
STYLE GUIDE — "Ecos do Abismo", a 2D side-scrolling dark fantasy metroidvania.
Mood: ruin, melancholy, mystery, corrupted spirituality. NOT clean medieval fantasy, NOT cartoonish, NOT anime.
Rendering: stylized hand-painted 2D game art, crisp readable silhouette, soft cel-like shading, subtle texture, clean edges suitable for a game sprite. No photorealism, no 3D render look.
Lighting: neutral, even, from upper left. No dramatic background lighting.
Readability over detail. The silhouette must read clearly at small size in pure side view.

Palette (base): faded black, dark mineral brown, cold greys, rusted iron, aged off-white cloth. Accent: a little dull white-gold ONLY on the Conclave lotus seal on his chest strap. No teal, no orange glow.
THE CHARACTER (keep identical in every image): "the Executioner", once a hero, now a hollow husk the Conclave left to guard a cellar. A huge, heavy figure about 1.6 times the height of the player, broad shoulders, thick arms, slightly stooped. A tall pointed executioner's hood of stiff dark cloth with two narrow eye holes (dark inside), a long stained leather apron over a dark tunic, heavy boots, thick iron bracers. A single leather strap crosses his chest with a small white-gold lotus seal. On his RIGHT iron bracer, a small engraved ring of tiny figures, worn almost smooth (subtle, never glowing). Weapon: a long-handled executioner's AXE, the handle as tall as he is, a wide crescent blade of dark iron; a heavy iron CHAIN is fixed to the end of the handle and coiled around his left forearm (he can throw the axe and pull it back by the chain). The silhouette must be unmistakable: pointed hood, wide apron, long axe, coiled chain.

Using the attached reference sheet (side view facing right), create a horizontal sprite strip. Holding something invisible in the left fist (a person, NOT drawn): frame 1 lifting it up high; frame 2 shaking it; frame 3 slamming it down to the ground in front; frame 4 letting go.
Frames 640x640 each, 4 frames placed left to right with no gaps (total 2560x640). Same character, same scale, same proportions, same colors in every frame; pure side view facing RIGHT; the feet stay on the same ground line in every frame. Flat solid magenta (#FF00FF) background. No ground shadow, no text, no frame borders, no motion lines, no slash effects.
```

### K14. Corrente — aviso do arremesso (4 quadros) ⭐
Salvar: `carrasco_chain_windup_tira.png`
```
STYLE GUIDE — "Ecos do Abismo", a 2D side-scrolling dark fantasy metroidvania.
Mood: ruin, melancholy, mystery, corrupted spirituality. NOT clean medieval fantasy, NOT cartoonish, NOT anime.
Rendering: stylized hand-painted 2D game art, crisp readable silhouette, soft cel-like shading, subtle texture, clean edges suitable for a game sprite. No photorealism, no 3D render look.
Lighting: neutral, even, from upper left. No dramatic background lighting.
Readability over detail. The silhouette must read clearly at small size in pure side view.

Palette (base): faded black, dark mineral brown, cold greys, rusted iron, aged off-white cloth. Accent: a little dull white-gold ONLY on the Conclave lotus seal on his chest strap. No teal, no orange glow.
THE CHARACTER (keep identical in every image): "the Executioner", once a hero, now a hollow husk the Conclave left to guard a cellar. A huge, heavy figure about 1.6 times the height of the player, broad shoulders, thick arms, slightly stooped. A tall pointed executioner's hood of stiff dark cloth with two narrow eye holes (dark inside), a long stained leather apron over a dark tunic, heavy boots, thick iron bracers. A single leather strap crosses his chest with a small white-gold lotus seal. On his RIGHT iron bracer, a small engraved ring of tiny figures, worn almost smooth (subtle, never glowing). Weapon: a long-handled executioner's AXE, the handle as tall as he is, a wide crescent blade of dark iron; a heavy iron CHAIN is fixed to the end of the handle and coiled around his left forearm (he can throw the axe and pull it back by the chain). The silhouette must be unmistakable: pointed hood, wide apron, long axe, coiled chain.

Using the attached reference sheet (side view facing right), create a horizontal sprite strip. The WIND-UP of throwing the axe by its chain (phase 2): he spins the axe on the chain beside him in a vertical circle, the chain uncoiling from the forearm, leaning back.
Frames 640x640 each, 4 frames placed left to right with no gaps (total 2560x640). Same character, same scale, same proportions, same colors in every frame; pure side view facing RIGHT; the feet stay on the same ground line in every frame. Flat solid magenta (#FF00FF) background. No ground shadow, no text, no frame borders, no motion lines, no slash effects.
```

### K15. Corrente — arremesso (3 quadros)
Salvar: `carrasco_chain_throw_tira.png`
```
STYLE GUIDE — "Ecos do Abismo", a 2D side-scrolling dark fantasy metroidvania.
Mood: ruin, melancholy, mystery, corrupted spirituality. NOT clean medieval fantasy, NOT cartoonish, NOT anime.
Rendering: stylized hand-painted 2D game art, crisp readable silhouette, soft cel-like shading, subtle texture, clean edges suitable for a game sprite. No photorealism, no 3D render look.
Lighting: neutral, even, from upper left. No dramatic background lighting.
Readability over detail. The silhouette must read clearly at small size in pure side view.

Palette (base): faded black, dark mineral brown, cold greys, rusted iron, aged off-white cloth. Accent: a little dull white-gold ONLY on the Conclave lotus seal on his chest strap. No teal, no orange glow.
THE CHARACTER (keep identical in every image): "the Executioner", once a hero, now a hollow husk the Conclave left to guard a cellar. A huge, heavy figure about 1.6 times the height of the player, broad shoulders, thick arms, slightly stooped. A tall pointed executioner's hood of stiff dark cloth with two narrow eye holes (dark inside), a long stained leather apron over a dark tunic, heavy boots, thick iron bracers. A single leather strap crosses his chest with a small white-gold lotus seal. On his RIGHT iron bracer, a small engraved ring of tiny figures, worn almost smooth (subtle, never glowing). Weapon: a long-handled executioner's AXE, the handle as tall as he is, a wide crescent blade of dark iron; a heavy iron CHAIN is fixed to the end of the handle and coiled around his left forearm (he can throw the axe and pull it back by the chain). The silhouette must be unmistakable: pointed hood, wide apron, long axe, coiled chain.

Using the attached reference sheet (side view facing right), create a horizontal sprite strip. THROWING: the axe flies away horizontally forward at chest height, the chain stretched straight from his left hand; in frame 3 only the first part of the stretched chain is drawn, leaving the frame at the right edge.
Frames 640x640 each, 3 frames placed left to right with no gaps (total 1920x640). Same character, same scale, same proportions, same colors in every frame; pure side view facing RIGHT; the feet stay on the same ground line in every frame. Flat solid magenta (#FF00FF) background. No ground shadow, no text, no frame borders, no motion lines, no slash effects.
```

### K16. Corrente — puxar de volta (4 quadros)
Salvar: `carrasco_chain_pull_tira.png`
```
STYLE GUIDE — "Ecos do Abismo", a 2D side-scrolling dark fantasy metroidvania.
Mood: ruin, melancholy, mystery, corrupted spirituality. NOT clean medieval fantasy, NOT cartoonish, NOT anime.
Rendering: stylized hand-painted 2D game art, crisp readable silhouette, soft cel-like shading, subtle texture, clean edges suitable for a game sprite. No photorealism, no 3D render look.
Lighting: neutral, even, from upper left. No dramatic background lighting.
Readability over detail. The silhouette must read clearly at small size in pure side view.

Palette (base): faded black, dark mineral brown, cold greys, rusted iron, aged off-white cloth. Accent: a little dull white-gold ONLY on the Conclave lotus seal on his chest strap. No teal, no orange glow.
THE CHARACTER (keep identical in every image): "the Executioner", once a hero, now a hollow husk the Conclave left to guard a cellar. A huge, heavy figure about 1.6 times the height of the player, broad shoulders, thick arms, slightly stooped. A tall pointed executioner's hood of stiff dark cloth with two narrow eye holes (dark inside), a long stained leather apron over a dark tunic, heavy boots, thick iron bracers. A single leather strap crosses his chest with a small white-gold lotus seal. On his RIGHT iron bracer, a small engraved ring of tiny figures, worn almost smooth (subtle, never glowing). Weapon: a long-handled executioner's AXE, the handle as tall as he is, a wide crescent blade of dark iron; a heavy iron CHAIN is fixed to the end of the handle and coiled around his left forearm (he can throw the axe and pull it back by the chain). The silhouette must be unmistakable: pointed hood, wide apron, long axe, coiled chain.

Using the attached reference sheet (side view facing right), create a horizontal sprite strip. PULLING THE AXE BACK by the chain hand over hand, leaning back; in the last frame he catches the handle.
Frames 640x640 each, 4 frames placed left to right with no gaps (total 2560x640). Same character, same scale, same proportions, same colors in every frame; pure side view facing RIGHT; the feet stay on the same ground line in every frame. Flat solid magenta (#FF00FF) background. No ground shadow, no text, no frame borders, no motion lines, no slash effects.
```

### K17. Mudança de fase (5 quadros)
Salvar: `carrasco_phase_tira.png`
```
STYLE GUIDE — "Ecos do Abismo", a 2D side-scrolling dark fantasy metroidvania.
Mood: ruin, melancholy, mystery, corrupted spirituality. NOT clean medieval fantasy, NOT cartoonish, NOT anime.
Rendering: stylized hand-painted 2D game art, crisp readable silhouette, soft cel-like shading, subtle texture, clean edges suitable for a game sprite. No photorealism, no 3D render look.
Lighting: neutral, even, from upper left. No dramatic background lighting.
Readability over detail. The silhouette must read clearly at small size in pure side view.

Palette (base): faded black, dark mineral brown, cold greys, rusted iron, aged off-white cloth. Accent: a little dull white-gold ONLY on the Conclave lotus seal on his chest strap. No teal, no orange glow.
THE CHARACTER (keep identical in every image): "the Executioner", once a hero, now a hollow husk the Conclave left to guard a cellar. A huge, heavy figure about 1.6 times the height of the player, broad shoulders, thick arms, slightly stooped. A tall pointed executioner's hood of stiff dark cloth with two narrow eye holes (dark inside), a long stained leather apron over a dark tunic, heavy boots, thick iron bracers. A single leather strap crosses his chest with a small white-gold lotus seal. On his RIGHT iron bracer, a small engraved ring of tiny figures, worn almost smooth (subtle, never glowing). Weapon: a long-handled executioner's AXE, the handle as tall as he is, a wide crescent blade of dark iron; a heavy iron CHAIN is fixed to the end of the handle and coiled around his left forearm (he can throw the axe and pull it back by the chain). The silhouette must be unmistakable: pointed hood, wide apron, long axe, coiled chain.

Using the attached reference sheet (side view facing right), create a horizontal sprite strip. PHASE CHANGE at half health: he drops to one knee, tears the hood partly open (the face stays in shadow), rises and unwraps the whole chain from the forearm, letting it hang long.
Frames 640x640 each, 5 frames placed left to right with no gaps (total 3200x640). Same character, same scale, same proportions, same colors in every frame; pure side view facing RIGHT; the feet stay on the same ground line in every frame. Flat solid magenta (#FF00FF) background. No ground shadow, no text, no frame borders, no motion lines, no slash effects.
```

### K18. Dano (3 quadros)
Salvar: `carrasco_hurt_tira.png`
```
STYLE GUIDE — "Ecos do Abismo", a 2D side-scrolling dark fantasy metroidvania.
Mood: ruin, melancholy, mystery, corrupted spirituality. NOT clean medieval fantasy, NOT cartoonish, NOT anime.
Rendering: stylized hand-painted 2D game art, crisp readable silhouette, soft cel-like shading, subtle texture, clean edges suitable for a game sprite. No photorealism, no 3D render look.
Lighting: neutral, even, from upper left. No dramatic background lighting.
Readability over detail. The silhouette must read clearly at small size in pure side view.

Palette (base): faded black, dark mineral brown, cold greys, rusted iron, aged off-white cloth. Accent: a little dull white-gold ONLY on the Conclave lotus seal on his chest strap. No teal, no orange glow.
THE CHARACTER (keep identical in every image): "the Executioner", once a hero, now a hollow husk the Conclave left to guard a cellar. A huge, heavy figure about 1.6 times the height of the player, broad shoulders, thick arms, slightly stooped. A tall pointed executioner's hood of stiff dark cloth with two narrow eye holes (dark inside), a long stained leather apron over a dark tunic, heavy boots, thick iron bracers. A single leather strap crosses his chest with a small white-gold lotus seal. On his RIGHT iron bracer, a small engraved ring of tiny figures, worn almost smooth (subtle, never glowing). Weapon: a long-handled executioner's AXE, the handle as tall as he is, a wide crescent blade of dark iron; a heavy iron CHAIN is fixed to the end of the handle and coiled around his left forearm (he can throw the axe and pull it back by the chain). The silhouette must be unmistakable: pointed hood, wide apron, long axe, coiled chain.

Using the attached reference sheet (side view facing right), create a horizontal sprite strip. Getting HIT hard: the huge body jolts back a little, a step back, the apron swings.
Frames 640x640 each, 3 frames placed left to right with no gaps (total 1920x640). Same character, same scale, same proportions, same colors in every frame; pure side view facing RIGHT; the feet stay on the same ground line in every frame. Flat solid magenta (#FF00FF) background. No ground shadow, no text, no frame borders, no motion lines, no slash effects.
```

### K19. Atordoado (4 quadros, loop) + misericórdia queda (5) e levanta (4)
Salvar: `carrasco_atordoado_tira.png, carrasco_misericordia_queda_tira.png, carrasco_misericordia_levanta_tira.png`
```
STYLE GUIDE — "Ecos do Abismo", a 2D side-scrolling dark fantasy metroidvania.
Mood: ruin, melancholy, mystery, corrupted spirituality. NOT clean medieval fantasy, NOT cartoonish, NOT anime.
Rendering: stylized hand-painted 2D game art, crisp readable silhouette, soft cel-like shading, subtle texture, clean edges suitable for a game sprite. No photorealism, no 3D render look.
Lighting: neutral, even, from upper left. No dramatic background lighting.
Readability over detail. The silhouette must read clearly at small size in pure side view.

Palette (base): faded black, dark mineral brown, cold greys, rusted iron, aged off-white cloth. Accent: a little dull white-gold ONLY on the Conclave lotus seal on his chest strap. No teal, no orange glow.
THE CHARACTER (keep identical in every image): "the Executioner", once a hero, now a hollow husk the Conclave left to guard a cellar. A huge, heavy figure about 1.6 times the height of the player, broad shoulders, thick arms, slightly stooped. A tall pointed executioner's hood of stiff dark cloth with two narrow eye holes (dark inside), a long stained leather apron over a dark tunic, heavy boots, thick iron bracers. A single leather strap crosses his chest with a small white-gold lotus seal. On his RIGHT iron bracer, a small engraved ring of tiny figures, worn almost smooth (subtle, never glowing). Weapon: a long-handled executioner's AXE, the handle as tall as he is, a wide crescent blade of dark iron; a heavy iron CHAIN is fixed to the end of the handle and coiled around his left forearm (he can throw the axe and pull it back by the chain). The silhouette must be unmistakable: pointed hood, wide apron, long axe, coiled chain.

Using the attached reference sheet (side view facing right), create a horizontal sprite strip. STUNNED loop: on one knee, leaning on the axe handle, the head hanging. Then a SECOND STRIP of 5 frames: receiving a finishing blow from someone in front of him, falling on his back. Then a THIRD STRIP of 4 frames: rising slowly, using the axe as support.
Frames 640x640 each, 4 frames placed left to right with no gaps (total 2560x640). Same character, same scale, same proportions, same colors in every frame; pure side view facing RIGHT; the feet stay on the same ground line in every frame. Flat solid magenta (#FF00FF) background. No ground shadow, no text, no frame borders, no motion lines, no slash effects.
```

### K20. Morte (5 + 5 quadros)
Salvar: `carrasco_morte_queda_tira.png e carrasco_morte_eco_tira.png`
```
STYLE GUIDE — "Ecos do Abismo", a 2D side-scrolling dark fantasy metroidvania.
Mood: ruin, melancholy, mystery, corrupted spirituality. NOT clean medieval fantasy, NOT cartoonish, NOT anime.
Rendering: stylized hand-painted 2D game art, crisp readable silhouette, soft cel-like shading, subtle texture, clean edges suitable for a game sprite. No photorealism, no 3D render look.
Lighting: neutral, even, from upper left. No dramatic background lighting.
Readability over detail. The silhouette must read clearly at small size in pure side view.

Palette (base): faded black, dark mineral brown, cold greys, rusted iron, aged off-white cloth. Accent: a little dull white-gold ONLY on the Conclave lotus seal on his chest strap. No teal, no orange glow.
THE CHARACTER (keep identical in every image): "the Executioner", once a hero, now a hollow husk the Conclave left to guard a cellar. A huge, heavy figure about 1.6 times the height of the player, broad shoulders, thick arms, slightly stooped. A tall pointed executioner's hood of stiff dark cloth with two narrow eye holes (dark inside), a long stained leather apron over a dark tunic, heavy boots, thick iron bracers. A single leather strap crosses his chest with a small white-gold lotus seal. On his RIGHT iron bracer, a small engraved ring of tiny figures, worn almost smooth (subtle, never glowing). Weapon: a long-handled executioner's AXE, the handle as tall as he is, a wide crescent blade of dark iron; a heavy iron CHAIN is fixed to the end of the handle and coiled around his left forearm (he can throw the axe and pull it back by the chain). The silhouette must be unmistakable: pointed hood, wide apron, long axe, coiled chain.

Using the attached reference sheet (side view facing right), create a horizontal sprite strip. DEATH, first strip: he falls to his knees, lets go of the axe (it falls flat on the ground), sits back. SECOND STRIP of 5 frames: kneeling, his body breaks into grey ash flakes from the shoulders down; the hood falls empty on the ground; the axe and the chain remain.
Frames 640x640 each, 5 frames placed left to right with no gaps (total 3200x640). Same character, same scale, same proportions, same colors in every frame; pure side view facing RIGHT; the feet stay on the same ground line in every frame. Flat solid magenta (#FF00FF) background. No ground shadow, no text, no frame borders, no motion lines, no slash effects.
```

---

## M1 — Misericórdia do player contra o Carrasco (espada)
Salvar: `ecovagante_misericordia_carrasco_tira.png`. Anexe `assets/source/ecovagante_referencia_01.jpg` e
`assets/source/ecovagante_golpe_pesado_tira.jpg` (como em `prompts_arte_misericordia.md`). A do machado vem na Tarefa 4.
```
Using the attached character reference and heavy attack strip (same character, scale and sword; teal glow on the eyes, chest rune and blade), create a horizontal sprite strip of 6 frames: a FINISHING BLOW against a huge hooded executioner kneeling on one knee in front of him (the executioner is NOT drawn), pure side view facing RIGHT.
Frame 1: he walks in close, sword low.
Frame 2: steps up onto the invisible kneeling giant's raised knee, one foot high, body rising.
Frame 3: at the top, grabbing forward with the left hand (as if seizing the hood), sword raised high with the right hand.
Frame 4: IMPACT: driving the sword straight down to the hilt in front of him at shoulder height (as if between the giant's neck and shoulder), whole body pushing down.
Frame 5: jumping backward off the giant, pulling the sword free, cloak flaring.
Frame 6: landing in a low ready stance, sword out to the side.
Frames 512x512 each, left to right, no gaps (total 3072x512). Standing character about 400 px tall; the same ground line in every frame (frames 2-5 he is up to about 120 px above it). No slash effect, no blood, no motion trail. Flat solid magenta (#FF00FF) background. No ground shadow, no text, no frame borders.
```

---

## Quando a IA errar (cole na mesma conversa)
- Personagem mudou: `Keep the character exactly as in the attached reference: same proportions, same colors, same weapon.`
- Pés subindo e descendo: `Keep the feet on exactly the same horizontal ground line in every frame.`
- Quadros de tamanhos diferentes: `All frames must be the same size, placed edge to edge, with the character at the same scale.`
- Fundo errado: `The background must be perfectly flat solid magenta #FF00FF, with no shadow, gradient or texture.`
- A tira não sai: peça **um quadro por vez** (`Create only frame 2 of ...`, uma imagem de 512 × 512) e salve como
  `<nome>_02.png`.

## Checklist antes de enviar
1. Fundo magenta liso, sem sombra.
2. Inimigos olhando para a **direita**.
3. Mesmo tamanho e mesma linha do chão em todos os quadros.
4. Laranja **só** onde o prompt pede (lanterna, fogo); teal **nunca** no Partido.
5. Nome do arquivo como indicado, em `assets/source/vila/`.
