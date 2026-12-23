# Prompts de arte: elites (Última Vigília e Golem Espelhado)

> Aprovadas pelo dev em 22/12 (`docs/01_game_design/proposta_elites.md`). Este arquivo é **gerado**: para mudar o estilo ou um
> quadro, edite `tools/art/gen_prompts_elites.py` e rode de novo.

**Como usar:** um prompt = uma imagem. Faça primeiro a **referência** (EV1 e EG1), aprove, e **anexe a referência** em todas as
outras; da 3ª imagem em diante, anexe também uma tira já aprovada, para a escala não mudar. Se vier com o número errado de
quadros, gere de novo numa conversa nova.

**Cores que são regra do jogo:** teal = dá para aparar; laranja = não dá. Na Vigília só o fogo é laranja, e ela não tem teal.

**Onde salvar:** Vigília em `assets/source/vila/`; Golem em `assets/source/cavernas/`. Pode me mandar aos poucos: ⭐ são as mais
importantes, porque mostram os avisos dos golpes.

## Lista

| Feito | Código | Imagem | Quadros |
|---|---|---|---|
| ☐ | EV1 | Referência da Última Vigília ⭐ | — |
| ☐ | EV2 | De costas, olhando a ponte | 2 |
| ☐ | EV3 | Percebe o jogador e se vira | 3 |
| ☐ | EV4 | Andar | 6 |
| ☐ | EV5 | Corte segurado: levanta a espada ⭐ | 3 |
| ☐ | EV6 | Corte segurado: treme ⭐ | 2 |
| ☐ | EV7 | Corte segurado: desce ⭐ | 3 |
| ☐ | EV8 | Recuperar | 2 |
| ☐ | EV9 | Lanterna no chão: aviso ⭐ | 3 |
| ☐ | EV10 | Lanterna no chão: bate ⭐ | 3 |
| ☐ | EV11 | Acende a lâmina (metade da vida) ⭐ | 4 |
| ☐ | EV12 | Andar com a lâmina acesa | 6 |
| ☐ | EV13 | Corte aceso: levanta e segura ⭐ | 3 |
| ☐ | EV14 | Corte aceso: desce ⭐ | 3 |
| ☐ | EV15 | Levou golpe | 2 |
| ☐ | EV16 | Postura quebrada | 4 |
| ☐ | EV17 | Golpe de misericórdia: cai | 5 |
| ☐ | EV18 | Golpe de misericórdia: levanta | 4 |
| ☐ | EV19 | Morte: a lanterna apaga por último ⭐ | 5 |
| ☐ | EV20 | Retrato para os Vestígios | — |
| ☐ | EG1 | Referência do Golem Espelhado ⭐ | — |
| ☐ | EG2 | Parado | 2 |
| ☐ | EG3 | Andar | 4 |
| ☐ | EG4 | Virar | 3 |
| ☐ | EG5 | Maça: aviso ⭐ | 2 |
| ☐ | EG6 | Maça: pancada ⭐ | 2 |
| ☐ | EG7 | Preso: costas à mostra ⭐ | 2 |
| ☐ | EG8 | Fileira de cristais: aviso e golpe ⭐ | 3 |
| ☐ | EG9 | Sacode as costas | 3 |
| ☐ | EG10 | Levou golpe | 2 |
| ☐ | EG11 | As placas quebram (metade da vida) ⭐ | 4 |
| ☐ | EG12 | Postura quebrada | 4 |
| ☐ | EG13 | Cristal que sobe do chão ⭐ | 4 |
| ☐ | EG14 | Cacos das placas | — |
| ☐ | EG15 | Retrato para os Vestígios | — |

O fogo no chão da Vigília já existe (é o do Lanterneiro), e a morte e a 2ª metade da luta do Golem usam a arte do Golem comum.

---

## 1. Última Vigília

### EV1. Referência: `vigilia_referencia.png` (FAÇA PRIMEIRO)

Anexe `assets/source/vila/partido_referencia_01.jpg` e `assets/source/vila/lanterneiro_referencia_01.jpg`.

```
STYLE GUIDE — "Ecos do Abismo", a 2D side-scrolling dark fantasy metroidvania.
Mood: ruin, melancholy, mystery, corrupted spirituality. NOT clean medieval fantasy, NOT cartoonish, NOT anime.
Rendering: stylized hand-painted 2D game art, crisp readable silhouette, soft cel-like shading, subtle texture, clean edges suitable for a game sprite. No photorealism, no 3D render look.
Palette (base): cold greys, faded black, aged off-white, worn gold, dark mineral brown.
Lighting: neutral, even, from upper left. No dramatic background lighting.
Readability over detail. The silhouette must read clearly at small size in pure side view.

THE CHARACTER (keep identical in every image): "the Last Vigil", the last Echo-Wanderer of a bridge watch who never left his post. An upright, tall, gaunt figure, broader and about 20 percent taller than the attached Broken Wanderer. A long heavy watchman's coat of faded black over cold grey rags, torn at the hem, with a short stiff shoulder cape covered in ash; a deep hood, the face only darkness with NO glowing eyes. A dead grey scar where a chest rune used to be. In his RIGHT hand (the hand nearer the viewer) a long, dull grey, chipped longsword. In his LEFT hand an old iron vigil lantern with a small warm orange flame, on a short chain. The lantern flame is the ONLY warm light. NO teal anywhere. He looks tired and dutiful, not angry.

The two attached images are other characters of the same game: use the first for body proportions and rendering style, the second only for the look of the iron lantern. Create a 2D game character reference sheet of "the Last Vigil". Show the SAME character three times side by side, same scale, feet on the same baseline: 1) pure side view facing RIGHT, low guard, sword in the near hand, lantern held forward; 2) the same pose as a flat dark silhouette only; 3) seen from behind in three-quarter view.
Canvas 1536x512, character about 330 px tall. Flat solid magenta (#FF00FF) background. No ground shadow, no text, no labels, no borders.
```

### EV2. De costas, olhando a ponte: `vigilia_costas_tira.png`

2 quadros, no jogo: **laço, antes da luta**. Anexe `vigilia_referencia.png` + uma tira já aprovada.

```
STYLE GUIDE — "Ecos do Abismo", a 2D side-scrolling dark fantasy metroidvania.
Mood: ruin, melancholy, mystery, corrupted spirituality. NOT clean medieval fantasy, NOT cartoonish, NOT anime.
Rendering: stylized hand-painted 2D game art, crisp readable silhouette, soft cel-like shading, subtle texture, clean edges suitable for a game sprite. No photorealism, no 3D render look.
Palette (base): cold greys, faded black, aged off-white, worn gold, dark mineral brown.
Lighting: neutral, even, from upper left. No dramatic background lighting.
Readability over detail. The silhouette must read clearly at small size in pure side view.

THE CHARACTER (keep identical in every image): "the Last Vigil", the last Echo-Wanderer of a bridge watch who never left his post. An upright, tall, gaunt figure, broader and about 20 percent taller than the attached Broken Wanderer. A long heavy watchman's coat of faded black over cold grey rags, torn at the hem, with a short stiff shoulder cape covered in ash; a deep hood, the face only darkness with NO glowing eyes. A dead grey scar where a chest rune used to be. In his RIGHT hand (the hand nearer the viewer) a long, dull grey, chipped longsword. In his LEFT hand an old iron vigil lantern with a small warm orange flame, on a short chain. The lantern flame is the ONLY warm light. NO teal anywhere. He looks tired and dutiful, not angry.

Using the attached reference image (same character, same scale, same ground line), create a horizontal sprite strip of 2 frames, pure side view facing RIGHT unless a frame says otherwise:
Frame 1: seen from BEHIND in three-quarter view, standing still and looking away into the distance (to the LEFT), lantern hanging low at his side, sword tip resting on the ground.
Frame 2: the same pose, the coat hem moved slightly by the wind, shoulders 3 px lower as if breathing.
FRAME RULES: exactly 2 frames, each 512x512 (strip total 1024x512), left to right with no gaps and no borders. The character is about 330 px tall when standing (this leaves room above the head for the raised sword and lantern). The feet stand on the SAME ground line in every frame, 40 px above the bottom edge, and the body stays horizontally centered. No part of the character or weapon may touch or cross the edge of its frame. Same scale in every frame. Flat solid magenta (#FF00FF) background. No ground shadow, no text, no frame numbers, no motion lines, no slash trails, no sparks (the game draws its own).
```

### EV3. Percebe o jogador e se vira: `vigilia_vira_tira.png`

3 quadros, no jogo: **uma vez**. Anexe `vigilia_referencia.png` + uma tira já aprovada.

```
STYLE GUIDE — "Ecos do Abismo", a 2D side-scrolling dark fantasy metroidvania.
Mood: ruin, melancholy, mystery, corrupted spirituality. NOT clean medieval fantasy, NOT cartoonish, NOT anime.
Rendering: stylized hand-painted 2D game art, crisp readable silhouette, soft cel-like shading, subtle texture, clean edges suitable for a game sprite. No photorealism, no 3D render look.
Palette (base): cold greys, faded black, aged off-white, worn gold, dark mineral brown.
Lighting: neutral, even, from upper left. No dramatic background lighting.
Readability over detail. The silhouette must read clearly at small size in pure side view.

THE CHARACTER (keep identical in every image): "the Last Vigil", the last Echo-Wanderer of a bridge watch who never left his post. An upright, tall, gaunt figure, broader and about 20 percent taller than the attached Broken Wanderer. A long heavy watchman's coat of faded black over cold grey rags, torn at the hem, with a short stiff shoulder cape covered in ash; a deep hood, the face only darkness with NO glowing eyes. A dead grey scar where a chest rune used to be. In his RIGHT hand (the hand nearer the viewer) a long, dull grey, chipped longsword. In his LEFT hand an old iron vigil lantern with a small warm orange flame, on a short chain. The lantern flame is the ONLY warm light. NO teal anywhere. He looks tired and dutiful, not angry.

Using the attached reference image (same character, same scale, same ground line), create a horizontal sprite strip of 3 frames, pure side view facing RIGHT unless a frame says otherwise:
Frame 1: the back view again, the head just starting to turn over the shoulder.
Frame 2: body halfway turned, the lantern lifting to light whoever is there.
Frame 3: side view facing RIGHT, lantern held forward at chest height, sword raised to a low guard.
FRAME RULES: exactly 3 frames, each 512x512 (strip total 1536x512), left to right with no gaps and no borders. The character is about 330 px tall when standing (this leaves room above the head for the raised sword and lantern). The feet stand on the SAME ground line in every frame, 40 px above the bottom edge, and the body stays horizontally centered. No part of the character or weapon may touch or cross the edge of its frame. Same scale in every frame. Flat solid magenta (#FF00FF) background. No ground shadow, no text, no frame numbers, no motion lines, no slash trails, no sparks (the game draws its own).
```

