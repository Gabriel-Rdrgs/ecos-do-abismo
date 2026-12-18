# Cavernas de Cristal — o que falta gerar (18/12)

Só os prompts das imagens que **ainda não chegaram**, copiados dos três documentos de prompts (o texto é o mesmo).
Já chegou e está no jogo (ou salvo): T0, T1, T3, T4, as 6 camadas do fundo, D1–D10, I1, I2, V1–V3 e as duas amostras
de rocha.

**Como usar:** um prompt = uma imagem. Copie o bloco inteiro e cole. Se o gerador errar o tamanho, o número de
quadros ou a forma, gere de novo numa conversa nova. Salve em `assets/source/cavernas/` com o nome indicado e me
mande: cada imagem entra sozinha, e o que faltar continua com o desenho provisório.

## Lista (marque conforme for gerando)

| Prioridade | O quê | Quantas imagens |
|---|---|---|
| 1 | Inimigos comuns: Golem de Cristal, Eco Retido, Prisma Vigia (referência + tiras) | 11 + 8 + 7 |
| 2 | Lapidário (mini-chefe da Mina) | 17 |
| 3 | Cristal Vivo (chefe): a mão, o corpo e o núcleo | 5 + 6 |
| 4 | Lâminas Gêmeas: referência, ícone e as lâminas no túmulo | 3 |
| 5 | V4, o último quadro da visão | 1 |
| opcional | T2, variações do terreno (mais variedade no chão, teto e paredes) | 1 |
| depois da Vila | O Eco-Vagante com as lâminas (B1–B10): espere eu avisar | — |

---

## 1. Inimigos e chefes

**Ordem para cada personagem:** primeiro a **referência** (uma imagem parada, que fixa o visual); em cada tira,
**anexe a referência** e, a partir da 2ª, uma tira já aprovada do mesmo personagem (para manter a escala).

