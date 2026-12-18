# Prompts de arte: Cavernas de Cristal (inimigos, chefes, cenário, itens, visão)

**Status:** a gerar. Hoje tudo nas Cavernas é **desenhado em código** (provisório, legível): os inimigos em
`scripts/enemy/cavernas_*_visuals.gd`, o cenário em `scripts/world/cavernas_*.gd`, os ícones em
`assets/sprites/world/cavernas/`. Cada arte que chegar substitui uma dessas peças.

**Um prompt = uma imagem.** O gerador faz uma tira por vez, então cada ação tem o seu prompt. Cada bloco já está
**completo** (guia de estilo + descrição do personagem + quadros + regras): é só copiar o bloco inteiro e colar.

**Ordem para cada personagem:**
1. gere primeiro a **referência** (uma imagem parada). É ela que fixa o visual;
2. em cada tira, **anexe a referência** (e, a partir da 2ª tira, uma tira já aprovada, para manter a escala);
3. salve em `assets/source/` com o nome indicado (`<personagem>_<ação>_tira.png`) e me avise: eu corto, monto a
   folha e ligo no jogo. Pode mandar aos poucos: cada tira entra sozinha, e o que faltar continua provisório.

**Se o gerador errar** o número de quadros ou a escala, gere de novo a mesma tira: não tente consertar pedindo
"mais um quadro" na mesma conversa (ele costuma mudar o personagem).

