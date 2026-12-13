# Prompts de Arte — Altar de descanso (checkpoint) e letras do jogo

Prompts prontos para gerar no ChatGPT (imagens) ou no Gemini:
- a arte do **altar de descanso** (`scenes/world/checkpoint.tscn`), que hoje é um placeholder de polígonos;
- as **teclas desenhadas** e a **placa** que aparecem com textos como "[E] Descansar".

Os prompts estão em **inglês** porque os geradores de imagem seguem melhor instruções em inglês.
As explicações estão em português. Como no documento do inimigo, cada bloco já vem **completo**:
copie a caixa cinza inteira e cole.

---

## 1. Passo a passo (leia uma vez)

1. Abra uma **conversa nova** no ChatGPT (ou Gemini).
2. Copie um bloco inteiro (tudo dentro da caixa cinza), cole e envie.
3. Se não gostar, peça de novo ou use uma frase de correção (seção 5).
4. Baixe e salve com o nome indicado embaixo do bloco.
5. Me envie as imagens aqui no chat. Eu recorto o fundo e integro no Godot.

Fundos:
- **Objetos (altar, teclas, placa): magenta liso `#FF00FF`.**
- **Efeitos de luz (chama, clarão): preto puro `#000000`.** No Godot o preto some e só a luz fica.

---

## 2. O altar de descanso

### O conceito (decisão sua)
O GDD não descreve o checkpoint dentro dos biomas, só o Santuário das Almas (hub).
**Proposta:** um pequeno **altar de pedra da era dos Colossos**, com uma bacia no topo. Nela
queima uma **chama de eco** (teal):
- **apagada** antes do primeiro descanso (só cinzas frias);
- **acesa** depois.

O teal é a cor do Eco, a mesma cor do herói. Assim o jogador associa "luz teal = lugar seguro",
em oposição ao laranja dos inimigos ("laranja = perigo").

Tamanho no jogo: cerca de **40 px de altura** (o player tem 64).

### A1. Altar (sem chama) — FAÇA PRIMEIRO
```
STYLE GUIDE — "Ecos do Abismo", a 2D side-scrolling dark fantasy metroidvania.
Mood: ruin, melancholy, mystery, corrupted spirituality. NOT clean medieval fantasy, NOT cartoonish, NOT anime.
Rendering: stylized hand-painted 2D game art, crisp readable silhouette, soft cel-like shading, subtle texture, clean edges suitable for a game sprite. No photorealism, no 3D render look.
Palette (base): cold greys, faded black, aged off-white, worn gold, dark mineral brown.
Accent: spectral teal (#3FE0D0-ish) used sparingly for "echo" energy.
Lighting: neutral, even, from upper left. No dramatic background lighting.
Readability over detail. The silhouette must read clearly at small size in pure side view.

Create a single 2D game prop for a side-scrolling platformer: a small ancient STONE ALTAR used as a resting place (checkpoint).
A short, sturdy pedestal of cracked grey stone from a fallen colossal civilization, with a wide shallow stone bowl on top. Worn carvings on the front, a thin band of worn gold, a few faded cloth ribbons tied around it.
Inside the bowl: only cold grey ash and a few dark embers, NO fire, NO glow (the flame is a separate effect).
View: straight-on side-scroller view (front face visible, no perspective from above). The altar is about as wide as it is tall.
Canvas 512x512, altar about 380 px tall, standing on the bottom of the canvas. Flat solid magenta (#FF00FF) background. No ground shadow, no text.
```
Salvar: `altar_descanso_01.png`

### A2. Chama de eco (6 quadros, loop) — efeito de luz
Não precisa anexar nada. A chama fica sobre a bacia do altar quando está acesa.
```
STYLE GUIDE — "Ecos do Abismo", a 2D side-scrolling dark fantasy metroidvania.
Rendering: stylized hand-painted 2D game art, soft glow, clean shapes. No photorealism.
Accent: spectral teal (#3FE0D0-ish) with a pale white core.

Create a horizontal sprite strip of 6 frames of a small spectral FLAME for a 2D side-view game, looping.
A calm, ghostly teal flame with a pale white-teal core, slightly wispy at the top, with 2–3 tiny floating sparks. The shape gently sways and flickers between frames; frame 6 must loop smoothly back to frame 1.
The flame is wider at the base and points upward. Keep it centered horizontally, base on the same line in every frame.
Frames 256x256 each, left to right, no gaps (total 1536x256). Pure black (#000000) background. No altar, no bowl, no text.
```
Salvar: `vfx_chama_eco_tira.png`