**Regras comuns:** teal = golpe **aparável**; laranja = golpe **não aparável**; fundo magenta liso (#FF00FF); quadros
de 512 × 512 sem espaço entre eles; pés sempre na mesma linha de chão; nada de efeito desenhado (faíscas, rastros,
estrelas): o jogo desenha os efeitos.

### Golem de Cristal

#### 1.0 Referência: `golem_referencia.png`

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

#### 1.1 Parado, respirando: `golem_idle_tira.png`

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

#### 1.2 Andando devagar: `golem_walk_tira.png`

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

#### 1.3 Virando (é lento: o player passa por trás): `golem_turn_tira.png`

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

#### 1.4 Aviso do golpe (0,12 s: tem de ser muito visível): `golem_windup_tira.png`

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

#### 1.5 A pancada no chão: `golem_slam_tira.png`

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

#### 1.6 Preso: costas expostas: `golem_stuck_tira.png`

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

#### 1.7 Sacode as costas (resposta aos pogos): `golem_shake_tira.png`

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

#### 1.8 Levou golpe: `golem_hurt_tira.png`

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

#### 1.9 Postura quebrada (atordoado): `golem_stun_tira.png`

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

#### 1.10 Morte: `golem_death_tira.png`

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

### Eco Retido

O corte falso (o eco) **não precisa de tira**: o jogo desenha a tira do corte de novo, mais transparente e com contorno teal. O "aparecer" é a tira do "sumir" de trás para a frente.

#### 2.0 Referência: `eco_retido_referencia.png`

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

#### 2.1 Flutuando: `eco_retido_float_tira.png`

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

#### 2.2 Aviso do corte (0,4 s): `eco_retido_windup_tira.png`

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

#### 2.3 O corte: `eco_retido_cut_tira.png`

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

#### 2.4 Sumindo (o jogo toca ao contrário para aparecer): `eco_retido_fade_tira.png`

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

#### 2.5 Levou golpe: `eco_retido_hurt_tira.png`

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

#### 2.6 Atordoado (depois do parry no corte verdadeiro): `eco_retido_stun_tira.png`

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

#### 2.7 Morte: `eco_retido_death_tira.png`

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

### Prisma Vigia

O feixe é desenhado pelo jogo: **não peça o raio** nas tiras. O Prisma não tem postura, por isso não tem tira de atordoado.

#### 3.0 Referência: `prisma_referencia.png`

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

#### 3.1 Parado: `prisma_idle_tira.png`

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

#### 3.2 Carregando o feixe (0,8 s): `prisma_charge_tira.png`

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

#### 3.3 Atirando: `prisma_fire_tira.png`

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

#### 3.4 Pulso de perto: `prisma_pulse_tira.png`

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

#### 3.5 Levou golpe: `prisma_hurt_tira.png`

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

#### 3.6 Quebra (morte): `prisma_break_tira.png`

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

### Lapidário (mini-chefe)

#### 4.0 Referência: `lapidario_referencia.png`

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

#### 4.1 Em guarda: `lapidario_idle_tira.png`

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

#### 4.2 Andando: `lapidario_walk_tira.png`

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

#### 4.3 Aviso dos cortes: `lapidario_cut_windup_tira.png`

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

#### 4.4 Corte rápido com a lâmina da frente: `lapidario_cut_a_tira.png`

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

#### 4.5 Corte rápido com a lâmina de trás: `lapidario_cut_b_tira.png`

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

#### 4.6 4º corte, mais pesado: `lapidario_cut_final_tira.png`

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

#### 4.7 Aviso da estocada (NÃO aparável): `lapidario_thrust_windup_tira.png`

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

#### 4.8 A estocada longa: `lapidario_thrust_tira.png`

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

#### 4.9 Exposto depois da estocada (REFAZER): `lapidario_exposed_tira.png`

2 quadros, no jogo: **laço (0,8 s)**. Anexe `lapidario_referencia.png` + `lapidario_thrust_tira.png`.
A 1ª versão saiu igual à pose parada: "de costas" e "virado para a direita" se contradiziam numa vista de lado.
No jogo ele passou pelo player na estocada e ainda olha para a frente: o player está ATRÁS dele (à esquerda).
A pose tem de gritar "aberto": corpo esticado e curvado para a frente, lâminas caídas, costas largas à mostra.

```
STYLE GUIDE — "Ecos do Abismo", a 2D side-scrolling dark fantasy metroidvania.
Mood: ruin, melancholy, mystery, corrupted spirituality. NOT clean medieval fantasy, NOT cartoonish, NOT anime.
Rendering: stylized hand-painted 2D game art, crisp readable silhouette, soft cel-like shading, subtle texture, clean edges suitable for a game sprite. No photorealism, no 3D render look.
Palette (base): cold greys, faded black, aged off-white, worn gold, dark mineral brown.
Accents: spectral teal for echoes and crystal light; igneous orange ONLY for attacks that cannot be parried.
Lighting: neutral, even, from upper left.
Readability over detail. The silhouette must read clearly at small size in pure side view.

THE CHARACTER (keep identical in every image): "the Lapidary", an old Oracle who cut memories out of people with two blades, the way someone cuts a gem. Tall and THIN, a long workshop robe in dark mineral brown with the sleeves tied back, a leather apron, a jeweler's LENS (loupe) strapped over one eye glinting worn gold, grey skin, a calm and precise posture. He holds TWO SHORT CRYSTAL BLADES of pale teal, one in each hand.

Using the attached images (same character, same scale, same ground line as the reference; the thrust strip shows the lunge he has just finished), create a horizontal sprite strip of 2 frames, side view, his body still pointing RIGHT.
The moment: he has just lunged PAST his enemy, who is now BEHIND him on the left. He is OVEREXTENDED and VULNERABLE, and the pose must read that way at a glance, clearly different from his calm guard stance:
- deep forward lunge: right (front) knee bent, left (back) leg stretched far behind, his weight thrown forward;
- torso bent forward and low, almost horizontal, so his wide BACK and the back of his robe face up and toward the left (toward the enemy);
- turn his upper body slightly AWAY from the viewer (three-quarter back view of the torso), so we see the shoulder blades, the apron straps crossing his back and the back of his head, not his chest or face; the loupe is hidden;
- both arms hanging down in front of him, the two crystal blades pointing at the ground, their glow dim (no orange, no teal flare);
- head bowed, white hair falling forward, catching his breath.
Frame 1: as described.
Frame 2: the same pose, his back rising a little with a breath (loops with frame 1); feet do not move.
FRAME RULES: exactly 2 frames, each 512x512 (strip total 1024x512), left to right with no gaps and no borders. Same scale as the reference (about 330 px tall when standing; lower here because he is bent). His feet stand on the SAME ground line in every frame, 40 px above the bottom edge, and his hips stay horizontally centered. Flat solid magenta (#FF00FF) background. No ground shadow, no text, no frame numbers, no motion lines, no sparks or effects (the game draws its own).
```

#### 4.10 X segurado (aparável): `lapidario_x_hold_tira.png`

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

#### 4.11 O X solta: `lapidario_x_cut_tira.png`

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

#### 4.12 Corta o teto (as lascas caem): `lapidario_carve_tira.png`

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

#### 4.13 Pulo para trás: `lapidario_backstep_tira.png`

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

#### 4.14 Levou golpe: `lapidario_hurt_tira.png`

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

#### 4.15 Atordoado: `lapidario_stun_tira.png`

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

#### 4.16 Morte: `lapidario_death_tira.png`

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

### Cristal Vivo: a mão

#### 5.0 Referência: `cristal_vivo_mao_referencia.png`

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

#### 5.1 Seguindo o player: `cristal_vivo_mao_hover_tira.png`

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

#### 5.2 Aviso (0,15 s): `cristal_vivo_mao_warn_tira.png`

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

#### 5.3 A pancada: `cristal_vivo_mao_slam_tira.png`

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

#### 5.4 Presa no chão (dá para bater nela): `cristal_vivo_mao_stuck_tira.png`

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

### Cristal Vivo: corpo e núcleo

O corpo é uma imagem grande e parada atrás da arena (o jogo faz ele pulsar e rachar). O núcleo vai por cima, no
buraco do meio. O **reflexo do Vagante** não precisa de arte nova: o jogo usa a folha do Eco-Vagante com um brilho de
cristal por cima.

#### 6.1 Corpo (inteiro): `cristal_vivo_corpo.png`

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

#### 6.2 Corpo (fase 2): `cristal_vivo_corpo_rachado.png`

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

#### 6.3 Corpo (vencido): `cristal_vivo_corpo_quebrado.png`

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

#### 6.4 Núcleo (fechado): `cristal_vivo_nucleo_fechado.png`

Gere esta primeiro do núcleo.

```
STYLE GUIDE — "Ecos do Abismo", a 2D side-scrolling dark fantasy metroidvania.
Mood: ruin, melancholy, mystery, corrupted spirituality. NOT clean medieval fantasy, NOT cartoonish, NOT anime.
Rendering: stylized hand-painted 2D game art, crisp readable silhouette, soft cel-like shading, subtle texture, clean edges suitable for a game sprite. No photorealism, no 3D render look.
Palette (base): cold greys, faded black, aged off-white, worn gold, dark mineral brown.
Accents: spectral teal for echoes and crystal light; igneous orange ONLY for attacks that cannot be parried.
Lighting: neutral, even, from upper left.
Readability over detail. The silhouette must read clearly at small size in pure side view.

A round core of spectral TEAL light, like a heart of glass with faint memories swirling inside, about 200 px wide, centered. CLOSED: the core is dim, covered by curved plates of crystal that close over it like an eyelid. Image 512x512. Flat solid BLACK background (it will be added as light). No text.
```

#### 6.5 Núcleo (aberto): `cristal_vivo_nucleo_aberto.png`

Anexe `cristal_vivo_nucleo_fechado.png` (mesmo tamanho).

```
STYLE GUIDE — "Ecos do Abismo", a 2D side-scrolling dark fantasy metroidvania.
Mood: ruin, melancholy, mystery, corrupted spirituality. NOT clean medieval fantasy, NOT cartoonish, NOT anime.
Rendering: stylized hand-painted 2D game art, crisp readable silhouette, soft cel-like shading, subtle texture, clean edges suitable for a game sprite. No photorealism, no 3D render look.
Palette (base): cold greys, faded black, aged off-white, worn gold, dark mineral brown.
Accents: spectral teal for echoes and crystal light; igneous orange ONLY for attacks that cannot be parried.
Lighting: neutral, even, from upper left.
Readability over detail. The silhouette must read clearly at small size in pure side view.

A round core of spectral TEAL light, like a heart of glass with faint memories swirling inside, about 200 px wide, centered. OPEN: the plates pulled back, the core bright and exposed. Image 512x512. Flat solid BLACK background (it will be added as light). No text.
```

#### 6.6 Núcleo (atordoado): `cristal_vivo_nucleo_atordoado.png`

Anexe `cristal_vivo_nucleo_fechado.png` (mesmo tamanho).

```
STYLE GUIDE — "Ecos do Abismo", a 2D side-scrolling dark fantasy metroidvania.
Mood: ruin, melancholy, mystery, corrupted spirituality. NOT clean medieval fantasy, NOT cartoonish, NOT anime.
Rendering: stylized hand-painted 2D game art, crisp readable silhouette, soft cel-like shading, subtle texture, clean edges suitable for a game sprite. No photorealism, no 3D render look.
Palette (base): cold greys, faded black, aged off-white, worn gold, dark mineral brown.
Accents: spectral teal for echoes and crystal light; igneous orange ONLY for attacks that cannot be parried.
Lighting: neutral, even, from upper left.
Readability over detail. The silhouette must read clearly at small size in pure side view.

A round core of spectral TEAL light, like a heart of glass with faint memories swirling inside, about 200 px wide, centered. STUNNED: the plates open, the core flickering with a white-gold glow. Image 512x512. Flat solid BLACK background (it will be added as light). No text.
```

---

## 2. Lâminas Gêmeas (a arma)

Comece pela A1: as outras duas anexam ela.

#### A1 Folha de referência: `laminas_gemeas_referencia.png`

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

#### A2 Ícone (Inventário e tela de nova arma): `laminas_gemeas_icone.png`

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

#### A3 As lâminas deitadas no túmulo: `laminas_gemeas_no_tumulo.png`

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

## 3. Visão: o último quadro

Anexe os quadros 1 a 3 (`assets/source/cavernas/visao_cavernas_1_bancadas.jpg`, `_2_pedra`, `_3_crescendo`) para manter o estilo.

#### V4 Visão, quadro 4: `visao_cavernas_4_o_que_nao_para.png`

```
STYLE GUIDE — "Ecos do Abismo", a 2D side-scrolling dark fantasy metroidvania. Area: THE CRYSTAL CAVES, natural caves and old mines under the world, where an order of Oracles once cut memories out of people and turned them into crystal.
Mood: fascination and unease: everything glows beautifully, and everything that glows was taken from someone. Ruin, melancholy, mystery. NOT clean medieval fantasy, NOT cartoonish, NOT anime.
Rendering: stylized hand-painted 2D game art, soft cel-like shading, subtle texture, clean readable shapes, thin dark outline on the edges that touch the air. No photorealism, no 3D render look.
Palette (base): cold greys, faded black, dark mineral brown, aged off-white. Accent: pale spectral TEAL in the crystals (the light of the area). Igneous orange only for danger. Gold only as worn metal fittings.
Lighting: dim, cold; the light comes from the crystals (teal), from the lower parts of the image, never a sunlit look.

Painterly cinematic frame, 1920x1080, soft focus at the edges, lit by spectral teal crystal light. One lone Oracle, alone in the dark at a bench, still cutting and storing memories, unable to stop, the crystal mass creeping over his shoulders. No text, no logos.
```

---

## 4. Opcional: T2, variações do terreno

#### T2 Variações (chão, teto, paredes e miolo): `cavernas_terreno_02.png`

Anexe, nesta ordem: 1) `assets/source/moldes/cavernas/molde_cavernas_terreno_02.png` 2) `assets/source/cavernas/cavernas_material_amostra.jpg` 3) `assets/source/cavernas/cavernas_terreno_01.jpg` (o T1 que já entrou).

