# Prompts de arte: Lâminas Gêmeas (a arma)

**Status:** a gerar. Hoje as lâminas são provisórias (duas linhas desenhadas em código sobre o túmulo e o ícone
`assets/sprites/world/cavernas/icone_laminas_gemeas.png`). O túmulo onde elas ficam está no documento do cenário
(`prompts_arte_cavernas_cenario.md`, D8–D10).

**Um prompt = uma imagem.** O gerador faz uma imagem (ou tira) por vez. Cada bloco já está **completo**
(guia de estilo + descrição + o que desenhar + regras de tamanho): copie o bloco inteiro e cole, sem montar nada.

**Se o gerador errar** o tamanho, o número de quadros ou a forma, gere de novo do zero numa conversa nova: pedir
"conserta" na mesma conversa costuma mudar o desenho.

Salve em `assets/source/cavernas/` com o nome indicado e me avise: eu corto, monto e ligo no jogo. Pode mandar aos
poucos: cada imagem entra sozinha, e o que faltar continua com o desenho provisório.

**Ordem:**
1. **A1, a folha de referência da arma**: fixa o desenho das lâminas. Todo o resto anexa ela.
2. A2 e A3 (ícone e as lâminas deitadas): podem ser gerados já.
3. **Seção B (o Eco-Vagante com as lâminas): espere o merge da Vila.** O sistema de armas é do chat B; depois do
   merge eu confirmo quais linhas da folha do player mudam com a arma (pode ser só o ataque) e aviso o que gerar.

---

## A. A arma

### A1 Folha de referência: `laminas_gemeas_referencia.png`

Gere esta primeiro. Nada para anexar.

```
STYLE GUIDE — "Ecos do Abismo", a 2D side-scrolling dark fantasy metroidvania.
Mood: ruin, melancholy, mystery, corrupted spirituality. NOT clean medieval fantasy, NOT cartoonish, NOT anime.
Rendering: stylized hand-painted 2D game art, crisp readable silhouette, soft cel-like shading, subtle texture, clean edges suitable for a game sprite. No photorealism, no 3D render look.
Palette (base): cold greys, faded black, aged off-white, worn gold, dark mineral brown.
Accent: spectral teal (#3FE0D0-ish) for the crystal of the blades and the character's eyes and chest rune.
Lighting: neutral, even, from upper left.
Readability over detail. The silhouette must read clearly at small size in pure side view.

THE WEAPON (keep identical in every image): "the TWIN BLADES", a PAIR of short crystal blades, one for each hand. Each blade is a slim, slightly curved shard of pale teal crystal about as long as a forearm (blade 2.5x the length of the grip), translucent at the edge and denser at the spine, with a short grip wrapped in dark-brown leather and a small, simple worn-gold guard. Made for an apprentice: light, precise, a little worn (small chips on the edges). Both blades are the same; one is a mirror of the other.

Weapon reference sheet, 1536x512, three views side by side with space between them: (1) ONE blade lying flat, pure side view, point to the RIGHT, about 400 px long; (2) the same blade seen from its edge (thin), same length; (3) the PAIR held together, crossed in an X. Flat solid magenta (#FF00FF) background. No hands, no characters, no text, no labels.
```

### A2 Ícone (Inventário e tela de nova arma): `laminas_gemeas_icone.png`

Anexe `laminas_gemeas_referencia.png`.

```
STYLE GUIDE — "Ecos do Abismo", a 2D side-scrolling dark fantasy metroidvania.
Mood: ruin, melancholy, mystery, corrupted spirituality. NOT clean medieval fantasy, NOT cartoonish, NOT anime.
Rendering: stylized hand-painted 2D game art, crisp readable silhouette, soft cel-like shading, subtle texture, clean edges suitable for a game sprite. No photorealism, no 3D render look.
Palette (base): cold greys, faded black, aged off-white, worn gold, dark mineral brown.
Accent: spectral teal (#3FE0D0-ish) for the crystal of the blades and the character's eyes and chest rune.
Lighting: neutral, even, from upper left.
Readability over detail. The silhouette must read clearly at small size in pure side view.

THE WEAPON (keep identical in every image): "the TWIN BLADES", a PAIR of short crystal blades, one for each hand. Each blade is a slim, slightly curved shard of pale teal crystal about as long as a forearm (blade 2.5x the length of the grip), translucent at the edge and denser at the spine, with a short grip wrapped in dark-brown leather and a small, simple worn-gold guard. Made for an apprentice: light, precise, a little worn (small chips on the edges). Both blades are the same; one is a mirror of the other.

Weapon icon, 512x512: the two blades crossed in an X, centered, filling about 80% of the image. Soft teal glow along the crystal edges. Readable at small size. Flat solid BLACK background. No text.
```

