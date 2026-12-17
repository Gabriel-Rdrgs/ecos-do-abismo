# Prompts de Arte — NPCs do Santuário (Liriel, Elowen e o novo Cálamo)

> Aprovado pelo dev (16/12/2026): Liriel e Elowen já ficam no Santuário (só conversa; as lojas vêm depois) e o Cálamo
> ganha um visual novo, mais perto da estética do jogo.
> ✅ **Gerado e integrado (17/12).** Fontes em `assets/source/liriel/`, `assets/source/elowen/`, `assets/source/calamo/`.
> Prompts em **inglês** (o gerador responde melhor). Uma **conversa por personagem**, na ordem (referência primeiro).
> Em **todo** pedido anexe: a referência do Vagante (`assets/source/ecovagante_referencia_01.jpg`, para o estilo) e a
> folha de referência do próprio personagem (depois que ela existir).

## Por que o Cálamo atual não casou (diagnóstico)
- O prompt antigo pedia "soft cel-like shading, clean edges": saiu limpo demais, quase cartum.
- Marrom quente e saturado (casaco, mochila), enquanto o jogo é cinza frio, preto desbotado, verde-acinzentado.
- Chapéu de aba larga + lenço no rosto = cara de caubói/bandido; nada de ruína ou espiritualidade.
- Falta o traço escuro e a textura de pano rasgado do Vagante e dos inimigos.

O que **fica**: a mochila alta com rolos de mapa (é a silhueta dele), a pena atrás da orelha, a tinta nos dedos.
O que **muda**: sem chapéu (capuz de pano cru, rosto à mostra), óculos redondos de arame com uma lente trincada,
capa cinza de cinza, e a **lanterna da Lira** presa ao cinto, com uma luz teal fraca.

## Como as tiras viram jogo
Igual ao Cálamo: cada personagem tem 3 tiras (parado em loop, "notou o jogador", falando em loop) e o
`tools/art/process_art.py` tira o magenta, corta os quadros e monta a folha. Quadros de 512x512, chão a 40 px da borda
de baixo, a mesma escala em todos.

| Bloco | Liriel | Elowen | Cálamo (novo) |
|---|---|---|---|
| 1. Referência | L1 | E1 | C1 |
| 2. Parado (loop, 4 quadros) | rezando ajoelhada | lendo o livro, páginas flutuando | sentado desenhando |
| 3. Notou o jogador (3 quadros) | levanta-se | fecha o livro e vira o rosto | susto |
| 4. Falando (loop, 4 quadros) | em pé, firme e gentil | em pé, gesticulando com o livro | em pé, nervoso |
| 5. Objetos | — | atril alto, pilha de livros | (os antigos continuam) |

Salvar em `assets/source/liriel/`, `assets/source/elowen/` e (Cálamo, por cima dos antigos) `assets/source/calamo/`,
com os nomes indicados em cada bloco. Pode ser `.png` ou `.jpg`.

---

## Bloco comum (cole no começo de TODO pedido)
```
STYLE GUIDE — "Ecos do Abismo", a 2D side-scrolling dark fantasy metroidvania (soulslike).
Match the attached reference of the main character EXACTLY in rendering: dark ink outlines, muted desaturated painterly
colors, textured hand-painted shading with deep shadows, tattered and frayed cloth, worn materials.
Mood: ruin, melancholy, mystery, corrupted spirituality. NOT clean medieval fantasy, NOT cartoonish, NOT anime,
NOT cute, NOT warm saturated colors.
Palette (base): cold ash greys, faded black, desaturated grey-green, aged off-white, worn tarnished gold, dark mineral brown.
Lighting: neutral, even, from upper left. No dramatic background lighting.
Readability over detail. The silhouette must read clearly at small size in pure side view.

FRAME RULES: pure side view facing RIGHT. Every frame is 512x512, placed left to right with no gaps. Same character
scale in EVERY frame. The feet (or knees, or stool) stand on the SAME ground line in every frame: 40 px above the
bottom edge of the frame. The character stays horizontally centered in each frame. Everything stays fully inside the
frame. Flat solid magenta (#FF00FF) background. No shadow on the ground, no text, no frame borders, no motion lines.
```

