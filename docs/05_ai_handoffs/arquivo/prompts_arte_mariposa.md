# Prompts de Arte — Mariposa de Cinza

> **Status: integrado (14/12).** MA1–MA5 gerados; originais em `assets/source/mariposa_*.jpg`.

Prompts para gerar no ChatGPT ou no Gemini a arte do inimigo voador das Ruínas Cinzentas
(`scenes/enemy/enemy_moth.tscn`). Hoje ela é um placeholder de polígonos (`enemy_moth_visuals.gd`).
Mesmo esquema do Oco (`prompts_arte_inimigo_basico.md`): cada bloco já vem **completo**, é só copiar e
colar; numa conversa só; anexe a referência (MA1) em todos os pedidos depois dela.

## O conceito
**Mariposa de Cinza**: inseto do tamanho de um gato, nascido das cinzas dos braseiros apagados das
Ruínas. Asas largas cor de cinza com **pintas de brasa** quase apagadas, corpo escuro e peludo,
olhos claros. É atraída pela luz do eco do Vagante — por isso mergulha nele.

No jogo (≈ 40 px de largura com as asas abertas):
- **Flutuando:** bate as asas devagar, sobe e desce em onda.
- **Aviso:** **ergue e abre as asas** e se encolhe para trás (é o sinal: "vai mergulhar"). Sem brilho.
- **Mergulho:** asas **fechadas para trás**, corpo esticado como uma flecha, em linha reta.
- **Recuperação:** asas caídas, meio tonta, um instante parada.

## Regras técnicas
- Vista **de perfil**, olhando para a **direita** (o Godot espelha).
- Quadros 512 × 512, tiras da esquerda para a direita, **mesmo tamanho do inseto em todos os quadros**,
  corpo no **centro** de cada quadro (ela voa: não há "chão").
- Fundo magenta liso `#FF00FF`.

---

### MA1. Folha de referência (FAÇA PRIMEIRO)
```
STYLE GUIDE — "Ecos do Abismo", a 2D side-scrolling dark fantasy metroidvania.
Mood: ruin, melancholy, mystery, corrupted spirituality. NOT clean medieval fantasy, NOT cartoonish, NOT anime.
Rendering: stylized hand-painted 2D game art, crisp readable silhouette, soft cel-like shading, subtle texture, clean edges suitable for a game sprite. No photorealism, no 3D render look.
Palette (base): ash greys, faded black, aged off-white, dark mineral brown.
Accent: dull ember orange (#C8742F-ish) used ONLY for a few small spots on the wings, like smoldering embers in ash. Pale off-white eyes. No teal anywhere.
Lighting: neutral, even, from upper left. No dramatic background lighting.
Readability over detail. The silhouette must read clearly at small size in pure side view.

Create a 2D game character reference sheet of an enemy, "the Ash Moth": a cat-sized moth born from the ashes of extinguished braziers in ancient ruins.
Wings: broad, dusty ash-grey moth wings with soft scalloped edges, darker veins, and three or four small dull ember-orange spots like dying embers. Forewings larger than hindwings.
Body: dark, fuzzy, segmented body, short feathery antennae, two small pale off-white eyes. Thin dark legs tucked under the body.
Show the SAME creature three times, side by side, same scale:
1) pure side view facing RIGHT, wings half raised (hovering pose);
2) pure side view facing RIGHT, same pose, as a flat dark silhouette only (to check readability);
3) three-quarter view from above, wings spread.
Canvas 1536x512, creature about 300 px wide. Flat solid magenta (#FF00FF) background. No shadow, no text, no frame borders.
```
Salvar: `assets/source/mariposa_referencia_01.png`

### MA2. Flutuando (4 quadros, loop)
```
STYLE GUIDE — "Ecos do Abismo", a 2D side-scrolling dark fantasy metroidvania.
Mood: ruin, melancholy, mystery, corrupted spirituality. NOT clean medieval fantasy, NOT cartoonish, NOT anime.
Rendering: stylized hand-painted 2D game art, crisp readable silhouette, soft cel-like shading, subtle texture, clean edges suitable for a game sprite. No photorealism, no 3D render look.
Palette (base): ash greys, faded black, aged off-white, dark mineral brown.
Accent: dull ember orange (#C8742F-ish) used ONLY for a few small spots on the wings, like smoldering embers in ash. Pale off-white eyes. No teal anywhere.
Lighting: neutral, even, from upper left. No dramatic background lighting.
Readability over detail. The silhouette must read clearly at small size in pure side view.

Using the attached reference sheet (side view facing right), create a horizontal sprite strip of 4 frames of a slow HOVER wing-beat loop, pure side view facing RIGHT.
Frame 1: wings fully up. Frame 2: wings half down. Frame 3: wings fully down below the body. Frame 4: wings half up.
The body stays in the same place and angle in every frame; only the wings move. Same scale and colors in every frame.
Frames 512x512 each, left to right, no gaps (total 2048x512), body centered in each frame. Flat solid magenta (#FF00FF) background. No shadow, no text, no frame borders.
```
Salvar: `assets/source/mariposa_hover_tira.png`