### A3 As lâminas deitadas no túmulo: `laminas_gemeas_no_tumulo.png`

Anexe `laminas_gemeas_referencia.png`. Fica sobre a tampa do túmulo; é ela que sobe até o player na cerimônia.

```
STYLE GUIDE — "Ecos do Abismo", a 2D side-scrolling dark fantasy metroidvania.
Mood: ruin, melancholy, mystery, corrupted spirituality. NOT clean medieval fantasy, NOT cartoonish, NOT anime.
Rendering: stylized hand-painted 2D game art, crisp readable silhouette, soft cel-like shading, subtle texture, clean edges suitable for a game sprite. No photorealism, no 3D render look.
Palette (base): cold greys, faded black, aged off-white, worn gold, dark mineral brown.
Accent: spectral teal (#3FE0D0-ish) for the crystal of the blades and the character's eyes and chest rune.
Lighting: neutral, even, from upper left.
Readability over detail. The silhouette must read clearly at small size in pure side view.

THE WEAPON (keep identical in every image): "the TWIN BLADES", a PAIR of short crystal blades, one for each hand. Each blade is a slim, slightly curved shard of pale teal crystal about as long as a forearm (blade 2.5x the length of the grip), translucent at the edge and denser at the spine, with a short grip wrapped in dark-brown leather and a small, simple worn-gold guard. Made for an apprentice: light, precise, a little worn (small chips on the edges). Both blades are the same; one is a mirror of the other.

The two blades lying crossed on a flat surface, seen from the side and slightly above, as if placed there with care. About 200 px wide, centered in a 512x256 image, resting on a ground line 60 px above the bottom edge. Flat solid magenta (#FF00FF) background. No surface drawn, no shadow, no text.
```

---

## B. O Eco-Vagante com as lâminas (depois do merge da Vila)

Anexe sempre `assets/source/ecovagante_referencia_01.jpg`, `assets/source/ecovagante_attack_tira.jpg` (escala e traço)
e `laminas_gemeas_referencia.png`; a partir da 2ª tira, também uma tira das lâminas já aprovada.

### B1 Parado em guarda: `ecovagante_laminas_idle_tira.png`

4 quadros, no jogo: **laço**.

```
STYLE GUIDE — "Ecos do Abismo", a 2D side-scrolling dark fantasy metroidvania.
Mood: ruin, melancholy, mystery, corrupted spirituality. NOT clean medieval fantasy, NOT cartoonish, NOT anime.
Rendering: stylized hand-painted 2D game art, crisp readable silhouette, soft cel-like shading, subtle texture, clean edges suitable for a game sprite. No photorealism, no 3D render look.
Palette (base): cold greys, faded black, aged off-white, worn gold, dark mineral brown.
Accent: spectral teal (#3FE0D0-ish) for the crystal of the blades and the character's eyes and chest rune.
Lighting: neutral, even, from upper left.
Readability over detail. The silhouette must read clearly at small size in pure side view.

THE CHARACTER: the Eco-Vagante from the attached reference sheet (same hooded armored wanderer, same cloak, same proportions). In this strip he holds THE TWIN BLADES instead of his sword: one short crystal blade in each hand.

THE WEAPON (keep identical in every image): "the TWIN BLADES", a PAIR of short crystal blades, one for each hand. Each blade is a slim, slightly curved shard of pale teal crystal about as long as a forearm (blade 2.5x the length of the grip), translucent at the edge and denser at the spine, with a short grip wrapped in dark-brown leather and a small, simple worn-gold guard. Made for an apprentice: light, precise, a little worn (small chips on the edges). Both blades are the same; one is a mirror of the other.

Using the attached reference sheet, the attached strip (same character, same scale, same ground line) and the attached weapon reference, create a horizontal sprite strip of 4 frames, pure side view facing RIGHT:
Frame 1: guard stance: knees bent, the front blade held forward at chest height, the back blade low and reversed along the forearm.
Frame 2: the same, breathing: shoulders slightly lower.
Frame 3: the same as frame 1.
Frame 4: the same, the blades turning a little in the hands (loops with frame 1).
FRAME RULES: exactly 4 frames, each 512x512 (strip total 2048x512), left to right, no gaps and no borders. Same scale as the attached strip: the standing character is about 400 px tall; his feet stand on the SAME ground line in every frame and his hips stay horizontally centered (except where a frame says he moves forward). No slash effect, motion trail or sparks (the game draws its own). Flat solid magenta (#FF00FF) background. No ground shadow, no text.
```

