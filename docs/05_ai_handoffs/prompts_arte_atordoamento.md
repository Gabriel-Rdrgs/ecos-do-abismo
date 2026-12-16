# Prompts de arte: atordoamento dos inimigos (postura quebrada)

**Status:** pendente. Hoje o jogo mostra o atordoamento com o que já existe:
- pose de recuperação (Oco, Mariposa) ou de "recupera do corte ascendente" (Guardião);
- corpo dourado, a barrinha de postura branco-dourada pulsando e três faíscas girando sobre a cabeça.

As tiras abaixo substituem a pose. O dourado e as faíscas continuam, feitos em código.

**Como a animação será usada (igual para os três):**
- quadros 1–2 tocam **uma vez** quando a postura quebra (o tranco);
- quadros 3–4 ficam **em laço** enquanto ele está atordoado (1,5 s; no Guardião, 1 s);
- no fim, ele volta direto para a pose normal, sem quadro de "levantar".

**Regras comuns:**
- só o personagem, sem estrelas, faíscas ou passarinhos: o efeito de tontura é desenhado pelo jogo;
- mesma escala e mesmo chão das tiras antigas; por isso anexe a referência e uma tira já usada;
- fundo magenta liso.

Depois de gerar, salve em `assets/source/` com os nomes abaixo e me avise: eu corto e ponho na folha de cada inimigo.

---

## 1. Oco Cinzento: `oco_atordoado_tira.png`

Anexe `assets/source/oco_referencia_01.jpg` e `assets/source/oco_hurt_tira.jpg` (escala e traço).

```
STYLE GUIDE — "Ecos do Abismo", a 2D side-scrolling dark fantasy metroidvania.
Mood: ruin, melancholy, mystery, corrupted spirituality. NOT clean medieval fantasy, NOT cartoonish, NOT anime.
Rendering: stylized hand-painted 2D game art, crisp readable silhouette, soft cel-like shading, subtle texture, clean edges suitable for a game sprite. No photorealism, no 3D render look.
Palette (base): cold greys, faded black, aged off-white, worn gold, dark mineral brown.
Accent: dim ember-orange glow in the eyes and chest crack (as in the reference).
Lighting: neutral, even, from upper left.
Readability over detail. The silhouette must read clearly at small size in pure side view.

Using the attached character reference and the attached hurt strip (same character, same scale, same ground line), create a horizontal sprite strip of 4 frames of this hollow armored husk being STAGGERED (its guard broken), pure side view facing RIGHT.
Frame 1: the guard breaks: the body jolts backward, head snapping back, sword arm flung out to the side and down, one foot sliding back.
Frame 2: the husk slumps forward, off balance, knees buckling, shoulders dropped, sword hanging loosely from the hand with its tip touching the ground, head hanging low.
Frame 3: dazed: still slumped and bent at the waist, swaying slightly to the left, the eye glow dimmed to a faint flicker.
Frame 4: dazed: the same slumped pose swaying slightly to the right (frames 3 and 4 will loop back and forth).
Frames 512x512 each, left to right, no gaps (total 2048x512). Same character scale as the attached strip; the feet on the same ground line in every frame. No stars, sparks, dizzy symbols or motion lines (the game draws its own). Flat solid magenta (#FF00FF) background. No ground shadow, no text, no frame borders.
```

---

## 2. Mariposa de Cinza: `mariposa_atordoada_tira.png`

Anexe `assets/source/mariposa_referencia_01.jpg` e `assets/source/mariposa_hover_tira.jpg`.

```
STYLE GUIDE — "Ecos do Abismo", a 2D side-scrolling dark fantasy metroidvania.
Mood: ruin, melancholy, mystery, corrupted spirituality. NOT cartoonish, NOT anime.
Rendering: stylized hand-painted 2D game art, crisp readable silhouette, soft cel-like shading, subtle texture, clean edges suitable for a game sprite. No photorealism, no 3D render look.
Palette: ash greys, faded black, dusty brown, aged off-white; the same accents as the reference.
Lighting: neutral, even, from upper left. Readability over detail.

Using the attached creature reference and the attached hover strip (same creature, same scale), create a horizontal sprite strip of 4 frames of this ash moth being STUNNED in mid-air, pure side view facing RIGHT.
Frame 1: the hit lands: the body tilts backward, wings thrown wide open and bent back, legs curled, a puff of grey ash dust shaken off the wings.
Frame 2: the moth sags: the body tips nose-down, wings half closed and drooping, flapping out of rhythm.
Frame 3: dazed hover: body hanging slightly tilted, wings drooping low and limp, antennae bent.
Frame 4: dazed hover: almost the same, wings a little higher, a weak flap (frames 3 and 4 will loop).
Frames 512x512 each, left to right, no gaps (total 2048x512). Same creature scale as the attached strip, centered in each frame at the same height. No stars, sparks, dizzy symbols or motion lines (the game draws its own). Flat solid magenta (#FF00FF) background. No shadow, no text, no frame borders.
```

---

## 3. Guardião das Sombras: `guardiao_atordoado_tira.jpg`

Anexe `assets/source/guardiao_referencia_01.jpg` e `assets/source/guardiao_dano_tira.jpg`.

```
STYLE GUIDE — "Ecos do Abismo", a 2D side-scrolling dark fantasy metroidvania (boss sprite).
Mood: ruin, melancholy, mystery, corrupted spirituality. NOT clean medieval fantasy, NOT cartoonish, NOT anime.
Rendering: stylized hand-painted 2D game art, crisp readable silhouette, soft cel-like shading, subtle texture, clean edges suitable for a game sprite. No photorealism, no 3D render look.
Palette (base): cold greys, faded black, aged off-white, worn gold, dark mineral brown. Accent: faint teal glow in the helm's eye slit.
Lighting: neutral, even, from upper left. Readability over detail.

THE CHARACTER (keep identical in every image): "the Shadow Warden", the echo of an ancient guardian of the Colossi. A tall, broad knight about 1.5 times the height of a man, in heavy weathered plate armor of ash-grey steel with worn gold trim, a tall closed helm with a single narrow horizontal eye slit (faint teal glow inside), a torn dark hooded mantle over the shoulders whose ragged ends dissolve into wisps of black smoke, and long tattered cloth hanging from the belt. Weapon: a long two-handed GLAIVE (a heavy curved single-edged blade on a pole as tall as he is), the blade old and chipped.

Using the attached reference and the attached hurt strip, create a horizontal sprite strip of 4 frames of the Warden being STAGGERED (his posture broken), pure side view facing RIGHT.
Frame 1: the guard breaks: the whole body recoils backward, helm thrown back, the glaive knocked out wide to the side, one foot stepping back heavily, smoke bursting from the mantle.
Frame 2: he sags: hunched forward, one knee bending, the glaive planted blade-down into the ground in front of him and held with one hand to keep from falling.
Frame 3: dazed: leaning on the planted glaive, head lowered, the eye slit glow dim, the smoke of the mantle drifting down.
Frame 4: dazed: the same pose, the body sinking a little lower on the glaive (frames 3 and 4 will loop).
FRAME RULES: every frame is 512x512 (strip total 2048x512), left to right with no gaps. Same scale as the attached strip (the knight is about 280 px tall standing). The feet stand on the SAME ground line in every frame: 40 px above the bottom edge. The hips stay horizontally centered. The glaive must stay fully inside the frame. No stars, sparks, dizzy symbols or motion lines. Flat solid magenta (#FF00FF) background. No ground shadow, no text, no frame borders.
```