### EV4. Andar: `vigilia_walk_tira.png`

6 quadros, no jogo: **laço**. Anexe `vigilia_referencia.png` + uma tira já aprovada.

```
STYLE GUIDE — "Ecos do Abismo", a 2D side-scrolling dark fantasy metroidvania.
Mood: ruin, melancholy, mystery, corrupted spirituality. NOT clean medieval fantasy, NOT cartoonish, NOT anime.
Rendering: stylized hand-painted 2D game art, crisp readable silhouette, soft cel-like shading, subtle texture, clean edges suitable for a game sprite. No photorealism, no 3D render look.
Palette (base): cold greys, faded black, aged off-white, worn gold, dark mineral brown.
Lighting: neutral, even, from upper left. No dramatic background lighting.
Readability over detail. The silhouette must read clearly at small size in pure side view.

THE CHARACTER (keep identical in every image): "the Last Vigil", the last Echo-Wanderer of a bridge watch who never left his post. An upright, tall, gaunt figure, broader and about 20 percent taller than the attached Broken Wanderer. A long heavy watchman's coat of faded black over cold grey rags, torn at the hem, with a short stiff shoulder cape covered in ash; a deep hood, the face only darkness with NO glowing eyes. A dead grey scar where a chest rune used to be. In his RIGHT hand (the hand nearer the viewer) a long, dull grey, chipped longsword. In his LEFT hand an old iron vigil lantern with a small warm orange flame, on a short chain. The lantern flame is the ONLY warm light. NO teal anywhere. He looks tired and dutiful, not angry.

Using the attached reference image (same character, same scale, same ground line), create a horizontal sprite strip of 6 frames, pure side view facing RIGHT unless a frame says otherwise:
Frame 1: slow heavy patrol walk, contact pose, right leg forward, the lantern swinging back.
Frame 2: weight moving over the front leg.
Frame 3: passing pose, body at its highest.
Frame 4: contact pose, left leg forward, the lantern swinging forward.
Frame 5: weight moving over the front leg.
Frame 6: passing pose (loops with frame 1).
FRAME RULES: exactly 6 frames, each 512x512 (strip total 3072x512), left to right with no gaps and no borders. The character is about 330 px tall when standing (this leaves room above the head for the raised sword and lantern). The feet stand on the SAME ground line in every frame, 40 px above the bottom edge, and the body stays horizontally centered. No part of the character or weapon may touch or cross the edge of its frame. Same scale in every frame. Flat solid magenta (#FF00FF) background. No ground shadow, no text, no frame numbers, no motion lines, no slash trails, no sparks (the game draws its own).
```

### EV5. Corte segurado: levanta a espada ⭐: `vigilia_windup_tira.png`

3 quadros, no jogo: **uma vez, segura o quadro 3**. Anexe `vigilia_referencia.png` + uma tira já aprovada.

```
STYLE GUIDE — "Ecos do Abismo", a 2D side-scrolling dark fantasy metroidvania.
Mood: ruin, melancholy, mystery, corrupted spirituality. NOT clean medieval fantasy, NOT cartoonish, NOT anime.
Rendering: stylized hand-painted 2D game art, crisp readable silhouette, soft cel-like shading, subtle texture, clean edges suitable for a game sprite. No photorealism, no 3D render look.
Palette (base): cold greys, faded black, aged off-white, worn gold, dark mineral brown.
Lighting: neutral, even, from upper left. No dramatic background lighting.
Readability over detail. The silhouette must read clearly at small size in pure side view.

THE CHARACTER (keep identical in every image): "the Last Vigil", the last Echo-Wanderer of a bridge watch who never left his post. An upright, tall, gaunt figure, broader and about 20 percent taller than the attached Broken Wanderer. A long heavy watchman's coat of faded black over cold grey rags, torn at the hem, with a short stiff shoulder cape covered in ash; a deep hood, the face only darkness with NO glowing eyes. A dead grey scar where a chest rune used to be. In his RIGHT hand (the hand nearer the viewer) a long, dull grey, chipped longsword. In his LEFT hand an old iron vigil lantern with a small warm orange flame, on a short chain. The lantern flame is the ONLY warm light. NO teal anywhere. He looks tired and dutiful, not angry.

Using the attached reference image (same character, same scale, same ground line), create a horizontal sprite strip of 3 frames, pure side view facing RIGHT unless a frame says otherwise:
Frame 1: he plants his feet and pulls the lantern arm back to balance.
Frame 2: the sword rises with one arm.
Frame 3: the sword fully raised and pulled back behind the head, body arched, frozen in tension.
FRAME RULES: exactly 3 frames, each 512x512 (strip total 1536x512), left to right with no gaps and no borders. The character is about 330 px tall when standing (this leaves room above the head for the raised sword and lantern). The feet stand on the SAME ground line in every frame, 40 px above the bottom edge, and the body stays horizontally centered. No part of the character or weapon may touch or cross the edge of its frame. Same scale in every frame. Flat solid magenta (#FF00FF) background. No ground shadow, no text, no frame numbers, no motion lines, no slash trails, no sparks (the game draws its own).
```

### EV6. Corte segurado: treme ⭐: `vigilia_hold_tira.png`

2 quadros, no jogo: **laço (0,4 a 1,2 s)**. Anexe `vigilia_referencia.png` + uma tira já aprovada.

```
STYLE GUIDE — "Ecos do Abismo", a 2D side-scrolling dark fantasy metroidvania.
Mood: ruin, melancholy, mystery, corrupted spirituality. NOT clean medieval fantasy, NOT cartoonish, NOT anime.
Rendering: stylized hand-painted 2D game art, crisp readable silhouette, soft cel-like shading, subtle texture, clean edges suitable for a game sprite. No photorealism, no 3D render look.
Palette (base): cold greys, faded black, aged off-white, worn gold, dark mineral brown.
Lighting: neutral, even, from upper left. No dramatic background lighting.
Readability over detail. The silhouette must read clearly at small size in pure side view.

THE CHARACTER (keep identical in every image): "the Last Vigil", the last Echo-Wanderer of a bridge watch who never left his post. An upright, tall, gaunt figure, broader and about 20 percent taller than the attached Broken Wanderer. A long heavy watchman's coat of faded black over cold grey rags, torn at the hem, with a short stiff shoulder cape covered in ash; a deep hood, the face only darkness with NO glowing eyes. A dead grey scar where a chest rune used to be. In his RIGHT hand (the hand nearer the viewer) a long, dull grey, chipped longsword. In his LEFT hand an old iron vigil lantern with a small warm orange flame, on a short chain. The lantern flame is the ONLY warm light. NO teal anywhere. He looks tired and dutiful, not angry.

Using the attached reference image (same character, same scale, same ground line), create a horizontal sprite strip of 2 frames, pure side view facing RIGHT unless a frame says otherwise:
Frame 1: exactly the last wind-up pose, sword raised behind the head.
Frame 2: the same pose with a tiny tremble of the arm and the blade, only a very small difference.
FRAME RULES: exactly 2 frames, each 512x512 (strip total 1024x512), left to right with no gaps and no borders. The character is about 330 px tall when standing (this leaves room above the head for the raised sword and lantern). The feet stand on the SAME ground line in every frame, 40 px above the bottom edge, and the body stays horizontally centered. No part of the character or weapon may touch or cross the edge of its frame. Same scale in every frame. Flat solid magenta (#FF00FF) background. No ground shadow, no text, no frame numbers, no motion lines, no slash trails, no sparks (the game draws its own).
```

### EV7. Corte segurado: desce ⭐: `vigilia_attack_tira.png`

3 quadros, no jogo: **uma vez**. Anexe `vigilia_referencia.png` + uma tira já aprovada.

```
STYLE GUIDE — "Ecos do Abismo", a 2D side-scrolling dark fantasy metroidvania.
Mood: ruin, melancholy, mystery, corrupted spirituality. NOT clean medieval fantasy, NOT cartoonish, NOT anime.
Rendering: stylized hand-painted 2D game art, crisp readable silhouette, soft cel-like shading, subtle texture, clean edges suitable for a game sprite. No photorealism, no 3D render look.
Palette (base): cold greys, faded black, aged off-white, worn gold, dark mineral brown.
Lighting: neutral, even, from upper left. No dramatic background lighting.
Readability over detail. The silhouette must read clearly at small size in pure side view.

THE CHARACTER (keep identical in every image): "the Last Vigil", the last Echo-Wanderer of a bridge watch who never left his post. An upright, tall, gaunt figure, broader and about 20 percent taller than the attached Broken Wanderer. A long heavy watchman's coat of faded black over cold grey rags, torn at the hem, with a short stiff shoulder cape covered in ash; a deep hood, the face only darkness with NO glowing eyes. A dead grey scar where a chest rune used to be. In his RIGHT hand (the hand nearer the viewer) a long, dull grey, chipped longsword. In his LEFT hand an old iron vigil lantern with a small warm orange flame, on a short chain. The lantern flame is the ONLY warm light. NO teal anywhere. He looks tired and dutiful, not angry.

Using the attached reference image (same character, same scale, same ground line), create a horizontal sprite strip of 3 frames, pure side view facing RIGHT unless a frame says otherwise:
Frame 1: the sword halfway down, body thrown forward.
Frame 2: the blade fully down in front of him at knee height, deep lunge.
Frame 3: the follow-through, the blade touching the ground.
FRAME RULES: exactly 3 frames, each 512x512 (strip total 1536x512), left to right with no gaps and no borders. The character is about 330 px tall when standing (this leaves room above the head for the raised sword and lantern). The feet stand on the SAME ground line in every frame, 40 px above the bottom edge, and the body stays horizontally centered. No part of the character or weapon may touch or cross the edge of its frame. Same scale in every frame. Flat solid magenta (#FF00FF) background. No ground shadow, no text, no frame numbers, no motion lines, no slash trails, no sparks (the game draws its own).
```

### EV8. Recuperar: `vigilia_recover_tira.png`

2 quadros, no jogo: **uma vez**. Anexe `vigilia_referencia.png` + uma tira já aprovada.

