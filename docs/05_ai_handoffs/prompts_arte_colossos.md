# Prompt de Arte — Colossos Semienterrados (Salão dos Colossos, Área 4)

Decisão do dev (14/12): no meio do Salão, os arcos de tijolo saem e entram **colossos como plataformas**.
Cada colosso é uma estátua gigante **afundada no chão até o peito**, com os braços abertos agarrando o
entulho. O corpo forma um "morro" que o player escala pelos dois lados, e por cima dele passa a rota alta.

Hoje o jogo desenha uma **silhueta provisória** (`scripts/world/colossus.gd`). Quando a arte chegar, ela
entra no lugar sem mudar a fase: basta seguir o **molde**.

## O molde (anexe no pedido!)
`docs/05_ai_handoffs/colosso_molde.png`: 960 × 832 px.
- Cada quadradinho = 1 tile do jogo (64 px na imagem = 32 px no jogo). O colosso ocupa 15 × 12 tiles.
- **Blocos cinza** = onde é pedra sólida (o player colide). A arte tem que **preencher** esses blocos.
- **Linha teal no topo de cada bloco** = onde o player **pisa**. A superfície de cima da arte tem que ficar
  nessa altura (até ~6 px de diferença). Isso é o mais importante: se o ombro da arte ficar mais alto ou
  mais baixo que a linha, o player vai parecer flutuar ou afundar.
- Faixa cinza escura embaixo = chão da sala (NÃO desenhar, é só referência).
- Pode sair um pouco do molde **para os lados e para cima** com detalhes finos (pano, borda do capuz),
  mas **não** pode deixar buraco dentro de um bloco cinza.

Degraus (da esquerda para a direita): entulho (2 tiles, topo na linha 9) → mão (2, linha 6) → ombro
(2, linha 3) → cabeça/capuz (3, linha 0) → ombro → mão → entulho. Cada degrau tem 3 tiles de altura:
é o pulo confortável do player.

## Prompt (cole com o molde anexado)
```
STYLE GUIDE — "Ecos do Abismo", a 2D side-scrolling dark fantasy metroidvania.
Mood: ruin, melancholy, mystery, corrupted spirituality. NOT clean medieval fantasy, NOT cartoonish, NOT anime.
Rendering: stylized hand-painted 2D game art, crisp readable silhouette, soft cel-like shading, subtle texture, clean edges suitable for a game sprite. No photorealism, no 3D render look.
Palette (base): cold greys, faded black, aged off-white, worn dull gold, dark mineral brown.
Lighting: neutral, even, from upper left.

Using the attached template as an EXACT shape guide, paint a colossal ancient stone statue SUNK INTO THE
GROUND up to its chest, seen in pure side-on front view: a hooded faceless guardian (same family as a
hooded stone knight holding a sword), its head and hood at the top center, broad flat stone pauldrons on
both shoulders, and both huge arms spread out to the sides with the stone hands gripping piles of rubble.
The walkable top surfaces must match the cyan lines of the template: flat top of the hood, flat tops of
both pauldrons, flat backs of both hands, flat tops of both rubble piles. Fill every grey block completely
with stone (no holes). Cracks, moss-like grey lichen, chipped edges, a few worn gold trims on the pauldrons,
a faint teal glow deep inside the dark hood.
Image size 960x832. Paint ONLY the statue and rubble; everything else flat solid magenta (#FF00FF),
including the dark grey strip at the bottom (that is the room floor, do not paint it). No text, no grid lines.
```
Salvar: `assets/source/colosso_enterrado.png` (fonte) — o agente de código recorta o magenta e a faixa do chão (fica 960 × 768), reduz para
480 × 384 e salva em `assets/sprites/world/ruinas/colosso_enterrado.png`.

Dica: peça também uma **variação** (mão direita segurando uma espada quebrada, capuz rachado) para o
segundo colosso não ficar igual ao primeiro. O jogo também pode espelhar (`flip_h`).