**Regras comuns (da art_bible):** teal = eco e golpe **aparável**; laranja = golpe **não aparável**; fundo magenta
liso (#FF00FF); quadros de 512 × 512, sem espaço entre eles; pés sempre na mesma linha de chão; nada de efeito
desenhado (faíscas, rastros, estrelas): o jogo desenha os efeitos.

**Quantas imagens:** Golem 11, Eco Retido 8, Prisma 7, Lapidário 17, mão do Cristal Vivo 5, corpo e núcleo do Cristal
Vivo 6, cenário 11, itens 2, visão 4. Prioridade: os três inimigos comuns > Lapidário > Cristal Vivo > cenário.

---

## 1. Golem de Cristal

### 1.0 Referência: `golem_referencia.png`

Gere esta primeiro. Nada para anexar.

```
STYLE GUIDE — "Ecos do Abismo", a 2D side-scrolling dark fantasy metroidvania.
Mood: ruin, melancholy, mystery, corrupted spirituality. NOT clean medieval fantasy, NOT cartoonish, NOT anime.
Rendering: stylized hand-painted 2D game art, crisp readable silhouette, soft cel-like shading, subtle texture, clean edges suitable for a game sprite. No photorealism, no 3D render look.
Palette (base): cold greys, faded black, aged off-white, worn gold, dark mineral brown.
Accents: spectral teal for echoes and crystal light; igneous orange ONLY for attacks that cannot be parried.
Lighting: neutral, even, from upper left.
Readability over detail. The silhouette must read clearly at small size in pure side view.

THE CHARACTER (keep identical in every image): a "Crystal Golem", an old stone hauler of a ruined underground crystal laboratory. Wide and LOW silhouette (wider than tall), heavy body of dark mineral-brown and cold-grey rock, short thick legs, a small dim teal eye-slit in a head sunk between the shoulders. Pale teal crystals grow out of its BACK like a broken ridge. Its RIGHT ARM ends in a huge club of pale teal crystal, like a mace grown out of the rock. Slow, patient, tool-like: it does not look angry, it looks like it is still doing a job nobody asked for.

A single full-body reference image of the golem standing still, pure side view facing RIGHT, 512x512. The golem is about 260 px tall and 340 px wide when standing. Its feet stand on the SAME ground line in every frame, 40 px above the bottom edge, and the body stays horizontally centered. Flat solid magenta (#FF00FF) background. No ground shadow, no text.
```

### 1.1 Parado, respirando: `golem_idle_tira.png`

2 quadros, no jogo: **laço**. Anexe `golem_referencia.png`.

```
STYLE GUIDE — "Ecos do Abismo", a 2D side-scrolling dark fantasy metroidvania.
Mood: ruin, melancholy, mystery, corrupted spirituality. NOT clean medieval fantasy, NOT cartoonish, NOT anime.
Rendering: stylized hand-painted 2D game art, crisp readable silhouette, soft cel-like shading, subtle texture, clean edges suitable for a game sprite. No photorealism, no 3D render look.
Palette (base): cold greys, faded black, aged off-white, worn gold, dark mineral brown.
Accents: spectral teal for echoes and crystal light; igneous orange ONLY for attacks that cannot be parried.
Lighting: neutral, even, from upper left.
Readability over detail. The silhouette must read clearly at small size in pure side view.

THE CHARACTER (keep identical in every image): a "Crystal Golem", an old stone hauler of a ruined underground crystal laboratory. Wide and LOW silhouette (wider than tall), heavy body of dark mineral-brown and cold-grey rock, short thick legs, a small dim teal eye-slit in a head sunk between the shoulders. Pale teal crystals grow out of its BACK like a broken ridge. Its RIGHT ARM ends in a huge club of pale teal crystal, like a mace grown out of the rock. Slow, patient, tool-like: it does not look angry, it looks like it is still doing a job nobody asked for.

Using the attached reference image (same character, same scale, same ground line), create a horizontal sprite strip of 2 frames, pure side view facing RIGHT:
Frame 1: standing still, weight low.
Frame 2: the same pose, the body sunk 4 px lower, as if breathing (loops with frame 1).
FRAME RULES: exactly 2 frames, each 512x512 (strip total 1024x512), left to right with no gaps and no borders. The golem is about 260 px tall and 340 px wide when standing. Its feet stand on the SAME ground line in every frame, 40 px above the bottom edge, and the body stays horizontally centered. Same scale in every frame. Flat solid magenta (#FF00FF) background. No ground shadow, no text, no frame numbers, no motion lines, no sparks or effects (the game draws its own).
```

### 1.2 Andando devagar: `golem_walk_tira.png`

4 quadros, no jogo: **laço**. Anexe `golem_referencia.png` + uma tira já aprovada deste personagem.

```
STYLE GUIDE — "Ecos do Abismo", a 2D side-scrolling dark fantasy metroidvania.
Mood: ruin, melancholy, mystery, corrupted spirituality. NOT clean medieval fantasy, NOT cartoonish, NOT anime.
Rendering: stylized hand-painted 2D game art, crisp readable silhouette, soft cel-like shading, subtle texture, clean edges suitable for a game sprite. No photorealism, no 3D render look.
Palette (base): cold greys, faded black, aged off-white, worn gold, dark mineral brown.
Accents: spectral teal for echoes and crystal light; igneous orange ONLY for attacks that cannot be parried.
Lighting: neutral, even, from upper left.
Readability over detail. The silhouette must read clearly at small size in pure side view.

THE CHARACTER (keep identical in every image): a "Crystal Golem", an old stone hauler of a ruined underground crystal laboratory. Wide and LOW silhouette (wider than tall), heavy body of dark mineral-brown and cold-grey rock, short thick legs, a small dim teal eye-slit in a head sunk between the shoulders. Pale teal crystals grow out of its BACK like a broken ridge. Its RIGHT ARM ends in a huge club of pale teal crystal, like a mace grown out of the rock. Slow, patient, tool-like: it does not look angry, it looks like it is still doing a job nobody asked for.

Using the attached reference image (same character, same scale, same ground line), create a horizontal sprite strip of 4 frames, pure side view facing RIGHT:
Frame 1: heavy step forward with the left leg, body leaning.
Frame 2: passing pose, body at its highest point.
Frame 3: heavy step forward with the right leg, the crystal club swinging slightly.
Frame 4: passing pose again (the loop returns to frame 1).
FRAME RULES: exactly 4 frames, each 512x512 (strip total 2048x512), left to right with no gaps and no borders. The golem is about 260 px tall and 340 px wide when standing. Its feet stand on the SAME ground line in every frame, 40 px above the bottom edge, and the body stays horizontally centered. Same scale in every frame. Flat solid magenta (#FF00FF) background. No ground shadow, no text, no frame numbers, no motion lines, no sparks or effects (the game draws its own).
```

### 1.3 Virando (é lento: o player passa por trás): `golem_turn_tira.png`

3 quadros, no jogo: **uma vez**. Anexe `golem_referencia.png` + uma tira já aprovada deste personagem.

```
STYLE GUIDE — "Ecos do Abismo", a 2D side-scrolling dark fantasy metroidvania.
Mood: ruin, melancholy, mystery, corrupted spirituality. NOT clean medieval fantasy, NOT cartoonish, NOT anime.
Rendering: stylized hand-painted 2D game art, crisp readable silhouette, soft cel-like shading, subtle texture, clean edges suitable for a game sprite. No photorealism, no 3D render look.
Palette (base): cold greys, faded black, aged off-white, worn gold, dark mineral brown.
Accents: spectral teal for echoes and crystal light; igneous orange ONLY for attacks that cannot be parried.
Lighting: neutral, even, from upper left.
Readability over detail. The silhouette must read clearly at small size in pure side view.

THE CHARACTER (keep identical in every image): a "Crystal Golem", an old stone hauler of a ruined underground crystal laboratory. Wide and LOW silhouette (wider than tall), heavy body of dark mineral-brown and cold-grey rock, short thick legs, a small dim teal eye-slit in a head sunk between the shoulders. Pale teal crystals grow out of its BACK like a broken ridge. Its RIGHT ARM ends in a huge club of pale teal crystal, like a mace grown out of the rock. Slow, patient, tool-like: it does not look angry, it looks like it is still doing a job nobody asked for.

Using the attached reference image (same character, same scale, same ground line), create a horizontal sprite strip of 3 frames, pure side view facing RIGHT:
Frame 1: still facing right, shoulders starting to twist toward the viewer.
Frame 2: body facing the viewer (three-quarter front), the club dragging on the ground.
Frame 3: almost facing LEFT, the last frame before the game flips the sprite.
FRAME RULES: exactly 3 frames, each 512x512 (strip total 1536x512), left to right with no gaps and no borders. The golem is about 260 px tall and 340 px wide when standing. Its feet stand on the SAME ground line in every frame, 40 px above the bottom edge, and the body stays horizontally centered. Same scale in every frame. Flat solid magenta (#FF00FF) background. No ground shadow, no text, no frame numbers, no motion lines, no sparks or effects (the game draws its own).
```

### 1.4 Aviso do golpe (0,12 s: tem de ser muito visível): `golem_windup_tira.png`

2 quadros, no jogo: **uma vez, depois segura o quadro 2**. Anexe `golem_referencia.png` + uma tira já aprovada deste personagem.

```
STYLE GUIDE — "Ecos do Abismo", a 2D side-scrolling dark fantasy metroidvania.
Mood: ruin, melancholy, mystery, corrupted spirituality. NOT clean medieval fantasy, NOT cartoonish, NOT anime.
Rendering: stylized hand-painted 2D game art, crisp readable silhouette, soft cel-like shading, subtle texture, clean edges suitable for a game sprite. No photorealism, no 3D render look.
Palette (base): cold greys, faded black, aged off-white, worn gold, dark mineral brown.
Accents: spectral teal for echoes and crystal light; igneous orange ONLY for attacks that cannot be parried.
Lighting: neutral, even, from upper left.
Readability over detail. The silhouette must read clearly at small size in pure side view.

THE CHARACTER (keep identical in every image): a "Crystal Golem", an old stone hauler of a ruined underground crystal laboratory. Wide and LOW silhouette (wider than tall), heavy body of dark mineral-brown and cold-grey rock, short thick legs, a small dim teal eye-slit in a head sunk between the shoulders. Pale teal crystals grow out of its BACK like a broken ridge. Its RIGHT ARM ends in a huge club of pale teal crystal, like a mace grown out of the rock. Slow, patient, tool-like: it does not look angry, it looks like it is still doing a job nobody asked for.

Using the attached reference image (same character, same scale, same ground line), create a horizontal sprite strip of 2 frames, pure side view facing RIGHT:
Frame 1: the crystal arm jerks UP behind the head, the body leaning back.
Frame 2: the arm at its highest, the edges of the crystal club flashing bright TEAL (a crack of light).
FRAME RULES: exactly 2 frames, each 512x512 (strip total 1024x512), left to right with no gaps and no borders. The golem is about 260 px tall and 340 px wide when standing. Its feet stand on the SAME ground line in every frame, 40 px above the bottom edge, and the body stays horizontally centered. Same scale in every frame. Flat solid magenta (#FF00FF) background. No ground shadow, no text, no frame numbers, no motion lines, no sparks or effects (the game draws its own).
```

### 1.5 A pancada no chão: `golem_slam_tira.png`

2 quadros, no jogo: **uma vez**. Anexe `golem_referencia.png` + uma tira já aprovada deste personagem.

```
STYLE GUIDE — "Ecos do Abismo", a 2D side-scrolling dark fantasy metroidvania.
Mood: ruin, melancholy, mystery, corrupted spirituality. NOT clean medieval fantasy, NOT cartoonish, NOT anime.
Rendering: stylized hand-painted 2D game art, crisp readable silhouette, soft cel-like shading, subtle texture, clean edges suitable for a game sprite. No photorealism, no 3D render look.
Palette (base): cold greys, faded black, aged off-white, worn gold, dark mineral brown.
Accents: spectral teal for echoes and crystal light; igneous orange ONLY for attacks that cannot be parried.
Lighting: neutral, even, from upper left.
Readability over detail. The silhouette must read clearly at small size in pure side view.

THE CHARACTER (keep identical in every image): a "Crystal Golem", an old stone hauler of a ruined underground crystal laboratory. Wide and LOW silhouette (wider than tall), heavy body of dark mineral-brown and cold-grey rock, short thick legs, a small dim teal eye-slit in a head sunk between the shoulders. Pale teal crystals grow out of its BACK like a broken ridge. Its RIGHT ARM ends in a huge club of pale teal crystal, like a mace grown out of the rock. Slow, patient, tool-like: it does not look angry, it looks like it is still doing a job nobody asked for.

Using the attached reference image (same character, same scale, same ground line), create a horizontal sprite strip of 2 frames, pure side view facing RIGHT:
Frame 1: the club comes down in front of the golem, mid-swing, the body thrown forward.
Frame 2: the club smashes into the ground in front of it and SINKS in, rock shards flying up.
FRAME RULES: exactly 2 frames, each 512x512 (strip total 1024x512), left to right with no gaps and no borders. The golem is about 260 px tall and 340 px wide when standing. Its feet stand on the SAME ground line in every frame, 40 px above the bottom edge, and the body stays horizontally centered. Same scale in every frame. Flat solid magenta (#FF00FF) background. No ground shadow, no text, no frame numbers, no motion lines, no sparks or effects (the game draws its own).
```

### 1.6 Preso: costas expostas: `golem_stuck_tira.png`

2 quadros, no jogo: **laço (1,4 s)**. Anexe `golem_referencia.png` + uma tira já aprovada deste personagem.

```
STYLE GUIDE — "Ecos do Abismo", a 2D side-scrolling dark fantasy metroidvania.
Mood: ruin, melancholy, mystery, corrupted spirituality. NOT clean medieval fantasy, NOT cartoonish, NOT anime.
Rendering: stylized hand-painted 2D game art, crisp readable silhouette, soft cel-like shading, subtle texture, clean edges suitable for a game sprite. No photorealism, no 3D render look.
Palette (base): cold greys, faded black, aged off-white, worn gold, dark mineral brown.
Accents: spectral teal for echoes and crystal light; igneous orange ONLY for attacks that cannot be parried.
Lighting: neutral, even, from upper left.
Readability over detail. The silhouette must read clearly at small size in pure side view.

THE CHARACTER (keep identical in every image): a "Crystal Golem", an old stone hauler of a ruined underground crystal laboratory. Wide and LOW silhouette (wider than tall), heavy body of dark mineral-brown and cold-grey rock, short thick legs, a small dim teal eye-slit in a head sunk between the shoulders. Pale teal crystals grow out of its BACK like a broken ridge. Its RIGHT ARM ends in a huge club of pale teal crystal, like a mace grown out of the rock. Slow, patient, tool-like: it does not look angry, it looks like it is still doing a job nobody asked for.

Using the attached reference image (same character, same scale, same ground line), create a horizontal sprite strip of 2 frames, pure side view facing RIGHT:
Frame 1: the club stuck in the ground, the golem pulling at it with its whole body, back crystals toward the viewer side.
Frame 2: the same pull, leaning a little further back (loops with frame 1).
FRAME RULES: exactly 2 frames, each 512x512 (strip total 1024x512), left to right with no gaps and no borders. The golem is about 260 px tall and 340 px wide when standing. Its feet stand on the SAME ground line in every frame, 40 px above the bottom edge, and the body stays horizontally centered. Same scale in every frame. Flat solid magenta (#FF00FF) background. No ground shadow, no text, no frame numbers, no motion lines, no sparks or effects (the game draws its own).
```

### 1.7 Sacode as costas (resposta aos pogos): `golem_shake_tira.png`

3 quadros, no jogo: **uma vez**. Anexe `golem_referencia.png` + uma tira já aprovada deste personagem.

```
STYLE GUIDE — "Ecos do Abismo", a 2D side-scrolling dark fantasy metroidvania.
Mood: ruin, melancholy, mystery, corrupted spirituality. NOT clean medieval fantasy, NOT cartoonish, NOT anime.
Rendering: stylized hand-painted 2D game art, crisp readable silhouette, soft cel-like shading, subtle texture, clean edges suitable for a game sprite. No photorealism, no 3D render look.
Palette (base): cold greys, faded black, aged off-white, worn gold, dark mineral brown.
Accents: spectral teal for echoes and crystal light; igneous orange ONLY for attacks that cannot be parried.
Lighting: neutral, even, from upper left.
Readability over detail. The silhouette must read clearly at small size in pure side view.

THE CHARACTER (keep identical in every image): a "Crystal Golem", an old stone hauler of a ruined underground crystal laboratory. Wide and LOW silhouette (wider than tall), heavy body of dark mineral-brown and cold-grey rock, short thick legs, a small dim teal eye-slit in a head sunk between the shoulders. Pale teal crystals grow out of its BACK like a broken ridge. Its RIGHT ARM ends in a huge club of pale teal crystal, like a mace grown out of the rock. Slow, patient, tool-like: it does not look angry, it looks like it is still doing a job nobody asked for.

Using the attached reference image (same character, same scale, same ground line), create a horizontal sprite strip of 3 frames, pure side view facing RIGHT:
Frame 1: the golem hunches down, the back crystals glowing ORANGE.
Frame 2: it shakes violently, the back crystals bright orange, crystal shards bursting upward from the back.
Frame 3: it settles back down, the glow fading.
FRAME RULES: exactly 3 frames, each 512x512 (strip total 1536x512), left to right with no gaps and no borders. The golem is about 260 px tall and 340 px wide when standing. Its feet stand on the SAME ground line in every frame, 40 px above the bottom edge, and the body stays horizontally centered. Same scale in every frame. Flat solid magenta (#FF00FF) background. No ground shadow, no text, no frame numbers, no motion lines, no sparks or effects (the game draws its own).
```

### 1.8 Levou golpe: `golem_hurt_tira.png`

2 quadros, no jogo: **uma vez**. Anexe `golem_referencia.png` + uma tira já aprovada deste personagem.

```
STYLE GUIDE — "Ecos do Abismo", a 2D side-scrolling dark fantasy metroidvania.
Mood: ruin, melancholy, mystery, corrupted spirituality. NOT clean medieval fantasy, NOT cartoonish, NOT anime.
Rendering: stylized hand-painted 2D game art, crisp readable silhouette, soft cel-like shading, subtle texture, clean edges suitable for a game sprite. No photorealism, no 3D render look.
Palette (base): cold greys, faded black, aged off-white, worn gold, dark mineral brown.
Accents: spectral teal for echoes and crystal light; igneous orange ONLY for attacks that cannot be parried.
Lighting: neutral, even, from upper left.
Readability over detail. The silhouette must read clearly at small size in pure side view.

THE CHARACTER (keep identical in every image): a "Crystal Golem", an old stone hauler of a ruined underground crystal laboratory. Wide and LOW silhouette (wider than tall), heavy body of dark mineral-brown and cold-grey rock, short thick legs, a small dim teal eye-slit in a head sunk between the shoulders. Pale teal crystals grow out of its BACK like a broken ridge. Its RIGHT ARM ends in a huge club of pale teal crystal, like a mace grown out of the rock. Slow, patient, tool-like: it does not look angry, it looks like it is still doing a job nobody asked for.

Using the attached reference image (same character, same scale, same ground line), create a horizontal sprite strip of 2 frames, pure side view facing RIGHT:
Frame 1: a small recoil: head and shoulders pushed back, chips of rock breaking off.
Frame 2: back to almost the normal pose.
FRAME RULES: exactly 2 frames, each 512x512 (strip total 1024x512), left to right with no gaps and no borders. The golem is about 260 px tall and 340 px wide when standing. Its feet stand on the SAME ground line in every frame, 40 px above the bottom edge, and the body stays horizontally centered. Same scale in every frame. Flat solid magenta (#FF00FF) background. No ground shadow, no text, no frame numbers, no motion lines, no sparks or effects (the game draws its own).
```

### 1.9 Postura quebrada (atordoado): `golem_stun_tira.png`

4 quadros, no jogo: **1–2 uma vez, 3–4 em laço**. Anexe `golem_referencia.png` + uma tira já aprovada deste personagem.

```
STYLE GUIDE — "Ecos do Abismo", a 2D side-scrolling dark fantasy metroidvania.
Mood: ruin, melancholy, mystery, corrupted spirituality. NOT clean medieval fantasy, NOT cartoonish, NOT anime.
Rendering: stylized hand-painted 2D game art, crisp readable silhouette, soft cel-like shading, subtle texture, clean edges suitable for a game sprite. No photorealism, no 3D render look.
Palette (base): cold greys, faded black, aged off-white, worn gold, dark mineral brown.
Accents: spectral teal for echoes and crystal light; igneous orange ONLY for attacks that cannot be parried.
Lighting: neutral, even, from upper left.
Readability over detail. The silhouette must read clearly at small size in pure side view.

THE CHARACTER (keep identical in every image): a "Crystal Golem", an old stone hauler of a ruined underground crystal laboratory. Wide and LOW silhouette (wider than tall), heavy body of dark mineral-brown and cold-grey rock, short thick legs, a small dim teal eye-slit in a head sunk between the shoulders. Pale teal crystals grow out of its BACK like a broken ridge. Its RIGHT ARM ends in a huge club of pale teal crystal, like a mace grown out of the rock. Slow, patient, tool-like: it does not look angry, it looks like it is still doing a job nobody asked for.

Using the attached reference image (same character, same scale, same ground line), create a horizontal sprite strip of 4 frames, pure side view facing RIGHT:
Frame 1: the guard breaks: the body jolts back, the club thrown out to the side.
Frame 2: it slumps forward, the club resting on the ground, the eye-slit dimmed.
Frame 3: dazed: slumped, swaying slightly to the left.
Frame 4: dazed: slumped, swaying slightly to the right.
FRAME RULES: exactly 4 frames, each 512x512 (strip total 2048x512), left to right with no gaps and no borders. The golem is about 260 px tall and 340 px wide when standing. Its feet stand on the SAME ground line in every frame, 40 px above the bottom edge, and the body stays horizontally centered. Same scale in every frame. Flat solid magenta (#FF00FF) background. No ground shadow, no text, no frame numbers, no motion lines, no sparks or effects (the game draws its own).
```

### 1.10 Morte: `golem_death_tira.png`

4 quadros, no jogo: **uma vez**. Anexe `golem_referencia.png` + uma tira já aprovada deste personagem.

```
STYLE GUIDE — "Ecos do Abismo", a 2D side-scrolling dark fantasy metroidvania.
Mood: ruin, melancholy, mystery, corrupted spirituality. NOT clean medieval fantasy, NOT cartoonish, NOT anime.
Rendering: stylized hand-painted 2D game art, crisp readable silhouette, soft cel-like shading, subtle texture, clean edges suitable for a game sprite. No photorealism, no 3D render look.
Palette (base): cold greys, faded black, aged off-white, worn gold, dark mineral brown.
Accents: spectral teal for echoes and crystal light; igneous orange ONLY for attacks that cannot be parried.
Lighting: neutral, even, from upper left.
Readability over detail. The silhouette must read clearly at small size in pure side view.

THE CHARACTER (keep identical in every image): a "Crystal Golem", an old stone hauler of a ruined underground crystal laboratory. Wide and LOW silhouette (wider than tall), heavy body of dark mineral-brown and cold-grey rock, short thick legs, a small dim teal eye-slit in a head sunk between the shoulders. Pale teal crystals grow out of its BACK like a broken ridge. Its RIGHT ARM ends in a huge club of pale teal crystal, like a mace grown out of the rock. Slow, patient, tool-like: it does not look angry, it looks like it is still doing a job nobody asked for.

Using the attached reference image (same character, same scale, same ground line), create a horizontal sprite strip of 4 frames, pure side view facing RIGHT:
Frame 1: big cracks open across the body, teal light leaking out.
Frame 2: the legs give way, the golem drops to its knees.
Frame 3: the rock body crumbles, the crystal club breaks off.
Frame 4: a low pile of rubble and broken crystal on the ground.
FRAME RULES: exactly 4 frames, each 512x512 (strip total 2048x512), left to right with no gaps and no borders. The golem is about 260 px tall and 340 px wide when standing. Its feet stand on the SAME ground line in every frame, 40 px above the bottom edge, and the body stays horizontally centered. Same scale in every frame. Flat solid magenta (#FF00FF) background. No ground shadow, no text, no frame numbers, no motion lines, no sparks or effects (the game draws its own).
```

## 2. Eco Retido

O corte falso (o eco) **não precisa de tira**: o jogo desenha a tira do corte de novo, mais transparente e com contorno teal. O "aparecer" é a tira do "sumir" de trás para a frente.

### 2.0 Referência: `eco_retido_referencia.png`

Gere esta primeiro. Nada para anexar.

```
STYLE GUIDE — "Ecos do Abismo", a 2D side-scrolling dark fantasy metroidvania.
Mood: ruin, melancholy, mystery, corrupted spirituality. NOT clean medieval fantasy, NOT cartoonish, NOT anime.
Rendering: stylized hand-painted 2D game art, crisp readable silhouette, soft cel-like shading, subtle texture, clean edges suitable for a game sprite. No photorealism, no 3D render look.
Palette (base): cold greys, faded black, aged off-white, worn gold, dark mineral brown.
Accents: spectral teal for echoes and crystal light; igneous orange ONLY for attacks that cannot be parried.
Lighting: neutral, even, from upper left.
Readability over detail. The silhouette must read clearly at small size in pure side view.

THE CHARACTER (keep identical in every image): an "Echo Retained", the ghost of a laboratory ASSISTANT whose memory was cut out and turned into crystal. A translucent, pale teal-white figure with NO face (a smooth hood-like blur where the face would be). It wears a long work APRON in aged off-white and LONG GLOVES up to the elbows, and holds a short crystal SCALPEL in its right hand. It floats a little above the ground, the lower robe fading into mist. Thin, slightly hunched, repeating the same gestures.

A single full-body reference image of the ghost floating still, pure side view facing RIGHT, 512x512. The figure is about 300 px tall from the top of the hood to the end of the mist. The end of the mist floats 60 px above the bottom edge in every frame, and the body stays horizontally centered. Flat solid magenta (#FF00FF) background. No ground shadow, no text.
```

### 2.1 Flutuando: `eco_retido_float_tira.png`

4 quadros, no jogo: **laço**. Anexe `eco_retido_referencia.png`.

```
STYLE GUIDE — "Ecos do Abismo", a 2D side-scrolling dark fantasy metroidvania.
Mood: ruin, melancholy, mystery, corrupted spirituality. NOT clean medieval fantasy, NOT cartoonish, NOT anime.
Rendering: stylized hand-painted 2D game art, crisp readable silhouette, soft cel-like shading, subtle texture, clean edges suitable for a game sprite. No photorealism, no 3D render look.
Palette (base): cold greys, faded black, aged off-white, worn gold, dark mineral brown.
Accents: spectral teal for echoes and crystal light; igneous orange ONLY for attacks that cannot be parried.
Lighting: neutral, even, from upper left.
Readability over detail. The silhouette must read clearly at small size in pure side view.

THE CHARACTER (keep identical in every image): an "Echo Retained", the ghost of a laboratory ASSISTANT whose memory was cut out and turned into crystal. A translucent, pale teal-white figure with NO face (a smooth hood-like blur where the face would be). It wears a long work APRON in aged off-white and LONG GLOVES up to the elbows, and holds a short crystal SCALPEL in its right hand. It floats a little above the ground, the lower robe fading into mist. Thin, slightly hunched, repeating the same gestures.

Using the attached reference image (same character, same scale, same ground line), create a horizontal sprite strip of 4 frames, pure side view facing RIGHT:
Frame 1: floating, the scalpel held low.
Frame 2: the body drifts 6 px up.
Frame 3: the body at its highest, the apron swaying.
Frame 4: the body drifts back down (loops with frame 1).
FRAME RULES: exactly 4 frames, each 512x512 (strip total 2048x512), left to right with no gaps and no borders. The figure is about 300 px tall from the top of the hood to the end of the mist. The end of the mist floats 60 px above the bottom edge in every frame, and the body stays horizontally centered. Same scale in every frame. Flat solid magenta (#FF00FF) background. No ground shadow, no text, no frame numbers, no motion lines, no sparks or effects (the game draws its own).
```

### 2.2 Aviso do corte (0,4 s): `eco_retido_windup_tira.png`

2 quadros, no jogo: **uma vez, segura o quadro 2**. Anexe `eco_retido_referencia.png` + uma tira já aprovada deste personagem.

```
STYLE GUIDE — "Ecos do Abismo", a 2D side-scrolling dark fantasy metroidvania.
Mood: ruin, melancholy, mystery, corrupted spirituality. NOT clean medieval fantasy, NOT cartoonish, NOT anime.
Rendering: stylized hand-painted 2D game art, crisp readable silhouette, soft cel-like shading, subtle texture, clean edges suitable for a game sprite. No photorealism, no 3D render look.
Palette (base): cold greys, faded black, aged off-white, worn gold, dark mineral brown.
Accents: spectral teal for echoes and crystal light; igneous orange ONLY for attacks that cannot be parried.
Lighting: neutral, even, from upper left.
Readability over detail. The silhouette must read clearly at small size in pure side view.

THE CHARACTER (keep identical in every image): an "Echo Retained", the ghost of a laboratory ASSISTANT whose memory was cut out and turned into crystal. A translucent, pale teal-white figure with NO face (a smooth hood-like blur where the face would be). It wears a long work APRON in aged off-white and LONG GLOVES up to the elbows, and holds a short crystal SCALPEL in its right hand. It floats a little above the ground, the lower robe fading into mist. Thin, slightly hunched, repeating the same gestures.

Using the attached reference image (same character, same scale, same ground line), create a horizontal sprite strip of 2 frames, pure side view facing RIGHT:
Frame 1: the scalpel rises above the shoulder.
Frame 2: the scalpel held HIGH, its edge glowing bright TEAL, the body leaning back.
FRAME RULES: exactly 2 frames, each 512x512 (strip total 1024x512), left to right with no gaps and no borders. The figure is about 300 px tall from the top of the hood to the end of the mist. The end of the mist floats 60 px above the bottom edge in every frame, and the body stays horizontally centered. Same scale in every frame. Flat solid magenta (#FF00FF) background. No ground shadow, no text, no frame numbers, no motion lines, no sparks or effects (the game draws its own).
```

### 2.3 O corte: `eco_retido_cut_tira.png`

3 quadros, no jogo: **uma vez**. Anexe `eco_retido_referencia.png` + uma tira já aprovada deste personagem.

```
STYLE GUIDE — "Ecos do Abismo", a 2D side-scrolling dark fantasy metroidvania.
Mood: ruin, melancholy, mystery, corrupted spirituality. NOT clean medieval fantasy, NOT cartoonish, NOT anime.
Rendering: stylized hand-painted 2D game art, crisp readable silhouette, soft cel-like shading, subtle texture, clean edges suitable for a game sprite. No photorealism, no 3D render look.
Palette (base): cold greys, faded black, aged off-white, worn gold, dark mineral brown.
Accents: spectral teal for echoes and crystal light; igneous orange ONLY for attacks that cannot be parried.
Lighting: neutral, even, from upper left.
Readability over detail. The silhouette must read clearly at small size in pure side view.

THE CHARACTER (keep identical in every image): an "Echo Retained", the ghost of a laboratory ASSISTANT whose memory was cut out and turned into crystal. A translucent, pale teal-white figure with NO face (a smooth hood-like blur where the face would be). It wears a long work APRON in aged off-white and LONG GLOVES up to the elbows, and holds a short crystal SCALPEL in its right hand. It floats a little above the ground, the lower robe fading into mist. Thin, slightly hunched, repeating the same gestures.

Using the attached reference image (same character, same scale, same ground line), create a horizontal sprite strip of 3 frames, pure side view facing RIGHT:
Frame 1: the arm sweeps down diagonally, mid-cut.
Frame 2: the cut ends low in front of the body, arm fully extended.
Frame 3: recovery: the arm comes back to the chest.
FRAME RULES: exactly 3 frames, each 512x512 (strip total 1536x512), left to right with no gaps and no borders. The figure is about 300 px tall from the top of the hood to the end of the mist. The end of the mist floats 60 px above the bottom edge in every frame, and the body stays horizontally centered. Same scale in every frame. Flat solid magenta (#FF00FF) background. No ground shadow, no text, no frame numbers, no motion lines, no sparks or effects (the game draws its own).
```

### 2.4 Sumindo (o jogo toca ao contrário para aparecer): `eco_retido_fade_tira.png`

3 quadros, no jogo: **uma vez**. Anexe `eco_retido_referencia.png` + uma tira já aprovada deste personagem.

```
STYLE GUIDE — "Ecos do Abismo", a 2D side-scrolling dark fantasy metroidvania.
Mood: ruin, melancholy, mystery, corrupted spirituality. NOT clean medieval fantasy, NOT cartoonish, NOT anime.
Rendering: stylized hand-painted 2D game art, crisp readable silhouette, soft cel-like shading, subtle texture, clean edges suitable for a game sprite. No photorealism, no 3D render look.
Palette (base): cold greys, faded black, aged off-white, worn gold, dark mineral brown.
Accents: spectral teal for echoes and crystal light; igneous orange ONLY for attacks that cannot be parried.
Lighting: neutral, even, from upper left.
Readability over detail. The silhouette must read clearly at small size in pure side view.

THE CHARACTER (keep identical in every image): an "Echo Retained", the ghost of a laboratory ASSISTANT whose memory was cut out and turned into crystal. A translucent, pale teal-white figure with NO face (a smooth hood-like blur where the face would be). It wears a long work APRON in aged off-white and LONG GLOVES up to the elbows, and holds a short crystal SCALPEL in its right hand. It floats a little above the ground, the lower robe fading into mist. Thin, slightly hunched, repeating the same gestures.

Using the attached reference image (same character, same scale, same ground line), create a horizontal sprite strip of 3 frames, pure side view facing RIGHT:
Frame 1: the figure starts to come apart at the edges into mist.
Frame 2: half of the figure is mist, the apron still visible.
Frame 3: only a faint teal haze where the figure was.
FRAME RULES: exactly 3 frames, each 512x512 (strip total 1536x512), left to right with no gaps and no borders. The figure is about 300 px tall from the top of the hood to the end of the mist. The end of the mist floats 60 px above the bottom edge in every frame, and the body stays horizontally centered. Same scale in every frame. Flat solid magenta (#FF00FF) background. No ground shadow, no text, no frame numbers, no motion lines, no sparks or effects (the game draws its own).
```

### 2.5 Levou golpe: `eco_retido_hurt_tira.png`

2 quadros, no jogo: **uma vez**. Anexe `eco_retido_referencia.png` + uma tira já aprovada deste personagem.

```
STYLE GUIDE — "Ecos do Abismo", a 2D side-scrolling dark fantasy metroidvania.
Mood: ruin, melancholy, mystery, corrupted spirituality. NOT clean medieval fantasy, NOT cartoonish, NOT anime.
Rendering: stylized hand-painted 2D game art, crisp readable silhouette, soft cel-like shading, subtle texture, clean edges suitable for a game sprite. No photorealism, no 3D render look.
Palette (base): cold greys, faded black, aged off-white, worn gold, dark mineral brown.
Accents: spectral teal for echoes and crystal light; igneous orange ONLY for attacks that cannot be parried.
Lighting: neutral, even, from upper left.
Readability over detail. The silhouette must read clearly at small size in pure side view.

THE CHARACTER (keep identical in every image): an "Echo Retained", the ghost of a laboratory ASSISTANT whose memory was cut out and turned into crystal. A translucent, pale teal-white figure with NO face (a smooth hood-like blur where the face would be). It wears a long work APRON in aged off-white and LONG GLOVES up to the elbows, and holds a short crystal SCALPEL in its right hand. It floats a little above the ground, the lower robe fading into mist. Thin, slightly hunched, repeating the same gestures.

Using the attached reference image (same character, same scale, same ground line), create a horizontal sprite strip of 2 frames, pure side view facing RIGHT:
Frame 1: the figure flickers and bends back, its outline breaking for a moment.
Frame 2: back to almost the normal pose.
FRAME RULES: exactly 2 frames, each 512x512 (strip total 1024x512), left to right with no gaps and no borders. The figure is about 300 px tall from the top of the hood to the end of the mist. The end of the mist floats 60 px above the bottom edge in every frame, and the body stays horizontally centered. Same scale in every frame. Flat solid magenta (#FF00FF) background. No ground shadow, no text, no frame numbers, no motion lines, no sparks or effects (the game draws its own).
```

### 2.6 Atordoado (depois do parry no corte verdadeiro): `eco_retido_stun_tira.png`

4 quadros, no jogo: **1–2 uma vez, 3–4 em laço**. Anexe `eco_retido_referencia.png` + uma tira já aprovada deste personagem.

```
STYLE GUIDE — "Ecos do Abismo", a 2D side-scrolling dark fantasy metroidvania.
Mood: ruin, melancholy, mystery, corrupted spirituality. NOT clean medieval fantasy, NOT cartoonish, NOT anime.
Rendering: stylized hand-painted 2D game art, crisp readable silhouette, soft cel-like shading, subtle texture, clean edges suitable for a game sprite. No photorealism, no 3D render look.
Palette (base): cold greys, faded black, aged off-white, worn gold, dark mineral brown.
Accents: spectral teal for echoes and crystal light; igneous orange ONLY for attacks that cannot be parried.
Lighting: neutral, even, from upper left.
Readability over detail. The silhouette must read clearly at small size in pure side view.

THE CHARACTER (keep identical in every image): an "Echo Retained", the ghost of a laboratory ASSISTANT whose memory was cut out and turned into crystal. A translucent, pale teal-white figure with NO face (a smooth hood-like blur where the face would be). It wears a long work APRON in aged off-white and LONG GLOVES up to the elbows, and holds a short crystal SCALPEL in its right hand. It floats a little above the ground, the lower robe fading into mist. Thin, slightly hunched, repeating the same gestures.

Using the attached reference image (same character, same scale, same ground line), create a horizontal sprite strip of 4 frames, pure side view facing RIGHT:
Frame 1: the body jolts back, the scalpel arm flung wide.
Frame 2: it sags, head hanging, the scalpel pointing at the ground.
Frame 3: dazed: hanging in the air, tilted slightly left, outline faint.
Frame 4: dazed: the same, tilted slightly right.
FRAME RULES: exactly 4 frames, each 512x512 (strip total 2048x512), left to right with no gaps and no borders. The figure is about 300 px tall from the top of the hood to the end of the mist. The end of the mist floats 60 px above the bottom edge in every frame, and the body stays horizontally centered. Same scale in every frame. Flat solid magenta (#FF00FF) background. No ground shadow, no text, no frame numbers, no motion lines, no sparks or effects (the game draws its own).
```

### 2.7 Morte: `eco_retido_death_tira.png`

4 quadros, no jogo: **uma vez**. Anexe `eco_retido_referencia.png` + uma tira já aprovada deste personagem.

```
STYLE GUIDE — "Ecos do Abismo", a 2D side-scrolling dark fantasy metroidvania.
Mood: ruin, melancholy, mystery, corrupted spirituality. NOT clean medieval fantasy, NOT cartoonish, NOT anime.
Rendering: stylized hand-painted 2D game art, crisp readable silhouette, soft cel-like shading, subtle texture, clean edges suitable for a game sprite. No photorealism, no 3D render look.
Palette (base): cold greys, faded black, aged off-white, worn gold, dark mineral brown.
Accents: spectral teal for echoes and crystal light; igneous orange ONLY for attacks that cannot be parried.
Lighting: neutral, even, from upper left.
Readability over detail. The silhouette must read clearly at small size in pure side view.

THE CHARACTER (keep identical in every image): an "Echo Retained", the ghost of a laboratory ASSISTANT whose memory was cut out and turned into crystal. A translucent, pale teal-white figure with NO face (a smooth hood-like blur where the face would be). It wears a long work APRON in aged off-white and LONG GLOVES up to the elbows, and holds a short crystal SCALPEL in its right hand. It floats a little above the ground, the lower robe fading into mist. Thin, slightly hunched, repeating the same gestures.

Using the attached reference image (same character, same scale, same ground line), create a horizontal sprite strip of 4 frames, pure side view facing RIGHT:
Frame 1: the figure arches back, the scalpel slipping from the glove.
Frame 2: it unravels into long drifting teal threads.
Frame 3: only the apron and the gloves remain, falling.
Frame 4: a few teal threads and the small scalpel lying on the ground line.
FRAME RULES: exactly 4 frames, each 512x512 (strip total 2048x512), left to right with no gaps and no borders. The figure is about 300 px tall from the top of the hood to the end of the mist. The end of the mist floats 60 px above the bottom edge in every frame, and the body stays horizontally centered. Same scale in every frame. Flat solid magenta (#FF00FF) background. No ground shadow, no text, no frame numbers, no motion lines, no sparks or effects (the game draws its own).
```

## 3. Prisma Vigia

O feixe é desenhado pelo jogo: **não peça o raio** nas tiras. O Prisma não tem postura, por isso não tem tira de atordoado.

### 3.0 Referência: `prisma_referencia.png`

Gere esta primeiro. Nada para anexar.

```
STYLE GUIDE — "Ecos do Abismo", a 2D side-scrolling dark fantasy metroidvania.
Mood: ruin, melancholy, mystery, corrupted spirituality. NOT clean medieval fantasy, NOT cartoonish, NOT anime.
Rendering: stylized hand-painted 2D game art, crisp readable silhouette, soft cel-like shading, subtle texture, clean edges suitable for a game sprite. No photorealism, no 3D render look.
Palette (base): cold greys, faded black, aged off-white, worn gold, dark mineral brown.
Accents: spectral teal for echoes and crystal light; igneous orange ONLY for attacks that cannot be parried.
Lighting: neutral, even, from upper left.
Readability over detail. The silhouette must read clearly at small size in pure side view.

THE CHARACTER (keep identical in every image): a "Prism Sentinel", a tall guardian crystal of a ruined underground laboratory. A slim six-sided prism of pale teal crystal, about three times as tall as it is wide, set on a small base of worn grey stone with dull gold fittings. In the middle of the prism, a round LENS like a big glass eye. It does not move: only the lens changes.

A single reference image of the prism sentinel, pure side view, 512x512. The prism with its base is about 360 px tall and 120 px wide. The base stands on the SAME ground line in every frame, 40 px above the bottom edge, horizontally centered. Flat solid magenta (#FF00FF) background. No ground shadow, no text.
```

### 3.1 Parado: `prisma_idle_tira.png`

2 quadros, no jogo: **laço**. Anexe `prisma_referencia.png`.

```
STYLE GUIDE — "Ecos do Abismo", a 2D side-scrolling dark fantasy metroidvania.
Mood: ruin, melancholy, mystery, corrupted spirituality. NOT clean medieval fantasy, NOT cartoonish, NOT anime.
Rendering: stylized hand-painted 2D game art, crisp readable silhouette, soft cel-like shading, subtle texture, clean edges suitable for a game sprite. No photorealism, no 3D render look.
Palette (base): cold greys, faded black, aged off-white, worn gold, dark mineral brown.
Accents: spectral teal for echoes and crystal light; igneous orange ONLY for attacks that cannot be parried.
Lighting: neutral, even, from upper left.
Readability over detail. The silhouette must read clearly at small size in pure side view.

THE CHARACTER (keep identical in every image): a "Prism Sentinel", a tall guardian crystal of a ruined underground laboratory. A slim six-sided prism of pale teal crystal, about three times as tall as it is wide, set on a small base of worn grey stone with dull gold fittings. In the middle of the prism, a round LENS like a big glass eye. It does not move: only the lens changes.

Using the attached reference image (same character, same scale, same ground line), create a horizontal sprite strip of 2 frames, pure side view:
Frame 1: the lens dim, a soft teal glint.
Frame 2: the lens glint moved slightly (loops with frame 1).
FRAME RULES: exactly 2 frames, each 512x512 (strip total 1024x512), left to right with no gaps and no borders. The prism with its base is about 360 px tall and 120 px wide. The base stands on the SAME ground line in every frame, 40 px above the bottom edge, horizontally centered. Same scale in every frame. Flat solid magenta (#FF00FF) background. No ground shadow, no text, no frame numbers, no motion lines, no sparks or effects (the game draws its own).
```

### 3.2 Carregando o feixe (0,8 s): `prisma_charge_tira.png`

4 quadros, no jogo: **uma vez**. Anexe `prisma_referencia.png` + uma tira já aprovada deste personagem.

```
STYLE GUIDE — "Ecos do Abismo", a 2D side-scrolling dark fantasy metroidvania.
Mood: ruin, melancholy, mystery, corrupted spirituality. NOT clean medieval fantasy, NOT cartoonish, NOT anime.
Rendering: stylized hand-painted 2D game art, crisp readable silhouette, soft cel-like shading, subtle texture, clean edges suitable for a game sprite. No photorealism, no 3D render look.
Palette (base): cold greys, faded black, aged off-white, worn gold, dark mineral brown.
Accents: spectral teal for echoes and crystal light; igneous orange ONLY for attacks that cannot be parried.
Lighting: neutral, even, from upper left.
Readability over detail. The silhouette must read clearly at small size in pure side view.

THE CHARACTER (keep identical in every image): a "Prism Sentinel", a tall guardian crystal of a ruined underground laboratory. A slim six-sided prism of pale teal crystal, about three times as tall as it is wide, set on a small base of worn grey stone with dull gold fittings. In the middle of the prism, a round LENS like a big glass eye. It does not move: only the lens changes.

Using the attached reference image (same character, same scale, same ground line), create a horizontal sprite strip of 4 frames, pure side view:
Frame 1: the lens starts to fill with ORANGE light.
Frame 2: the lens half orange, light seeping into the crystal around it.
Frame 3: the lens bright orange, the whole prism tinted warm.
Frame 4: the lens almost white-orange, glowing hard.
FRAME RULES: exactly 4 frames, each 512x512 (strip total 2048x512), left to right with no gaps and no borders. The prism with its base is about 360 px tall and 120 px wide. The base stands on the SAME ground line in every frame, 40 px above the bottom edge, horizontally centered. Same scale in every frame. Flat solid magenta (#FF00FF) background. No ground shadow, no text, no frame numbers, no motion lines, no sparks or effects (the game draws its own).
```

### 3.3 Atirando: `prisma_fire_tira.png`

2 quadros, no jogo: **laço enquanto atira**. Anexe `prisma_referencia.png` + uma tira já aprovada deste personagem.

```
STYLE GUIDE — "Ecos do Abismo", a 2D side-scrolling dark fantasy metroidvania.
Mood: ruin, melancholy, mystery, corrupted spirituality. NOT clean medieval fantasy, NOT cartoonish, NOT anime.
Rendering: stylized hand-painted 2D game art, crisp readable silhouette, soft cel-like shading, subtle texture, clean edges suitable for a game sprite. No photorealism, no 3D render look.
Palette (base): cold greys, faded black, aged off-white, worn gold, dark mineral brown.
Accents: spectral teal for echoes and crystal light; igneous orange ONLY for attacks that cannot be parried.
Lighting: neutral, even, from upper left.
Readability over detail. The silhouette must read clearly at small size in pure side view.

THE CHARACTER (keep identical in every image): a "Prism Sentinel", a tall guardian crystal of a ruined underground laboratory. A slim six-sided prism of pale teal crystal, about three times as tall as it is wide, set on a small base of worn grey stone with dull gold fittings. In the middle of the prism, a round LENS like a big glass eye. It does not move: only the lens changes.

Using the attached reference image (same character, same scale, same ground line), create a horizontal sprite strip of 2 frames, pure side view:
Frame 1: the lens flares white-orange at full strength.
Frame 2: the same, the flare slightly smaller (loops with frame 1).
FRAME RULES: exactly 2 frames, each 512x512 (strip total 1024x512), left to right with no gaps and no borders. The prism with its base is about 360 px tall and 120 px wide. The base stands on the SAME ground line in every frame, 40 px above the bottom edge, horizontally centered. Same scale in every frame. Flat solid magenta (#FF00FF) background. No ground shadow, no text, no frame numbers, no motion lines, no sparks or effects (the game draws its own).
```

### 3.4 Pulso de perto: `prisma_pulse_tira.png`

3 quadros, no jogo: **uma vez**. Anexe `prisma_referencia.png` + uma tira já aprovada deste personagem.

```
STYLE GUIDE — "Ecos do Abismo", a 2D side-scrolling dark fantasy metroidvania.
Mood: ruin, melancholy, mystery, corrupted spirituality. NOT clean medieval fantasy, NOT cartoonish, NOT anime.
Rendering: stylized hand-painted 2D game art, crisp readable silhouette, soft cel-like shading, subtle texture, clean edges suitable for a game sprite. No photorealism, no 3D render look.
Palette (base): cold greys, faded black, aged off-white, worn gold, dark mineral brown.
Accents: spectral teal for echoes and crystal light; igneous orange ONLY for attacks that cannot be parried.
Lighting: neutral, even, from upper left.
Readability over detail. The silhouette must read clearly at small size in pure side view.

THE CHARACTER (keep identical in every image): a "Prism Sentinel", a tall guardian crystal of a ruined underground laboratory. A slim six-sided prism of pale teal crystal, about three times as tall as it is wide, set on a small base of worn grey stone with dull gold fittings. In the middle of the prism, a round LENS like a big glass eye. It does not move: only the lens changes.

Using the attached reference image (same character, same scale, same ground line), create a horizontal sprite strip of 3 frames, pure side view:
Frame 1: the lens blinks orange.
Frame 2: a ring of orange light bursts out around the whole prism.
Frame 3: the ring fades, the lens dims.
FRAME RULES: exactly 3 frames, each 512x512 (strip total 1536x512), left to right with no gaps and no borders. The prism with its base is about 360 px tall and 120 px wide. The base stands on the SAME ground line in every frame, 40 px above the bottom edge, horizontally centered. Same scale in every frame. Flat solid magenta (#FF00FF) background. No ground shadow, no text, no frame numbers, no motion lines, no sparks or effects (the game draws its own).
```

### 3.5 Levou golpe: `prisma_hurt_tira.png`

2 quadros, no jogo: **uma vez**. Anexe `prisma_referencia.png` + uma tira já aprovada deste personagem.

```
STYLE GUIDE — "Ecos do Abismo", a 2D side-scrolling dark fantasy metroidvania.
Mood: ruin, melancholy, mystery, corrupted spirituality. NOT clean medieval fantasy, NOT cartoonish, NOT anime.
Rendering: stylized hand-painted 2D game art, crisp readable silhouette, soft cel-like shading, subtle texture, clean edges suitable for a game sprite. No photorealism, no 3D render look.
Palette (base): cold greys, faded black, aged off-white, worn gold, dark mineral brown.
Accents: spectral teal for echoes and crystal light; igneous orange ONLY for attacks that cannot be parried.
Lighting: neutral, even, from upper left.
Readability over detail. The silhouette must read clearly at small size in pure side view.

THE CHARACTER (keep identical in every image): a "Prism Sentinel", a tall guardian crystal of a ruined underground laboratory. A slim six-sided prism of pale teal crystal, about three times as tall as it is wide, set on a small base of worn grey stone with dull gold fittings. In the middle of the prism, a round LENS like a big glass eye. It does not move: only the lens changes.

Using the attached reference image (same character, same scale, same ground line), create a horizontal sprite strip of 2 frames, pure side view:
Frame 1: a thin crack appears on the prism, the lens flickers.
Frame 2: back to normal, the crack still faintly visible.
FRAME RULES: exactly 2 frames, each 512x512 (strip total 1024x512), left to right with no gaps and no borders. The prism with its base is about 360 px tall and 120 px wide. The base stands on the SAME ground line in every frame, 40 px above the bottom edge, horizontally centered. Same scale in every frame. Flat solid magenta (#FF00FF) background. No ground shadow, no text, no frame numbers, no motion lines, no sparks or effects (the game draws its own).
```

### 3.6 Quebra (morte): `prisma_break_tira.png`

4 quadros, no jogo: **uma vez**. Anexe `prisma_referencia.png` + uma tira já aprovada deste personagem.

```
STYLE GUIDE — "Ecos do Abismo", a 2D side-scrolling dark fantasy metroidvania.
Mood: ruin, melancholy, mystery, corrupted spirituality. NOT clean medieval fantasy, NOT cartoonish, NOT anime.
Rendering: stylized hand-painted 2D game art, crisp readable silhouette, soft cel-like shading, subtle texture, clean edges suitable for a game sprite. No photorealism, no 3D render look.
Palette (base): cold greys, faded black, aged off-white, worn gold, dark mineral brown.
Accents: spectral teal for echoes and crystal light; igneous orange ONLY for attacks that cannot be parried.
Lighting: neutral, even, from upper left.
Readability over detail. The silhouette must read clearly at small size in pure side view.

THE CHARACTER (keep identical in every image): a "Prism Sentinel", a tall guardian crystal of a ruined underground laboratory. A slim six-sided prism of pale teal crystal, about three times as tall as it is wide, set on a small base of worn grey stone with dull gold fittings. In the middle of the prism, a round LENS like a big glass eye. It does not move: only the lens changes.

Using the attached reference image (same character, same scale, same ground line), create a horizontal sprite strip of 4 frames, pure side view:
Frame 1: cracks spread across the whole prism.
Frame 2: the lens shatters into pieces.
Frame 3: the prism splits and falls apart.
Frame 4: only the stone base remains, with crystal shards around it on the ground.
FRAME RULES: exactly 4 frames, each 512x512 (strip total 2048x512), left to right with no gaps and no borders. The prism with its base is about 360 px tall and 120 px wide. The base stands on the SAME ground line in every frame, 40 px above the bottom edge, horizontally centered. Same scale in every frame. Flat solid magenta (#FF00FF) background. No ground shadow, no text, no frame numbers, no motion lines, no sparks or effects (the game draws its own).
```

## 4. Lapidário (mini-chefe)

### 4.0 Referência: `lapidario_referencia.png`

Gere esta primeiro. Nada para anexar.

```
STYLE GUIDE — "Ecos do Abismo", a 2D side-scrolling dark fantasy metroidvania.
Mood: ruin, melancholy, mystery, corrupted spirituality. NOT clean medieval fantasy, NOT cartoonish, NOT anime.
Rendering: stylized hand-painted 2D game art, crisp readable silhouette, soft cel-like shading, subtle texture, clean edges suitable for a game sprite. No photorealism, no 3D render look.
Palette (base): cold greys, faded black, aged off-white, worn gold, dark mineral brown.
Accents: spectral teal for echoes and crystal light; igneous orange ONLY for attacks that cannot be parried.
Lighting: neutral, even, from upper left.
Readability over detail. The silhouette must read clearly at small size in pure side view.

THE CHARACTER (keep identical in every image): "the Lapidary", an old Oracle who cut memories out of people with two blades, the way someone cuts a gem. Tall and THIN, a long workshop robe in dark mineral brown with the sleeves tied back, a leather apron, a jeweler's LENS (loupe) strapped over one eye glinting worn gold, grey skin, a calm and precise posture. He holds TWO SHORT CRYSTAL BLADES of pale teal, one in each hand.

A single full-body reference image of the Lapidary standing in guard, pure side view facing RIGHT, 512x512. He is about 330 px tall standing. His feet stand on the SAME ground line in every frame, 40 px above the bottom edge, and his hips stay horizontally centered. Flat solid magenta (#FF00FF) background. No ground shadow, no text.
```

### 4.1 Em guarda: `lapidario_idle_tira.png`

2 quadros, no jogo: **laço**. Anexe `lapidario_referencia.png`.

```
STYLE GUIDE — "Ecos do Abismo", a 2D side-scrolling dark fantasy metroidvania.
Mood: ruin, melancholy, mystery, corrupted spirituality. NOT clean medieval fantasy, NOT cartoonish, NOT anime.
Rendering: stylized hand-painted 2D game art, crisp readable silhouette, soft cel-like shading, subtle texture, clean edges suitable for a game sprite. No photorealism, no 3D render look.
Palette (base): cold greys, faded black, aged off-white, worn gold, dark mineral brown.
Accents: spectral teal for echoes and crystal light; igneous orange ONLY for attacks that cannot be parried.
Lighting: neutral, even, from upper left.
Readability over detail. The silhouette must read clearly at small size in pure side view.

THE CHARACTER (keep identical in every image): "the Lapidary", an old Oracle who cut memories out of people with two blades, the way someone cuts a gem. Tall and THIN, a long workshop robe in dark mineral brown with the sleeves tied back, a leather apron, a jeweler's LENS (loupe) strapped over one eye glinting worn gold, grey skin, a calm and precise posture. He holds TWO SHORT CRYSTAL BLADES of pale teal, one in each hand.

Using the attached reference image (same character, same scale, same ground line), create a horizontal sprite strip of 2 frames, pure side view facing RIGHT:
Frame 1: standing in guard, both blades low, the loupe glinting.
Frame 2: the same, shoulders slightly lower (loops with frame 1).
FRAME RULES: exactly 2 frames, each 512x512 (strip total 1024x512), left to right with no gaps and no borders. He is about 330 px tall standing. His feet stand on the SAME ground line in every frame, 40 px above the bottom edge, and his hips stay horizontally centered. Same scale in every frame. Flat solid magenta (#FF00FF) background. No ground shadow, no text, no frame numbers, no motion lines, no sparks or effects (the game draws its own).
```

### 4.2 Andando: `lapidario_walk_tira.png`

4 quadros, no jogo: **laço**. Anexe `lapidario_referencia.png` + uma tira já aprovada deste personagem.

```
STYLE GUIDE — "Ecos do Abismo", a 2D side-scrolling dark fantasy metroidvania.
Mood: ruin, melancholy, mystery, corrupted spirituality. NOT clean medieval fantasy, NOT cartoonish, NOT anime.
Rendering: stylized hand-painted 2D game art, crisp readable silhouette, soft cel-like shading, subtle texture, clean edges suitable for a game sprite. No photorealism, no 3D render look.
Palette (base): cold greys, faded black, aged off-white, worn gold, dark mineral brown.
Accents: spectral teal for echoes and crystal light; igneous orange ONLY for attacks that cannot be parried.
Lighting: neutral, even, from upper left.
Readability over detail. The silhouette must read clearly at small size in pure side view.

THE CHARACTER (keep identical in every image): "the Lapidary", an old Oracle who cut memories out of people with two blades, the way someone cuts a gem. Tall and THIN, a long workshop robe in dark mineral brown with the sleeves tied back, a leather apron, a jeweler's LENS (loupe) strapped over one eye glinting worn gold, grey skin, a calm and precise posture. He holds TWO SHORT CRYSTAL BLADES of pale teal, one in each hand.

Using the attached reference image (same character, same scale, same ground line), create a horizontal sprite strip of 4 frames, pure side view facing RIGHT:
Frame 1: a measured step with the left foot, blades low.
Frame 2: passing pose.
Frame 3: a measured step with the right foot.
Frame 4: passing pose again.
FRAME RULES: exactly 4 frames, each 512x512 (strip total 2048x512), left to right with no gaps and no borders. He is about 330 px tall standing. His feet stand on the SAME ground line in every frame, 40 px above the bottom edge, and his hips stay horizontally centered. Same scale in every frame. Flat solid magenta (#FF00FF) background. No ground shadow, no text, no frame numbers, no motion lines, no sparks or effects (the game draws its own).
```

### 4.3 Aviso dos cortes: `lapidario_cut_windup_tira.png`

2 quadros, no jogo: **uma vez, segura o quadro 2**. Anexe `lapidario_referencia.png` + uma tira já aprovada deste personagem.

```
STYLE GUIDE — "Ecos do Abismo", a 2D side-scrolling dark fantasy metroidvania.
Mood: ruin, melancholy, mystery, corrupted spirituality. NOT clean medieval fantasy, NOT cartoonish, NOT anime.
Rendering: stylized hand-painted 2D game art, crisp readable silhouette, soft cel-like shading, subtle texture, clean edges suitable for a game sprite. No photorealism, no 3D render look.
Palette (base): cold greys, faded black, aged off-white, worn gold, dark mineral brown.
Accents: spectral teal for echoes and crystal light; igneous orange ONLY for attacks that cannot be parried.
Lighting: neutral, even, from upper left.
Readability over detail. The silhouette must read clearly at small size in pure side view.

THE CHARACTER (keep identical in every image): "the Lapidary", an old Oracle who cut memories out of people with two blades, the way someone cuts a gem. Tall and THIN, a long workshop robe in dark mineral brown with the sleeves tied back, a leather apron, a jeweler's LENS (loupe) strapped over one eye glinting worn gold, grey skin, a calm and precise posture. He holds TWO SHORT CRYSTAL BLADES of pale teal, one in each hand.

Using the attached reference image (same character, same scale, same ground line), create a horizontal sprite strip of 2 frames, pure side view facing RIGHT:
Frame 1: both blades rise to the chest.
Frame 2: both blades raised to one side, their edges flashing bright TEAL.
FRAME RULES: exactly 2 frames, each 512x512 (strip total 1024x512), left to right with no gaps and no borders. He is about 330 px tall standing. His feet stand on the SAME ground line in every frame, 40 px above the bottom edge, and his hips stay horizontally centered. Same scale in every frame. Flat solid magenta (#FF00FF) background. No ground shadow, no text, no frame numbers, no motion lines, no sparks or effects (the game draws its own).
```

### 4.4 Corte rápido com a lâmina da frente: `lapidario_cut_a_tira.png`

3 quadros, no jogo: **uma vez**. Anexe `lapidario_referencia.png` + uma tira já aprovada deste personagem.

```
STYLE GUIDE — "Ecos do Abismo", a 2D side-scrolling dark fantasy metroidvania.
Mood: ruin, melancholy, mystery, corrupted spirituality. NOT clean medieval fantasy, NOT cartoonish, NOT anime.
Rendering: stylized hand-painted 2D game art, crisp readable silhouette, soft cel-like shading, subtle texture, clean edges suitable for a game sprite. No photorealism, no 3D render look.
Palette (base): cold greys, faded black, aged off-white, worn gold, dark mineral brown.
Accents: spectral teal for echoes and crystal light; igneous orange ONLY for attacks that cannot be parried.
Lighting: neutral, even, from upper left.
Readability over detail. The silhouette must read clearly at small size in pure side view.

THE CHARACTER (keep identical in every image): "the Lapidary", an old Oracle who cut memories out of people with two blades, the way someone cuts a gem. Tall and THIN, a long workshop robe in dark mineral brown with the sleeves tied back, a leather apron, a jeweler's LENS (loupe) strapped over one eye glinting worn gold, grey skin, a calm and precise posture. He holds TWO SHORT CRYSTAL BLADES of pale teal, one in each hand.

Using the attached reference image (same character, same scale, same ground line), create a horizontal sprite strip of 3 frames, pure side view facing RIGHT:
Frame 1: the front blade slashes forward, mid-cut.
Frame 2: the cut ends, arm extended.
Frame 3: the arm returns to guard.
FRAME RULES: exactly 3 frames, each 512x512 (strip total 1536x512), left to right with no gaps and no borders. He is about 330 px tall standing. His feet stand on the SAME ground line in every frame, 40 px above the bottom edge, and his hips stay horizontally centered. Same scale in every frame. Flat solid magenta (#FF00FF) background. No ground shadow, no text, no frame numbers, no motion lines, no sparks or effects (the game draws its own).
```

### 4.5 Corte rápido com a lâmina de trás: `lapidario_cut_b_tira.png`

3 quadros, no jogo: **uma vez**. Anexe `lapidario_referencia.png` + uma tira já aprovada deste personagem.

```
STYLE GUIDE — "Ecos do Abismo", a 2D side-scrolling dark fantasy metroidvania.
Mood: ruin, melancholy, mystery, corrupted spirituality. NOT clean medieval fantasy, NOT cartoonish, NOT anime.
Rendering: stylized hand-painted 2D game art, crisp readable silhouette, soft cel-like shading, subtle texture, clean edges suitable for a game sprite. No photorealism, no 3D render look.
Palette (base): cold greys, faded black, aged off-white, worn gold, dark mineral brown.
Accents: spectral teal for echoes and crystal light; igneous orange ONLY for attacks that cannot be parried.
Lighting: neutral, even, from upper left.
Readability over detail. The silhouette must read clearly at small size in pure side view.

THE CHARACTER (keep identical in every image): "the Lapidary", an old Oracle who cut memories out of people with two blades, the way someone cuts a gem. Tall and THIN, a long workshop robe in dark mineral brown with the sleeves tied back, a leather apron, a jeweler's LENS (loupe) strapped over one eye glinting worn gold, grey skin, a calm and precise posture. He holds TWO SHORT CRYSTAL BLADES of pale teal, one in each hand.

Using the attached reference image (same character, same scale, same ground line), create a horizontal sprite strip of 3 frames, pure side view facing RIGHT:
Frame 1: the back blade slashes forward in the opposite direction, mid-cut.
Frame 2: the cut ends, arm extended across the body.
Frame 3: the arm returns to guard.
FRAME RULES: exactly 3 frames, each 512x512 (strip total 1536x512), left to right with no gaps and no borders. He is about 330 px tall standing. His feet stand on the SAME ground line in every frame, 40 px above the bottom edge, and his hips stay horizontally centered. Same scale in every frame. Flat solid magenta (#FF00FF) background. No ground shadow, no text, no frame numbers, no motion lines, no sparks or effects (the game draws its own).
```

### 4.6 4º corte, mais pesado: `lapidario_cut_final_tira.png`

3 quadros, no jogo: **uma vez**. Anexe `lapidario_referencia.png` + uma tira já aprovada deste personagem.

```
STYLE GUIDE — "Ecos do Abismo", a 2D side-scrolling dark fantasy metroidvania.
Mood: ruin, melancholy, mystery, corrupted spirituality. NOT clean medieval fantasy, NOT cartoonish, NOT anime.
Rendering: stylized hand-painted 2D game art, crisp readable silhouette, soft cel-like shading, subtle texture, clean edges suitable for a game sprite. No photorealism, no 3D render look.
Palette (base): cold greys, faded black, aged off-white, worn gold, dark mineral brown.
Accents: spectral teal for echoes and crystal light; igneous orange ONLY for attacks that cannot be parried.
Lighting: neutral, even, from upper left.
Readability over detail. The silhouette must read clearly at small size in pure side view.

THE CHARACTER (keep identical in every image): "the Lapidary", an old Oracle who cut memories out of people with two blades, the way someone cuts a gem. Tall and THIN, a long workshop robe in dark mineral brown with the sleeves tied back, a leather apron, a jeweler's LENS (loupe) strapped over one eye glinting worn gold, grey skin, a calm and precise posture. He holds TWO SHORT CRYSTAL BLADES of pale teal, one in each hand.

Using the attached reference image (same character, same scale, same ground line), create a horizontal sprite strip of 3 frames, pure side view facing RIGHT:
Frame 1: both blades pulled far back, the body coiled.
Frame 2: both blades swing forward together in a wide cut.
Frame 3: the follow-through, body leaning forward.
FRAME RULES: exactly 3 frames, each 512x512 (strip total 1536x512), left to right with no gaps and no borders. He is about 330 px tall standing. His feet stand on the SAME ground line in every frame, 40 px above the bottom edge, and his hips stay horizontally centered. Same scale in every frame. Flat solid magenta (#FF00FF) background. No ground shadow, no text, no frame numbers, no motion lines, no sparks or effects (the game draws its own).
```

### 4.7 Aviso da estocada (não aparável): `lapidario_thrust_windup_tira.png`

2 quadros, no jogo: **uma vez, segura o quadro 2**. Anexe `lapidario_referencia.png` + uma tira já aprovada deste personagem.

```
STYLE GUIDE — "Ecos do Abismo", a 2D side-scrolling dark fantasy metroidvania.
Mood: ruin, melancholy, mystery, corrupted spirituality. NOT clean medieval fantasy, NOT cartoonish, NOT anime.
Rendering: stylized hand-painted 2D game art, crisp readable silhouette, soft cel-like shading, subtle texture, clean edges suitable for a game sprite. No photorealism, no 3D render look.
Palette (base): cold greys, faded black, aged off-white, worn gold, dark mineral brown.
Accents: spectral teal for echoes and crystal light; igneous orange ONLY for attacks that cannot be parried.
Lighting: neutral, even, from upper left.
Readability over detail. The silhouette must read clearly at small size in pure side view.

THE CHARACTER (keep identical in every image): "the Lapidary", an old Oracle who cut memories out of people with two blades, the way someone cuts a gem. Tall and THIN, a long workshop robe in dark mineral brown with the sleeves tied back, a leather apron, a jeweler's LENS (loupe) strapped over one eye glinting worn gold, grey skin, a calm and precise posture. He holds TWO SHORT CRYSTAL BLADES of pale teal, one in each hand.

Using the attached reference image (same character, same scale, same ground line), create a horizontal sprite strip of 2 frames, pure side view facing RIGHT:
Frame 1: he steps back, both blades pointing forward.
Frame 2: crouched low, both blades pointing forward and glowing ORANGE.
FRAME RULES: exactly 2 frames, each 512x512 (strip total 1024x512), left to right with no gaps and no borders. He is about 330 px tall standing. His feet stand on the SAME ground line in every frame, 40 px above the bottom edge, and his hips stay horizontally centered. Same scale in every frame. Flat solid magenta (#FF00FF) background. No ground shadow, no text, no frame numbers, no motion lines, no sparks or effects (the game draws its own).
```

### 4.8 A estocada longa: `lapidario_thrust_tira.png`

3 quadros, no jogo: **uma vez**. Anexe `lapidario_referencia.png` + uma tira já aprovada deste personagem.

```
STYLE GUIDE — "Ecos do Abismo", a 2D side-scrolling dark fantasy metroidvania.
Mood: ruin, melancholy, mystery, corrupted spirituality. NOT clean medieval fantasy, NOT cartoonish, NOT anime.
Rendering: stylized hand-painted 2D game art, crisp readable silhouette, soft cel-like shading, subtle texture, clean edges suitable for a game sprite. No photorealism, no 3D render look.
Palette (base): cold greys, faded black, aged off-white, worn gold, dark mineral brown.
Accents: spectral teal for echoes and crystal light; igneous orange ONLY for attacks that cannot be parried.
Lighting: neutral, even, from upper left.
Readability over detail. The silhouette must read clearly at small size in pure side view.

THE CHARACTER (keep identical in every image): "the Lapidary", an old Oracle who cut memories out of people with two blades, the way someone cuts a gem. Tall and THIN, a long workshop robe in dark mineral brown with the sleeves tied back, a leather apron, a jeweler's LENS (loupe) strapped over one eye glinting worn gold, grey skin, a calm and precise posture. He holds TWO SHORT CRYSTAL BLADES of pale teal, one in each hand.

Using the attached reference image (same character, same scale, same ground line), create a horizontal sprite strip of 3 frames, pure side view facing RIGHT:
Frame 1: he lunges forward, body almost horizontal, blades leading.
Frame 2: the lunge at full reach.
Frame 3: he skids to a stop, still leaning forward.
FRAME RULES: exactly 3 frames, each 512x512 (strip total 1536x512), left to right with no gaps and no borders. He is about 330 px tall standing. His feet stand on the SAME ground line in every frame, 40 px above the bottom edge, and his hips stay horizontally centered. Same scale in every frame. Flat solid magenta (#FF00FF) background. No ground shadow, no text, no frame numbers, no motion lines, no sparks or effects (the game draws its own).
```

### 4.9 Parado de costas depois da estocada: `lapidario_exposed_tira.png`

2 quadros, no jogo: **laço (0,8 s)**. Anexe `lapidario_referencia.png` + uma tira já aprovada deste personagem.

```
STYLE GUIDE — "Ecos do Abismo", a 2D side-scrolling dark fantasy metroidvania.
Mood: ruin, melancholy, mystery, corrupted spirituality. NOT clean medieval fantasy, NOT cartoonish, NOT anime.
Rendering: stylized hand-painted 2D game art, crisp readable silhouette, soft cel-like shading, subtle texture, clean edges suitable for a game sprite. No photorealism, no 3D render look.
Palette (base): cold greys, faded black, aged off-white, worn gold, dark mineral brown.
Accents: spectral teal for echoes and crystal light; igneous orange ONLY for attacks that cannot be parried.
Lighting: neutral, even, from upper left.
Readability over detail. The silhouette must read clearly at small size in pure side view.

THE CHARACTER (keep identical in every image): "the Lapidary", an old Oracle who cut memories out of people with two blades, the way someone cuts a gem. Tall and THIN, a long workshop robe in dark mineral brown with the sleeves tied back, a leather apron, a jeweler's LENS (loupe) strapped over one eye glinting worn gold, grey skin, a calm and precise posture. He holds TWO SHORT CRYSTAL BLADES of pale teal, one in each hand.

Using the attached reference image (same character, same scale, same ground line), create a horizontal sprite strip of 2 frames, pure side view facing RIGHT:
Frame 1: standing with his BACK turned to where he came from, catching his breath, blades low.
Frame 2: the same, shoulders rising (loops with frame 1).
FRAME RULES: exactly 2 frames, each 512x512 (strip total 1024x512), left to right with no gaps and no borders. He is about 330 px tall standing. His feet stand on the SAME ground line in every frame, 40 px above the bottom edge, and his hips stay horizontally centered. Same scale in every frame. Flat solid magenta (#FF00FF) background. No ground shadow, no text, no frame numbers, no motion lines, no sparks or effects (the game draws its own).
```

### 4.10 X segurado (aparável): `lapidario_x_hold_tira.png`

3 quadros, no jogo: **1 uma vez, 2–3 em laço (tempo variável)**. Anexe `lapidario_referencia.png` + uma tira já aprovada deste personagem.

```
STYLE GUIDE — "Ecos do Abismo", a 2D side-scrolling dark fantasy metroidvania.
Mood: ruin, melancholy, mystery, corrupted spirituality. NOT clean medieval fantasy, NOT cartoonish, NOT anime.
Rendering: stylized hand-painted 2D game art, crisp readable silhouette, soft cel-like shading, subtle texture, clean edges suitable for a game sprite. No photorealism, no 3D render look.
Palette (base): cold greys, faded black, aged off-white, worn gold, dark mineral brown.
Accents: spectral teal for echoes and crystal light; igneous orange ONLY for attacks that cannot be parried.
Lighting: neutral, even, from upper left.
Readability over detail. The silhouette must read clearly at small size in pure side view.

THE CHARACTER (keep identical in every image): "the Lapidary", an old Oracle who cut memories out of people with two blades, the way someone cuts a gem. Tall and THIN, a long workshop robe in dark mineral brown with the sleeves tied back, a leather apron, a jeweler's LENS (loupe) strapped over one eye glinting worn gold, grey skin, a calm and precise posture. He holds TWO SHORT CRYSTAL BLADES of pale teal, one in each hand.

Using the attached reference image (same character, same scale, same ground line), create a horizontal sprite strip of 3 frames, pure side view facing RIGHT:
Frame 1: the blades come together in front of the face.
Frame 2: blades crossed in an X in front of the face, trembling, glowing teal.
Frame 3: the same X, the glow slightly stronger.
FRAME RULES: exactly 3 frames, each 512x512 (strip total 1536x512), left to right with no gaps and no borders. He is about 330 px tall standing. His feet stand on the SAME ground line in every frame, 40 px above the bottom edge, and his hips stay horizontally centered. Same scale in every frame. Flat solid magenta (#FF00FF) background. No ground shadow, no text, no frame numbers, no motion lines, no sparks or effects (the game draws its own).
```

### 4.11 O x solta: `lapidario_x_cut_tira.png`

3 quadros, no jogo: **uma vez**. Anexe `lapidario_referencia.png` + uma tira já aprovada deste personagem.

```
STYLE GUIDE — "Ecos do Abismo", a 2D side-scrolling dark fantasy metroidvania.
Mood: ruin, melancholy, mystery, corrupted spirituality. NOT clean medieval fantasy, NOT cartoonish, NOT anime.
Rendering: stylized hand-painted 2D game art, crisp readable silhouette, soft cel-like shading, subtle texture, clean edges suitable for a game sprite. No photorealism, no 3D render look.
Palette (base): cold greys, faded black, aged off-white, worn gold, dark mineral brown.
Accents: spectral teal for echoes and crystal light; igneous orange ONLY for attacks that cannot be parried.
Lighting: neutral, even, from upper left.
Readability over detail. The silhouette must read clearly at small size in pure side view.

THE CHARACTER (keep identical in every image): "the Lapidary", an old Oracle who cut memories out of people with two blades, the way someone cuts a gem. Tall and THIN, a long workshop robe in dark mineral brown with the sleeves tied back, a leather apron, a jeweler's LENS (loupe) strapped over one eye glinting worn gold, grey skin, a calm and precise posture. He holds TWO SHORT CRYSTAL BLADES of pale teal, one in each hand.

Using the attached reference image (same character, same scale, same ground line), create a horizontal sprite strip of 3 frames, pure side view facing RIGHT:
Frame 1: the blades open outward in an X-shaped slash.
Frame 2: the slash at full width, arms wide.
Frame 3: recovery to guard.
FRAME RULES: exactly 3 frames, each 512x512 (strip total 1536x512), left to right with no gaps and no borders. He is about 330 px tall standing. His feet stand on the SAME ground line in every frame, 40 px above the bottom edge, and his hips stay horizontally centered. Same scale in every frame. Flat solid magenta (#FF00FF) background. No ground shadow, no text, no frame numbers, no motion lines, no sparks or effects (the game draws its own).
```

### 4.12 Corta o teto (as lascas caem): `lapidario_carve_tira.png`

3 quadros, no jogo: **uma vez**. Anexe `lapidario_referencia.png` + uma tira já aprovada deste personagem.

```
STYLE GUIDE — "Ecos do Abismo", a 2D side-scrolling dark fantasy metroidvania.
Mood: ruin, melancholy, mystery, corrupted spirituality. NOT clean medieval fantasy, NOT cartoonish, NOT anime.
Rendering: stylized hand-painted 2D game art, crisp readable silhouette, soft cel-like shading, subtle texture, clean edges suitable for a game sprite. No photorealism, no 3D render look.
Palette (base): cold greys, faded black, aged off-white, worn gold, dark mineral brown.
Accents: spectral teal for echoes and crystal light; igneous orange ONLY for attacks that cannot be parried.
Lighting: neutral, even, from upper left.
Readability over detail. The silhouette must read clearly at small size in pure side view.

THE CHARACTER (keep identical in every image): "the Lapidary", an old Oracle who cut memories out of people with two blades, the way someone cuts a gem. Tall and THIN, a long workshop robe in dark mineral brown with the sleeves tied back, a leather apron, a jeweler's LENS (loupe) strapped over one eye glinting worn gold, grey skin, a calm and precise posture. He holds TWO SHORT CRYSTAL BLADES of pale teal, one in each hand.

Using the attached reference image (same character, same scale, same ground line), create a horizontal sprite strip of 3 frames, pure side view facing RIGHT:
Frame 1: he looks up, blades lowered.
Frame 2: he slashes UPWARD at the ceiling with both blades.
Frame 3: arms high, the blades above his head.
FRAME RULES: exactly 3 frames, each 512x512 (strip total 1536x512), left to right with no gaps and no borders. He is about 330 px tall standing. His feet stand on the SAME ground line in every frame, 40 px above the bottom edge, and his hips stay horizontally centered. Same scale in every frame. Flat solid magenta (#FF00FF) background. No ground shadow, no text, no frame numbers, no motion lines, no sparks or effects (the game draws its own).
```

### 4.13 Pulo para trás: `lapidario_backstep_tira.png`

3 quadros, no jogo: **uma vez**. Anexe `lapidario_referencia.png` + uma tira já aprovada deste personagem.

```
STYLE GUIDE — "Ecos do Abismo", a 2D side-scrolling dark fantasy metroidvania.
Mood: ruin, melancholy, mystery, corrupted spirituality. NOT clean medieval fantasy, NOT cartoonish, NOT anime.
Rendering: stylized hand-painted 2D game art, crisp readable silhouette, soft cel-like shading, subtle texture, clean edges suitable for a game sprite. No photorealism, no 3D render look.
Palette (base): cold greys, faded black, aged off-white, worn gold, dark mineral brown.
Accents: spectral teal for echoes and crystal light; igneous orange ONLY for attacks that cannot be parried.
Lighting: neutral, even, from upper left.
Readability over detail. The silhouette must read clearly at small size in pure side view.

THE CHARACTER (keep identical in every image): "the Lapidary", an old Oracle who cut memories out of people with two blades, the way someone cuts a gem. Tall and THIN, a long workshop robe in dark mineral brown with the sleeves tied back, a leather apron, a jeweler's LENS (loupe) strapped over one eye glinting worn gold, grey skin, a calm and precise posture. He holds TWO SHORT CRYSTAL BLADES of pale teal, one in each hand.

Using the attached reference image (same character, same scale, same ground line), create a horizontal sprite strip of 3 frames, pure side view facing RIGHT:
Frame 1: he crouches, ready to jump back.
Frame 2: in the air, jumping backward, blades held close.
Frame 3: landing, back in guard.
FRAME RULES: exactly 3 frames, each 512x512 (strip total 1536x512), left to right with no gaps and no borders. He is about 330 px tall standing. His feet stand on the SAME ground line in every frame, 40 px above the bottom edge, and his hips stay horizontally centered. Same scale in every frame. Flat solid magenta (#FF00FF) background. No ground shadow, no text, no frame numbers, no motion lines, no sparks or effects (the game draws its own).
```

### 4.14 Levou golpe: `lapidario_hurt_tira.png`

2 quadros, no jogo: **uma vez**. Anexe `lapidario_referencia.png` + uma tira já aprovada deste personagem.

```
STYLE GUIDE — "Ecos do Abismo", a 2D side-scrolling dark fantasy metroidvania.
Mood: ruin, melancholy, mystery, corrupted spirituality. NOT clean medieval fantasy, NOT cartoonish, NOT anime.
Rendering: stylized hand-painted 2D game art, crisp readable silhouette, soft cel-like shading, subtle texture, clean edges suitable for a game sprite. No photorealism, no 3D render look.
Palette (base): cold greys, faded black, aged off-white, worn gold, dark mineral brown.
Accents: spectral teal for echoes and crystal light; igneous orange ONLY for attacks that cannot be parried.
Lighting: neutral, even, from upper left.
Readability over detail. The silhouette must read clearly at small size in pure side view.

THE CHARACTER (keep identical in every image): "the Lapidary", an old Oracle who cut memories out of people with two blades, the way someone cuts a gem. Tall and THIN, a long workshop robe in dark mineral brown with the sleeves tied back, a leather apron, a jeweler's LENS (loupe) strapped over one eye glinting worn gold, grey skin, a calm and precise posture. He holds TWO SHORT CRYSTAL BLADES of pale teal, one in each hand.

Using the attached reference image (same character, same scale, same ground line), create a horizontal sprite strip of 2 frames, pure side view facing RIGHT:
Frame 1: a small recoil, the head turned away.
Frame 2: back to almost the guard pose.
FRAME RULES: exactly 2 frames, each 512x512 (strip total 1024x512), left to right with no gaps and no borders. He is about 330 px tall standing. His feet stand on the SAME ground line in every frame, 40 px above the bottom edge, and his hips stay horizontally centered. Same scale in every frame. Flat solid magenta (#FF00FF) background. No ground shadow, no text, no frame numbers, no motion lines, no sparks or effects (the game draws its own).
```

### 4.15 Atordoado: `lapidario_stun_tira.png`

4 quadros, no jogo: **1–2 uma vez, 3–4 em laço**. Anexe `lapidario_referencia.png` + uma tira já aprovada deste personagem.

```
STYLE GUIDE — "Ecos do Abismo", a 2D side-scrolling dark fantasy metroidvania.
Mood: ruin, melancholy, mystery, corrupted spirituality. NOT clean medieval fantasy, NOT cartoonish, NOT anime.
Rendering: stylized hand-painted 2D game art, crisp readable silhouette, soft cel-like shading, subtle texture, clean edges suitable for a game sprite. No photorealism, no 3D render look.
Palette (base): cold greys, faded black, aged off-white, worn gold, dark mineral brown.
Accents: spectral teal for echoes and crystal light; igneous orange ONLY for attacks that cannot be parried.
Lighting: neutral, even, from upper left.
Readability over detail. The silhouette must read clearly at small size in pure side view.

THE CHARACTER (keep identical in every image): "the Lapidary", an old Oracle who cut memories out of people with two blades, the way someone cuts a gem. Tall and THIN, a long workshop robe in dark mineral brown with the sleeves tied back, a leather apron, a jeweler's LENS (loupe) strapped over one eye glinting worn gold, grey skin, a calm and precise posture. He holds TWO SHORT CRYSTAL BLADES of pale teal, one in each hand.

Using the attached reference image (same character, same scale, same ground line), create a horizontal sprite strip of 4 frames, pure side view facing RIGHT:
Frame 1: the guard breaks: the body jolts back, the blades flung wide.
Frame 2: he sags on one knee, the blades touching the ground.
Frame 3: dazed: on one knee, head lowered, swaying slightly left.
Frame 4: dazed: the same, swaying slightly right.
FRAME RULES: exactly 4 frames, each 512x512 (strip total 2048x512), left to right with no gaps and no borders. He is about 330 px tall standing. His feet stand on the SAME ground line in every frame, 40 px above the bottom edge, and his hips stay horizontally centered. Same scale in every frame. Flat solid magenta (#FF00FF) background. No ground shadow, no text, no frame numbers, no motion lines, no sparks or effects (the game draws its own).
```

### 4.16 Morte: `lapidario_death_tira.png`

5 quadros, no jogo: **uma vez**. Anexe `lapidario_referencia.png` + uma tira já aprovada deste personagem.

```
STYLE GUIDE — "Ecos do Abismo", a 2D side-scrolling dark fantasy metroidvania.
Mood: ruin, melancholy, mystery, corrupted spirituality. NOT clean medieval fantasy, NOT cartoonish, NOT anime.
Rendering: stylized hand-painted 2D game art, crisp readable silhouette, soft cel-like shading, subtle texture, clean edges suitable for a game sprite. No photorealism, no 3D render look.
Palette (base): cold greys, faded black, aged off-white, worn gold, dark mineral brown.
Accents: spectral teal for echoes and crystal light; igneous orange ONLY for attacks that cannot be parried.
Lighting: neutral, even, from upper left.
Readability over detail. The silhouette must read clearly at small size in pure side view.

THE CHARACTER (keep identical in every image): "the Lapidary", an old Oracle who cut memories out of people with two blades, the way someone cuts a gem. Tall and THIN, a long workshop robe in dark mineral brown with the sleeves tied back, a leather apron, a jeweler's LENS (loupe) strapped over one eye glinting worn gold, grey skin, a calm and precise posture. He holds TWO SHORT CRYSTAL BLADES of pale teal, one in each hand.

Using the attached reference image (same character, same scale, same ground line), create a horizontal sprite strip of 5 frames, pure side view facing RIGHT:
Frame 1: he staggers, the loupe falling from his eye.
Frame 2: he drops to his knees.
Frame 3: the blades slip from his hands.
Frame 4: he bows forward, kneeling, hands open.
Frame 5: the same kneeling pose, still, the two blades lying on the ground in front of him.
FRAME RULES: exactly 5 frames, each 512x512 (strip total 2560x512), left to right with no gaps and no borders. He is about 330 px tall standing. His feet stand on the SAME ground line in every frame, 40 px above the bottom edge, and his hips stay horizontally centered. Same scale in every frame. Flat solid magenta (#FF00FF) background. No ground shadow, no text, no frame numbers, no motion lines, no sparks or effects (the game draws its own).
```

## 5. Cristal Vivo: a mão

### 5.0 Referência: `cristal_vivo_mao_referencia.png`

Gere esta primeiro. Nada para anexar.

```
STYLE GUIDE — "Ecos do Abismo", a 2D side-scrolling dark fantasy metroidvania.
Mood: ruin, melancholy, mystery, corrupted spirituality. NOT clean medieval fantasy, NOT cartoonish, NOT anime.
Rendering: stylized hand-painted 2D game art, crisp readable silhouette, soft cel-like shading, subtle texture, clean edges suitable for a game sprite. No photorealism, no 3D render look.
Palette (base): cold greys, faded black, aged off-white, worn gold, dark mineral brown.
Accents: spectral teal for echoes and crystal light; igneous orange ONLY for attacks that cannot be parried.
Lighting: neutral, even, from upper left.
Readability over detail. The silhouette must read clearly at small size in pure side view.

THE CHARACTER (keep identical in every image): the GIANT HAND of "the Living Crystal", a colossal mass of pale teal crystal. The hand comes down from above: the arm enters from the TOP edge of the frame, the palm and four long jagged crystal fingers point DOWN. Dark veins of trapped memories inside the crystal.

A single reference image of the giant crystal hand hanging from above, side view, 512x512. The hand fills about 420 px of height, from the top edge down to the fingertips. The fingertips stop 40 px above the bottom edge (except where the frame says the fingers sink in), horizontally centered. Flat solid magenta (#FF00FF) background. No ground shadow, no text.
```

### 5.1 Seguindo o player: `cristal_vivo_mao_hover_tira.png`

2 quadros, no jogo: **laço**. Anexe `cristal_vivo_mao_referencia.png`.

```
STYLE GUIDE — "Ecos do Abismo", a 2D side-scrolling dark fantasy metroidvania.
Mood: ruin, melancholy, mystery, corrupted spirituality. NOT clean medieval fantasy, NOT cartoonish, NOT anime.
Rendering: stylized hand-painted 2D game art, crisp readable silhouette, soft cel-like shading, subtle texture, clean edges suitable for a game sprite. No photorealism, no 3D render look.
Palette (base): cold greys, faded black, aged off-white, worn gold, dark mineral brown.
Accents: spectral teal for echoes and crystal light; igneous orange ONLY for attacks that cannot be parried.
Lighting: neutral, even, from upper left.
Readability over detail. The silhouette must read clearly at small size in pure side view.

THE CHARACTER (keep identical in every image): the GIANT HAND of "the Living Crystal", a colossal mass of pale teal crystal. The hand comes down from above: the arm enters from the TOP edge of the frame, the palm and four long jagged crystal fingers point DOWN. Dark veins of trapped memories inside the crystal.

Using the attached reference image (same character, same scale, same ground line), create a horizontal sprite strip of 2 frames, pure side view:
Frame 1: the hand hanging still, fingers slightly open.
Frame 2: the same, fingers slightly closed (loops with frame 1).
FRAME RULES: exactly 2 frames, each 512x512 (strip total 1024x512), left to right with no gaps and no borders. The hand fills about 420 px of height, from the top edge down to the fingertips. The fingertips stop 40 px above the bottom edge (except where the frame says the fingers sink in), horizontally centered. Same scale in every frame. Flat solid magenta (#FF00FF) background. No ground shadow, no text, no frame numbers, no motion lines, no sparks or effects (the game draws its own).
```

### 5.2 Aviso (0,15 s): `cristal_vivo_mao_warn_tira.png`

2 quadros, no jogo: **uma vez, segura o quadro 2**. Anexe `cristal_vivo_mao_referencia.png` + uma tira já aprovada deste personagem.

```
STYLE GUIDE — "Ecos do Abismo", a 2D side-scrolling dark fantasy metroidvania.
Mood: ruin, melancholy, mystery, corrupted spirituality. NOT clean medieval fantasy, NOT cartoonish, NOT anime.
Rendering: stylized hand-painted 2D game art, crisp readable silhouette, soft cel-like shading, subtle texture, clean edges suitable for a game sprite. No photorealism, no 3D render look.
Palette (base): cold greys, faded black, aged off-white, worn gold, dark mineral brown.
Accents: spectral teal for echoes and crystal light; igneous orange ONLY for attacks that cannot be parried.
Lighting: neutral, even, from upper left.
Readability over detail. The silhouette must read clearly at small size in pure side view.

THE CHARACTER (keep identical in every image): the GIANT HAND of "the Living Crystal", a colossal mass of pale teal crystal. The hand comes down from above: the arm enters from the TOP edge of the frame, the palm and four long jagged crystal fingers point DOWN. Dark veins of trapped memories inside the crystal.

Using the attached reference image (same character, same scale, same ground line), create a horizontal sprite strip of 2 frames, pure side view:
Frame 1: the fingers curl, the hand rising a little.
Frame 2: the fingers glowing bright ORANGE at the tips.
FRAME RULES: exactly 2 frames, each 512x512 (strip total 1024x512), left to right with no gaps and no borders. The hand fills about 420 px of height, from the top edge down to the fingertips. The fingertips stop 40 px above the bottom edge (except where the frame says the fingers sink in), horizontally centered. Same scale in every frame. Flat solid magenta (#FF00FF) background. No ground shadow, no text, no frame numbers, no motion lines, no sparks or effects (the game draws its own).
```

### 5.3 A pancada: `cristal_vivo_mao_slam_tira.png`

2 quadros, no jogo: **uma vez**. Anexe `cristal_vivo_mao_referencia.png` + uma tira já aprovada deste personagem.

```
STYLE GUIDE — "Ecos do Abismo", a 2D side-scrolling dark fantasy metroidvania.
Mood: ruin, melancholy, mystery, corrupted spirituality. NOT clean medieval fantasy, NOT cartoonish, NOT anime.
Rendering: stylized hand-painted 2D game art, crisp readable silhouette, soft cel-like shading, subtle texture, clean edges suitable for a game sprite. No photorealism, no 3D render look.
Palette (base): cold greys, faded black, aged off-white, worn gold, dark mineral brown.
Accents: spectral teal for echoes and crystal light; igneous orange ONLY for attacks that cannot be parried.
Lighting: neutral, even, from upper left.
Readability over detail. The silhouette must read clearly at small size in pure side view.

THE CHARACTER (keep identical in every image): the GIANT HAND of "the Living Crystal", a colossal mass of pale teal crystal. The hand comes down from above: the arm enters from the TOP edge of the frame, the palm and four long jagged crystal fingers point DOWN. Dark veins of trapped memories inside the crystal.

Using the attached reference image (same character, same scale, same ground line), create a horizontal sprite strip of 2 frames, pure side view:
Frame 1: the hand rushing down, mid-fall.
Frame 2: the fingers smashing into the ground, crystal shards flying sideways.
FRAME RULES: exactly 2 frames, each 512x512 (strip total 1024x512), left to right with no gaps and no borders. The hand fills about 420 px of height, from the top edge down to the fingertips. The fingertips stop 40 px above the bottom edge (except where the frame says the fingers sink in), horizontally centered. Same scale in every frame. Flat solid magenta (#FF00FF) background. No ground shadow, no text, no frame numbers, no motion lines, no sparks or effects (the game draws its own).
```

### 5.4 Presa no chão (dá para bater nela): `cristal_vivo_mao_stuck_tira.png`

2 quadros, no jogo: **laço (1,2 s)**. Anexe `cristal_vivo_mao_referencia.png` + uma tira já aprovada deste personagem.

```
STYLE GUIDE — "Ecos do Abismo", a 2D side-scrolling dark fantasy metroidvania.
Mood: ruin, melancholy, mystery, corrupted spirituality. NOT clean medieval fantasy, NOT cartoonish, NOT anime.
Rendering: stylized hand-painted 2D game art, crisp readable silhouette, soft cel-like shading, subtle texture, clean edges suitable for a game sprite. No photorealism, no 3D render look.
Palette (base): cold greys, faded black, aged off-white, worn gold, dark mineral brown.
Accents: spectral teal for echoes and crystal light; igneous orange ONLY for attacks that cannot be parried.
Lighting: neutral, even, from upper left.
Readability over detail. The silhouette must read clearly at small size in pure side view.

THE CHARACTER (keep identical in every image): the GIANT HAND of "the Living Crystal", a colossal mass of pale teal crystal. The hand comes down from above: the arm enters from the TOP edge of the frame, the palm and four long jagged crystal fingers point DOWN. Dark veins of trapped memories inside the crystal.

Using the attached reference image (same character, same scale, same ground line), create a horizontal sprite strip of 2 frames, pure side view:
Frame 1: the fingers sunk into the ground, cracks on the knuckles.
Frame 2: the same, the hand trembling as it pulls (loops with frame 1).
FRAME RULES: exactly 2 frames, each 512x512 (strip total 1024x512), left to right with no gaps and no borders. The hand fills about 420 px of height, from the top edge down to the fingertips. The fingertips stop 40 px above the bottom edge (except where the frame says the fingers sink in), horizontally centered. Same scale in every frame. Flat solid magenta (#FF00FF) background. No ground shadow, no text, no frame numbers, no motion lines, no sparks or effects (the game draws its own).
```

## 6. Cristal Vivo: corpo e núcleo

O corpo é uma imagem grande e parada atrás da arena (o jogo faz ele pulsar e rachar aos poucos). O núcleo é colocado
por cima, no buraco do meio. O **reflexo do Vagante** não precisa de arte nova: o jogo usa a folha do Eco-Vagante com
um brilho de cristal por cima.

### 6.1 Corpo (inteiro): `cristal_vivo_corpo.png`

Gere esta primeiro.

```
STYLE GUIDE — "Ecos do Abismo", a 2D side-scrolling dark fantasy metroidvania.
Mood: ruin, melancholy, mystery, corrupted spirituality. NOT clean medieval fantasy, NOT cartoonish, NOT anime.
Rendering: stylized hand-painted 2D game art, crisp readable silhouette, soft cel-like shading, subtle texture, clean edges suitable for a game sprite. No photorealism, no 3D render look.
Palette (base): cold greys, faded black, aged off-white, worn gold, dark mineral brown.
Accents: spectral teal for echoes and crystal light; igneous orange ONLY for attacks that cannot be parried.
Lighting: neutral, even, from upper left.
Readability over detail. The silhouette must read clearly at small size in pure side view.

THE CHARACTER: "the Living Crystal", a colossal mass of pale teal crystal growing from the floor of a round underground crystal chamber. A fan of huge jagged crystal spires, the tallest in the middle. Dark veins of trapped memories inside the crystal. In the middle, a round SOCKET where a glowing core sits: leave the socket EMPTY and dark (the core is a separate image).

The crystal mass intact, quiet, beautiful and cold. Front view (the boss faces the player), centered, the base of the mass on the bottom edge. Image 1536x1024. Flat solid magenta (#FF00FF) background. No characters, no text.
```

### 6.2 Corpo (fase 2): `cristal_vivo_corpo_rachado.png`

Anexe `cristal_vivo_corpo.png` (mesma forma e tamanho).

```
STYLE GUIDE — "Ecos do Abismo", a 2D side-scrolling dark fantasy metroidvania.
Mood: ruin, melancholy, mystery, corrupted spirituality. NOT clean medieval fantasy, NOT cartoonish, NOT anime.
Rendering: stylized hand-painted 2D game art, crisp readable silhouette, soft cel-like shading, subtle texture, clean edges suitable for a game sprite. No photorealism, no 3D render look.
Palette (base): cold greys, faded black, aged off-white, worn gold, dark mineral brown.
Accents: spectral teal for echoes and crystal light; igneous orange ONLY for attacks that cannot be parried.
Lighting: neutral, even, from upper left.
Readability over detail. The silhouette must read clearly at small size in pure side view.

THE CHARACTER: "the Living Crystal", a colossal mass of pale teal crystal growing from the floor of a round underground crystal chamber. A fan of huge jagged crystal spires, the tallest in the middle. Dark veins of trapped memories inside the crystal. In the middle, a round SOCKET where a glowing core sits: leave the socket EMPTY and dark (the core is a separate image).

The same crystal mass, same shape and size, now CRACKED: long cracks across the spires with ORANGE light leaking through (second phase). Front view (the boss faces the player), centered, the base of the mass on the bottom edge. Image 1536x1024. Flat solid magenta (#FF00FF) background. No characters, no text.
```

### 6.3 Corpo (vencido): `cristal_vivo_corpo_quebrado.png`

Anexe `cristal_vivo_corpo.png` (mesma forma e tamanho).

```
STYLE GUIDE — "Ecos do Abismo", a 2D side-scrolling dark fantasy metroidvania.
Mood: ruin, melancholy, mystery, corrupted spirituality. NOT clean medieval fantasy, NOT cartoonish, NOT anime.
Rendering: stylized hand-painted 2D game art, crisp readable silhouette, soft cel-like shading, subtle texture, clean edges suitable for a game sprite. No photorealism, no 3D render look.
Palette (base): cold greys, faded black, aged off-white, worn gold, dark mineral brown.
Accents: spectral teal for echoes and crystal light; igneous orange ONLY for attacks that cannot be parried.
Lighting: neutral, even, from upper left.
Readability over detail. The silhouette must read clearly at small size in pure side view.

THE CHARACTER: "the Living Crystal", a colossal mass of pale teal crystal growing from the floor of a round underground crystal chamber. A fan of huge jagged crystal spires, the tallest in the middle. Dark veins of trapped memories inside the crystal. In the middle, a round SOCKET where a glowing core sits: leave the socket EMPTY and dark (the core is a separate image).

The same crystal mass, same shape and size, SHATTERED: spires broken in half, pieces on the ground, no light inside, only a faint teal haze. Front view (the boss faces the player), centered, the base of the mass on the bottom edge. Image 1536x1024. Flat solid magenta (#FF00FF) background. No characters, no text.
```

### 6.4 Núcleo (fechado): `cristal_vivo_nucleo_fechado.png`

Gere esta primeiro do núcleo.

```
A round core of spectral TEAL light, like a heart of glass with faint memories swirling inside, about 200 px wide, centered. CLOSED: the core is dim, covered by curved plates of crystal that close over it like an eyelid. Stylized hand-painted 2D game art, soft glow. Image 512x512. Flat solid BLACK background (it will be added as light). No text.
```

### 6.5 Núcleo (aberto): `cristal_vivo_nucleo_aberto.png`

Anexe `cristal_vivo_nucleo_fechado.png` (mesmo tamanho).

```
A round core of spectral TEAL light, like a heart of glass with faint memories swirling inside, about 200 px wide, centered. OPEN: the plates pulled back, the core bright and exposed. Stylized hand-painted 2D game art, soft glow. Image 512x512. Flat solid BLACK background (it will be added as light). No text.
```

### 6.6 Núcleo (atordoado): `cristal_vivo_nucleo_atordoado.png`

Anexe `cristal_vivo_nucleo_fechado.png` (mesmo tamanho).

```
A round core of spectral TEAL light, like a heart of glass with faint memories swirling inside, about 200 px wide, centered. STUNNED: the plates open, the core flickering with a white-gold glow. Stylized hand-painted 2D game art, soft glow. Image 512x512. Flat solid BLACK background (it will be added as light). No text.
```

## 7. Cenário

Os tiles têm 32 × 32 px no jogo; peça grande (128 × 128 por tile) e eu reduzo. Uma folha por material.

### 7.1 Rocha: `cavernas_tiles_rocha.png`

```
Tile sheet for a 2D side-scrolling dark fantasy game, stylized hand-painted, readable, seamless edges. Each tile 128x128 px, arranged in a grid with no gaps: top edge, left edge, right edge, inner fill, top-left corner, top-right corner, bottom edge, and a variation of the inner fill (8 tiles, 4 columns x 2 rows, total 512x256). Underground crystal caves inside ruined laboratories of an ancient order of Oracles. Palette: cold greys, faded black, dark mineral brown, pale teal crystal. Flat solid magenta (#FF00FF) background behind the tiles. No text.
MATERIAL: cave rock in cold grey and mineral brown with thin pale teal crystal veins.
```

### 7.2 Parede lisa (Garra): `cavernas_tiles_lisa.png`

```
Tile sheet for a 2D side-scrolling dark fantasy game, stylized hand-painted, readable, seamless edges. Each tile 128x128 px, arranged in a grid with no gaps: top edge, left edge, right edge, inner fill, top-left corner, top-right corner, bottom edge, and a variation of the inner fill (8 tiles, 4 columns x 2 rows, total 512x256). Underground crystal caves inside ruined laboratories of an ancient order of Oracles. Palette: cold greys, faded black, dark mineral brown, pale teal crystal. Flat solid magenta (#FF00FF) background behind the tiles. No text.
MATERIAL: POLISHED WALL, smooth dark stone, slightly shiny, with three diagonal CLAW scratches every few tiles (it marks a wall that can be climbed). It must look clearly different from the normal rock.
```

### 7.3 Cristal grosso (Investida): `cavernas_tiles_cristal.png`

```
Tile sheet for a 2D side-scrolling dark fantasy game, stylized hand-painted, readable, seamless edges. Each tile 128x128 px, arranged in a grid with no gaps: top edge, left edge, right edge, inner fill, top-left corner, top-right corner, bottom edge, and a variation of the inner fill (8 tiles, 4 columns x 2 rows, total 512x256). Underground crystal caves inside ruined laboratories of an ancient order of Oracles. Palette: cold greys, faded black, dark mineral brown, pale teal crystal. Flat solid magenta (#FF00FF) background behind the tiles. No text.
MATERIAL: THICK CRYSTAL, translucent pale teal blocks, chunky and faceted, clearly breakable by a charge.
```

### 7.4 Gelo negro: `cavernas_tiles_gelo.png`

```
Tile sheet for a 2D side-scrolling dark fantasy game, stylized hand-painted, readable, seamless edges. Each tile 128x128 px, arranged in a grid with no gaps: top edge, left edge, right edge, inner fill, top-left corner, top-right corner, bottom edge, and a variation of the inner fill (8 tiles, 4 columns x 2 rows, total 512x256). Underground crystal caves inside ruined laboratories of an ancient order of Oracles. Palette: cold greys, faded black, dark mineral brown, pale teal crystal. Flat solid magenta (#FF00FF) background behind the tiles. No text.
MATERIAL: BLACK ICE, blue-white ice over dark stone, matte, NO teal.
```

### 7.5 Teto espelhado: `cavernas_tiles_espelho.png`

```
Tile sheet for a 2D side-scrolling dark fantasy game, stylized hand-painted, readable, seamless edges. Each tile 128x128 px, arranged in a grid with no gaps: top edge, left edge, right edge, inner fill, top-left corner, top-right corner, bottom edge, and a variation of the inner fill (8 tiles, 4 columns x 2 rows, total 512x256). Underground crystal caves inside ruined laboratories of an ancient order of Oracles. Palette: cold greys, faded black, dark mineral brown, pale teal crystal. Flat solid magenta (#FF00FF) background behind the tiles. No text.
MATERIAL: MIRROR CEILING, strips of tarnished silver mirror set in dark stone, with faint reflections.
```

### 7.6 Fundo de longe: `cavernas_fundo_longe.png`

```
Parallax background layer for a 2D side-scrolling dark fantasy game, 1920x1080, painterly, dark, muted cold palette, seamless left and right edges (it repeats horizontally). Underground crystal caves inside ruined laboratories of an ancient order of Oracles.
FAR layer: deep cave darkness with huge faint silhouettes of crystal spires in dark teal. Full background, NO magenta. No characters, no text.
```

### 7.7 Fundo do meio: `cavernas_fundo_meio.png`

Anexe a camada já aprovada, para manter o estilo.

```
Parallax background layer for a 2D side-scrolling dark fantasy game, 1920x1080, painterly, dark, muted cold palette, seamless left and right edges (it repeats horizontally). Underground crystal caves inside ruined laboratories of an ancient order of Oracles.
MIDDLE layer: dark stone pillars and abandoned laboratory scaffolding, worktables and wooden mine beams, in cold grey. Flat solid magenta (#FF00FF) where it is empty. No characters, no text.
```

### 7.8 Fundo de perto: `cavernas_fundo_perto.png`

Anexe a camada já aprovada, para manter o estilo.

```
Parallax background layer for a 2D side-scrolling dark fantasy game, 1920x1080, painterly, dark, muted cold palette, seamless left and right edges (it repeats horizontally). Underground crystal caves inside ruined laboratories of an ancient order of Oracles.
NEAR layer: hanging crystal stalactites from the top edge and crystal clusters on the bottom edge, dark, with pale teal edges. Flat solid magenta (#FF00FF) where it is empty. No characters, no text.
```

### 7.9 Decoração: Cristais: `cavernas_deco_cristais.png`

```
Decoration sprites for a 2D side-scrolling dark fantasy game, stylized hand-painted, pure side view, readable silhouettes. Palette: cold greys, faded black, dark mineral brown, worn gold, pale teal crystal light. 4 items: a small crystal cluster growing from the floor, a medium one, a large one, and a cluster hanging from the ceiling (pointing down). Each item in its own 512x512 cell, left to right, no gaps (total 2048x512), resting on a ground line 40 px above the bottom edge (the hanging one touches the top edge). Flat solid magenta (#FF00FF) background. No text.
```

### 7.10 Decoração: Laboratório: `cavernas_deco_laboratorio.png`

```
Decoration sprites for a 2D side-scrolling dark fantasy game, stylized hand-painted, pure side view, readable silhouettes. Palette: cold greys, faded black, dark mineral brown, worn gold, pale teal crystal light. 4 items: a toppled stone workbench, glass jars with crystallized fog inside, a broken brass lens on a stand, a pile of crystal shards. Each item in its own 512x512 cell, left to right, no gaps (total 2048x512), resting on a ground line 40 px above the bottom edge (the hanging one touches the top edge). Flat solid magenta (#FF00FF) background. No text.
```

### 7.11 Decoração: Criptas: `cavernas_deco_criptas.png`

```
Decoration sprites for a 2D side-scrolling dark fantasy game, stylized hand-painted, pure side view, readable silhouettes. Palette: cold greys, faded black, dark mineral brown, worn gold, pale teal crystal light. 4 items: a crystal coffin standing upright in a stone niche with a blurred human silhouette inside (no face), the same coffin cracked, a stone lectern with an engraved rune, a small offering bowl with dried flowers. Each item in its own 512x512 cell, left to right, no gaps (total 2048x512), resting on a ground line 40 px above the bottom edge (the hanging one touches the top edge). Flat solid magenta (#FF00FF) background. No text.
```

## 8. Itens

Os provisórios estão em `assets/sprites/world/cavernas/` (desenhados por mim): a arte final só troca o arquivo.

### 8.1 Garra (medalhão da habilidade): `garra_medalhao.png`

```
Round medallion icon for an ability in a dark fantasy game, 512x512: "THE CLAW", three deep diagonal claw marks of spectral teal light carved into a polished dark stone disc, with a thin worn-gold rim. Stylized hand-painted, readable at small size. Flat solid BLACK background. No text.
```

### 8.2 Fragmento da Chama II: `fragmento_chama_2.png`

```
Key item icon for a dark fantasy game, 512x512: "FRAGMENT OF THE WHITE FLAME", a jagged shard of pale teal crystal with a small WHITE-GOLD flame burning inside it, as if trapped. Soft glow, stylized hand-painted, readable at small size. Flat solid BLACK background. No text.
```

## 9. Visão das Cavernas (4 quadros): `assets/cutscenes/visao/visao_cavernas_*.png`

Mesmo jeito da visão das Ruínas: cada quadro é uma pintura que **cobre a tela** (sem magenta). Os nomes são os que
o jogo já procura; enquanto não existem, aparece o provisório. A partir do 2º, anexe o 1º para manter o estilo.

### 9.1 Quadro 1: `visao_cavernas_1_bancadas.png`

```
Painterly cinematic frame for a dark fantasy game, 1920x1080, dark and melancholic, muted cold palette lit by spectral teal crystal light, soft focus at the edges. No text, no logos.
An underground laboratory of Oracles in long robes, bent over stone workbenches, carefully drawing glowing threads of memory out of sleeping people and sealing them into small crystals. Quiet, clinical, sad.
```

### 9.2 Quadro 2: `visao_cavernas_2_pedra.png`

```
Painterly cinematic frame for a dark fantasy game, 1920x1080, dark and melancholic, muted cold palette lit by spectral teal crystal light, soft focus at the edges. No text, no logos.
Shelves upon shelves of small memory crystals, thousands of them, each with a faint scene trapped inside; a single Oracle's gloved hand placing one more on the shelf.
```

### 9.3 Quadro 3: `visao_cavernas_3_crescendo.png`

```
Painterly cinematic frame for a dark fantasy game, 1920x1080, dark and melancholic, muted cold palette lit by spectral teal crystal light, soft focus at the edges. No text, no logos.
The crystals have grown together into one huge living mass that fills the hall, swallowing the shelves and the benches; its teal core pulsing like a heart.
```

### 9.4 Quadro 4: `visao_cavernas_4_o_que_nao_para.png`

```
Painterly cinematic frame for a dark fantasy game, 1920x1080, dark and melancholic, muted cold palette lit by spectral teal crystal light, soft focus at the edges. No text, no logos.
One lone Oracle, alone in the dark at a bench, still cutting and storing memories, unable to stop, the crystal mass creeping over his shoulders.
```