```
STYLE GUIDE — "Ecos do Abismo", a 2D side-scrolling dark fantasy metroidvania.
Mood: ruin, melancholy, mystery, corrupted spirituality. NOT clean medieval fantasy, NOT cartoonish, NOT anime.
Rendering: stylized hand-painted 2D game art, crisp readable silhouette, soft cel-like shading, subtle texture, clean edges suitable for a game sprite. No photorealism, no 3D render look.
Palette (base): cold greys, faded black, aged off-white, worn gold, dark mineral brown.
Lighting: neutral, even, from upper left. No dramatic background lighting.
Readability over detail. The silhouette must read clearly at small size in pure side view.

THE CHARACTER (keep identical in every image): "the Last Vigil", the last Echo-Wanderer of a bridge watch who never left his post. An upright, tall, gaunt figure, broader and about 20 percent taller than the attached Broken Wanderer. A long heavy watchman's coat of faded black over cold grey rags, torn at the hem, with a short stiff shoulder cape covered in ash; a deep hood, the face only darkness with NO glowing eyes. A dead grey scar where a chest rune used to be. In his RIGHT hand (the hand nearer the viewer) a long, dull grey, chipped longsword. In his LEFT hand an old iron vigil lantern with a small warm orange flame, on a short chain. The lantern flame is the ONLY warm light. NO teal anywhere. He looks tired and dutiful, not angry.

Using the attached reference image (same character, same scale, same ground line), create a horizontal sprite strip of 2 frames, pure side view facing RIGHT unless a frame says otherwise:
Frame 1: bent forward, the sword still low, catching his breath.
Frame 2: straightening up back into the low guard.
FRAME RULES: exactly 2 frames, each 512x512 (strip total 1024x512), left to right with no gaps and no borders. The character is about 330 px tall when standing (this leaves room above the head for the raised sword and lantern). The feet stand on the SAME ground line in every frame, 40 px above the bottom edge, and the body stays horizontally centered. No part of the character or weapon may touch or cross the edge of its frame. Same scale in every frame. Flat solid magenta (#FF00FF) background. No ground shadow, no text, no frame numbers, no motion lines, no slash trails, no sparks (the game draws its own).
```

### EV9. Lanterna no chão: aviso ⭐: `vigilia_lanterna_aviso_tira.png`

3 quadros, no jogo: **uma vez, segura o quadro 3**. Anexe `vigilia_referencia.png` + uma tira já aprovada.

```
STYLE GUIDE — "Ecos do Abismo", a 2D side-scrolling dark fantasy metroidvania.
Mood: ruin, melancholy, mystery, corrupted spirituality. NOT clean medieval fantasy, NOT cartoonish, NOT anime.
Rendering: stylized hand-painted 2D game art, crisp readable silhouette, soft cel-like shading, subtle texture, clean edges suitable for a game sprite. No photorealism, no 3D render look.
Palette (base): cold greys, faded black, aged off-white, worn gold, dark mineral brown.
Lighting: neutral, even, from upper left. No dramatic background lighting.
Readability over detail. The silhouette must read clearly at small size in pure side view.

THE CHARACTER (keep identical in every image): "the Last Vigil", the last Echo-Wanderer of a bridge watch who never left his post. An upright, tall, gaunt figure, broader and about 20 percent taller than the attached Broken Wanderer. A long heavy watchman's coat of faded black over cold grey rags, torn at the hem, with a short stiff shoulder cape covered in ash; a deep hood, the face only darkness with NO glowing eyes. A dead grey scar where a chest rune used to be. In his RIGHT hand (the hand nearer the viewer) a long, dull grey, chipped longsword. In his LEFT hand an old iron vigil lantern with a small warm orange flame, on a short chain. The lantern flame is the ONLY warm light. NO teal anywhere. He looks tired and dutiful, not angry.

Using the attached reference image (same character, same scale, same ground line), create a horizontal sprite strip of 3 frames, pure side view facing RIGHT unless a frame says otherwise:
Frame 1: he lets the sword hang and lifts the lantern to the height of his face.
Frame 2: the lantern high above his head at the end of its chain, the flame grown to twice its size, bright orange.
Frame 3: the same pose pulled further back, the whole body stretched, the flame at its brightest.
FRAME RULES: exactly 3 frames, each 512x512 (strip total 1536x512), left to right with no gaps and no borders. The character is about 330 px tall when standing (this leaves room above the head for the raised sword and lantern). The feet stand on the SAME ground line in every frame, 40 px above the bottom edge, and the body stays horizontally centered. No part of the character or weapon may touch or cross the edge of its frame. Same scale in every frame. Flat solid magenta (#FF00FF) background. No ground shadow, no text, no frame numbers, no motion lines, no slash trails, no sparks (the game draws its own).
```

### EV10. Lanterna no chão: bate ⭐: `vigilia_lanterna_tira.png`

3 quadros, no jogo: **uma vez**. Anexe `vigilia_referencia.png` + uma tira já aprovada.

```
STYLE GUIDE — "Ecos do Abismo", a 2D side-scrolling dark fantasy metroidvania.
Mood: ruin, melancholy, mystery, corrupted spirituality. NOT clean medieval fantasy, NOT cartoonish, NOT anime.
Rendering: stylized hand-painted 2D game art, crisp readable silhouette, soft cel-like shading, subtle texture, clean edges suitable for a game sprite. No photorealism, no 3D render look.
Palette (base): cold greys, faded black, aged off-white, worn gold, dark mineral brown.
Lighting: neutral, even, from upper left. No dramatic background lighting.
Readability over detail. The silhouette must read clearly at small size in pure side view.

THE CHARACTER (keep identical in every image): "the Last Vigil", the last Echo-Wanderer of a bridge watch who never left his post. An upright, tall, gaunt figure, broader and about 20 percent taller than the attached Broken Wanderer. A long heavy watchman's coat of faded black over cold grey rags, torn at the hem, with a short stiff shoulder cape covered in ash; a deep hood, the face only darkness with NO glowing eyes. A dead grey scar where a chest rune used to be. In his RIGHT hand (the hand nearer the viewer) a long, dull grey, chipped longsword. In his LEFT hand an old iron vigil lantern with a small warm orange flame, on a short chain. The lantern flame is the ONLY warm light. NO teal anywhere. He looks tired and dutiful, not angry.

Using the attached reference image (same character, same scale, same ground line), create a horizontal sprite strip of 3 frames, pure side view facing RIGHT unless a frame says otherwise:
Frame 1: the lantern swinging down in front of him.
Frame 2: crouched, the lantern smashed against the ground at arm's length in front of him, its flame bursting low.
Frame 3: still crouched, the flame small again, pulling the lantern back.
FRAME RULES: exactly 3 frames, each 512x512 (strip total 1536x512), left to right with no gaps and no borders. The character is about 330 px tall when standing (this leaves room above the head for the raised sword and lantern). The feet stand on the SAME ground line in every frame, 40 px above the bottom edge, and the body stays horizontally centered. No part of the character or weapon may touch or cross the edge of its frame. Same scale in every frame. Flat solid magenta (#FF00FF) background. No ground shadow, no text, no frame numbers, no motion lines, no slash trails, no sparks (the game draws its own).
```

### EV11. Acende a lâmina (metade da vida) ⭐: `vigilia_acende_tira.png`

4 quadros, no jogo: **uma vez (1 s: a hora de bater)**. Anexe `vigilia_referencia.png` + uma tira já aprovada.

```
STYLE GUIDE — "Ecos do Abismo", a 2D side-scrolling dark fantasy metroidvania.
Mood: ruin, melancholy, mystery, corrupted spirituality. NOT clean medieval fantasy, NOT cartoonish, NOT anime.
Rendering: stylized hand-painted 2D game art, crisp readable silhouette, soft cel-like shading, subtle texture, clean edges suitable for a game sprite. No photorealism, no 3D render look.
Palette (base): cold greys, faded black, aged off-white, worn gold, dark mineral brown.
Lighting: neutral, even, from upper left. No dramatic background lighting.
Readability over detail. The silhouette must read clearly at small size in pure side view.

THE CHARACTER (keep identical in every image): "the Last Vigil", the last Echo-Wanderer of a bridge watch who never left his post. An upright, tall, gaunt figure, broader and about 20 percent taller than the attached Broken Wanderer. A long heavy watchman's coat of faded black over cold grey rags, torn at the hem, with a short stiff shoulder cape covered in ash; a deep hood, the face only darkness with NO glowing eyes. A dead grey scar where a chest rune used to be. In his RIGHT hand (the hand nearer the viewer) a long, dull grey, chipped longsword. In his LEFT hand an old iron vigil lantern with a small warm orange flame, on a short chain. The lantern flame is the ONLY warm light. NO teal anywhere. He looks tired and dutiful, not angry.

Using the attached reference image (same character, same scale, same ground line), create a horizontal sprite strip of 4 frames, pure side view facing RIGHT unless a frame says otherwise:
Frame 1: he lowers his head and brings the blade next to the lantern.
Frame 2: the blade touches the open lantern, the first fire on the edge near the guard.
Frame 3: he slides the blade slowly across the lantern, half of the edge burning.
Frame 4: he raises the sword in front of his face, the whole edge burning orange, the lantern flame now almost out.
FRAME RULES: exactly 4 frames, each 512x512 (strip total 2048x512), left to right with no gaps and no borders. The character is about 330 px tall when standing (this leaves room above the head for the raised sword and lantern). The feet stand on the SAME ground line in every frame, 40 px above the bottom edge, and the body stays horizontally centered. No part of the character or weapon may touch or cross the edge of its frame. Same scale in every frame. Flat solid magenta (#FF00FF) background. No ground shadow, no text, no frame numbers, no motion lines, no slash trails, no sparks (the game draws its own).
```

### EV12. Andar com a lâmina acesa: `vigilia_fogo_walk_tira.png`

6 quadros, no jogo: **laço**. Anexe `vigilia_referencia.png` + uma tira já aprovada.

```
STYLE GUIDE — "Ecos do Abismo", a 2D side-scrolling dark fantasy metroidvania.
Mood: ruin, melancholy, mystery, corrupted spirituality. NOT clean medieval fantasy, NOT cartoonish, NOT anime.
Rendering: stylized hand-painted 2D game art, crisp readable silhouette, soft cel-like shading, subtle texture, clean edges suitable for a game sprite. No photorealism, no 3D render look.
Palette (base): cold greys, faded black, aged off-white, worn gold, dark mineral brown.
Lighting: neutral, even, from upper left. No dramatic background lighting.
Readability over detail. The silhouette must read clearly at small size in pure side view.

THE CHARACTER (keep identical in every image): "the Last Vigil", the last Echo-Wanderer of a bridge watch who never left his post. An upright, tall, gaunt figure, broader and about 20 percent taller than the attached Broken Wanderer. A long heavy watchman's coat of faded black over cold grey rags, torn at the hem, with a short stiff shoulder cape covered in ash; a deep hood, the face only darkness with NO glowing eyes. A dead grey scar where a chest rune used to be. In his RIGHT hand (the hand nearer the viewer) a long, dull grey, chipped longsword. In his LEFT hand an old iron vigil lantern with a small warm orange flame, on a short chain. The lantern flame is the ONLY warm light. NO teal anywhere. He looks tired and dutiful, not angry.

Using the attached reference image (same character, same scale, same ground line), create a horizontal sprite strip of 6 frames, pure side view facing RIGHT unless a frame says otherwise:
Frame 1: the same walk as before, contact pose, right leg forward, but the sword's edge BURNS with low orange flames and he leans forward.
Frame 2: weight moving over the front leg, blade burning.
Frame 3: passing pose, blade burning.
Frame 4: contact pose, left leg forward, blade burning.
Frame 5: weight moving over the front leg, blade burning.
Frame 6: passing pose, blade burning (loops with frame 1).
FRAME RULES: exactly 6 frames, each 512x512 (strip total 3072x512), left to right with no gaps and no borders. The character is about 330 px tall when standing (this leaves room above the head for the raised sword and lantern). The feet stand on the SAME ground line in every frame, 40 px above the bottom edge, and the body stays horizontally centered. No part of the character or weapon may touch or cross the edge of its frame. Same scale in every frame. Flat solid magenta (#FF00FF) background. No ground shadow, no text, no frame numbers, no motion lines, no slash trails, no sparks (the game draws its own).
```

