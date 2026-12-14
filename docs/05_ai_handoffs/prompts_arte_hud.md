# Prompts de Arte — HUD (vida, stamina, mana e eco)

Prompts prontos para gerar no ChatGPT (imagens) ou no Gemini a arte da **HUD**, que hoje é só texto
("HP: 340 / 340").

Os prompts estão em **inglês** porque os geradores de imagem seguem melhor instruções em inglês.
As explicações estão em português. Cada bloco já vem **completo**: copie a caixa cinza inteira e cole.

---

## 1. Passo a passo (leia uma vez)

1. Abra uma **conversa nova** no ChatGPT (ou Gemini).
2. Copie um bloco inteiro (tudo dentro da caixa cinza), cole e envie.
3. Se não gostar, peça de novo ou use uma frase de correção (seção 4).
4. Baixe e salve com o nome indicado embaixo do bloco.
5. Me envie as imagens aqui no chat. Eu recorto o fundo e monto a HUD no Godot.

Fundo: **magenta liso `#FF00FF`** em todas as peças desta página.

---

## 2. A proposta (decisão sua)

Canto superior esquerdo da tela, no estilo dos Souls e do Hollow Knight:

```
 ( medalhão )══════════════════════╗   ← vida (vermelho escuro)
 (  com o   )═════════════╗            ← stamina (dourado gasto)
 (  cristal )══════════╗               ← mana (azul frio)
    ◆ 1250                             ← eco carregado (ícone teal + número)
```

- **Medalhão**: disco de pedra antiga com um **cristal teal rachado** no centro (a alma do Eco-Vagante).
  Ele "segura" as três barras.
- **Barras**: uma moldura de pedra e metal gasto, com o miolo vazio. O comprimento de cada barra
  cresce com o atributo (mais Vigor = barra de vida mais longa), como em Dark Souls. Por isso a
  moldura precisa ter **pontas decoradas e o meio liso**: eu estico só o meio no Godot.
- **Cores das barras**:
  - vida: **vermelho escuro desbotado**;
  - stamina: **dourado gasto**;
  - mana: **azul frio acinzentado**.

  O **teal** fica reservado para o Eco, como no resto do jogo.
- **Eco**: um pequeno **fragmento teal** brilhando, ao lado do número.
- Efeitos que eu faço em código, sem arte nova:
  - um "rastro" claro na barra quando você leva dano (a parte perdida some devagar);
  - o número do eco contando quando você ganha eco;
  - o cristal do medalhão perdendo o brilho enquanto há eco perdido na sombra.

Se quiser outra disposição ou outras cores, me diga antes de gerar.

---

## 3. Os prompts

### H1. Moldura da barra (vazia) — FAÇA PRIMEIRO
Uma só moldura serve para as três barras.
```
STYLE GUIDE — "Ecos do Abismo", a 2D side-scrolling dark fantasy metroidvania.
Mood: ruin, melancholy, mystery, corrupted spirituality. NOT clean medieval fantasy, NOT cartoonish, NOT anime, NOT sci-fi.
Rendering: stylized hand-painted 2D game UI art, crisp readable shapes, soft shading, subtle texture, clean edges.
Palette (base): cold greys, faded black, aged off-white, worn gold, dark mineral brown.

Create a single EMPTY horizontal status-bar FRAME for a video game HUD (health bar style), seen perfectly flat and straight-on.
A long, thin frame made of dark weathered stone with thin worn-gold metal trim. The LEFT end has a small carved cap; the RIGHT end has a small pointed carved cap. The long MIDDLE section is plain and uniform (no ornaments in the middle), so it can be stretched.
The inside of the frame is completely EMPTY and shows the flat magenta background (no fill, no liquid, no color inside).
Proportions: very wide and short, about 12 times wider than tall. Canvas 1536x256, the frame about 1400 px wide and 110 px tall, centered.
Flat solid magenta (#FF00FF) background everywhere, including inside the frame. No shadow, no text, no icons.
```
Salvar: `hud_moldura_barra_01.png`

### H2. Preenchimento das barras (3 cores)
O "líquido" que fica dentro da moldura.
```
STYLE GUIDE — "Ecos do Abismo", a 2D side-scrolling dark fantasy metroidvania.
Rendering: stylized hand-painted 2D game UI art, subtle texture, clean edges. No photorealism.

Create three horizontal FILL STRIPS for video game status bars, stacked vertically with a big gap between them, all the same size, seen perfectly flat.
Each strip is a perfect long rectangle with straight edges, filled with a subtle painted texture: soft vertical streaks like thick ink or smoke, a slightly brighter thin highlight line along the top edge and a slightly darker bottom edge. The texture must be even along the whole length (it will be cut and repeated).
Strip 1 (top): deep faded crimson red (around #8E2A2A).
Strip 2 (middle): worn antique gold (around #B8963E).
Strip 3 (bottom): cold greyish blue (around #4A6FA5).
Canvas 1536x768. Each strip about 1400 px wide and 80 px tall. Flat solid magenta (#FF00FF) background. No frame, no text, no icons.
```
Salvar: `hud_preenchimentos_01.png`