### MA3. Aviso — recua antes do mergulho (3 quadros) ⭐ a mais importante
O jogador precisa ler "vai mergulhar em mim". A pose é que avisa, não a cor.
```
STYLE GUIDE — "Ecos do Abismo", a 2D side-scrolling dark fantasy metroidvania.
Mood: ruin, melancholy, mystery, corrupted spirituality. NOT clean medieval fantasy, NOT cartoonish, NOT anime.
Rendering: stylized hand-painted 2D game art, crisp readable silhouette, soft cel-like shading, subtle texture, clean edges suitable for a game sprite. No photorealism, no 3D render look.
Palette (base): ash greys, faded black, aged off-white, dark mineral brown.
Accent: dull ember orange (#C8742F-ish) used ONLY for a few small spots on the wings, like smoldering embers in ash. Pale off-white eyes. No teal anywhere.
Lighting: neutral, even, from upper left. No dramatic background lighting.
Readability over detail. The silhouette must read clearly at small size in pure side view.

Using the attached reference sheet, create a horizontal sprite strip of 3 frames of a WARNING pose before a dive attack, pure side view facing RIGHT.
Frame 1: wings rising, body starting to pull back.
Frame 2: wings raised HIGH and spread wide above the body, body curled back and tilted up, antennae pointing forward at the target.
Frame 3: same as frame 2 but slightly more tense, wing tips trembling.
No glow, no color change: the pose alone is the warning. Same scale and colors in every frame.
Frames 512x512 each, left to right, no gaps (total 1536x512), body centered in each frame. Flat solid magenta (#FF00FF) background. No shadow, no text, no frame borders.
```
Salvar: `assets/source/mariposa_aviso_tira.png`

### MA4. Mergulho (2 quadros, loop)
O jogo gira o sprite na direção do mergulho; desenhe apontando **reto para a direita**.
```
STYLE GUIDE — "Ecos do Abismo", a 2D side-scrolling dark fantasy metroidvania.
Mood: ruin, melancholy, mystery, corrupted spirituality. NOT clean medieval fantasy, NOT cartoonish, NOT anime.
Rendering: stylized hand-painted 2D game art, crisp readable silhouette, soft cel-like shading, subtle texture, clean edges suitable for a game sprite. No photorealism, no 3D render look.
Palette (base): ash greys, faded black, aged off-white, dark mineral brown.
Accent: dull ember orange (#C8742F-ish) used ONLY for a few small spots on the wings, like smoldering embers in ash. Pale off-white eyes. No teal anywhere.
Lighting: neutral, even, from upper left. No dramatic background lighting.
Readability over detail. The silhouette must read clearly at small size in pure side view.

Using the attached reference sheet, create a horizontal sprite strip of 2 frames of a fast straight DIVE, the moth flying horizontally to the RIGHT like an arrow.
Wings folded back tight along the body, body stretched forward, legs tucked, antennae swept back. A few ash flakes trailing behind.
Frame 2 is the same with the wings fluttering very slightly.
Frames 512x512 each, left to right, no gaps (total 1024x512), body centered in each frame. Flat solid magenta (#FF00FF) background. No shadow, no text, no frame borders.
```
Salvar: `assets/source/mariposa_mergulho_tira.png`

### MA5. Tonta, dano e morte (5 quadros)
```
STYLE GUIDE — "Ecos do Abismo", a 2D side-scrolling dark fantasy metroidvania.
Mood: ruin, melancholy, mystery, corrupted spirituality. NOT clean medieval fantasy, NOT cartoonish, NOT anime.
Rendering: stylized hand-painted 2D game art, crisp readable silhouette, soft cel-like shading, subtle texture, clean edges suitable for a game sprite. No photorealism, no 3D render look.
Palette (base): ash greys, faded black, aged off-white, dark mineral brown.
Accent: dull ember orange (#C8742F-ish) used ONLY for a few small spots on the wings, like smoldering embers in ash. Pale off-white eyes. No teal anywhere.
Lighting: neutral, even, from upper left. No dramatic background lighting.
Readability over detail. The silhouette must read clearly at small size in pure side view.

Using the attached reference sheet, create a horizontal sprite strip of 5 frames, pure side view facing RIGHT:
Frame 1 (dazed after missing): wings drooping down, body tilted, antennae limp.
Frame 2 (hurt): body jolted backward, wings flung open, ash flakes bursting off the wings.
Frame 3 (death start): wings crumpling, body falling, ember spots going dark.
Frame 4 (death): wings breaking apart into ash flakes.
Frame 5 (death end): only a small cloud of drifting grey ash flakes.
Same scale and colors. Frames 512x512 each, left to right, no gaps (total 2560x512), body centered in each frame. Flat solid magenta (#FF00FF) background. No shadow, no text, no frame borders.
```
Salvar: `assets/source/mariposa_dano_morte_tira.png`

---

## Integração (agente de código)
- Recorte como o Oco (fundo magenta, destaque laranja), folha `assets/sprites/enemy/mariposa_sheet.png`.
- Trocar o `_draw` do `EnemyMothVisuals` por `Sprite2D` + `AnimationPlayer`: `hover`, `windup`, `dive`
  (sprite girado para `dive_direction`), `recover`, `hurt`, `death`. Hurtbox 34×24, corpo ~40 px.
