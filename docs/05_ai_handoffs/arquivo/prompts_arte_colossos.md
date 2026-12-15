# Prompt de Arte — Colossos Semienterrados (Salão dos Colossos, Área 4)

Decisão do dev (14/12): no meio do Salão, os arcos de tijolo saem e entram **colossos como plataformas**.
Cada colosso é uma estátua gigante **afundada no chão**, **de costas para a esquerda**, com o braço direito
estendido e a mão apoiada no chão. É assimétrico de propósito: do lado direito há degraus (entulho, mão,
ombro, cabeça) para quem caiu subir e retomar a rota alta; o lado esquerdo (costas e manto) é liso, para o
chão de baixo nunca virar atalho para a frente.

**Status (14/12):** arte do 1º colosso integrada (`assets/source/colosso_enterrado.jpg` → `assets/sprites/world/ruinas/colosso_enterrado.png`) e a variação do 2º (`colosso_enterrado_b.jpg` → `colosso_enterrado_b.png`: capuz rachado, mão na espada quebrada). A colisão segue o contorno da arte, então pequenas diferenças do molde (ex.: capuz arredondado) não fazem o player flutuar; mas os degraus precisam continuar a 3 tiles um do outro.

## O molde (anexe no pedido!)
`docs/05_ai_handoffs/colosso_molde.png`: 640 × 832 px.
- Cada quadradinho = 1 tile do jogo (64 px na imagem = 32 px no jogo). O colosso ocupa 10 × 12 tiles.
- **Blocos cinza** = onde é pedra sólida (o player colide). A arte tem que **preencher** esses blocos.
- **Linha teal no topo de cada bloco** = onde o player **pisa**. A superfície de cima da arte tem que ficar
  nessa altura (até ~6 px de diferença). Isso é o mais importante: se o ombro da arte ficar mais alto ou
  mais baixo que a linha, o player vai parecer flutuar ou afundar.
- Faixa cinza escura embaixo = chão da sala (NÃO desenhar, é só referência).
- Pode sair um pouco do molde **para os lados e para cima** com detalhes finos (pano, borda do capuz),
  mas **não** pode deixar buraco dentro de um bloco cinza.

Blocos (da esquerda para a direita): capuz + costas (topo plano de 2 tiles na linha 0; o lado esquerdo é uma
**curva**: capuz arredondado e manto caindo até o chão, abrindo um pouco na base — nunca um corte reto) → ombro (2, linha 3) → mão (2, linha 6) → entulho (2, linha 9). Cada degrau tem 3 tiles de
altura: é o pulo confortável do player. A face esquerda **não pode** ter saliências onde se apoiar.

## Prompt (cole com o molde anexado)
```
STYLE GUIDE — "Ecos do Abismo", a 2D side-scrolling dark fantasy metroidvania.
Mood: ruin, melancholy, mystery, corrupted spirituality. NOT clean medieval fantasy, NOT cartoonish, NOT anime.
Rendering: stylized hand-painted 2D game art, crisp readable silhouette, soft cel-like shading, subtle texture, clean edges suitable for a game sprite. No photorealism, no 3D render look.
Palette (base): cold greys, faded black, aged off-white, worn dull gold, dark mineral brown.
Lighting: neutral, even, from upper left.

Using the attached template as an EXACT shape guide, paint a colossal ancient stone statue SUNK INTO THE
GROUND, seen in pure side view, facing RIGHT: a hooded faceless guardian (same family as a hooded stone
knight holding a sword). Its hooded head and its back/cloak fill the left grey shape: a rounded hood on top, and a heavy stone
cloak that falls in a natural CURVE down to the ground, flaring slightly at the base (organic drapery with
deep folds — NOT a straight vertical edge, NOT a box; follow the curved grey outline of the template); a broad flat stone pauldron
steps down to the right, then the huge right arm reaches down and the flat back of its stone hand rests on
the ground, then a pile of rubble. The walkable top surfaces must match the cyan lines of the template:
flat top of the hood, flat top of the pauldron, flat back of the hand, flat top of the rubble. Fill every grey block completely
with stone (no holes). Cracks, moss-like grey lichen, chipped edges, a few worn gold trims on the pauldrons,
a faint teal glow deep inside the dark hood.
Image size 640x832. Paint ONLY the statue and rubble; everything else flat solid magenta (#FF00FF),
including the dark grey strip at the bottom (that is the room floor, do not paint it). No text, no grid lines.
```
Salvar: `assets/source/colosso_enterrado.png` (fonte) — o agente de código recorta o magenta e a faixa do chão (fica 640 × 768), reduz para
320 × 384 e salva em `assets/sprites/world/ruinas/colosso_enterrado.png`.

Dica: peça também uma **variação** (mão direita segurando uma espada quebrada, capuz rachado) para o
segundo colosso não ficar igual ao primeiro, **mantendo o mesmo molde**. (Não espelhe: o lado liso tem que
ficar sempre à esquerda.)