### EV13. Corte aceso: levanta e segura ⭐: `vigilia_fogo_windup_tira.png`

3 quadros, no jogo: **uma vez, depois 2 e 3 em laço**. Anexe `vigilia_referencia.png` + uma tira já aprovada.

```
STYLE GUIDE — "Ecos do Abismo", a 2D side-scrolling dark fantasy metroidvania.
Mood: ruin, melancholy, mystery, corrupted spirituality. NOT clean medieval fantasy, NOT cartoonish, NOT anime.
Rendering: stylized hand-painted 2D game art, crisp readable silhouette, soft cel-like shading, subtle texture, clean edges suitable for a game sprite. No photorealism, no 3D render look.
Palette (base): cold greys, faded black, aged off-white, worn gold, dark mineral brown.
Lighting: neutral, even, from upper left. No dramatic background lighting.
Readability over detail. The silhouette must read clearly at small size in pure side view.

THE CHARACTER (keep identical in every image): "the Last Vigil", the last Echo-Wanderer of a bridge watch who never left his post. An upright, tall, gaunt figure, broader and about 20 percent taller than the attached Broken Wanderer. A long heavy watchman's coat of faded black over cold grey rags, torn at the hem, with a short stiff shoulder cape covered in ash; a deep hood, the face only darkness with NO glowing eyes. A dead grey scar where a chest rune used to be. In his RIGHT hand (the hand nearer the viewer) a long, dull grey, chipped longsword. In his LEFT hand an old iron vigil lantern with a small warm orange flame, on a short chain. The lantern flame is the ONLY warm light. NO teal anywhere. He looks tired and dutiful, not angry.

Using the attached reference image (same character, same scale, same ground line), create a horizontal sprite strip of 3 frames, pure side view facing RIGHT unless a frame says otherwise:
Frame 1: the burning sword rises with one arm.
Frame 2: the burning sword fully raised behind the head, body arched.
Frame 3: the same pose with a tiny tremble, the flames in a slightly different shape.
FRAME RULES: exactly 3 frames, each 512x512 (strip total 1536x512), left to right with no gaps and no borders. The character is about 330 px tall when standing (this leaves room above the head for the raised sword and lantern). The feet stand on the SAME ground line in every frame, 40 px above the bottom edge, and the body stays horizontally centered. No part of the character or weapon may touch or cross the edge of its frame. Same scale in every frame. Flat solid magenta (#FF00FF) background. No ground shadow, no text, no frame numbers, no motion lines, no slash trails, no sparks (the game draws its own).
```

### EV14. Corte aceso: desce ⭐: `vigilia_fogo_attack_tira.png`

3 quadros, no jogo: **uma vez**. Anexe `vigilia_referencia.png` + uma tira já aprovada.

```
STYLE GUIDE — "Ecos do Abismo", a 2D side-scrolling dark fantasy metroidvania.
Mood: ruin, melancholy, mystery, corrupted spirituality. NOT clean medieval fantasy, NOT cartoonish, NOT anime.
Rendering: stylized hand-painted 2D game art, crisp readable silhouette, soft cel-like shading, subtle texture, clean edges suitable for a game sprite. No photorealism, no 3D render look.
Palette (base): cold greys, faded black, aged off-white, worn gold, dark mineral brown.
Lighting: neutral, even, from upper left. No dramatic background lighting.
Readability over detail. The silhouette must read clearly at small size in pure side view.

THE CHARACTER (keep identical in every image): "the Last Vigil", the last Echo-Wanderer of a bridge watch who never left his post. An upright, tall, gaunt figure, broader and about 20 percent taller than the attached Broken Wanderer. A long heavy watchman's coat of faded black over cold grey rags, torn at the hem, with a short stiff shoulder cape covered in ash; a deep hood, the face only darkness with NO glowing eyes. A dead grey scar where a chest rune used to be. In his RIGHT hand (the hand nearer the viewer) a long, dull grey, chipped longsword. In his LEFT hand an old iron vigil lantern with a small warm orange flame, on a short chain. The lantern flame is the ONLY warm light. NO teal anywhere. He looks tired and dutiful, not angry.

Using the attached reference image (same character, same scale, same ground line), create a horizontal sprite strip of 3 frames, pure side view facing RIGHT unless a frame says otherwise:
Frame 1: the burning sword halfway down, body thrown forward.
Frame 2: the burning blade fully down at knee height, deep lunge.
Frame 3: the follow-through, the burning blade touching the ground.
FRAME RULES: exactly 3 frames, each 512x512 (strip total 1536x512), left to right with no gaps and no borders. The character is about 330 px tall when standing (this leaves room above the head for the raised sword and lantern). The feet stand on the SAME ground line in every frame, 40 px above the bottom edge, and the body stays horizontally centered. No part of the character or weapon may touch or cross the edge of its frame. Same scale in every frame. Flat solid magenta (#FF00FF) background. No ground shadow, no text, no frame numbers, no motion lines, no slash trails, no sparks (the game draws its own).
```

### EV15. Levou golpe: `vigilia_hurt_tira.png`

2 quadros, no jogo: **uma vez**. Anexe `vigilia_referencia.png` + uma tira já aprovada.

```
STYLE GUIDE — "Ecos do Abismo", a 2D side-scrolling dark fantasy metroidvania.
Mood: ruin, melancholy, mystery, corrupted spirituality. NOT clean medieval fantasy, NOT cartoonish, NOT anime.
Rendering: stylized hand-painted 2D game art, crisp readable silhouette, soft cel-like shading, subtle texture, clean edges suitable for a game sprite. No photorealism, no 3D render look.
Palette (base): cold greys, faded black, aged off-white, worn gold, dark mineral brown.
Lighting: neutral, even, from upper left. No dramatic background lighting.
Readability over detail. The silhouette must read clearly at small size in pure side view.

THE CHARACTER (keep identical in every image): "the Last Vigil", the last Echo-Wanderer of a bridge watch who never left his post. An upright, tall, gaunt figure, broader and about 20 percent taller than the attached Broken Wanderer. A long heavy watchman's coat of faded black over cold grey rags, torn at the hem, with a short stiff shoulder cape covered in ash; a deep hood, the face only darkness with NO glowing eyes. A dead grey scar where a chest rune used to be. In his RIGHT hand (the hand nearer the viewer) a long, dull grey, chipped longsword. In his LEFT hand an old iron vigil lantern with a small warm orange flame, on a short chain. The lantern flame is the ONLY warm light. NO teal anywhere. He looks tired and dutiful, not angry.

Using the attached reference image (same character, same scale, same ground line), create a horizontal sprite strip of 2 frames, pure side view facing RIGHT unless a frame says otherwise:
Frame 1: head and shoulders thrown back, the lantern swinging.
Frame 2: bringing the weight forward again.
FRAME RULES: exactly 2 frames, each 512x512 (strip total 1024x512), left to right with no gaps and no borders. The character is about 330 px tall when standing (this leaves room above the head for the raised sword and lantern). The feet stand on the SAME ground line in every frame, 40 px above the bottom edge, and the body stays horizontally centered. No part of the character or weapon may touch or cross the edge of its frame. Same scale in every frame. Flat solid magenta (#FF00FF) background. No ground shadow, no text, no frame numbers, no motion lines, no slash trails, no sparks (the game draws its own).
```

### EV16. Postura quebrada: `vigilia_atordoado_tira.png`

4 quadros, no jogo: **1–2 uma vez, 3–4 em laço**. Anexe `vigilia_referencia.png` + uma tira já aprovada.

```
STYLE GUIDE — "Ecos do Abismo", a 2D side-scrolling dark fantasy metroidvania.
Mood: ruin, melancholy, mystery, corrupted spirituality. NOT clean medieval fantasy, NOT cartoonish, NOT anime.
Rendering: stylized hand-painted 2D game art, crisp readable silhouette, soft cel-like shading, subtle texture, clean edges suitable for a game sprite. No photorealism, no 3D render look.
Palette (base): cold greys, faded black, aged off-white, worn gold, dark mineral brown.
Lighting: neutral, even, from upper left. No dramatic background lighting.
Readability over detail. The silhouette must read clearly at small size in pure side view.

THE CHARACTER (keep identical in every image): "the Last Vigil", the last Echo-Wanderer of a bridge watch who never left his post. An upright, tall, gaunt figure, broader and about 20 percent taller than the attached Broken Wanderer. A long heavy watchman's coat of faded black over cold grey rags, torn at the hem, with a short stiff shoulder cape covered in ash; a deep hood, the face only darkness with NO glowing eyes. A dead grey scar where a chest rune used to be. In his RIGHT hand (the hand nearer the viewer) a long, dull grey, chipped longsword. In his LEFT hand an old iron vigil lantern with a small warm orange flame, on a short chain. The lantern flame is the ONLY warm light. NO teal anywhere. He looks tired and dutiful, not angry.

Using the attached reference image (same character, same scale, same ground line), create a horizontal sprite strip of 4 frames, pure side view facing RIGHT unless a frame says otherwise:
Frame 1: staggering back, the sword arm falling.
Frame 2: dropping onto one knee, the sword tip on the ground.
Frame 3: on one knee, head hanging, leaning on the sword.
Frame 4: the same pose, the body 4 px lower (loops with frame 3).
FRAME RULES: exactly 4 frames, each 512x512 (strip total 2048x512), left to right with no gaps and no borders. The character is about 330 px tall when standing (this leaves room above the head for the raised sword and lantern). The feet stand on the SAME ground line in every frame, 40 px above the bottom edge, and the body stays horizontally centered. No part of the character or weapon may touch or cross the edge of its frame. Same scale in every frame. Flat solid magenta (#FF00FF) background. No ground shadow, no text, no frame numbers, no motion lines, no slash trails, no sparks (the game draws its own).
```

### EV17. Golpe de misericórdia: cai: `vigilia_misericordia_queda_tira.png`