### H3. Medalhão com o cristal
```
STYLE GUIDE — "Ecos do Abismo", a 2D side-scrolling dark fantasy metroidvania.
Mood: ruin, melancholy, mystery, corrupted spirituality. NOT clean medieval fantasy, NOT cartoonish, NOT anime.
Rendering: stylized hand-painted 2D game UI art, crisp readable shapes, soft shading, subtle texture, clean edges.
Palette (base): cold greys, faded black, aged off-white, worn gold, dark mineral brown.
Accent: spectral teal (#3FE0D0-ish) used only in the crystal.

Create a single round HUD MEDALLION for a video game, seen perfectly flat and straight-on.
A thick disc of dark cracked ancient stone with a thin worn-gold rim and faint carved runes around the edge. In the center, set into the stone, a small cracked crystal shard glowing softly in spectral teal with a pale white core — like a captured soul.
Slight chips and cracks on the stone, a little moss-grey dust. Symmetric, centered.
Canvas 512x512, medallion about 420 px wide, centered. Flat solid magenta (#FF00FF) background. No text, no shadow.
```
Salvar: `hud_medalhao_01.png`

### H4. Ícone do Eco
Aparece ao lado do número de eco carregado.
```
STYLE GUIDE — "Ecos do Abismo", a 2D side-scrolling dark fantasy metroidvania.
Rendering: stylized hand-painted 2D game UI icon, crisp readable silhouette, soft glow, clean edges.
Accent: spectral teal (#3FE0D0-ish) with a pale white core.

Create a single small game ICON: a floating ECHO FRAGMENT — a small sharp crystal shard of spectral teal light with a pale white core, with a soft wispy trail curling below it like a tiny ghost flame.
Must read clearly when shown very small (32 px). Simple, bold silhouette, centered, upright.
Canvas 512x512, icon about 360 px tall, centered. Flat solid magenta (#FF00FF) background. No text, no frame, no shadow.
```
Salvar: `hud_icone_eco_01.png`

---

## 4. Frases de correção

Cole na mesma conversa, depois da imagem:
- "Make the middle section of the frame plain and identical along its length, ornaments only at the two ends."
- "The inside of the frame must be empty magenta, with no color or liquid."
- "Less ornate, simpler and more worn."
- "Make it flatter, no perspective, perfectly straight horizontal edges."
- "Use a perfectly flat magenta #FF00FF background, no gradient, no shadow."

---

## 5. Frascos de cura (arte provisória hoje)

Os frascos já funcionam no jogo, mas com arte provisória: um frasco âmbar desenhado por código
(`assets/ui/hud/icone_frasco.png`). O mesmo desenho aparece no Fragmento de Frasco da fase.
A cor da cura é **âmbar quente**, para não confundir com o teal do Eco nem com o azul da mana.

### H5. Ícone do frasco (HUD)
```
STYLE GUIDE — "Ecos do Abismo", a 2D side-scrolling dark fantasy metroidvania.
Mood: ruin, melancholy, mystery, corrupted spirituality. NOT clean medieval fantasy, NOT cartoonish, NOT anime.
Rendering: stylized hand-painted 2D game UI icon, crisp readable silhouette, soft shading, clean edges.
Palette (base): cold greys, faded black, aged off-white, worn gold, dark mineral brown.

Create a single small game ICON: an old healing FLASK seen from the side. A round-bellied flask of thick, slightly cloudy glass with a short neck, a worn-gold metal collar and a dark cork. Inside, a warm glowing AMBER liquid (around #E8963A) fills about two thirds of the flask, with a soft pale-gold highlight.
Simple, bold silhouette that reads clearly at 28 px tall. Upright, centered.
Canvas 512x512, flask about 400 px tall, centered. Flat solid magenta (#FF00FF) background. No text, no frame, no shadow.
```
Salvar: `hud_icone_frasco_01.png`

### H6. Fragmento de Frasco (item na fase)
O item que aumenta o número de frascos. Ele fica flutuando no cenário.
```
STYLE GUIDE — "Ecos do Abismo", a 2D side-scrolling dark fantasy metroidvania.
Mood: ruin, melancholy, mystery, corrupted spirituality. NOT clean medieval fantasy, NOT cartoonish, NOT anime.
Rendering: stylized hand-painted 2D game art, crisp readable silhouette, soft glow, clean edges.
Palette (base): cold greys, faded black, aged off-white, worn gold, dark mineral brown.

Create a single small collectible ITEM for a 2D side-view game: a curved SHARD of a broken glass flask, with a piece of the worn-gold collar still attached. A few drops of warm glowing AMBER liquid (around #E8963A) cling to the inside of the glass, giving off a soft amber glow.
Must read clearly at 32 px tall. Upright, centered, slightly tilted.
Canvas 512x512, item about 360 px tall, centered. Flat solid magenta (#FF00FF) background. No text, no frame, no shadow.
```
Salvar: `item_fragmento_frasco_01.png`

### H7. Eco-Vagante bebendo o frasco (4 quadros)
Use as regras do `prompts_arte_player_feel_1.md`: anexe `assets/source/ecovagante_referencia_01.jpg`
e cole o bloco de estilo de lá. Hoje o jogo usa a animação parada (idle) com um brilho âmbar.
```
[cole o STYLE GUIDE do prompts_arte_player_feel_1.md]

Using the attached reference sheet, create a horizontal sprite strip of 4 frames of the character DRINKING a healing flask, pure side view facing RIGHT, same character, scale and colors.
The sword stays lowered in the right hand; the small round flask with glowing AMBER liquid is held in the LEFT hand.
Frame 1: left hand brings the flask up toward the face.
Frame 2: the hood tilts back slightly, the flask is lifted under the cloth mask (drinking).
Frame 3: the flask lowers, a soft warm amber glow spreads over the chest.
Frame 4: recovery — arm lowering, glow fading.
Frames 512x512 each, left to right, no gaps (total 2048x512). Feet baseline consistent. Flat solid magenta (#FF00FF) background. No ground shadow, no text, no frame borders.
```
Salvar: `ecovagante_beber_tira.png`