### A3. Clarão do descanso (4 quadros, opcional)
Toca uma vez quando o jogador descansa. Hoje o altar só pisca branco.
```
STYLE GUIDE — "Ecos do Abismo", a 2D side-scrolling dark fantasy metroidvania.
Rendering: stylized hand-painted 2D game art, soft glow, clean shapes. No photorealism.
Accent: spectral teal (#3FE0D0-ish) with a pale white core.

Create a horizontal sprite strip of 4 frames of a REST BURST effect for a 2D side-view game: a soft ring of spectral-teal light expanding outward from the center, with small rising echo motes (tiny glowing teal particles) drifting upward.
Frame 1: small bright flash; frame 2: ring expanding; frame 3: wide faint ring, motes rising; frame 4: almost gone, a few motes left.
Frames 256x256 each, left to right, no gaps (total 1024x256). Pure black (#000000) background. No text.
```
Salvar: `vfx_descanso_tira.png`

---

## 3. Letras do jogo

### Por que as letras NÃO vêm de imagem
Os textos do jogo ("[E] Descansar", menus, nomes de itens, números) mudam o tempo todo.
Por isso vêm de um **arquivo de fonte** (`.ttf`), que o Godot desenha em qualquer tamanho e com
qualquer texto. Além disso, IA de imagem costuma **errar letras** em palavras.

O que a IA faz bem, e fica bonito, é:
- **teclas desenhadas** (uma pedra com a letra "E" gravada), no lugar do texto "[E]";
- uma **placa** decorada atrás do texto.

### Escolha a fonte (decisão sua)
Separei 5 fontes gratuitas (licença SIL Open Font License: uso comercial permitido, basta
incluir o arquivo de licença no jogo). Todas têm os acentos do português (ç, ê, é, ã).
Veja a comparação em **`docs/05_ai_handoffs/fontes_candidatas.jpg`**:

| Nº | Fonte | Caráter |
|---|---|---|
| 1 | **Cinzel** | Letras romanas gravadas em pedra. Solene, "monumental", combina com os Colossos. A mais "Souls". |
| 2 | **IM Fell English SC** | Impressão antiga, irregular. Bem melancólica, mas menos legível em tamanho pequeno. |
| 3 | **Alegreya SC** | Clássica e caligráfica, a mais legível em tamanho pequeno. |
| 4 | **Cormorant SC** | Elegante e fina. Bonita em títulos, some em tamanho pequeno. |
| 5 | **Spectral SC** | Sóbria, firme e legível. Menos personalidade. |

**Minha sugestão:** **Cinzel** para títulos e **Alegreya SC** para textos pequenos (avisos, HUD, menus).
Me diga os números que você prefere. Eu baixo, coloco em `assets/fonts/` com a licença e aplico
num tema único do Godot, para todo texto do jogo seguir o mesmo estilo.

### L1. Teclas desenhadas (folha com várias teclas)
```
STYLE GUIDE — "Ecos do Abismo", a 2D side-scrolling dark fantasy metroidvania.
Mood: ruin, melancholy, mystery. NOT cartoonish, NOT glossy modern UI.
Rendering: stylized hand-painted 2D game art, crisp readable shapes, clean edges.
Palette: cold greys, faded black, aged off-white, worn gold. Accent: a faint spectral teal (#3FE0D0-ish) glow inside the carved letters.

Create a UI sprite sheet of KEYBOARD KEY ICONS for a dark fantasy game, arranged in a grid of 4 columns x 2 rows, evenly spaced.
Each key is a small, slightly worn square tablet of grey stone with beveled edges and a thin worn-gold rim, seen straight from the front. The symbol is carved into the stone and filled with a faint teal glow.
Keys, in order: "E", "J", "K", "A", "D", a wide "SPACE" key (spanning 2 cells in the bottom row), "SHIFT".
The letters must be large, simple, bold capital letters, perfectly readable, exactly as written. No other text.
Each square key about 200x200 px; canvas 1024x512. Flat solid magenta (#FF00FF) background. No shadows.
```
Salvar: `ui_teclas_01.png`