5 quadros, no jogo: **uma vez**. Anexe `vigilia_referencia.png` + uma tira já aprovada.

```
STYLE GUIDE — "Ecos do Abismo", a 2D side-scrolling dark fantasy metroidvania.
Mood: ruin, melancholy, mystery, corrupted spirituality. NOT clean medieval fantasy, NOT cartoonish, NOT anime.
Rendering: stylized hand-painted 2D game art, crisp readable silhouette, soft cel-like shading, subtle texture, clean edges suitable for a game sprite. No photorealism, no 3D render look.
Palette (base): cold greys, faded black, aged off-white, worn gold, dark mineral brown.
Lighting: neutral, even, from upper left. No dramatic background lighting.
Readability over detail. The silhouette must read clearly at small size in pure side view.

THE CHARACTER (keep identical in every image): "the Last Vigil", the last Echo-Wanderer of a bridge watch who never left his post. An upright, tall, gaunt figure, broader and about 20 percent taller than the attached Broken Wanderer. A long heavy watchman's coat of faded black over cold grey rags, torn at the hem, with a short stiff shoulder cape covered in ash; a deep hood, the face only darkness with NO glowing eyes. A dead grey scar where a chest rune used to be. In his RIGHT hand (the hand nearer the viewer) a long, dull grey, chipped longsword. In his LEFT hand an old iron vigil lantern with a small warm orange flame, on a short chain. The lantern flame is the ONLY warm light. NO teal anywhere. He looks tired and dutiful, not angry.

Using the attached reference image (same character, same scale, same ground line), create a horizontal sprite strip of 5 frames, pure side view facing RIGHT unless a frame says otherwise:
Frame 1: on one knee, struck in the chest, back arching.
Frame 2: falling backwards, the sword slipping from his hand.
Frame 3: hitting the ground on his back.
Frame 4: lying on his back, one arm still around the lantern.
Frame 5: lying still.
FRAME RULES: exactly 5 frames, each 512x512 (strip total 2560x512), left to right with no gaps and no borders. The character is about 330 px tall when standing (this leaves room above the head for the raised sword and lantern). The feet stand on the SAME ground line in every frame, 40 px above the bottom edge, and the body stays horizontally centered. No part of the character or weapon may touch or cross the edge of its frame. Same scale in every frame. Flat solid magenta (#FF00FF) background. No ground shadow, no text, no frame numbers, no motion lines, no slash trails, no sparks (the game draws its own).
```

### EV18. Golpe de misericórdia: levanta: `vigilia_misericordia_levanta_tira.png`

4 quadros, no jogo: **uma vez**. Anexe `vigilia_referencia.png` + uma tira já aprovada.

```
STYLE GUIDE — "Ecos do Abismo", a 2D side-scrolling dark fantasy metroidvania.
Mood: ruin, melancholy, mystery, corrupted spirituality. NOT clean medieval fantasy, NOT cartoonish, NOT anime.
Rendering: stylized hand-painted 2D game art, crisp readable silhouette, soft cel-like shading, subtle texture, clean edges suitable for a game sprite. No photorealism, no 3D render look.
Palette (base): cold greys, faded black, aged off-white, worn gold, dark mineral brown.
Lighting: neutral, even, from upper left. No dramatic background lighting.
Readability over detail. The silhouette must read clearly at small size in pure side view.

THE CHARACTER (keep identical in every image): "the Last Vigil", the last Echo-Wanderer of a bridge watch who never left his post. An upright, tall, gaunt figure, broader and about 20 percent taller than the attached Broken Wanderer. A long heavy watchman's coat of faded black over cold grey rags, torn at the hem, with a short stiff shoulder cape covered in ash; a deep hood, the face only darkness with NO glowing eyes. A dead grey scar where a chest rune used to be. In his RIGHT hand (the hand nearer the viewer) a long, dull grey, chipped longsword. In his LEFT hand an old iron vigil lantern with a small warm orange flame, on a short chain. The lantern flame is the ONLY warm light. NO teal anywhere. He looks tired and dutiful, not angry.

Using the attached reference image (same character, same scale, same ground line), create a horizontal sprite strip of 4 frames, pure side view facing RIGHT unless a frame says otherwise:
Frame 1: lying on his back, one hand searching for the sword.
Frame 2: propped on one elbow.
Frame 3: on one knee, pushing up with the sword.
Frame 4: standing in the low guard.
FRAME RULES: exactly 4 frames, each 512x512 (strip total 2048x512), left to right with no gaps and no borders. The character is about 330 px tall when standing (this leaves room above the head for the raised sword and lantern). The feet stand on the SAME ground line in every frame, 40 px above the bottom edge, and the body stays horizontally centered. No part of the character or weapon may touch or cross the edge of its frame. Same scale in every frame. Flat solid magenta (#FF00FF) background. No ground shadow, no text, no frame numbers, no motion lines, no slash trails, no sparks (the game draws its own).
```

### EV19. Morte: a lanterna apaga por último ⭐: `vigilia_morte_tira.png`

5 quadros, no jogo: **uma vez**. Anexe `vigilia_referencia.png` + uma tira já aprovada.

```
STYLE GUIDE — "Ecos do Abismo", a 2D side-scrolling dark fantasy metroidvania.
Mood: ruin, melancholy, mystery, corrupted spirituality. NOT clean medieval fantasy, NOT cartoonish, NOT anime.
Rendering: stylized hand-painted 2D game art, crisp readable silhouette, soft cel-like shading, subtle texture, clean edges suitable for a game sprite. No photorealism, no 3D render look.
Palette (base): cold greys, faded black, aged off-white, worn gold, dark mineral brown.
Lighting: neutral, even, from upper left. No dramatic background lighting.
Readability over detail. The silhouette must read clearly at small size in pure side view.

THE CHARACTER (keep identical in every image): "the Last Vigil", the last Echo-Wanderer of a bridge watch who never left his post. An upright, tall, gaunt figure, broader and about 20 percent taller than the attached Broken Wanderer. A long heavy watchman's coat of faded black over cold grey rags, torn at the hem, with a short stiff shoulder cape covered in ash; a deep hood, the face only darkness with NO glowing eyes. A dead grey scar where a chest rune used to be. In his RIGHT hand (the hand nearer the viewer) a long, dull grey, chipped longsword. In his LEFT hand an old iron vigil lantern with a small warm orange flame, on a short chain. The lantern flame is the ONLY warm light. NO teal anywhere. He looks tired and dutiful, not angry.

Using the attached reference image (same character, same scale, same ground line), create a horizontal sprite strip of 5 frames, pure side view facing RIGHT unless a frame says otherwise:
Frame 1: he falls to both knees, the sword already on the ground.
Frame 2: kneeling, he gently sets the lantern down in front of him with both hands.
Frame 3: his body starts crumbling into grey ash from the shoulders, the lantern still lit.
Frame 4: only a heap of ash and the empty coat, the lantern still lit beside it.
Frame 5: the heap of ash and the lantern, its flame OUT, a thin line of smoke.
FRAME RULES: exactly 5 frames, each 512x512 (strip total 2560x512), left to right with no gaps and no borders. The character is about 330 px tall when standing (this leaves room above the head for the raised sword and lantern). The feet stand on the SAME ground line in every frame, 40 px above the bottom edge, and the body stays horizontally centered. No part of the character or weapon may touch or cross the edge of its frame. Same scale in every frame. Flat solid magenta (#FF00FF) background. No ground shadow, no text, no frame numbers, no motion lines, no slash trails, no sparks (the game draws its own).
```

### EV20. Retrato para os Vestígios: `vestigio_vigilia.png`

Anexe `vigilia_referencia.png`.

```
STYLE GUIDE — "Ecos do Abismo", a 2D side-scrolling dark fantasy metroidvania.
Mood: ruin, melancholy, mystery, corrupted spirituality. NOT clean medieval fantasy, NOT cartoonish, NOT anime.
Rendering: stylized hand-painted 2D game art, crisp readable silhouette, soft cel-like shading, subtle texture, clean edges suitable for a game sprite. No photorealism, no 3D render look.
Palette (base): cold greys, faded black, aged off-white, worn gold, dark mineral brown.
Lighting: neutral, even, from upper left. No dramatic background lighting.
Readability over detail. The silhouette must read clearly at small size in pure side view.

THE CHARACTER (keep identical in every image): "the Last Vigil", the last Echo-Wanderer of a bridge watch who never left his post. An upright, tall, gaunt figure, broader and about 20 percent taller than the attached Broken Wanderer. A long heavy watchman's coat of faded black over cold grey rags, torn at the hem, with a short stiff shoulder cape covered in ash; a deep hood, the face only darkness with NO glowing eyes. A dead grey scar where a chest rune used to be. In his RIGHT hand (the hand nearer the viewer) a long, dull grey, chipped longsword. In his LEFT hand an old iron vigil lantern with a small warm orange flame, on a short chain. The lantern flame is the ONLY warm light. NO teal anywhere. He looks tired and dutiful, not angry.

A single full-body illustration for an old bestiary page: the Last Vigil standing on a broken stone bridge edge, seen from behind in three-quarter view, holding the lantern up toward the mist. Only the character and one piece of broken bridge stone under his feet.
1024x1024, character centered. Flat solid magenta (#FF00FF) background. No ground shadow, no text, no border.
```

---

## 2. Golem Espelhado

### EG1. Referência: `golem_espelhado_referencia.png` (FAÇA PRIMEIRO)

Anexe `assets/source/cavernas/golem_referencia.jpg`.

```
STYLE GUIDE — "Ecos do Abismo", a 2D side-scrolling dark fantasy metroidvania.
Mood: ruin, melancholy, mystery, corrupted spirituality. NOT clean medieval fantasy, NOT cartoonish, NOT anime.
Rendering: stylized hand-painted 2D game art, crisp readable silhouette, soft cel-like shading, subtle texture, clean edges suitable for a game sprite. No photorealism, no 3D render look.
Palette (base): cold greys, faded black, aged off-white, worn gold, dark mineral brown.
Lighting: neutral, even, from upper left. No dramatic background lighting.
Readability over detail. The silhouette must read clearly at small size in pure side view.
Accents: spectral teal for crystal light; igneous orange ONLY for attacks that cannot be parried.

THE CHARACTER (keep identical in every image): a "Mirrored Golem": EXACTLY the same body as the attached Crystal Golem (wide and LOW silhouette, dark mineral-brown and cold-grey rock, short thick legs, a dim teal eye-slit in a head sunk between the shoulders, pale teal crystals like a broken ridge on its BACK, the RIGHT ARM ending in a huge club of pale teal crystal), but its chest, belly, shoulder and forehead are covered by large flat plates of polished silver-white MIRROR CRYSTAL, bolted on with worn bronze clamps like crude armor. The plates are smooth and bright with one simple diagonal highlight each; one of them is cracked. Its BACK has NO plates, only rock and teal crystals. The front reads bright and flat, the back reads dark and rough: the player must tell front from back at a glance.

Create a 2D game character reference sheet. Show the SAME golem twice side by side, same scale, feet on the same baseline: 1) pure side view facing RIGHT, standing still; 2) the same pose as a flat dark silhouette only.
Canvas 1024x512. The golem is about 270 px tall and 350 px wide. Flat solid magenta (#FF00FF) background. No ground shadow, no text, no labels, no borders.
```