### B2 Golpe 1: corte rápido com a lâmina da frente: `ecovagante_laminas_combo_1_tira.png`

3 quadros, no jogo: **uma vez**.

```
STYLE GUIDE — "Ecos do Abismo", a 2D side-scrolling dark fantasy metroidvania.
Mood: ruin, melancholy, mystery, corrupted spirituality. NOT clean medieval fantasy, NOT cartoonish, NOT anime.
Rendering: stylized hand-painted 2D game art, crisp readable silhouette, soft cel-like shading, subtle texture, clean edges suitable for a game sprite. No photorealism, no 3D render look.
Palette (base): cold greys, faded black, aged off-white, worn gold, dark mineral brown.
Accent: spectral teal (#3FE0D0-ish) for the crystal of the blades and the character's eyes and chest rune.
Lighting: neutral, even, from upper left.
Readability over detail. The silhouette must read clearly at small size in pure side view.

THE CHARACTER: the Eco-Vagante from the attached reference sheet (same hooded armored wanderer, same cloak, same proportions). In this strip he holds THE TWIN BLADES instead of his sword: one short crystal blade in each hand.

THE WEAPON (keep identical in every image): "the TWIN BLADES", a PAIR of short crystal blades, one for each hand. Each blade is a slim, slightly curved shard of pale teal crystal about as long as a forearm (blade 2.5x the length of the grip), translucent at the edge and denser at the spine, with a short grip wrapped in dark-brown leather and a small, simple worn-gold guard. Made for an apprentice: light, precise, a little worn (small chips on the edges). Both blades are the same; one is a mirror of the other.

Using the attached reference sheet, the attached strip (same character, same scale, same ground line) and the attached weapon reference, create a horizontal sprite strip of 3 frames, pure side view facing RIGHT:
Frame 1: a quick horizontal cut forward with the front blade, mid-swing.
Frame 2: the cut ends, front arm extended.
Frame 3: back to guard.
FRAME RULES: exactly 3 frames, each 512x512 (strip total 1536x512), left to right, no gaps and no borders. Same scale as the attached strip: the standing character is about 400 px tall; his feet stand on the SAME ground line in every frame and his hips stay horizontally centered (except where a frame says he moves forward). No slash effect, motion trail or sparks (the game draws its own). Flat solid magenta (#FF00FF) background. No ground shadow, no text.
```

### B3 Golpe 2: corte com a lâmina de trás: `ecovagante_laminas_combo_2_tira.png`

3 quadros, no jogo: **uma vez**.

```
STYLE GUIDE — "Ecos do Abismo", a 2D side-scrolling dark fantasy metroidvania.
Mood: ruin, melancholy, mystery, corrupted spirituality. NOT clean medieval fantasy, NOT cartoonish, NOT anime.
Rendering: stylized hand-painted 2D game art, crisp readable silhouette, soft cel-like shading, subtle texture, clean edges suitable for a game sprite. No photorealism, no 3D render look.
Palette (base): cold greys, faded black, aged off-white, worn gold, dark mineral brown.
Accent: spectral teal (#3FE0D0-ish) for the crystal of the blades and the character's eyes and chest rune.
Lighting: neutral, even, from upper left.
Readability over detail. The silhouette must read clearly at small size in pure side view.

THE CHARACTER: the Eco-Vagante from the attached reference sheet (same hooded armored wanderer, same cloak, same proportions). In this strip he holds THE TWIN BLADES instead of his sword: one short crystal blade in each hand.

THE WEAPON (keep identical in every image): "the TWIN BLADES", a PAIR of short crystal blades, one for each hand. Each blade is a slim, slightly curved shard of pale teal crystal about as long as a forearm (blade 2.5x the length of the grip), translucent at the edge and denser at the spine, with a short grip wrapped in dark-brown leather and a small, simple worn-gold guard. Made for an apprentice: light, precise, a little worn (small chips on the edges). Both blades are the same; one is a mirror of the other.

Using the attached reference sheet, the attached strip (same character, same scale, same ground line) and the attached weapon reference, create a horizontal sprite strip of 3 frames, pure side view facing RIGHT:
Frame 1: the back blade swings forward across the body, mid-swing, the body turning.
Frame 2: the cut ends, the back arm extended across.
Frame 3: back to guard, now with the other blade in front.
FRAME RULES: exactly 3 frames, each 512x512 (strip total 1536x512), left to right, no gaps and no borders. Same scale as the attached strip: the standing character is about 400 px tall; his feet stand on the SAME ground line in every frame and his hips stay horizontally centered (except where a frame says he moves forward). No slash effect, motion trail or sparks (the game draws its own). Flat solid magenta (#FF00FF) background. No ground shadow, no text.
```

