# Prompts de Arte — Cálamo, o Cartógrafo

> Personagem aprovado pelo dev (16/12/2026). História: `docs/01_game_design/mapa_no_jogo.md`, seção 3.
> Prompts em **inglês** (o gerador responde melhor). Gere **na ordem**, numa **conversa só**, anexando a referência (C1)
> em cada pedido. Salve em `assets/source/calamo/`.

## O conceito
**Cálamo**: um homem **vivo** (não é um Vagante), magro, um pouco curvado, medroso e falador. Vende mapas inacabados.
O que tem de ser reconhecível só pelo contorno: o **chapéu de aba larga e mole**, a **mochila alta cheia de rolos de
mapa** saindo para cima, a **lanterna** pendurada num gancho na frente do corpo e o **cálamo** (pena de junco) atrás da
orelha. A lanterna queima **Eco** (chama teal): é o único brilho dele.

Tamanho: da altura do Vagante, um pouco mais baixo por andar curvado. O jogo reduz a arte; o que importa é a escala ser
igual em todas as tiras.

| Bloco | O quê | Onde aparece |
|---|---|---|
| C1 | Folha de referência | só para guiar as outras |
| C2 | Sentado desenhando (loop, 4 quadros) | parado, nas áreas e na banca do Santuário |
| C3 | Susto (3 quadros) | quando o jogador chega perto dele pela 1ª vez numa área |
| C4 | Em pé falando (loop, 4 quadros) | durante a conversa e a loja |
| C5 | Objetos: folhas caídas, marcas da irmã | no chão perto dele; nas paredes, pela missão |

---

### C1. Folha de referência (FAÇA PRIMEIRO)
```
STYLE GUIDE — "Ecos do Abismo", a 2D side-scrolling dark fantasy metroidvania.
Mood: ruin, melancholy, mystery, corrupted spirituality. NOT clean medieval fantasy, NOT cartoonish, NOT anime.
Rendering: stylized hand-painted 2D game art, crisp readable silhouette, soft cel-like shading, subtle texture, clean edges suitable for a game sprite. No photorealism, no 3D render look.
Palette (base): ash greys, faded black, aged off-white, worn tarnished gold, dark mineral brown.
Accent: spectral teal (#4FB8B0-ish) used ONLY for the small flame inside his lantern. No other glow, no orange.
Lighting: neutral, even, from upper left. No dramatic background lighting.
Readability over detail. The silhouette must read clearly at small size in pure side view.

THE CHARACTER (keep identical in every image): "Calamo, the Cartographer", a living, thin, slightly hunched man in his forties with a nervous, kind face, a thin unkempt beard and tired eyes. He wears a wide, floppy, weathered brimmed hat, a long patched travelling coat of dull brown wool with many pockets, a scarf of faded off-white cloth, fingerless gloves, and worn boots with cloth wrappings. On his back: a TALL wooden-framed backpack stuffed with rolled maps and paper sheets sticking out of the top, a rolled blanket and a small folding stool tied to it. A small iron lantern hangs from a hook on his chest strap, with a small spectral teal flame inside. A reed pen (a calamus) is tucked behind his ear; ink stains on his fingers. The silhouette must be unmistakable: floppy hat, tall backpack with rolls sticking up, lantern in front.

FRAME RULES: pure side view facing RIGHT. Every frame is 512x512, placed left to right with no gaps. Same character scale in EVERY frame (he is about 230 px tall standing, from boot to the top of the hat; the map rolls may rise above the hat). The feet (or the stool, when sitting) stand on the SAME ground line in every frame: 40 px above the bottom edge of the frame. The character stays horizontally centered in each frame. Everything stays fully inside the frame. Flat solid magenta (#FF00FF) background. No shadow on the ground, no text, no frame borders, no motion lines.

Create a character reference sheet of THE CHARACTER, 3 images side by side, same scale (each panel 512x512, total 1536x512):
1) pure side view facing RIGHT, standing, slightly hunched, holding a rolled map in one hand;
2) the same pose as a flat solid dark silhouette only (to check readability);
3) three-quarter front view of the same man, to show the face, the hat, the lantern and the coat.
```
Salvar: `assets/source/calamo/calamo_referencia.png`

### C2. Sentado desenhando (4 quadros, loop)
```
[cole o STYLE GUIDE, THE CHARACTER e FRAME RULES do C1]

Using the attached reference sheet, create a horizontal sprite strip of 4 frames (total 2048x512) of an IDLE loop:
he SITS on his small folding stool, facing RIGHT, the tall backpack set down on the ground behind him, a wooden drawing
board on his knees with a sheet of paper, drawing with the reed pen. The lantern now hangs from the top of the backpack.
Frame 1: pen touching the paper. Frame 2: pen moves along the paper, head follows. Frame 3: he lifts the pen and looks
up nervously over his shoulder (to the left). Frame 4: back to the paper, shoulders relax.
Small movements only: the stool and the backpack do not move. Same scale and colors in every frame.
```
Salvar: `assets/source/calamo/calamo_desenhando_tira.png`

### C3. Susto (3 quadros)
```
[cole o STYLE GUIDE, THE CHARACTER e FRAME RULES do C1]

Using the attached reference sheet and the attached sitting strip, create a horizontal sprite strip of 3 frames
(total 1536x512): he gets STARTLED by someone arriving.
Frame 1: sitting as in the sitting strip, body suddenly stiff, eyes wide, pen frozen.
Frame 2: he jumps up from the stool, the drawing board flying slightly up, hat lifting off his head a little, arms up
in fright. Frame 3: standing, clutching the drawing board to his chest like a shield, leaning back, hat back on.
The stool and the backpack stay in place on the ground. Same scale and ground line in every frame.
```
Salvar: `assets/source/calamo/calamo_susto_tira.png`

### C4. Em pé falando (4 quadros, loop)
```
[cole o STYLE GUIDE, THE CHARACTER e FRAME RULES do C1]

Using the attached reference sheet, create a horizontal sprite strip of 4 frames (total 2048x512) of a TALKING loop:
he stands facing RIGHT, backpack on his back, talking to someone, a little nervous but friendly.
Frame 1: neutral, holding a rolled map. Frame 2: he gestures with the rolled map, mouth open. Frame 3: he scratches the
back of his neck under the hat, awkward smile. Frame 4: back towards neutral, small shrug.
Feet do not move. Same scale and colors in every frame.
```
Salvar: `assets/source/calamo/calamo_falando_tira.png`

### C5. Objetos (folhas caídas e as marcas da irmã)
```
[cole o STYLE GUIDE do C1]

A sprite sheet on a flat solid magenta (#FF00FF) background, each item well separated, no shadow on the background,
same style as the attached character:
1-3) three different loose map sheets lying flat on the ground, seen from the side (thin, slightly curled, ink lines
     barely visible, one crumpled);
4) a small ink pot with a spilled stain;
5-7) three variations of a TRAIL MARK scratched into a stone wall by someone with a knife: a simple sign of a circle
     with an arrow and three short lines under it, shallow scratches, pale against the dark stone, each a bit more
     hurried and worn than the previous one. Show only the mark on a small patch of grey stone, as a decal.
```
Salvar: `assets/source/calamo/calamo_objetos.png`

---

## Depois que as imagens chegarem (trabalho do código)
- `process_art.py`: tirar o magenta, cortar os quadros e ajustar a escala ao Vagante.
- Falta o sistema de NPC (falar com E / Y) e o de loja: o Cálamo será o primeiro a usar os dois.
