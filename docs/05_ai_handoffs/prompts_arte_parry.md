# Prompts de arte — Parry (aparar)

**Status:** pendente. O parry já funciona no jogo com quadros provisórios do golpe pesado
(guarda = quadro 84, aparou = 86 → 89, errou = 88 → 89). Quando a tira chegar, eu corto e troco os quadros
(os tempos do jogo não mudam).

**Como o parry funciona (para desenhar no ritmo certo):**
- o jogador aperta U / LB: o Vagante fica parado na **guarda** durante a janela (~0,15 s);
- **aparou** (o golpe inimigo chegou na janela): a lâmina desvia o golpe para cima, com um estalo de faísca
  (a faísca é do jogo, não desenhe), e ele volta à guarda (~0,2 s);
- **errou** (a janela passou sem golpe): ele fica um instante desequilibrado, aberto (~0,35 s).

Uma tira só, **5 quadros**: 1 = guarda; 2–3 = aparou; 4–5 = errou.

**Regras (iguais às das outras tiras do player):**
- vista lateral pura, olhando para a **DIREITA**, mesma escala e mesma espada das tiras antigas;
- os pés na mesma linha de chão em todos os quadros (ele não sai do lugar);
- sem rastro, faísca ou efeitos (o jogo desenha os seus);
- fundo magenta liso **#FF00FF** (não rosa), sem sombra, sem texto, sem bordas;
- quadros 512×512 lado a lado, sem espaço entre eles (total 2560×512).

Anexe `assets/source/ecovagante_referencia_01.jpg` e `assets/source/ecovagante_golpe_pesado_tira.jpg`.
Depois de gerar, salve em `assets/source/ecovagante_parry_tira.png` e me avise.

## Prompt — `ecovagante_parry_tira.png`

Cole o guia de estilo antes:

```
STYLE GUIDE — "Ecos do Abismo", a 2D side-scrolling dark fantasy metroidvania.
Mood: ruin, melancholy, mystery, corrupted spirituality. NOT clean medieval fantasy, NOT cartoonish, NOT anime.
Rendering: stylized hand-painted 2D game art, crisp readable silhouette, soft cel-like shading, subtle texture, clean edges suitable for a game sprite. No photorealism, no 3D render look.
Palette (base): cold greys, faded black, aged off-white, worn gold, dark mineral brown.
Lighting: neutral, even, from upper left. Readability over detail. Pure side view.
```

```
Using the attached character reference and heavy attack strip (same character, scale and sword; teal glow on the eyes, chest rune and blade), create a horizontal sprite strip of 5 frames of the Echo-Wanderer PARRYING (deflecting an enemy's blow with his sword, no shield), pure side view facing RIGHT. The enemy is NOT drawn.
Frame 1: GUARD: feet planted wide and low, knees bent, the sword held diagonally in front of the body with both hands, blade angled up and forward (hilt at the hip, tip above the head level), braced for an incoming strike; cloak hanging still.
Frame 2: DEFLECT: the blade sweeps up and outward, knocking the invisible enemy weapon aside; arms extended forward and up, torso leaning slightly back from the impact, cloak flicking back.
Frame 3: deflect follow-through: sword coming back down to a ready position in front of him, weight shifting forward, poised to counterattack.
Frame 4: MISSED PARRY: off balance, the sword swung too early and now low and out of line to the side, torso twisted and open, one foot slipping back.
Frame 5: recovering from the miss: straightening up, pulling the sword back toward the guard, still exposed.
Frames 512x512 each, left to right, no gaps (total 2560x512). Standing character about 400 px tall; the feet stay on the same ground line in every frame (he does not move from his spot). No spark, no slash effect, no motion trail. Flat solid magenta (#FF00FF) background. No ground shadow, no text, no frame borders.
```