### EG2. Parado: `golem_espelhado_idle_tira.png`

2 quadros, no jogo: **laço**. Anexe `golem_espelhado_referencia.png` + uma tira já aprovada.

```
STYLE GUIDE — "Ecos do Abismo", a 2D side-scrolling dark fantasy metroidvania.
Mood: ruin, melancholy, mystery, corrupted spirituality. NOT clean medieval fantasy, NOT cartoonish, NOT anime.
Rendering: stylized hand-painted 2D game art, crisp readable silhouette, soft cel-like shading, subtle texture, clean edges suitable for a game sprite. No photorealism, no 3D render look.
Palette (base): cold greys, faded black, aged off-white, worn gold, dark mineral brown.
Lighting: neutral, even, from upper left. No dramatic background lighting.
Readability over detail. The silhouette must read clearly at small size in pure side view.

THE CHARACTER (keep identical in every image): a "Mirrored Golem": EXACTLY the same body as the attached Crystal Golem (wide and LOW silhouette, dark mineral-brown and cold-grey rock, short thick legs, a dim teal eye-slit in a head sunk between the shoulders, pale teal crystals like a broken ridge on its BACK, the RIGHT ARM ending in a huge club of pale teal crystal), but its chest, belly, shoulder and forehead are covered by large flat plates of polished silver-white MIRROR CRYSTAL, bolted on with worn bronze clamps like crude armor. The plates are smooth and bright with one simple diagonal highlight each; one of them is cracked. Its BACK has NO plates, only rock and teal crystals. The front reads bright and flat, the back reads dark and rough: the player must tell front from back at a glance.

Using the attached reference image (same character, same scale, same ground line), create a horizontal sprite strip of 2 frames, pure side view facing RIGHT unless a frame says otherwise:
Frame 1: standing still, weight low.
Frame 2: the same pose, the body sunk 4 px lower, as if breathing (loops with frame 1).
FRAME RULES: exactly 2 frames, each 512x512 (strip total 1024x512), left to right with no gaps and no borders. The golem is about 270 px tall and 350 px wide when standing. Its feet stand on the SAME ground line in every frame, 40 px above the bottom edge, and the body stays horizontally centered. No part of the character or weapon may touch or cross the edge of its frame. Same scale in every frame. Flat solid magenta (#FF00FF) background. No ground shadow, no text, no frame numbers, no motion lines, no slash trails, no sparks (the game draws its own).
```

### EG3. Andar: `golem_espelhado_walk_tira.png`

4 quadros, no jogo: **laço**. Anexe `golem_espelhado_referencia.png` + uma tira já aprovada.

```
STYLE GUIDE — "Ecos do Abismo", a 2D side-scrolling dark fantasy metroidvania.
Mood: ruin, melancholy, mystery, corrupted spirituality. NOT clean medieval fantasy, NOT cartoonish, NOT anime.
Rendering: stylized hand-painted 2D game art, crisp readable silhouette, soft cel-like shading, subtle texture, clean edges suitable for a game sprite. No photorealism, no 3D render look.
Palette (base): cold greys, faded black, aged off-white, worn gold, dark mineral brown.
Lighting: neutral, even, from upper left. No dramatic background lighting.
Readability over detail. The silhouette must read clearly at small size in pure side view.

THE CHARACTER (keep identical in every image): a "Mirrored Golem": EXACTLY the same body as the attached Crystal Golem (wide and LOW silhouette, dark mineral-brown and cold-grey rock, short thick legs, a dim teal eye-slit in a head sunk between the shoulders, pale teal crystals like a broken ridge on its BACK, the RIGHT ARM ending in a huge club of pale teal crystal), but its chest, belly, shoulder and forehead are covered by large flat plates of polished silver-white MIRROR CRYSTAL, bolted on with worn bronze clamps like crude armor. The plates are smooth and bright with one simple diagonal highlight each; one of them is cracked. Its BACK has NO plates, only rock and teal crystals. The front reads bright and flat, the back reads dark and rough: the player must tell front from back at a glance.

Using the attached reference image (same character, same scale, same ground line), create a horizontal sprite strip of 4 frames, pure side view facing RIGHT unless a frame says otherwise:
Frame 1: heavy step forward with the left leg, body leaning.
Frame 2: passing pose, body at its highest point.
Frame 3: heavy step forward with the right leg, the crystal club swinging slightly.
Frame 4: passing pose again (loops with frame 1).
FRAME RULES: exactly 4 frames, each 512x512 (strip total 2048x512), left to right with no gaps and no borders. The golem is about 270 px tall and 350 px wide when standing. Its feet stand on the SAME ground line in every frame, 40 px above the bottom edge, and the body stays horizontally centered. No part of the character or weapon may touch or cross the edge of its frame. Same scale in every frame. Flat solid magenta (#FF00FF) background. No ground shadow, no text, no frame numbers, no motion lines, no slash trails, no sparks (the game draws its own).
```

### EG4. Virar: `golem_espelhado_turn_tira.png`

3 quadros, no jogo: **uma vez**. Anexe `golem_espelhado_referencia.png` + uma tira já aprovada.

```
STYLE GUIDE — "Ecos do Abismo", a 2D side-scrolling dark fantasy metroidvania.
Mood: ruin, melancholy, mystery, corrupted spirituality. NOT clean medieval fantasy, NOT cartoonish, NOT anime.
Rendering: stylized hand-painted 2D game art, crisp readable silhouette, soft cel-like shading, subtle texture, clean edges suitable for a game sprite. No photorealism, no 3D render look.
Palette (base): cold greys, faded black, aged off-white, worn gold, dark mineral brown.
Lighting: neutral, even, from upper left. No dramatic background lighting.
Readability over detail. The silhouette must read clearly at small size in pure side view.

THE CHARACTER (keep identical in every image): a "Mirrored Golem": EXACTLY the same body as the attached Crystal Golem (wide and LOW silhouette, dark mineral-brown and cold-grey rock, short thick legs, a dim teal eye-slit in a head sunk between the shoulders, pale teal crystals like a broken ridge on its BACK, the RIGHT ARM ending in a huge club of pale teal crystal), but its chest, belly, shoulder and forehead are covered by large flat plates of polished silver-white MIRROR CRYSTAL, bolted on with worn bronze clamps like crude armor. The plates are smooth and bright with one simple diagonal highlight each; one of them is cracked. Its BACK has NO plates, only rock and teal crystals. The front reads bright and flat, the back reads dark and rough: the player must tell front from back at a glance.

Using the attached reference image (same character, same scale, same ground line), create a horizontal sprite strip of 3 frames, pure side view facing RIGHT unless a frame says otherwise:
Frame 1: still facing right, the shoulders starting to twist toward the viewer.
Frame 2: body facing the viewer (three-quarter front), all the mirror plates visible, the club dragging on the ground.
Frame 3: almost facing LEFT, the last frame before the game flips the sprite.
FRAME RULES: exactly 3 frames, each 512x512 (strip total 1536x512), left to right with no gaps and no borders. The golem is about 270 px tall and 350 px wide when standing. Its feet stand on the SAME ground line in every frame, 40 px above the bottom edge, and the body stays horizontally centered. No part of the character or weapon may touch or cross the edge of its frame. Same scale in every frame. Flat solid magenta (#FF00FF) background. No ground shadow, no text, no frame numbers, no motion lines, no slash trails, no sparks (the game draws its own).
```

### EG5. Maça: aviso ⭐: `golem_espelhado_windup_tira.png`

2 quadros, no jogo: **uma vez, segura o quadro 2**. Anexe `golem_espelhado_referencia.png` + uma tira já aprovada.

```
STYLE GUIDE — "Ecos do Abismo", a 2D side-scrolling dark fantasy metroidvania.
Mood: ruin, melancholy, mystery, corrupted spirituality. NOT clean medieval fantasy, NOT cartoonish, NOT anime.
Rendering: stylized hand-painted 2D game art, crisp readable silhouette, soft cel-like shading, subtle texture, clean edges suitable for a game sprite. No photorealism, no 3D render look.
Palette (base): cold greys, faded black, aged off-white, worn gold, dark mineral brown.
Lighting: neutral, even, from upper left. No dramatic background lighting.
Readability over detail. The silhouette must read clearly at small size in pure side view.

THE CHARACTER (keep identical in every image): a "Mirrored Golem": EXACTLY the same body as the attached Crystal Golem (wide and LOW silhouette, dark mineral-brown and cold-grey rock, short thick legs, a dim teal eye-slit in a head sunk between the shoulders, pale teal crystals like a broken ridge on its BACK, the RIGHT ARM ending in a huge club of pale teal crystal), but its chest, belly, shoulder and forehead are covered by large flat plates of polished silver-white MIRROR CRYSTAL, bolted on with worn bronze clamps like crude armor. The plates are smooth and bright with one simple diagonal highlight each; one of them is cracked. Its BACK has NO plates, only rock and teal crystals. The front reads bright and flat, the back reads dark and rough: the player must tell front from back at a glance.

Using the attached reference image (same character, same scale, same ground line), create a horizontal sprite strip of 2 frames, pure side view facing RIGHT unless a frame says otherwise:
Frame 1: the club arm rising beside the head.
Frame 2: the club fully raised above the head, crystal glowing pale teal, body leaning back.
FRAME RULES: exactly 2 frames, each 512x512 (strip total 1024x512), left to right with no gaps and no borders. The golem is about 270 px tall and 350 px wide when standing. Its feet stand on the SAME ground line in every frame, 40 px above the bottom edge, and the body stays horizontally centered. No part of the character or weapon may touch or cross the edge of its frame. Same scale in every frame. Flat solid magenta (#FF00FF) background. No ground shadow, no text, no frame numbers, no motion lines, no slash trails, no sparks (the game draws its own).
```

### EG6. Maça: pancada ⭐: `golem_espelhado_slam_tira.png`

2 quadros, no jogo: **uma vez**. Anexe `golem_espelhado_referencia.png` + uma tira já aprovada.

