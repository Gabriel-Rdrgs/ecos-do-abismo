# Prompts de arte: Lâminas Gêmeas (item, túmulo e o player com as lâminas)

**Status:** a gerar. Hoje o túmulo, as lâminas deitadas e o ícone são **provisórios** (desenhados em código:
`scripts/world/twin_blades_tomb.gd`, `scenes/world/twin_blades_tomb.tscn`, `assets/sprites/world/cavernas/icone_laminas_gemeas.png`).

**Um prompt = uma imagem** (o gerador faz uma tira por vez). Cada bloco está completo: copie inteiro e cole. Salve em
`assets/source/` com o nome indicado e me avise.

**Ordem:**
1. **Seção 1 (item e túmulo): pode gerar já.**
2. **Seção 2 (o Eco-Vagante com as lâminas): espere o merge da Vila.** O sistema de armas é do chat B; depois do
   merge eu confirmo quais linhas da folha do player mudam com a arma (pode ser só o ataque) e aviso o que gerar.

**Regras comuns:** teal = eco e cristal; fundo magenta liso (#FF00FF), exceto onde o prompt pede preto; sem efeitos
desenhados (o jogo faz os rastros e o brilho); pés sempre na mesma linha de chão.

---

## 1. Item e túmulo

### 1.1 Ícone e medalhão: `laminas_gemeas_icone.png`

Usado no Inventário e na tela de "Nova arma".

```
Weapon icon for a dark fantasy game, 512x512: two short crystal blades crossed in an X, each a slim, slightly curved shard of pale teal crystal with a dark-brown leather grip and a small worn-gold guard. Soft teal glow along the edges. Stylized hand-painted, readable at small size. Flat solid BLACK background. No text.
```

### 1.2 As lâminas deitadas no túmulo: `laminas_gemeas_no_tumulo.png`

Pequeno: fica sobre a laje e é ele que sobe até o player na cerimônia.

```
STYLE GUIDE — "Ecos do Abismo", a 2D side-scrolling dark fantasy metroidvania.
Mood: ruin, melancholy, mystery, corrupted spirituality. NOT clean medieval fantasy, NOT cartoonish, NOT anime.
Rendering: stylized hand-painted 2D game art, crisp readable silhouette, soft cel-like shading, subtle texture, clean edges suitable for a game sprite. No photorealism, no 3D render look.
Palette (base): cold greys, faded black, aged off-white, worn gold, dark mineral brown.
Accent: spectral teal (#3FE0D0-ish) for the eyes, chest rune and the crystal blades.
Lighting: neutral, even, from upper left.
Readability over detail. The silhouette must read clearly at small size in pure side view.

THE WEAPON (keep identical in every image): "the Twin Blades", a PAIR of short crystal blades, one in each hand. Each blade is a slim, slightly curved shard of pale teal crystal about as long as a forearm, with a short dark-brown leather grip and a small worn-gold guard. They were made for an apprentice: light, precise, a little worn.

The two blades lying crossed on a flat surface, seen from the side and slightly above, as if placed there with care. About 200 px wide, centered in a 512x256 image, resting on a ground line 60 px above the bottom edge. Flat solid magenta (#FF00FF) background. No shadow, no text.
```

### 1.2 Túmulo: Coberto de cristal (Lapidário vivo): `tumulo_coberto.png`

Gere esta primeiro.

```
STYLE GUIDE — "Ecos do Abismo", a 2D side-scrolling dark fantasy metroidvania.
Mood: ruin, melancholy, mystery, corrupted spirituality. NOT clean medieval fantasy, NOT cartoonish, NOT anime.
Rendering: stylized hand-painted 2D game art, crisp readable silhouette, soft cel-like shading, subtle texture, clean edges suitable for a game sprite. No photorealism, no 3D render look.
Palette (base): cold greys, faded black, aged off-white, worn gold, dark mineral brown.
Accent: spectral teal (#3FE0D0-ish) for the eyes, chest rune and the crystal blades.
Lighting: neutral, even, from upper left.
Readability over detail. The silhouette must read clearly at small size in pure side view.

THE TOMB (keep identical in every image): the grave of a young apprentice in an abandoned underground crystal mine. A low rectangular stone coffin-box of worn grey stone, about 3 tiles long and knee-high, with a plain heavy lid; at its LEFT end a small upright headstone with a single engraved rune. Simple, humble, cared for: no skulls, no ornaments.

The whole tomb, headstone included, is buried under a jagged mass of raw pale teal crystal that grew over it. Only the outline of the coffin can be guessed through the translucent crystal. Pure side view. The tomb is about 230 px wide; centered in a 512x256 image, standing on a ground line 20 px above the bottom edge. Flat solid magenta (#FF00FF) background. No characters, no shadow, no text.
```

### 1.3 Túmulo: Aberto (Lapidário vencido): `tumulo_aberto.png`

Anexe `tumulo_coberto.png` (mesmo túmulo, mesmo tamanho).

```
STYLE GUIDE — "Ecos do Abismo", a 2D side-scrolling dark fantasy metroidvania.
Mood: ruin, melancholy, mystery, corrupted spirituality. NOT clean medieval fantasy, NOT cartoonish, NOT anime.
Rendering: stylized hand-painted 2D game art, crisp readable silhouette, soft cel-like shading, subtle texture, clean edges suitable for a game sprite. No photorealism, no 3D render look.
Palette (base): cold greys, faded black, aged off-white, worn gold, dark mineral brown.
Accent: spectral teal (#3FE0D0-ish) for the eyes, chest rune and the crystal blades.
Lighting: neutral, even, from upper left.
Readability over detail. The silhouette must read clearly at small size in pure side view.

THE TOMB (keep identical in every image): the grave of a young apprentice in an abandoned underground crystal mine. A low rectangular stone coffin-box of worn grey stone, about 3 tiles long and knee-high, with a plain heavy lid; at its LEFT end a small upright headstone with a single engraved rune. Simple, humble, cared for: no skulls, no ornaments.

The crystal has shattered away: a few broken teal shards on the ground around it. The lid is closed. Leave the lid's top EMPTY (the blades are a separate image placed on top by the game). Pure side view. The tomb is about 230 px wide; centered in a 512x256 image, standing on a ground line 20 px above the bottom edge. Flat solid magenta (#FF00FF) background. No characters, no shadow, no text.
```

### 1.4 Túmulo: Vazio (lâminas tomadas): `tumulo_vazio.png`

Anexe `tumulo_aberto.png`.

```
STYLE GUIDE — "Ecos do Abismo", a 2D side-scrolling dark fantasy metroidvania.
Mood: ruin, melancholy, mystery, corrupted spirituality. NOT clean medieval fantasy, NOT cartoonish, NOT anime.
Rendering: stylized hand-painted 2D game art, crisp readable silhouette, soft cel-like shading, subtle texture, clean edges suitable for a game sprite. No photorealism, no 3D render look.
Palette (base): cold greys, faded black, aged off-white, worn gold, dark mineral brown.
Accent: spectral teal (#3FE0D0-ish) for the eyes, chest rune and the crystal blades.
Lighting: neutral, even, from upper left.
Readability over detail. The silhouette must read clearly at small size in pure side view.

THE TOMB (keep identical in every image): the grave of a young apprentice in an abandoned underground crystal mine. A low rectangular stone coffin-box of worn grey stone, about 3 tiles long and knee-high, with a plain heavy lid; at its LEFT end a small upright headstone with a single engraved rune. Simple, humble, cared for: no skulls, no ornaments.

The crystal is gone. The heavy lid has slid off to the RIGHT and rests tilted, one end on the box edge and the other on the ground, showing the dark empty inside of the box. Pure side view. The tomb is about 230 px wide; centered in a 512x256 image, standing on a ground line 20 px above the bottom edge. Flat solid magenta (#FF00FF) background. No characters, no shadow, no text.
```

---

## 2. O Eco-Vagante com as Lâminas (depois do merge da Vila)

Anexe sempre `assets/source/ecovagante_referencia_01.jpg` e `assets/source/ecovagante_attack_tira.jpg` (escala e
traço) e, a partir da 2ª tira, uma tira das lâminas já aprovada.

### 2.1 Parado em guarda: `ecovagante_laminas_idle_tira.png`

4 quadros, no jogo: **laço**.

```
STYLE GUIDE — "Ecos do Abismo", a 2D side-scrolling dark fantasy metroidvania.
Mood: ruin, melancholy, mystery, corrupted spirituality. NOT clean medieval fantasy, NOT cartoonish, NOT anime.
Rendering: stylized hand-painted 2D game art, crisp readable silhouette, soft cel-like shading, subtle texture, clean edges suitable for a game sprite. No photorealism, no 3D render look.
Palette (base): cold greys, faded black, aged off-white, worn gold, dark mineral brown.
Accent: spectral teal (#3FE0D0-ish) for the eyes, chest rune and the crystal blades.
Lighting: neutral, even, from upper left.
Readability over detail. The silhouette must read clearly at small size in pure side view.

THE CHARACTER: the Eco-Vagante from the attached reference sheet (same hooded armored wanderer, same cloak, same proportions). In this strip he holds THE TWIN BLADES instead of his sword: one short crystal blade in each hand.

THE WEAPON (keep identical in every image): "the Twin Blades", a PAIR of short crystal blades, one in each hand. Each blade is a slim, slightly curved shard of pale teal crystal about as long as a forearm, with a short dark-brown leather grip and a small worn-gold guard. They were made for an apprentice: light, precise, a little worn.

Using the attached reference sheet and the attached strip (same character, same scale, same ground line), create a horizontal sprite strip of 4 frames, pure side view facing RIGHT:
Frame 1: guard stance: knees bent, the front blade held forward at chest height, the back blade low and reversed along the forearm.
Frame 2: the same, breathing: shoulders slightly lower.
Frame 3: the same as frame 1.
Frame 4: the same, the blades turning a little in the hands (loops with frame 1).
FRAME RULES: exactly 4 frames, each 512x512 (strip total 2048x512), left to right, no gaps and no borders. Same scale as the attached strip: the standing character is about 400 px tall; his feet stand on the SAME ground line in every frame and his hips stay horizontally centered (except where a frame says he moves forward). No slash effect, motion trail or sparks (the game draws its own). Flat solid magenta (#FF00FF) background. No ground shadow, no text.
```

### 2.2 Golpe 1: corte rápido com a lâmina da frente: `ecovagante_laminas_combo_1_tira.png`

3 quadros, no jogo: **uma vez**.

```
STYLE GUIDE — "Ecos do Abismo", a 2D side-scrolling dark fantasy metroidvania.
Mood: ruin, melancholy, mystery, corrupted spirituality. NOT clean medieval fantasy, NOT cartoonish, NOT anime.
Rendering: stylized hand-painted 2D game art, crisp readable silhouette, soft cel-like shading, subtle texture, clean edges suitable for a game sprite. No photorealism, no 3D render look.
Palette (base): cold greys, faded black, aged off-white, worn gold, dark mineral brown.
Accent: spectral teal (#3FE0D0-ish) for the eyes, chest rune and the crystal blades.
Lighting: neutral, even, from upper left.
Readability over detail. The silhouette must read clearly at small size in pure side view.

THE CHARACTER: the Eco-Vagante from the attached reference sheet (same hooded armored wanderer, same cloak, same proportions). In this strip he holds THE TWIN BLADES instead of his sword: one short crystal blade in each hand.

THE WEAPON (keep identical in every image): "the Twin Blades", a PAIR of short crystal blades, one in each hand. Each blade is a slim, slightly curved shard of pale teal crystal about as long as a forearm, with a short dark-brown leather grip and a small worn-gold guard. They were made for an apprentice: light, precise, a little worn.

Using the attached reference sheet and the attached strip (same character, same scale, same ground line), create a horizontal sprite strip of 3 frames, pure side view facing RIGHT:
Frame 1: a quick horizontal cut forward with the front blade, mid-swing.
Frame 2: the cut ends, front arm extended.
Frame 3: back to guard.
FRAME RULES: exactly 3 frames, each 512x512 (strip total 1536x512), left to right, no gaps and no borders. Same scale as the attached strip: the standing character is about 400 px tall; his feet stand on the SAME ground line in every frame and his hips stay horizontally centered (except where a frame says he moves forward). No slash effect, motion trail or sparks (the game draws its own). Flat solid magenta (#FF00FF) background. No ground shadow, no text.
```

### 2.3 Golpe 2: corte com a lâmina de trás: `ecovagante_laminas_combo_2_tira.png`

3 quadros, no jogo: **uma vez**.

```
STYLE GUIDE — "Ecos do Abismo", a 2D side-scrolling dark fantasy metroidvania.
Mood: ruin, melancholy, mystery, corrupted spirituality. NOT clean medieval fantasy, NOT cartoonish, NOT anime.
Rendering: stylized hand-painted 2D game art, crisp readable silhouette, soft cel-like shading, subtle texture, clean edges suitable for a game sprite. No photorealism, no 3D render look.
Palette (base): cold greys, faded black, aged off-white, worn gold, dark mineral brown.
Accent: spectral teal (#3FE0D0-ish) for the eyes, chest rune and the crystal blades.
Lighting: neutral, even, from upper left.
Readability over detail. The silhouette must read clearly at small size in pure side view.

THE CHARACTER: the Eco-Vagante from the attached reference sheet (same hooded armored wanderer, same cloak, same proportions). In this strip he holds THE TWIN BLADES instead of his sword: one short crystal blade in each hand.

THE WEAPON (keep identical in every image): "the Twin Blades", a PAIR of short crystal blades, one in each hand. Each blade is a slim, slightly curved shard of pale teal crystal about as long as a forearm, with a short dark-brown leather grip and a small worn-gold guard. They were made for an apprentice: light, precise, a little worn.

Using the attached reference sheet and the attached strip (same character, same scale, same ground line), create a horizontal sprite strip of 3 frames, pure side view facing RIGHT:
Frame 1: the back blade swings forward across the body, mid-swing, the body turning.
Frame 2: the cut ends, the back arm extended across.
Frame 3: back to guard, now with the other blade in front.
FRAME RULES: exactly 3 frames, each 512x512 (strip total 1536x512), left to right, no gaps and no borders. Same scale as the attached strip: the standing character is about 400 px tall; his feet stand on the SAME ground line in every frame and his hips stay horizontally centered (except where a frame says he moves forward). No slash effect, motion trail or sparks (the game draws its own). Flat solid magenta (#FF00FF) background. No ground shadow, no text.
```

### 2.4 Golpe 3: corte de baixo para cima: `ecovagante_laminas_combo_3_tira.png`

3 quadros, no jogo: **uma vez**.

```
STYLE GUIDE — "Ecos do Abismo", a 2D side-scrolling dark fantasy metroidvania.
Mood: ruin, melancholy, mystery, corrupted spirituality. NOT clean medieval fantasy, NOT cartoonish, NOT anime.
Rendering: stylized hand-painted 2D game art, crisp readable silhouette, soft cel-like shading, subtle texture, clean edges suitable for a game sprite. No photorealism, no 3D render look.
Palette (base): cold greys, faded black, aged off-white, worn gold, dark mineral brown.
Accent: spectral teal (#3FE0D0-ish) for the eyes, chest rune and the crystal blades.
Lighting: neutral, even, from upper left.
Readability over detail. The silhouette must read clearly at small size in pure side view.

THE CHARACTER: the Eco-Vagante from the attached reference sheet (same hooded armored wanderer, same cloak, same proportions). In this strip he holds THE TWIN BLADES instead of his sword: one short crystal blade in each hand.

THE WEAPON (keep identical in every image): "the Twin Blades", a PAIR of short crystal blades, one in each hand. Each blade is a slim, slightly curved shard of pale teal crystal about as long as a forearm, with a short dark-brown leather grip and a small worn-gold guard. They were made for an apprentice: light, precise, a little worn.

Using the attached reference sheet and the attached strip (same character, same scale, same ground line), create a horizontal sprite strip of 3 frames, pure side view facing RIGHT:
Frame 1: both knees bent, the front blade low.
Frame 2: a rising diagonal cut, from the hip to above the head.
Frame 3: recovery.
FRAME RULES: exactly 3 frames, each 512x512 (strip total 1536x512), left to right, no gaps and no borders. Same scale as the attached strip: the standing character is about 400 px tall; his feet stand on the SAME ground line in every frame and his hips stay horizontally centered (except where a frame says he moves forward). No slash effect, motion trail or sparks (the game draws its own). Flat solid magenta (#FF00FF) background. No ground shadow, no text.
```

### 2.5 Golpe 4: estocada dupla: `ecovagante_laminas_combo_4_tira.png`

3 quadros, no jogo: **uma vez**.

```
STYLE GUIDE — "Ecos do Abismo", a 2D side-scrolling dark fantasy metroidvania.
Mood: ruin, melancholy, mystery, corrupted spirituality. NOT clean medieval fantasy, NOT cartoonish, NOT anime.
Rendering: stylized hand-painted 2D game art, crisp readable silhouette, soft cel-like shading, subtle texture, clean edges suitable for a game sprite. No photorealism, no 3D render look.
Palette (base): cold greys, faded black, aged off-white, worn gold, dark mineral brown.
Accent: spectral teal (#3FE0D0-ish) for the eyes, chest rune and the crystal blades.
Lighting: neutral, even, from upper left.
Readability over detail. The silhouette must read clearly at small size in pure side view.

THE CHARACTER: the Eco-Vagante from the attached reference sheet (same hooded armored wanderer, same cloak, same proportions). In this strip he holds THE TWIN BLADES instead of his sword: one short crystal blade in each hand.

THE WEAPON (keep identical in every image): "the Twin Blades", a PAIR of short crystal blades, one in each hand. Each blade is a slim, slightly curved shard of pale teal crystal about as long as a forearm, with a short dark-brown leather grip and a small worn-gold guard. They were made for an apprentice: light, precise, a little worn.

Using the attached reference sheet and the attached strip (same character, same scale, same ground line), create a horizontal sprite strip of 3 frames, pure side view facing RIGHT:
Frame 1: both blades pulled back to the hips.
Frame 2: both blades thrust forward together, arms straight.
Frame 3: recovery.
FRAME RULES: exactly 3 frames, each 512x512 (strip total 1536x512), left to right, no gaps and no borders. Same scale as the attached strip: the standing character is about 400 px tall; his feet stand on the SAME ground line in every frame and his hips stay horizontally centered (except where a frame says he moves forward). No slash effect, motion trail or sparks (the game draws its own). Flat solid magenta (#FF00FF) background. No ground shadow, no text.
```

### 2.6 Golpe 5: giro com as duas lâminas: `ecovagante_laminas_combo_5_tira.png`

4 quadros, no jogo: **uma vez (o fim do combo; o dash pode cancelar a partir do quadro 3)**.

```
STYLE GUIDE — "Ecos do Abismo", a 2D side-scrolling dark fantasy metroidvania.
Mood: ruin, melancholy, mystery, corrupted spirituality. NOT clean medieval fantasy, NOT cartoonish, NOT anime.
Rendering: stylized hand-painted 2D game art, crisp readable silhouette, soft cel-like shading, subtle texture, clean edges suitable for a game sprite. No photorealism, no 3D render look.
Palette (base): cold greys, faded black, aged off-white, worn gold, dark mineral brown.
Accent: spectral teal (#3FE0D0-ish) for the eyes, chest rune and the crystal blades.
Lighting: neutral, even, from upper left.
Readability over detail. The silhouette must read clearly at small size in pure side view.

THE CHARACTER: the Eco-Vagante from the attached reference sheet (same hooded armored wanderer, same cloak, same proportions). In this strip he holds THE TWIN BLADES instead of his sword: one short crystal blade in each hand.

THE WEAPON (keep identical in every image): "the Twin Blades", a PAIR of short crystal blades, one in each hand. Each blade is a slim, slightly curved shard of pale teal crystal about as long as a forearm, with a short dark-brown leather grip and a small worn-gold guard. They were made for an apprentice: light, precise, a little worn.

Using the attached reference sheet and the attached strip (same character, same scale, same ground line), create a horizontal sprite strip of 4 frames, pure side view facing RIGHT:
Frame 1: he turns his back for an instant, both blades out wide.
Frame 2: a full spin, both blades sweeping around at chest height.
Frame 3: the spin ends facing forward, arms crossed in front.
Frame 4: recovery to guard, a little off balance.
FRAME RULES: exactly 4 frames, each 512x512 (strip total 2048x512), left to right, no gaps and no borders. Same scale as the attached strip: the standing character is about 400 px tall; his feet stand on the SAME ground line in every frame and his hips stay horizontally centered (except where a frame says he moves forward). No slash effect, motion trail or sparks (the game draws its own). Flat solid magenta (#FF00FF) background. No ground shadow, no text.
```

### 2.7 Golpe pesado: avança ~2 tiles cortando: `ecovagante_laminas_heavy_tira.png`

5 quadros, no jogo: **uma vez**.

```
STYLE GUIDE — "Ecos do Abismo", a 2D side-scrolling dark fantasy metroidvania.
Mood: ruin, melancholy, mystery, corrupted spirituality. NOT clean medieval fantasy, NOT cartoonish, NOT anime.
Rendering: stylized hand-painted 2D game art, crisp readable silhouette, soft cel-like shading, subtle texture, clean edges suitable for a game sprite. No photorealism, no 3D render look.
Palette (base): cold greys, faded black, aged off-white, worn gold, dark mineral brown.
Accent: spectral teal (#3FE0D0-ish) for the eyes, chest rune and the crystal blades.
Lighting: neutral, even, from upper left.
Readability over detail. The silhouette must read clearly at small size in pure side view.

THE CHARACTER: the Eco-Vagante from the attached reference sheet (same hooded armored wanderer, same cloak, same proportions). In this strip he holds THE TWIN BLADES instead of his sword: one short crystal blade in each hand.

THE WEAPON (keep identical in every image): "the Twin Blades", a PAIR of short crystal blades, one in each hand. Each blade is a slim, slightly curved shard of pale teal crystal about as long as a forearm, with a short dark-brown leather grip and a small worn-gold guard. They were made for an apprentice: light, precise, a little worn.

Using the attached reference sheet and the attached strip (same character, same scale, same ground line), create a horizontal sprite strip of 5 frames, pure side view facing RIGHT:
Frame 1: crouched low, both blades pulled back, weight on the back foot.
Frame 2: he dashes forward low, blades leading (the body 80 px forward of the center).
Frame 3: a crossing X cut at full reach (the body 140 px forward).
Frame 4: the follow-through, blades low (140 px forward).
Frame 5: recovery (140 px forward).
FRAME RULES: exactly 5 frames, each 512x512 (strip total 2560x512), left to right, no gaps and no borders. Same scale as the attached strip: the standing character is about 400 px tall; his feet stand on the SAME ground line in every frame and his hips stay horizontally centered (except where a frame says he moves forward). No slash effect, motion trail or sparks (the game draws its own). Flat solid magenta (#FF00FF) background. No ground shadow, no text.
```

### 2.8 Parry (janela curta): `ecovagante_laminas_parry_tira.png`

3 quadros, no jogo: **uma vez**.

```
STYLE GUIDE — "Ecos do Abismo", a 2D side-scrolling dark fantasy metroidvania.
Mood: ruin, melancholy, mystery, corrupted spirituality. NOT clean medieval fantasy, NOT cartoonish, NOT anime.
Rendering: stylized hand-painted 2D game art, crisp readable silhouette, soft cel-like shading, subtle texture, clean edges suitable for a game sprite. No photorealism, no 3D render look.
Palette (base): cold greys, faded black, aged off-white, worn gold, dark mineral brown.
Accent: spectral teal (#3FE0D0-ish) for the eyes, chest rune and the crystal blades.
Lighting: neutral, even, from upper left.
Readability over detail. The silhouette must read clearly at small size in pure side view.

THE CHARACTER: the Eco-Vagante from the attached reference sheet (same hooded armored wanderer, same cloak, same proportions). In this strip he holds THE TWIN BLADES instead of his sword: one short crystal blade in each hand.

THE WEAPON (keep identical in every image): "the Twin Blades", a PAIR of short crystal blades, one in each hand. Each blade is a slim, slightly curved shard of pale teal crystal about as long as a forearm, with a short dark-brown leather grip and a small worn-gold guard. They were made for an apprentice: light, precise, a little worn.

Using the attached reference sheet and the attached strip (same character, same scale, same ground line), create a horizontal sprite strip of 3 frames, pure side view facing RIGHT:
Frame 1: both blades snap up crossed in front of the face.
Frame 2: the blades turn outward, deflecting.
Frame 3: back to guard.
FRAME RULES: exactly 3 frames, each 512x512 (strip total 1536x512), left to right, no gaps and no borders. Same scale as the attached strip: the standing character is about 400 px tall; his feet stand on the SAME ground line in every frame and his hips stay horizontally centered (except where a frame says he moves forward). No slash effect, motion trail or sparks (the game draws its own). Flat solid magenta (#FF00FF) background. No ground shadow, no text.
```

### 2.9 Golpe para baixo no ar (pogo baixo e rápido): `ecovagante_laminas_pogo_tira.png`

3 quadros, no jogo: **uma vez (no ar)**.

```
STYLE GUIDE — "Ecos do Abismo", a 2D side-scrolling dark fantasy metroidvania.
Mood: ruin, melancholy, mystery, corrupted spirituality. NOT clean medieval fantasy, NOT cartoonish, NOT anime.
Rendering: stylized hand-painted 2D game art, crisp readable silhouette, soft cel-like shading, subtle texture, clean edges suitable for a game sprite. No photorealism, no 3D render look.
Palette (base): cold greys, faded black, aged off-white, worn gold, dark mineral brown.
Accent: spectral teal (#3FE0D0-ish) for the eyes, chest rune and the crystal blades.
Lighting: neutral, even, from upper left.
Readability over detail. The silhouette must read clearly at small size in pure side view.

THE CHARACTER: the Eco-Vagante from the attached reference sheet (same hooded armored wanderer, same cloak, same proportions). In this strip he holds THE TWIN BLADES instead of his sword: one short crystal blade in each hand.

THE WEAPON (keep identical in every image): "the Twin Blades", a PAIR of short crystal blades, one in each hand. Each blade is a slim, slightly curved shard of pale teal crystal about as long as a forearm, with a short dark-brown leather grip and a small worn-gold guard. They were made for an apprentice: light, precise, a little worn.

Using the attached reference sheet and the attached strip (same character, same scale, same ground line), create a horizontal sprite strip of 3 frames, pure side view facing RIGHT:
Frame 1: in the air, knees up, both blades pointing straight DOWN under the feet.
Frame 2: the blades stabbing down, the body compact.
Frame 3: the bounce: the body rising, blades pulled back up.
FRAME RULES: exactly 3 frames, each 512x512 (strip total 1536x512), left to right, no gaps and no borders. Same scale as the attached strip: the standing character is about 400 px tall; his feet stand on the SAME ground line in every frame and his hips stay horizontally centered (except where a frame says he moves forward). No slash effect, motion trail or sparks (the game draws its own). Flat solid magenta (#FF00FF) background. No ground shadow, no text.
```

### 2.10 Golpe para cima: `ecovagante_laminas_up_tira.png`

3 quadros, no jogo: **uma vez**.

```
STYLE GUIDE — "Ecos do Abismo", a 2D side-scrolling dark fantasy metroidvania.
Mood: ruin, melancholy, mystery, corrupted spirituality. NOT clean medieval fantasy, NOT cartoonish, NOT anime.
Rendering: stylized hand-painted 2D game art, crisp readable silhouette, soft cel-like shading, subtle texture, clean edges suitable for a game sprite. No photorealism, no 3D render look.
Palette (base): cold greys, faded black, aged off-white, worn gold, dark mineral brown.
Accent: spectral teal (#3FE0D0-ish) for the eyes, chest rune and the crystal blades.
Lighting: neutral, even, from upper left.
Readability over detail. The silhouette must read clearly at small size in pure side view.

THE CHARACTER: the Eco-Vagante from the attached reference sheet (same hooded armored wanderer, same cloak, same proportions). In this strip he holds THE TWIN BLADES instead of his sword: one short crystal blade in each hand.

THE WEAPON (keep identical in every image): "the Twin Blades", a PAIR of short crystal blades, one in each hand. Each blade is a slim, slightly curved shard of pale teal crystal about as long as a forearm, with a short dark-brown leather grip and a small worn-gold guard. They were made for an apprentice: light, precise, a little worn.

Using the attached reference sheet and the attached strip (same character, same scale, same ground line), create a horizontal sprite strip of 3 frames, pure side view facing RIGHT:
Frame 1: the front blade raised, looking up.
Frame 2: a quick upward cut above the head.
Frame 3: recovery.
FRAME RULES: exactly 3 frames, each 512x512 (strip total 1536x512), left to right, no gaps and no borders. Same scale as the attached strip: the standing character is about 400 px tall; his feet stand on the SAME ground line in every frame and his hips stay horizontally centered (except where a frame says he moves forward). No slash effect, motion trail or sparks (the game draws its own). Flat solid magenta (#FF00FF) background. No ground shadow, no text.
```