### B4 Golpe 3: corte de baixo para cima: `ecovagante_laminas_combo_3_tira.png`

3 quadros, no jogo: **uma vez**.

```
STYLE GUIDE — "Ecos do Abismo", a 2D side-scrolling dark fantasy metroidvania.
Mood: ruin, melancholy, mystery, corrupted spirituality. NOT clean medieval fantasy, NOT cartoonish, NOT anime.
Rendering: stylized hand-painted 2D game art, crisp readable silhouette, soft cel-like shading, subtle texture, clean edges suitable for a game sprite. No photorealism, no 3D render look.
Palette (base): cold greys, faded black, aged off-white, worn gold, dark mineral brown.
Accent: spectral teal (#3FE0D0-ish) for the crystal of the blades and the character's eyes and chest rune.
Lighting: neutral, even, from upper left.
Readability over detail. The silhouette must read clearly at small size in pure side view.

THE CHARACTER: the Eco-Vagante from the attached reference sheet (same hooded armored wanderer, same cloak, same proportions). In this strip he holds THE TWIN BLADES instead of his sword: one short crystal blade in each hand.

THE WEAPON (keep identical in every image): "the TWIN BLADES", a PAIR of short crystal blades, one for each hand. Each blade is a slim, slightly curved shard of pale teal crystal about as long as a forearm (blade 2.5x the length of the grip), translucent at the edge and denser at the spine, with a short grip wrapped in dark-brown leather and a small, simple worn-gold guard. Made for an apprentice: light, precise, a little worn (small chips on the edges). Both blades are the same; one is a mirror of the other.

Using the attached reference sheet, the attached strip (same character, same scale, same ground line) and the attached weapon reference, create a horizontal sprite strip of 3 frames, pure side view facing RIGHT:
Frame 1: both knees bent, the front blade low.
Frame 2: a rising diagonal cut, from the hip to above the head.
Frame 3: recovery.
FRAME RULES: exactly 3 frames, each 512x512 (strip total 1536x512), left to right, no gaps and no borders. Same scale as the attached strip: the standing character is about 400 px tall; his feet stand on the SAME ground line in every frame and his hips stay horizontally centered (except where a frame says he moves forward). No slash effect, motion trail or sparks (the game draws its own). Flat solid magenta (#FF00FF) background. No ground shadow, no text.
```

### B5 Golpe 4: estocada dupla: `ecovagante_laminas_combo_4_tira.png`

3 quadros, no jogo: **uma vez**.