```
STYLE GUIDE — "Ecos do Abismo", a 2D side-scrolling dark fantasy metroidvania.
Mood: ruin, melancholy, mystery, corrupted spirituality. NOT clean medieval fantasy, NOT cartoonish, NOT anime.
Rendering: stylized hand-painted 2D game art, crisp readable silhouette, soft cel-like shading, subtle texture, clean edges suitable for a game sprite. No photorealism, no 3D render look.
Palette (base): cold greys, faded black, aged off-white, worn gold, dark mineral brown.
Lighting: neutral, even, from upper left. No dramatic background lighting.
Readability over detail. The silhouette must read clearly at small size in pure side view.

THE CHARACTER (keep identical in every image): a "Mirrored Golem": EXACTLY the same body as the attached Crystal Golem (wide and LOW silhouette, dark mineral-brown and cold-grey rock, short thick legs, a dim teal eye-slit in a head sunk between the shoulders, pale teal crystals like a broken ridge on its BACK, the RIGHT ARM ending in a huge club of pale teal crystal), but its chest, belly, shoulder and forehead are covered by large flat plates of polished silver-white MIRROR CRYSTAL, bolted on with worn bronze clamps like crude armor. The plates are smooth and bright with one simple diagonal highlight each; one of them is cracked. Its BACK has NO plates, only rock and teal crystals. The front reads bright and flat, the back reads dark and rough: the player must tell front from back at a glance.

Using the attached reference image (same character, same scale, same ground line), create a horizontal sprite strip of 2 frames, pure side view facing RIGHT unless a frame says otherwise:
Frame 1: the club coming down in front of the golem, body thrown forward.
Frame 2: the club buried in the ground in front of it, body bent low.
FRAME RULES: exactly 2 frames, each 512x512 (strip total 1024x512), left to right with no gaps and no borders. The golem is about 270 px tall and 350 px wide when standing. Its feet stand on the SAME ground line in every frame, 40 px above the bottom edge, and the body stays horizontally centered. No part of the character or weapon may touch or cross the edge of its frame. Same scale in every frame. Flat solid magenta (#FF00FF) background. No ground shadow, no text, no frame numbers, no motion lines, no slash trails, no sparks (the game draws its own).
```

### EG7. Preso: costas à mostra ⭐: `golem_espelhado_stuck_tira.png`

2 quadros, no jogo: **laço (1,2 s)**. Anexe `golem_espelhado_referencia.png` + uma tira já aprovada.

```
STYLE GUIDE — "Ecos do Abismo", a 2D side-scrolling dark fantasy metroidvania.
Mood: ruin, melancholy, mystery, corrupted spirituality. NOT clean medieval fantasy, NOT cartoonish, NOT anime.
Rendering: stylized hand-painted 2D game art, crisp readable silhouette, soft cel-like shading, subtle texture, clean edges suitable for a game sprite. No photorealism, no 3D render look.
Palette (base): cold greys, faded black, aged off-white, worn gold, dark mineral brown.
Lighting: neutral, even, from upper left. No dramatic background lighting.
Readability over detail. The silhouette must read clearly at small size in pure side view.

THE CHARACTER (keep identical in every image): a "Mirrored Golem": EXACTLY the same body as the attached Crystal Golem (wide and LOW silhouette, dark mineral-brown and cold-grey rock, short thick legs, a dim teal eye-slit in a head sunk between the shoulders, pale teal crystals like a broken ridge on its BACK, the RIGHT ARM ending in a huge club of pale teal crystal), but its chest, belly, shoulder and forehead are covered by large flat plates of polished silver-white MIRROR CRYSTAL, bolted on with worn bronze clamps like crude armor. The plates are smooth and bright with one simple diagonal highlight each; one of them is cracked. Its BACK has NO plates, only rock and teal crystals. The front reads bright and flat, the back reads dark and rough: the player must tell front from back at a glance.

Using the attached reference image (same character, same scale, same ground line), create a horizontal sprite strip of 2 frames, pure side view facing RIGHT unless a frame says otherwise:
Frame 1: the club stuck in the ground, the golem pulling with its whole body, the rough back with crystals fully exposed.
Frame 2: pulling harder, the body 6 px further back.
FRAME RULES: exactly 2 frames, each 512x512 (strip total 1024x512), left to right with no gaps and no borders. The golem is about 270 px tall and 350 px wide when standing. Its feet stand on the SAME ground line in every frame, 40 px above the bottom edge, and the body stays horizontally centered. No part of the character or weapon may touch or cross the edge of its frame. Same scale in every frame. Flat solid magenta (#FF00FF) background. No ground shadow, no text, no frame numbers, no motion lines, no slash trails, no sparks (the game draws its own).
```

### EG8. Fileira de cristais: aviso e golpe ⭐: `golem_espelhado_fileira_tira.png`

3 quadros, no jogo: **1–2 aviso, 3 golpe**. Anexe `golem_espelhado_referencia.png` + uma tira já aprovada.

```
STYLE GUIDE — "Ecos do Abismo", a 2D side-scrolling dark fantasy metroidvania.
Mood: ruin, melancholy, mystery, corrupted spirituality. NOT clean medieval fantasy, NOT cartoonish, NOT anime.
Rendering: stylized hand-painted 2D game art, crisp readable silhouette, soft cel-like shading, subtle texture, clean edges suitable for a game sprite. No photorealism, no 3D render look.
Palette (base): cold greys, faded black, aged off-white, worn gold, dark mineral brown.
Lighting: neutral, even, from upper left. No dramatic background lighting.
Readability over detail. The silhouette must read clearly at small size in pure side view.

THE CHARACTER (keep identical in every image): a "Mirrored Golem": EXACTLY the same body as the attached Crystal Golem (wide and LOW silhouette, dark mineral-brown and cold-grey rock, short thick legs, a dim teal eye-slit in a head sunk between the shoulders, pale teal crystals like a broken ridge on its BACK, the RIGHT ARM ending in a huge club of pale teal crystal), but its chest, belly, shoulder and forehead are covered by large flat plates of polished silver-white MIRROR CRYSTAL, bolted on with worn bronze clamps like crude armor. The plates are smooth and bright with one simple diagonal highlight each; one of them is cracked. Its BACK has NO plates, only rock and teal crystals. The front reads bright and flat, the back reads dark and rough: the player must tell front from back at a glance.

Using the attached reference image (same character, same scale, same ground line), create a horizontal sprite strip of 3 frames, pure side view facing RIGHT unless a frame says otherwise:
Frame 1: both arms raised, the club crystal glowing bright ORANGE.
Frame 2: the same pose pulled further back, the orange glow at its brightest, light on the mirror plates.
Frame 3: the club driven straight down into the ground right at its feet, the orange glow running into the floor.
FRAME RULES: exactly 3 frames, each 512x512 (strip total 1536x512), left to right with no gaps and no borders. The golem is about 270 px tall and 350 px wide when standing. Its feet stand on the SAME ground line in every frame, 40 px above the bottom edge, and the body stays horizontally centered. No part of the character or weapon may touch or cross the edge of its frame. Same scale in every frame. Flat solid magenta (#FF00FF) background. No ground shadow, no text, no frame numbers, no motion lines, no slash trails, no sparks (the game draws its own).
```

### EG9. Sacode as costas: `golem_espelhado_shake_tira.png`

3 quadros, no jogo: **uma vez**. Anexe `golem_espelhado_referencia.png` + uma tira já aprovada.

```
STYLE GUIDE — "Ecos do Abismo", a 2D side-scrolling dark fantasy metroidvania.
Mood: ruin, melancholy, mystery, corrupted spirituality. NOT clean medieval fantasy, NOT cartoonish, NOT anime.
Rendering: stylized hand-painted 2D game art, crisp readable silhouette, soft cel-like shading, subtle texture, clean edges suitable for a game sprite. No photorealism, no 3D render look.
Palette (base): cold greys, faded black, aged off-white, worn gold, dark mineral brown.
Lighting: neutral, even, from upper left. No dramatic background lighting.
Readability over detail. The silhouette must read clearly at small size in pure side view.

THE CHARACTER (keep identical in every image): a "Mirrored Golem": EXACTLY the same body as the attached Crystal Golem (wide and LOW silhouette, dark mineral-brown and cold-grey rock, short thick legs, a dim teal eye-slit in a head sunk between the shoulders, pale teal crystals like a broken ridge on its BACK, the RIGHT ARM ending in a huge club of pale teal crystal), but its chest, belly, shoulder and forehead are covered by large flat plates of polished silver-white MIRROR CRYSTAL, bolted on with worn bronze clamps like crude armor. The plates are smooth and bright with one simple diagonal highlight each; one of them is cracked. Its BACK has NO plates, only rock and teal crystals. The front reads bright and flat, the back reads dark and rough: the player must tell front from back at a glance.

Using the attached reference image (same character, same scale, same ground line), create a horizontal sprite strip of 3 frames, pure side view facing RIGHT unless a frame says otherwise:
Frame 1: hunched down, the back crystals glowing ORANGE.
Frame 2: shaking violently to the left.
Frame 3: shaking violently to the right.
FRAME RULES: exactly 3 frames, each 512x512 (strip total 1536x512), left to right with no gaps and no borders. The golem is about 270 px tall and 350 px wide when standing. Its feet stand on the SAME ground line in every frame, 40 px above the bottom edge, and the body stays horizontally centered. No part of the character or weapon may touch or cross the edge of its frame. Same scale in every frame. Flat solid magenta (#FF00FF) background. No ground shadow, no text, no frame numbers, no motion lines, no slash trails, no sparks (the game draws its own).
```

### EG10. Levou golpe: `golem_espelhado_hurt_tira.png`

2 quadros, no jogo: **uma vez**. Anexe `golem_espelhado_referencia.png` + uma tira já aprovada.

```
STYLE GUIDE — "Ecos do Abismo", a 2D side-scrolling dark fantasy metroidvania.
Mood: ruin, melancholy, mystery, corrupted spirituality. NOT clean medieval fantasy, NOT cartoonish, NOT anime.
Rendering: stylized hand-painted 2D game art, crisp readable silhouette, soft cel-like shading, subtle texture, clean edges suitable for a game sprite. No photorealism, no 3D render look.
Palette (base): cold greys, faded black, aged off-white, worn gold, dark mineral brown.
Lighting: neutral, even, from upper left. No dramatic background lighting.
Readability over detail. The silhouette must read clearly at small size in pure side view.

THE CHARACTER (keep identical in every image): a "Mirrored Golem": EXACTLY the same body as the attached Crystal Golem (wide and LOW silhouette, dark mineral-brown and cold-grey rock, short thick legs, a dim teal eye-slit in a head sunk between the shoulders, pale teal crystals like a broken ridge on its BACK, the RIGHT ARM ending in a huge club of pale teal crystal), but its chest, belly, shoulder and forehead are covered by large flat plates of polished silver-white MIRROR CRYSTAL, bolted on with worn bronze clamps like crude armor. The plates are smooth and bright with one simple diagonal highlight each; one of them is cracked. Its BACK has NO plates, only rock and teal crystals. The front reads bright and flat, the back reads dark and rough: the player must tell front from back at a glance.

Using the attached reference image (same character, same scale, same ground line), create a horizontal sprite strip of 2 frames, pure side view facing RIGHT unless a frame says otherwise:
Frame 1: the body rocked back by a hit, one mirror plate loose.
Frame 2: settling back into place.
FRAME RULES: exactly 2 frames, each 512x512 (strip total 1024x512), left to right with no gaps and no borders. The golem is about 270 px tall and 350 px wide when standing. Its feet stand on the SAME ground line in every frame, 40 px above the bottom edge, and the body stays horizontally centered. No part of the character or weapon may touch or cross the edge of its frame. Same scale in every frame. Flat solid magenta (#FF00FF) background. No ground shadow, no text, no frame numbers, no motion lines, no slash trails, no sparks (the game draws its own).
```