---

## Irmã Liriel (Conclave da Lótus Branca — a Capela)
Curandeira austera: gentil, mas firme. Acredita que esquecer é curar. Acento de cor: **branco-dourado** (o Conclave),
só na chama do incensário.

```
THE CHARACTER (keep identical in every image): "Sister Liriel", a tall, thin, austere healer-nun of a fading holy order,
in her fifties, gaunt calm face, pale skin, tired but steady eyes, thin lips. She wears a long tall veil and wimple of
aged off-white cloth, stained grey with ash at the hem, falling past her shoulders; a long layered robe of faded
ash-grey and off-white; a simple tarnished gold lotus pendant on her chest; both hands and forearms wrapped in old
linen bandages. From a short chain in her right hand hangs a small brass censer with a tiny WHITE-GOLD flame and a thin
wisp of pale smoke (the only glow on her). Silhouette: tall narrow veil shape, long straight robe, censer hanging in front.
Standing height: about 250 px from feet to the top of the veil.
```

### L1. Referência (FAÇA PRIMEIRO)
```
[STYLE GUIDE + FRAME RULES + THE CHARACTER]
Create a character reference sheet, 3 images side by side, same scale (each 512x512, total 1536x512):
1) pure side view facing RIGHT, standing upright, hands folded, censer hanging from the chain;
2) the same pose as a flat solid dark silhouette only (to check readability);
3) three-quarter front view to show the face, the veil, the lotus pendant and the bandaged hands.
```
Salvar: `assets/source/liriel/liriel_referencia.png`

### L2. Rezando ajoelhada (4 quadros, loop)
```
[STYLE GUIDE + FRAME RULES + THE CHARACTER]
Using the attached reference sheet, create a horizontal sprite strip of 4 frames (total 2048x512) of an IDLE loop:
she KNEELS facing RIGHT, head bowed, praying, the censer resting on the ground in front of her knees, its small
white-gold flame and pale smoke rising. Frame 1: head bowed, hands joined at the chest. Frame 2: she breathes in,
shoulders rise slightly. Frame 3: hands still joined, the smoke drifts a bit. Frame 4: she breathes out, back to frame 1.
Very small movements. Knees on the same ground line in every frame.
```
Salvar: `assets/source/liriel/liriel_rezando_tira.png`

### L3. Levanta-se (3 quadros)
```
[STYLE GUIDE + FRAME RULES + THE CHARACTER]
Using the attached reference sheet and the attached kneeling strip, create a horizontal sprite strip of 3 frames
(total 1536x512): she NOTICES someone and rises, calm, without fear.
Frame 1: kneeling as in the praying strip, head lifting, eyes open. Frame 2: rising on one knee, picking up the censer
by its chain. Frame 3: standing upright, censer hanging from her right hand, looking forward, composed.
Same scale and ground line in every frame.
```
Salvar: `assets/source/liriel/liriel_levanta_tira.png`

### L4. Falando (4 quadros, loop)
```
[STYLE GUIDE + FRAME RULES + THE CHARACTER]
Using the attached reference sheet, create a horizontal sprite strip of 4 frames (total 2048x512) of a TALKING loop:
she stands facing RIGHT, speaking with quiet authority. Frame 1: neutral, censer hanging. Frame 2: she raises her free
bandaged hand slightly, palm open, as if blessing. Frame 3: hand lowers to her chest over the lotus pendant, head tilts.
Frame 4: back to neutral. Feet do not move. Small, solemn gestures.
```
Salvar: `assets/source/liriel/liriel_falando_tira.png`

---

## Sábia Elowen (Oráculos de Profundália — o Leitoril)
Estudiosa enigmática: curiosa, responde com perguntas, trata o jogador como objeto de estudo. Acento de cor: **teal
espectral** (os Ecos que os Oráculos querem controlar), só nas páginas que flutuam e na tinta.