```
STYLE GUIDE — "Ecos do Abismo", a 2D side-scrolling dark fantasy metroidvania.
Mood: ruin, melancholy, mystery, corrupted spirituality. NOT clean medieval fantasy, NOT cartoonish, NOT anime.
Rendering: stylized hand-painted 2D game art, crisp readable silhouette, soft cel-like shading, subtle texture, clean edges suitable for a game sprite. No photorealism, no 3D render look.
Palette (base): cold greys, faded black, aged off-white, worn gold, dark mineral brown.
Accent: spectral teal (#3FE0D0-ish) for the crystal of the blades and the character's eyes and chest rune.
Lighting: neutral, even, from upper left.
Readability over detail. The silhouette must read clearly at small size in pure side view.

THE CHARACTER: the Eco-Vagante from the attached reference sheet (same hooded armored wanderer, same cloak, same proportions). In this strip he holds THE TWIN BLADES instead of his sword: one short crystal blade in each hand.

THE WEAPON (keep identical in every image): "the TWIN BLADES", a PAIR of short crystal blades, one for each hand. Each blade is a slim, slightly curved shard of pale teal crystal about as long as a forearm (blade 2.5x the length of the grip), translucent at the edge and denser at the spine, with a short grip wrapped in dark-brown leather and a small, simple worn-gold guard. Made for an apprentice: light, precise, a little worn (small chips on the edges). Both blades are the same; one is a mirror of the other.

Using the attached reference sheet, the attached strip (same character, same scale, same ground line) and the attached weapon reference, create a horizontal sprite strip of 3 frames, pure side view facing RIGHT:
Frame 1: both blades pulled back to the hips.
Frame 2: both blades thrust forward together, arms straight.
Frame 3: recovery.
FRAME RULES: exactly 3 frames, each 512x512 (strip total 1536x512), left to right, no gaps and no borders. Same scale as the attached strip: the standing character is about 400 px tall; his feet stand on the SAME ground line in every frame and his hips stay horizontally centered (except where a frame says he moves forward). No slash effect, motion trail or sparks (the game draws its own). Flat solid magenta (#FF00FF) background. No ground shadow, no text.
```

### B6 Golpe 5: giro com as duas lâminas: `ecovagante_laminas_combo_5_tira.png`

4 quadros, no jogo: **uma vez (o fim do combo; o dash pode cancelar a partir do quadro 3)**.

```
STYLE GUIDE — "Ecos do Abismo", a 2D side-scrolling dark fantasy metroidvania.
Mood: ruin, melancholy, mystery, corrupted spirituality. NOT clean medieval fantasy, NOT cartoonish, NOT anime.
Rendering: stylized hand-painted 2D game art, crisp readable silhouette, soft cel-like shading, subtle texture, clean edges suitable for a game sprite. No photorealism, no 3D render look.
Palette (base): cold greys, faded black, aged off-white, worn gold, dark mineral brown.
Accent: spectral teal (#3FE0D0-ish) for the crystal of the blades and the character's eyes and chest rune.
Lighting: neutral, even, from upper left.
Readability over detail. The silhouette must read clearly at small size in pure side view.

THE CHARACTER: the Eco-Vagante from the attached reference sheet (same hooded armored wanderer, same cloak, same proportions). In this strip he holds THE TWIN BLADES instead of his sword: one short crystal blade in each hand.

THE WEAPON (keep identical in every image): "the TWIN BLADES", a PAIR of short crystal blades, one for each hand. Each blade is a slim, slightly curved shard of pale teal crystal about as long as a forearm (blade 2.5x the length of the grip), translucent at the edge and denser at the spine, with a short grip wrapped in dark-brown leather and a small, simple worn-gold guard. Made for an apprentice: light, precise, a little worn (small chips on the edges). Both blades are the same; one is a mirror of the other.

Using the attached reference sheet, the attached strip (same character, same scale, same ground line) and the attached weapon reference, create a horizontal sprite strip of 4 frames, pure side view facing RIGHT:
Frame 1: he turns his back for an instant, both blades out wide.
Frame 2: a full spin, both blades sweeping around at chest height.
Frame 3: the spin ends facing forward, arms crossed in front.
Frame 4: recovery to guard, a little off balance.
FRAME RULES: exactly 4 frames, each 512x512 (strip total 2048x512), left to right, no gaps and no borders. Same scale as the attached strip: the standing character is about 400 px tall; his feet stand on the SAME ground line in every frame and his hips stay horizontally centered (except where a frame says he moves forward). No slash effect, motion trail or sparks (the game draws its own). Flat solid magenta (#FF00FF) background. No ground shadow, no text.
```

### B7 Golpe pesado: avança ~2 tiles cortando: `ecovagante_laminas_heavy_tira.png`

5 quadros, no jogo: **uma vez**.