### EG11. As placas quebram (metade da vida) ⭐: `golem_espelhado_quebra_tira.png`

4 quadros, no jogo: **uma vez; depois o jogo usa a arte do Golem comum**. Anexe `golem_espelhado_referencia.png` + uma tira já aprovada.

```
STYLE GUIDE — "Ecos do Abismo", a 2D side-scrolling dark fantasy metroidvania.
Mood: ruin, melancholy, mystery, corrupted spirituality. NOT clean medieval fantasy, NOT cartoonish, NOT anime.
Rendering: stylized hand-painted 2D game art, crisp readable silhouette, soft cel-like shading, subtle texture, clean edges suitable for a game sprite. No photorealism, no 3D render look.
Palette (base): cold greys, faded black, aged off-white, worn gold, dark mineral brown.
Lighting: neutral, even, from upper left. No dramatic background lighting.
Readability over detail. The silhouette must read clearly at small size in pure side view.

THE CHARACTER (keep identical in every image): a "Mirrored Golem": EXACTLY the same body as the attached Crystal Golem (wide and LOW silhouette, dark mineral-brown and cold-grey rock, short thick legs, a dim teal eye-slit in a head sunk between the shoulders, pale teal crystals like a broken ridge on its BACK, the RIGHT ARM ending in a huge club of pale teal crystal), but its chest, belly, shoulder and forehead are covered by large flat plates of polished silver-white MIRROR CRYSTAL, bolted on with worn bronze clamps like crude armor. The plates are smooth and bright with one simple diagonal highlight each; one of them is cracked. Its BACK has NO plates, only rock and teal crystals. The front reads bright and flat, the back reads dark and rough: the player must tell front from back at a glance.

Using the attached reference image (same character, same scale, same ground line), create a horizontal sprite strip of 4 frames, pure side view facing RIGHT unless a frame says otherwise:
Frame 1: stopped, thin white cracks running through ALL the mirror plates.
Frame 2: arms opening, the plates bursting off its chest and shoulders in large shards.
Frame 3: the shards falling around its feet, the bare dark rock chest showing.
Frame 4: standing with NO plates at all, exactly like the attached Crystal Golem, head low, eye-slit brighter.
FRAME RULES: exactly 4 frames, each 512x512 (strip total 2048x512), left to right with no gaps and no borders. The golem is about 270 px tall and 350 px wide when standing. Its feet stand on the SAME ground line in every frame, 40 px above the bottom edge, and the body stays horizontally centered. No part of the character or weapon may touch or cross the edge of its frame. Same scale in every frame. Flat solid magenta (#FF00FF) background. No ground shadow, no text, no frame numbers, no motion lines, no slash trails, no sparks (the game draws its own).
```

### EG12. Postura quebrada: `golem_espelhado_stun_tira.png`

4 quadros, no jogo: **1–2 uma vez, 3–4 em laço**. Anexe `golem_espelhado_referencia.png` + uma tira já aprovada.

```
STYLE GUIDE — "Ecos do Abismo", a 2D side-scrolling dark fantasy metroidvania.
Mood: ruin, melancholy, mystery, corrupted spirituality. NOT clean medieval fantasy, NOT cartoonish, NOT anime.
Rendering: stylized hand-painted 2D game art, crisp readable silhouette, soft cel-like shading, subtle texture, clean edges suitable for a game sprite. No photorealism, no 3D render look.
Palette (base): cold greys, faded black, aged off-white, worn gold, dark mineral brown.
Lighting: neutral, even, from upper left. No dramatic background lighting.
Readability over detail. The silhouette must read clearly at small size in pure side view.

THE CHARACTER (keep identical in every image): a "Mirrored Golem": EXACTLY the same body as the attached Crystal Golem (wide and LOW silhouette, dark mineral-brown and cold-grey rock, short thick legs, a dim teal eye-slit in a head sunk between the shoulders, pale teal crystals like a broken ridge on its BACK, the RIGHT ARM ending in a huge club of pale teal crystal), but its chest, belly, shoulder and forehead are covered by large flat plates of polished silver-white MIRROR CRYSTAL, bolted on with worn bronze clamps like crude armor. The plates are smooth and bright with one simple diagonal highlight each; one of them is cracked. Its BACK has NO plates, only rock and teal crystals. The front reads bright and flat, the back reads dark and rough: the player must tell front from back at a glance.

Using the attached reference image (same character, same scale, same ground line), create a horizontal sprite strip of 4 frames, pure side view facing RIGHT unless a frame says otherwise:
Frame 1: staggering, one leg giving way.
Frame 2: falling onto one knee, the club arm limp.
Frame 3: on one knee, head low, eye-slit dark.
Frame 4: the same pose, the body 4 px lower (loops with frame 3).
FRAME RULES: exactly 4 frames, each 512x512 (strip total 2048x512), left to right with no gaps and no borders. The golem is about 270 px tall and 350 px wide when standing. Its feet stand on the SAME ground line in every frame, 40 px above the bottom edge, and the body stays horizontally centered. No part of the character or weapon may touch or cross the edge of its frame. Same scale in every frame. Flat solid magenta (#FF00FF) background. No ground shadow, no text, no frame numbers, no motion lines, no slash trails, no sparks (the game draws its own).
```

### EG13. Cristal que sobe do chão: `golem_fileira_cristal_tira.png`

4 quadros, no jogo: **1 é o aviso, 2–4 sobem uma vez**. Nada para anexar.

```
STYLE GUIDE — "Ecos do Abismo", a 2D side-scrolling dark fantasy metroidvania.
Mood: ruin, melancholy, mystery, corrupted spirituality. NOT clean medieval fantasy, NOT cartoonish, NOT anime.
Rendering: stylized hand-painted 2D game art, crisp readable silhouette, soft cel-like shading, subtle texture, clean edges suitable for a game sprite. No photorealism, no 3D render look.
Palette (base): cold greys, faded black, aged off-white, worn gold, dark mineral brown.
Lighting: neutral, even, from upper left. No dramatic background lighting.
Readability over detail. The silhouette must read clearly at small size in pure side view.
Accents: igneous orange for attacks that cannot be parried.

Create a horizontal sprite strip of 4 frames of ONE cluster of crystal spikes erupting from the ground:
Frame 1: only a glowing ORANGE crack on the ground line, about 120 px wide, no spikes.
Frame 2: short sharp crystal tips, 80 px tall, breaking out of the crack, orange light inside.
Frame 3: the full cluster, 230 px tall and 150 px wide, five sharp pale crystals, the tallest in the middle, orange glow at the base.
Frame 4: the same cluster dull and cracked, the orange glow gone.
FRAME RULES: exactly 4 frames, each 256x256 (strip total 1024x256), left to right with no gaps and no borders. The base stands on the SAME ground line, 12 px above the bottom edge, horizontally centered. Flat solid magenta (#FF00FF) background. No ground shadow, no text, no sparks.
```

### EG14. Cacos das placas: `golem_espelhado_cacos.png`

Anexe `golem_espelhado_referencia.png`.

```
STYLE GUIDE — "Ecos do Abismo", a 2D side-scrolling dark fantasy metroidvania.
Mood: ruin, melancholy, mystery, corrupted spirituality. NOT clean medieval fantasy, NOT cartoonish, NOT anime.
Rendering: stylized hand-painted 2D game art, crisp readable silhouette, soft cel-like shading, subtle texture, clean edges suitable for a game sprite. No photorealism, no 3D render look.
Palette (base): cold greys, faded black, aged off-white, worn gold, dark mineral brown.
Lighting: neutral, even, from upper left. No dramatic background lighting.
Readability over detail. The silhouette must read clearly at small size in pure side view.

A prop sheet of 6 separate broken shards of polished silver-white mirror crystal, the same material as the golem's plates in the attached image: two large (about 180 px), two medium (about 110 px), two small (about 60 px), sharp irregular shapes, one of them with a bent bronze clamp still attached. Each shard fully separated from the others with at least 40 px of empty space around it, in a 3x2 grid.
768x512. Flat solid magenta (#FF00FF) background. No ground shadow, no text, no labels.
```

### EG15. Retrato para os Vestígios: `vestigio_golem_espelhado.png`

Anexe `golem_espelhado_referencia.png`.

```
STYLE GUIDE — "Ecos do Abismo", a 2D side-scrolling dark fantasy metroidvania.
Mood: ruin, melancholy, mystery, corrupted spirituality. NOT clean medieval fantasy, NOT cartoonish, NOT anime.
Rendering: stylized hand-painted 2D game art, crisp readable silhouette, soft cel-like shading, subtle texture, clean edges suitable for a game sprite. No photorealism, no 3D render look.
Palette (base): cold greys, faded black, aged off-white, worn gold, dark mineral brown.
Lighting: neutral, even, from upper left. No dramatic background lighting.
Readability over detail. The silhouette must read clearly at small size in pure side view.

THE CHARACTER (keep identical in every image): a "Mirrored Golem": EXACTLY the same body as the attached Crystal Golem (wide and LOW silhouette, dark mineral-brown and cold-grey rock, short thick legs, a dim teal eye-slit in a head sunk between the shoulders, pale teal crystals like a broken ridge on its BACK, the RIGHT ARM ending in a huge club of pale teal crystal), but its chest, belly, shoulder and forehead are covered by large flat plates of polished silver-white MIRROR CRYSTAL, bolted on with worn bronze clamps like crude armor. The plates are smooth and bright with one simple diagonal highlight each; one of them is cracked. Its BACK has NO plates, only rock and teal crystals. The front reads bright and flat, the back reads dark and rough: the player must tell front from back at a glance.

A single full-body illustration for an old bestiary page: the Mirrored Golem standing in front three-quarter view; in the largest mirror plate on its chest, a faint blurred reflection of a small hooded wanderer. Only the character.
1024x1024, character centered. Flat solid magenta (#FF00FF) background. No ground shadow, no text, no border.
```