> Confira as letras. Se alguma sair errada ou deformada, peça só ela:
> `Create only the "E" key, same style, single 256x256 image.`

### L2. Placa para textos curtos (sem texto)
É o "fundo" do aviso "[E] Descansar". O texto vem da fonte, por cima.
```
STYLE GUIDE — "Ecos do Abismo", a 2D side-scrolling dark fantasy metroidvania.
Mood: ruin, melancholy, mystery. NOT cartoonish, NOT glossy modern UI.
Rendering: stylized hand-painted 2D game art, crisp readable shapes, clean edges.
Palette: cold greys, faded black, aged off-white, worn gold.

Create a single UI element: an EMPTY horizontal plaque for short text in a dark fantasy game.
A thin, dark slate-grey stone plate, slightly translucent-looking, with a simple worn-gold border line and small decorative corner notches. The center must be plain and EMPTY (no text, no symbols), so text can be placed on top.
Keep all decoration on the border so the plaque can be stretched horizontally (9-slice): the left and right ends are decorated, the middle is a plain repeatable band.
Canvas 1024x256, plaque about 960x160. Flat solid magenta (#FF00FF) background. No text anywhere.
```
Salvar: `ui_placa_texto_01.png`

### L3. Logotipo "Ecos do Abismo" (opcional, para a tela de título)
O título é o único texto que vale desenhar como imagem: é fixo e pode ter acabamento artístico.
```
STYLE GUIDE — "Ecos do Abismo", a 2D side-scrolling dark fantasy metroidvania.
Mood: ruin, melancholy, mystery, corrupted spirituality. NOT cartoonish.
Palette: aged off-white and worn gold letters, cracked like old stone; accent: faint spectral teal glow leaking from the cracks.

Create a game title logo with the exact text "Ecos do Abismo" (Portuguese, exactly this spelling, capital E and A).
Elegant Roman-style serif capitals carved in cracked pale stone, with thin worn-gold edges; small teal light leaking through a few cracks; a few tiny fragments drifting off the letters to the side, like echoes.
Centered, horizontal layout, highly readable. Canvas 1536x512. Flat solid magenta (#FF00FF) background. No other text.
```
Salvar: `logo_ecos_do_abismo_01.png`. **Confira a grafia** letra por letra antes de me mandar.

---

## 4. O que eu faço quando você mandar
- **Altar:** troco os polígonos pelo sprite. A chama vira um efeito animado que só aparece depois do primeiro descanso. O clarão (A3) toca a cada descanso.
- **Teclas e placa:** o aviso vira "[pedra com E] Descansar" sobre a placa. As teclas ficam prontas para futuros tutoriais ("[J] Atacar", "[SHIFT] Esquivar").
- **Fonte:** tema único no Godot (`assets/ui/tema_padrao.tres`), usado pela HUD e por todos os avisos.

---

## 5. Quando a IA errar — frases de correção
- Fundo errado: `The background must be a single flat solid color #FF00FF (or #000000 for light effects), no gradient, no texture, no shadow.`
- Altar em perspectiva de cima: `Straight-on side view, like a prop in a 2D side-scrolling game. Do not show the top surface from above.`
- Chama com fogo no altar (A1): `Remove the fire completely. Only cold grey ash in the bowl, no glow.`
- Letra errada nas teclas: `The letters must be exactly: E, J, K, A, D, SPACE, SHIFT. Simple bold capitals, nothing else.`
- Texto na placa: `The plaque must be completely empty in the center. No letters, no runes, no symbols.`
- Ficou realista/3D demais: `Less realistic: stylized hand-painted 2D game art, simpler shapes, fewer tiny details, clean readable silhouette.`

---

## 6. Ordem recomendada
1. Escolher as fontes (seção 3) → 2. A1 altar → 3. A2 chama → 4. L1 teclas → 5. L2 placa → 6. A3 clarão (opcional) → 7. L3 logo (opcional).
