# Prompts de arte — Vagante agarrado na parede (Garra)

**Status (18/12):** ⬜ a gerar. Hoje, agarrado, o Vagante usa a pose de queda.

**Como a Garra funciona (para desenhar no ritmo certo):**
- no ar, encostado numa parede lisa e segurando para ela, o Vagante **agarra**: fica de **costas para a parede**,
  olhando para fora, e **escorrega devagar**;
- do agarrado ele pula para longe da parede (o pulo usa a tira de pulo que já existe: não precisa desenhar).

Uma tira por arma, **3 quadros**: 1 = agarrou (o tranco); 2–3 = escorregando (repetem em laço).

**Visual (aprovado pelo dev, 18/12):** a Garra é a mesma dos riscos do medalhão. Quando ele agarra, a mão de
trás ganha **três garras curtas de luz teal espectral** que se cravam na pedra. A outra mão segura a arma, baixa.

**Regras (iguais às das outras tiras do player):**
- vista lateral pura, olhando para a **DIREITA**, mesma escala das tiras antigas (em pé teria ~400 px);
- a parede **não** é desenhada: ela é uma linha vertical invisível a **120 px da borda esquerda** de cada quadro.
  As costas, a mão de trás (com as garras) e a sola da bota de trás encostam nessa linha, no mesmo x em todos os
  quadros;
- ele está no ar: nada de chão nem de sombra;
- sem faíscas, poeira ou rastro de arranhão (o jogo desenha os seus);
- fundo magenta liso **#FF00FF** (não rosa), sem texto, sem bordas;
- quadros 512×512 lado a lado, sem espaço entre eles (total 1536×512).

Ordem: **G1** primeiro (com a espada); depois **G2** e **G3** editando a G1 (só troca a arma, como as tiras de
movimento do machado e das Lâminas).

---

## G1 — Agarrado, com a espada: `ecovagante_garra_tira.jpg`

Anexe `assets/source/ecovagante_referencia_01.jpg` e `assets/source/ecovagante_jump_tira.jpg`.

```
STYLE GUIDE — "Ecos do Abismo", a 2D side-scrolling dark fantasy metroidvania.
Mood: ruin, melancholy, mystery, corrupted spirituality. NOT clean medieval fantasy, NOT cartoonish, NOT anime.
Rendering: stylized hand-painted 2D game art, crisp readable silhouette, soft cel-like shading, subtle texture, clean edges suitable for a game sprite. No photorealism, no 3D render look.
Palette (base): cold greys, faded black, aged off-white, worn gold, dark mineral brown.
Accent: spectral teal (#3FE0D0-ish) for the eyes, chest rune, the sword and the claws.
Lighting: neutral, even, from upper left. Readability over detail. Pure side view.
```

```
Using the attached character reference and the attached jump strip (same character, same scale, same sword; teal glow on the eyes, chest rune and blade), create a horizontal sprite strip of 3 frames of the Echo-Wanderer CLINGING TO A SHEER WALL that is BEHIND HIM, on his left. Pure side view, he faces RIGHT, away from the wall. The wall is NOT drawn: it is an invisible vertical line 120 px from the left edge of every frame; his back, his back hand and the sole of his back boot touch that line in every frame.
His back hand (the one nearest the wall) has three short curved claws of translucent spectral teal light growing from the fingertips, dug into the invisible wall. His other hand holds the sword low, pointing down and slightly forward, away from the wall. He is in mid-air: no ground.
Frame 1: GRAB: the moment he catches the wall: body compressed, knees pulled up, back boot slammed flat against the wall, the clawed hand reaching up and back above the shoulder, the hood tilted down, the cloak flung up by the sudden stop.
Frame 2: SLIDE: hanging, sliding down slowly: back flat against the wall, clawed hand above the shoulder digging in, knees bent with the back boot braced on the wall and the front leg hanging a little forward, the cloak hanging down along the wall.
Frame 3: SLIDE (loop with frame 2): the same pose with a small change: the clawed hand slightly lower, the front leg slightly raised, the cloak tips swaying.
Frames 512x512 each, left to right, no gaps (total 1536x512). The character, if he stood up straight, would be about 400 px tall; keep the whole body inside each frame. No sparks, no dust, no scratch trail, no motion lines. Flat solid magenta (#FF00FF) background. No shadow, no text, no frame borders.
```

Salvar: `assets/source/ecovagante_garra_tira.jpg`.

---

## G2 — Agarrado, com o Machado de Ásper: `ecovagante_machado_garra_tira.jpg`

Anexe a G1 e `assets/source/vila/machado_asper_emblema.jpg` (para a forma do machado).

```
Edit the attached sprite strip. Keep EVERYTHING exactly the same: the same number of frames, the same frame size and spacing, the same character, poses, proportions, cloak, the teal claws on the back hand, colors, lighting, the same position against the invisible wall, the same flat magenta (#FF00FF) background. Change ONLY the weapon: replace the sword with the great axe of the attached emblem (long haft, single heavy blade with a teal glow), held in the same hand, low, the head of the axe hanging down and slightly forward, away from the wall. No other change.
```

Salvar: `assets/source/ecovagante_machado_garra_tira.jpg`.

---

## G3 — Agarrado, com as Lâminas Gêmeas: `ecovagante_laminas_garra_tira.jpg`

Anexe a G1 e `assets/source/cavernas/laminas_gemeas_emblema.jpg` (para a forma das lâminas).

```
Edit the attached sprite strip. Keep EVERYTHING exactly the same: the same number of frames, the same frame size and spacing, the same character, poses, proportions, cloak, colors, lighting, the same position against the invisible wall, the same flat magenta (#FF00FF) background. Change ONLY the weapons: replace the sword with ONE short, slim, slightly curved single-edged blade of translucent spectral teal light, exactly the shape of the attached emblem, held the same way, low, point down. The back hand keeps its three teal claws dug into the wall AND also holds the second blade in a reverse grip, the blade lying flat along the forearm, point toward the elbow. No other change.
```

Salvar: `assets/source/ecovagante_laminas_garra_tira.jpg`.

---

## Depois de gerar
**Feito (19/12):** as três tiras estão em `assets/source/ecovagante_*garra_tira.jpg` e nas folhas.

O agente de código:
- acrescenta uma linha `cling` (3 quadros) **no fim** das três folhas (espada, machado, Lâminas) com
  `tools/levels/cavernas/processar_garra.py` (espada: linha 19, quadros 114–116; machado e Lâminas: linha 20,
  quadros 120–122; cada arma diz os seus em `WeaponData.cling_frames`);
- a animação `cling` (o 1º quadro uma vez, depois 2–3 em laço) entra quando `PlayerClaw.is_clinging` (sinal
  `clung`), no `PlayerVisuals`, com o sprite virado para fora da parede;
- confere no jogo que as costas encostam na parede (a linha dos 120 px vira a borda do corpo de colisão).