```
STYLE GUIDE — "Ecos do Abismo", a 2D side-scrolling dark fantasy metroidvania. Area: THE CRYSTAL CAVES, natural caves and old mines under the world, where an order of Oracles once cut memories out of people and turned them into crystal.
Mood: fascination and unease: everything glows beautifully, and everything that glows was taken from someone. Ruin, melancholy, mystery. NOT clean medieval fantasy, NOT cartoonish, NOT anime.
Rendering: stylized hand-painted 2D game art, soft cel-like shading, subtle texture, clean readable shapes, thin dark outline on the edges that touch the air. No photorealism, no 3D render look.
Palette (base): cold greys, faded black, dark mineral brown, aged off-white. Accent: pale spectral TEAL in the crystals (the light of the area). Igneous orange only for danger. Gold only as worn metal fittings.
Lighting: dim, cold; the light comes from the crystals (teal), from the lower parts of the image, never a sunlit look.

THE MATERIAL — NATURAL CAVE ROCK (not a building): no bricks, no blocks, no mortar lines, no carved or cut stone, no straight edges.
- FLOORS (the top of a shape, where the character walks): packed dark earth and flat worn rock with small pebbles and a few thin teal crystal veins; a slightly lighter walking surface, kept FLAT.
- WALLS (the sides of a shape): rough cold-grey rock in uneven natural layers (strata), cracks, mineral-brown stains, small crystal buds growing in the cracks.
- CEILINGS (the bottom of a shape, with air below): darker rock with small drip stones (short stalactites) that stay INSIDE the grey area.
- The INSIDE of big shapes: dark rock fading toward faded black, low detail.

TEMPLATE RULES: the FIRST attached image is a template: GREY = solid rock, MAGENTA = empty air. Paint the rock over EVERY grey area following its outline EXACTLY. The outline is already irregular on purpose: do NOT straighten it, do NOT add, remove or move rock, do NOT paint anything on the magenta. The result must have exactly the same size as the template and the magenta must stay flat solid magenta (#FF00FF) in exactly the same places. No grid lines, no text, no shadow or glow on the magenta.
The SECOND attached image is the material sample and the THIRD is an approved painted template: match them exactly in rock, colors and brushwork, but vary the details (different cracks, pebbles and crystal buds) so the repeated pieces do not look identical. This is a TILESET SHEET, not a scene: the game cuts it into 128x128 pieces, so every grey shape must stay exactly where it is, even if the picture as a whole does not look like a natural cave. Image size 1536x1024.
```

**Dica (aprendida no T1):** se a IA desenhar uma cena nova em vez de pintar o molde, use o modo de **editar imagem**
sobre o próprio molde e confira lado a lado antes de salvar. Peças que não batem com o molde eu descarto; o resto entra.