```
THE CHARACTER (keep identical in every image): "Elowen the Sage", a slender, ageless woman scholar of a secret order of
oracles. A strip of dark grey cloth is tied over her eyes as a blindfold, with faint spectral teal ink symbols painted
on it; sharp calm face, a faint knowing smile, long silver-grey hair in a loose braid. She wears a high-collared layered
robe of desaturated blue-grey and faded black, long sleeves with ink-stained cuffs, a belt with small scroll cases and a
tarnished brass astrolabe hanging at her hip. She carries a large heavy old book. Three or four loose paper pages float
slowly around her, their writing glowing faint spectral teal (the only glow on her). Silhouette: tall collar, long
braid, big book, floating pages. Standing height: about 235 px from feet to the top of the head.
```

### E1. Referência (FAÇA PRIMEIRO)
```
[STYLE GUIDE + FRAME RULES + THE CHARACTER]
Create a character reference sheet, 3 images side by side, same scale (each 512x512, total 1536x512):
1) pure side view facing RIGHT, standing, the open book in both hands, pages floating around her;
2) the same pose as a flat solid dark silhouette only (to check readability);
3) three-quarter front view to show the blindfold, the face, the braid, the collar and the astrolabe.
```
Salvar: `assets/source/elowen/elowen_referencia.png`

### E2. Lendo (4 quadros, loop)
```
[STYLE GUIDE + FRAME RULES + THE CHARACTER]
Using the attached reference sheet, create a horizontal sprite strip of 4 frames (total 2048x512) of an IDLE loop:
she stands facing RIGHT, "reading" the open book held low in both hands (blindfolded, she runs two fingers over the page),
the loose pages floating slowly around her. Frame 1: fingers on the page. Frame 2: fingers slide along the line, one
floating page drifts up. Frame 3: she turns a page, another floating page drifts down. Frame 4: back towards frame 1.
Small movements; the floating pages change position a little in every frame. Feet do not move.
```
Salvar: `assets/source/elowen/elowen_lendo_tira.png`

### E3. Fecha o livro e vira o rosto (3 quadros)
```
[STYLE GUIDE + FRAME RULES + THE CHARACTER]
Using the attached reference sheet and the attached reading strip, create a horizontal sprite strip of 3 frames
(total 1536x512): she SENSES someone arriving.
Frame 1: reading as in the reading strip, head suddenly still, fingers frozen on the page. Frame 2: she closes the book
with a soft snap, the floating pages swirl around her. Frame 3: book held against her chest, head turned slightly up
and forward towards the viewer's side, a faint curious smile, pages settled around her.
Same scale and ground line in every frame.
```
Salvar: `assets/source/elowen/elowen_fecha_tira.png`

### E4. Falando (4 quadros, loop)
```
[STYLE GUIDE + FRAME RULES + THE CHARACTER]
Using the attached reference sheet, create a horizontal sprite strip of 4 frames (total 2048x512) of a TALKING loop:
she stands facing RIGHT, the closed book in one arm, speaking in riddles. Frame 1: neutral. Frame 2: she raises her free
hand, one floating page drifts to her fingertips. Frame 3: she tilts her head, the page floats away. Frame 4: back to
neutral. Feet do not move. Slow, elegant gestures.
```
Salvar: `assets/source/elowen/elowen_falando_tira.png`

### E5. Objetos (o Leitoril)
```
[STYLE GUIDE]
A sprite sheet on a flat solid magenta (#FF00FF) background, each item well separated, pure side view, same style as
the attached character:
1) a tall old lectern of dark carved wood and tarnished brass, about as tall as her chest, with a closed thick book on it;
2) a small leaning stack of old books with loose papers and a candle stub on top (unlit);
3) a scroll case on the floor, half open, one rolled scroll with faint teal writing.
```
Salvar: `assets/source/elowen/elowen_objetos.png`

---

## Cálamo, o Cartógrafo (visual novo)
> ✅ **Aprovado pelo dev (17/12), com o lenço no rosto** que o gerador acrescentou. Ao gerar poses novas, peça
> "a dark grey cloth scarf tied over his nose and mouth" para manter igual.
Mesmas poses e nomes de arquivo de antes (a folha do jogo e o código não mudam). Os objetos antigos (folhas, tinteiro,
marcas da Lira) continuam.