```
STYLE GUIDE — "Ecos do Abismo", a 2D side-scrolling dark fantasy metroidvania.
Mood: ruin, melancholy, mystery, corrupted spirituality. NOT clean medieval fantasy, NOT cartoonish, NOT anime.
Rendering: stylized hand-painted 2D game art, crisp readable silhouette, soft cel-like shading, subtle texture, clean edges suitable for a game sprite. No photorealism, no 3D render look.
Palette (base): cold greys, faded black, aged off-white, worn gold, dark mineral brown.
Accent: spectral teal (#3FE0D0-ish) for the crystal of the blades and the character's eyes and chest rune.
Lighting: neutral, even, from upper left.
Readability over detail. The silhouette must read clearly at small size in pure side view.

THE CHARACTER: the Eco-Vagante from the attached reference sheet (same hooded armored wanderer, same cloak, same proportions). In this strip he holds THE TWIN BLADES instead of his sword: one short crystal blade in each hand.

THE WEAPON (keep identical in every image): "the TWIN BLADES", a PAIR of short crystal blades, one for each hand. Each blade is a slim, slightly curved shard of pale teal crystal about as long as a forearm (blade 2.5x the length of the grip), translucent at the edge and denser at the spine, with a short grip wrapped in dark-brown leather and a small, simple worn-gold guard. Made for an apprentice: light, precise, a little worn (small chips on the edges). Both blades are the same; one is a mirror of the other.

Using the attached reference sheet, the attached strip (same character, same scale, same ground line) and the attached weapon reference, create a horizontal sprite strip of 5 frames, pure side view facing RIGHT:
Frame 1: crouched low, both blades pulled back, weight on the back foot.
Frame 2: he dashes forward low, blades leading (the body 80 px forward of the center).
Frame 3: a crossing X cut at full reach (the body 140 px forward).
Frame 4: the follow-through, blades low (140 px forward).
Frame 5: recovery (140 px forward).
FRAME RULES: exactly 5 frames, each 512x512 (strip total 2560x512), left to right, no gaps and no borders. Same scale as the attached strip: the standing character is about 400 px tall; his feet stand on the SAME ground line in every frame and his hips stay horizontally centered (except where a frame says he moves forward). No slash effect, motion trail or sparks (the game draws its own). Flat solid magenta (#FF00FF) background. No ground shadow, no text.
```

### B8 Parry (janela curta): `ecovagante_laminas_parry_tira.png`

3 quadros, no jogo: **uma vez**.

```
STYLE GUIDE — "Ecos do Abismo", a 2D side-scrolling dark fantasy metroidvania.
Mood: ruin, melancholy, mystery, corrupted spirituality. NOT clean medieval fantasy, NOT cartoonish, NOT anime.
Rendering: stylized hand-painted 2D game art, crisp readable silhouette, soft cel-like shading, subtle texture, clean edges suitable for a game sprite. No photorealism, no 3D render look.
Palette (base): cold greys, faded black, aged off-white, worn gold, dark mineral brown.
Accent: spectral teal (#3FE0D0-ish) for the crystal of the blades and the character's eyes and chest rune.
Lighting: neutral, even, from upper left.
Readability over detail. The silhouette must read clearly at small size in pure side view.

THE CHARACTER: the Eco-Vagante from the attached reference sheet (same hooded armored wanderer, same cloak, same proportions). In this strip he holds THE TWIN BLADES instead of his sword: one short crystal blade in each hand.

THE WEAPON (keep identical in every image): "the TWIN BLADES", a PAIR of short crystal blades, one for each hand. Each blade is a slim, slightly curved shard of pale teal crystal about as long as a forearm (blade 2.5x the length of the grip), translucent at the edge and denser at the spine, with a short grip wrapped in dark-brown leather and a small, simple worn-gold guard. Made for an apprentice: light, precise, a little worn (small chips on the edges). Both blades are the same; one is a mirror of the other.

Using the attached reference sheet, the attached strip (same character, same scale, same ground line) and the attached weapon reference, create a horizontal sprite strip of 3 frames, pure side view facing RIGHT:
Frame 1: both blades snap up crossed in front of the face.
Frame 2: the blades turn outward, deflecting.
Frame 3: back to guard.
FRAME RULES: exactly 3 frames, each 512x512 (strip total 1536x512), left to right, no gaps and no borders. Same scale as the attached strip: the standing character is about 400 px tall; his feet stand on the SAME ground line in every frame and his hips stay horizontally centered (except where a frame says he moves forward). No slash effect, motion trail or sparks (the game draws its own). Flat solid magenta (#FF00FF) background. No ground shadow, no text.
```

### B9 Golpe para baixo no ar (pogo baixo e rápido): `ecovagante_laminas_pogo_tira.png`

3 quadros, no jogo: **uma vez (no ar)**.