```
THE CHARACTER (keep identical in every image): "Calamo, the Cartographer", a living, thin, hunched man in his forties
with a gaunt, nervous, kind face, sunken tired eyes, a thin unkempt grey-streaked beard. NO HAT: a deep hood of raw,
frayed off-white cloth, pushed back enough to show his face; small round wire spectacles with one cracked lens; a reed
pen (a calamus) tucked behind his ear. A long patched cloak of ash-grey wool over a faded grey-green coat, frayed and
torn at the hem; fingerless gloves; ink-stained fingers and cuffs; worn boots with cloth wrappings. On his back: a TALL
wooden-framed backpack stuffed with rolled maps and paper sheets sticking out of the top, tied with cords, a small
folding stool strapped to it. At his belt hangs a small dented iron lantern that belonged to his lost sister, with a
faint spectral teal flame inside (the only glow on him). Silhouette: hood, round spectacles, tall backpack with rolls
sticking up, lantern at the belt.
Standing height: about 230 px from boot to the top of the hood (the map rolls may rise above).
```

### C1. Referência (FAÇA PRIMEIRO)
```
[STYLE GUIDE + FRAME RULES + THE CHARACTER]
Create a character reference sheet, 3 images side by side, same scale (each 512x512, total 1536x512):
1) pure side view facing RIGHT, standing, slightly hunched, holding a rolled map in one hand;
2) the same pose as a flat solid dark silhouette only (to check readability);
3) three-quarter front view to show the face, the hood, the spectacles, the lantern and the cloak.
```
Salvar: `assets/source/calamo/calamo_referencia.png`

### C2. Sentado desenhando (4 quadros, loop)
```
[STYLE GUIDE + FRAME RULES + THE CHARACTER]
Using the attached reference sheet, create a horizontal sprite strip of 4 frames (total 2048x512) of an IDLE loop:
he SITS on his small folding stool, facing RIGHT, the tall backpack set down on the ground behind him, a wooden drawing
board on his knees with a sheet of paper, drawing with the reed pen. The lantern now stands on the ground by the stool.
Frame 1: pen touching the paper. Frame 2: pen moves along the paper, head follows. Frame 3: he lifts the pen and looks
up nervously over his shoulder (to the left). Frame 4: back to the paper, shoulders relax.
Small movements only: the stool, the backpack and the lantern do not move.
```
Salvar: `assets/source/calamo/calamo_desenhando_tira.png`

### C3. Susto (3 quadros)
```
[STYLE GUIDE + FRAME RULES + THE CHARACTER]
Using the attached reference sheet and the attached sitting strip, create a horizontal sprite strip of 3 frames
(total 1536x512): he gets STARTLED by someone arriving.
Frame 1: sitting as in the sitting strip, body suddenly stiff, eyes wide behind the spectacles, pen frozen.
Frame 2: he jumps up from the stool, the drawing board flying slightly up, hood slipping back, arms up in fright.
Frame 3: standing, clutching the drawing board to his chest like a shield, leaning back, spectacles crooked.
The stool, the backpack and the lantern stay in place on the ground. Same scale and ground line in every frame.
```
Salvar: `assets/source/calamo/calamo_susto_tira.png`

### C4. Em pé falando (4 quadros, loop)
```
[STYLE GUIDE + FRAME RULES + THE CHARACTER]
Using the attached reference sheet, create a horizontal sprite strip of 4 frames (total 2048x512) of a TALKING loop:
he stands facing RIGHT, backpack on his back, lantern at his belt, talking to someone, nervous but friendly.
Frame 1: neutral, holding a rolled map. Frame 2: he gestures with the rolled map, mouth open. Frame 3: he pushes the
spectacles up his nose, awkward smile. Frame 4: back towards neutral, small shrug. Feet do not move.
```
Salvar: `assets/source/calamo/calamo_falando_tira.png`

---

## Depois que as imagens chegarem (trabalho do código)
- `process_art.py`: Cálamo = rodar de novo `calamo` (apaga os `.jpg` antigos de mesmo nome se vierem `.png`);
  Liriel e Elowen = mesmo corte em folha (parado / notou / falando).
- Liriel e Elowen nos lugares da Praça (Capela e Leitoril), com a placa "Falar" e as conversas de
  `data/dialog/liriel_*.tres` e `elowen_*.tres` (já escritas).