```
STYLE GUIDE — "Ecos do Abismo", a 2D side-scrolling dark fantasy metroidvania.
Mood: ruin, melancholy, mystery, corrupted spirituality. NOT clean medieval fantasy, NOT cartoonish, NOT anime.
Rendering: stylized hand-painted 2D game art, crisp readable silhouette, soft cel-like shading, subtle texture, clean edges suitable for a game sprite. No photorealism, no 3D render look.
Palette (base): cold greys, faded black, aged off-white, worn gold, dark mineral brown.
Accent: spectral teal (#3FE0D0-ish) for the crystal of the blades and the character's eyes and chest rune.
Lighting: neutral, even, from upper left.
Readability over detail. The silhouette must read clearly at small size in pure side view.

THE CHARACTER: the Eco-Vagante from the attached reference sheet (same hooded armored wanderer, same cloak, same proportions). In this strip he holds THE TWIN BLADES instead of his sword: one short crystal blade in each hand.

THE WEAPON (keep identical in every image): "the TWIN BLADES", a PAIR of short crystal blades, one for each hand. Each blade is a slim, slightly curved shard of pale teal crystal about as long as a forearm (blade 2.5x the length of the grip), translucent at the edge and denser at the spine, with a short grip wrapped in dark-brown leather and a small, simple worn-gold guard. Made for an apprentice: light, precise, a little worn (small chips on the edges). Both blades are the same; one is a mirror of the other.

Using the attached reference sheet, the attached strip (same character, same scale, same ground line) and the attached weapon reference, create a horizontal sprite strip of 3 frames, pure side view facing RIGHT:
Frame 1: in the air, knees up, both blades pointing straight DOWN under the feet.
Frame 2: the blades stabbing down, the body compact.
Frame 3: the bounce: the body rising, blades pulled back up.
FRAME RULES: exactly 3 frames, each 512x512 (strip total 1536x512), left to right, no gaps and no borders. Same scale as the attached strip: the standing character is about 400 px tall; his feet stand on the SAME ground line in every frame and his hips stay horizontally centered (except where a frame says he moves forward). No slash effect, motion trail or sparks (the game draws its own). Flat solid magenta (#FF00FF) background. No ground shadow, no text.
```

### B10 Golpe para cima: `ecovagante_laminas_up_tira.png`

3 quadros, no jogo: **uma vez**.

```
STYLE GUIDE — "Ecos do Abismo", a 2D side-scrolling dark fantasy metroidvania.
Mood: ruin, melancholy, mystery, corrupted spirituality. NOT clean medieval fantasy, NOT cartoonish, NOT anime.
Rendering: stylized hand-painted 2D game art, crisp readable silhouette, soft cel-like shading, subtle texture, clean edges suitable for a game sprite. No photorealism, no 3D render look.
Palette (base): cold greys, faded black, aged off-white, worn gold, dark mineral brown.
Accent: spectral teal (#3FE0D0-ish) for the crystal of the blades and the character's eyes and chest rune.
Lighting: neutral, even, from upper left.
Readability over detail. The silhouette must read clearly at small size in pure side view.

THE CHARACTER: the Eco-Vagante from the attached reference sheet (same hooded armored wanderer, same cloak, same proportions). In this strip he holds THE TWIN BLADES instead of his sword: one short crystal blade in each hand.

THE WEAPON (keep identical in every image): "the TWIN BLADES", a PAIR of short crystal blades, one for each hand. Each blade is a slim, slightly curved shard of pale teal crystal about as long as a forearm (blade 2.5x the length of the grip), translucent at the edge and denser at the spine, with a short grip wrapped in dark-brown leather and a small, simple worn-gold guard. Made for an apprentice: light, precise, a little worn (small chips on the edges). Both blades are the same; one is a mirror of the other.

Using the attached reference sheet, the attached strip (same character, same scale, same ground line) and the attached weapon reference, create a horizontal sprite strip of 3 frames, pure side view facing RIGHT:
Frame 1: the front blade raised, looking up.
Frame 2: a quick upward cut above the head.
Frame 3: recovery.
FRAME RULES: exactly 3 frames, each 512x512 (strip total 1536x512), left to right, no gaps and no borders. Same scale as the attached strip: the standing character is about 400 px tall; his feet stand on the SAME ground line in every frame and his hips stay horizontally centered (except where a frame says he moves forward). No slash effect, motion trail or sparks (the game draws its own). Flat solid magenta (#FF00FF) background. No ground shadow, no text.
```
