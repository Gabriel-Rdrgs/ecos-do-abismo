# Prompts de Arte — Guardião das Sombras (chefe das Ruínas Cinzentas)

> **Status: arte gerada e integrada (15/12/2026)** — `scenes/enemy/boss_guardiao.tscn`. Falta só a G3b (2ª metade do
> andar): o jogo toca a 1ª metade em laço. Se gerar a G3b depois, salve em `assets/source/guardiao_andar_b_tira.jpg` e
> peça ao agente de código para juntá-la à linha `walk` da folha.

## O conceito
**Guardião das Sombras**: o eco de um guardião dos Colossos que continua de vigia na arena, séculos depois de tudo ruir.
Cavaleiro alto (~1,5× o Vagante), armadura cinza de aço gasto com filetes de ouro velho, elmo fechado com **uma fenda
de olho com brilho teal fraco** (ele é um eco, como o Vagante), manto rasgado que **se desfaz em fumaça preta** nas pontas, e
uma **glaive** (lâmina curva pesada numa haste do tamanho dele). A silhueta (elmo alto, ombros largos, glaive comprida)
precisa ser reconhecível só pelo contorno.

## Como a luta deve ser (o que a arte precisa mostrar)
Primeiro chefe do jogo: **ensina, não pune**. Avisos longos, janelas de castigo largas, só um golpe novo na fase 2.
**Toda ação tem uma pose de aviso própria**: dá para saber o golpe só pela silhueta, sem cor e sem som
(o som e a fumaça só reforçam). Meta: ~2 minutos numa primeira tentativa com o Vagante nível 1–3.

| Golpe | Fase | Aviso (o que o jogador vê) | Duração do aviso | Como escapar | Castigo |
|---|---|---|---|---|---|
| **Golpe largo** (varre o chão à frente) | 1 e 2 | Ergue a glaive **sobre o ombro de trás**, tronco torcido para trás | 0,8 s (fase 2: 0,6 s) | Pular por cima ou dash para trás | A lâmina **crava no chão**: ~1 s parado |
| **Investida** (atravessa a arena com o ombro) | 1 e 2 | **Agacha baixo**, ombro à frente, glaive arrastada atrás, fumaça junta nos pés | 0,9 s | Dash através dele (i-frames) ou subir numa laje | Freia derrapando e fica de costas |
| **Corte ascendente** (anti-pogo: varre o ar acima da cabeça) | 1 e 2 | **Olha para cima** e afunda o corpo, glaive baixa atrás do quadril | 0,6 s | Sair de cima dele para o lado | Glaive no alto, guarda aberta |
| **Combo de dois** (golpe largo + revés) | só 2 | O mesmo aviso do golpe largo; o revés vem logo depois, do outro lado | — | Recuar depois do 1º, ou pular os dois | Depois do revés, mais tempo parado |
| **Passo de sombra** (some e reaparece atrás do player) | só 2 | **Afunda numa poça de sombra**; a poça aparece **antes** onde ele vai sair | 0,7 s até sair | Virar e se afastar da poça | Sai devagar (0,5 s) |

**Regra anti-pogo (o golpe para cima):** se o player quicar na cabeça dele **2 vezes em 2 s** ou ficar **acima dele por 0,6 s**,
o próximo golpe é o corte ascendente. O pogo continua valendo (1 ou 2 quiques por janela), só não dá para ficar em cima
para sempre. O aviso é o mais claro de todos: ele **olha para você** lá em cima.

**Duas fases:** com 50% da vida ele **ajoelha**, a armadura racha, a sombra explode para fora e ele levanta mais rápido
(animação própria, invulnerável durante ela: o jogador entende que algo mudou). Na fase 2, as animações são as mesmas,
tocadas um pouco mais rápido, com o jogo pondo rachaduras teal e fumaça por código (não precisa gerar tudo de novo).

## Por que tantos quadros e como ficam fluidos
O Oco tem 2–6 quadros por animação; o Guardião tem **4–10**, divididos em tiras de no máximo 5 (as IAs de imagem erram
mais em tiras longas). Para a animação ficar fluida e legível:
- **Antecipação longa, golpe curto, recuperação longa**: os quadros de aviso seguram a pose (o jogo repete o último quadro de
  aviso pelo tempo da tabela); o golpe tem 1 quadro de "borrão" (smear) da lâmina; a recuperação volta devagar.
- **Mesma linha de chão e mesma escala em todos os quadros** (escrito em todo prompt): é o que impede o personagem de
  "tremer" entre quadros.
- **Uma conversa só**, anexando a referência (G1) **e a tira anterior do mesmo golpe** em cada pedido: a tira "golpe"
  continua exatamente da última pose da tira "aviso".
- O que a IA não fizer bem, o código completa: tremor no aviso, rastro da lâmina, poeira, fumaça, piscar no dano.
- Se a IA não conseguir a largura pedida, aceite a mesma tira menor: o recorte acerta a escala de cada tira.

Gere **na ordem** (G1 primeiro; depois a tira de aviso antes da de golpe). Todos os blocos já vêm completos: é só copiar e colar.

---

### G1. Folha de referência (FAÇA PRIMEIRO)
```
STYLE GUIDE — "Ecos do Abismo", a 2D side-scrolling dark fantasy metroidvania.
Mood: ruin, melancholy, mystery, corrupted spirituality. NOT clean medieval fantasy, NOT cartoonish, NOT anime.
Rendering: stylized hand-painted 2D game art, crisp readable silhouette, soft cel-like shading, subtle texture, clean edges suitable for a game sprite. No photorealism, no 3D render look.
Palette (base): ash greys, faded black, aged off-white, worn tarnished gold, dark mineral brown.
Accent: spectral teal (#4FB8B0-ish) used ONLY for the thin glow inside the helmet's eye slit. No other glow, no orange.
Lighting: neutral, even, from upper left. No dramatic background lighting.
Readability over detail. The silhouette must read clearly at small size in pure side view.

THE CHARACTER (keep identical in every image): "the Shadow Warden", the echo of an ancient guardian of the Colossi. A tall, broad knight about 1.5 times the height of a man, in heavy weathered plate armor of ash-grey steel with worn gold trim, a tall closed helm with a single narrow horizontal eye slit (faint teal glow inside), a torn dark hooded mantle over the shoulders whose ragged ends dissolve into wisps of black smoke, and long tattered cloth hanging from the belt. Weapon: a long two-handed GLAIVE (a heavy curved single-edged blade on a pole as tall as he is), the blade old and chipped. The silhouette must be unmistakable: tall helm, wide shoulders with the mantle, long glaive.

FRAME RULES: pure side view facing RIGHT. Every frame is 512x512 (strip total 1536x512), placed left to right with no gaps. Same character scale in EVERY frame (the knight is about 280 px tall standing, leaving room above him for the raised glaive). The feet stand on the SAME ground line in every frame: 40 px above the bottom edge of the frame. The hips stay horizontally centered in each frame, except where the motion says otherwise. The glaive must stay fully inside the frame. Flat solid magenta (#FF00FF) background. No shadow on the ground, no text, no frame borders, no motion lines outside the character unless asked.

Create a character reference sheet of THE CHARACTER, 3 images side by side, same scale (this time each panel is 512x512, total 1536x512):
1) pure side view facing RIGHT, standing guard: glaive held upright in the right hand beside him, blade up, butt of the pole on the ground; mantle hanging, smoke wisps at its torn ends;
2) the same pose as a flat solid dark silhouette only (to check readability);
3) three-quarter front view of the same knight, to show the helm, the eye slit and the armor.
```
Salvar: `assets/source/guardiao_referencia_01.png`

### G2. Parado (5 quadros, loop)
Respiração pesada e o manto se mexendo: a vida da luta parada.
```
STYLE GUIDE — "Ecos do Abismo", a 2D side-scrolling dark fantasy metroidvania.
Mood: ruin, melancholy, mystery, corrupted spirituality. NOT clean medieval fantasy, NOT cartoonish, NOT anime.
Rendering: stylized hand-painted 2D game art, crisp readable silhouette, soft cel-like shading, subtle texture, clean edges suitable for a game sprite. No photorealism, no 3D render look.
Palette (base): ash greys, faded black, aged off-white, worn tarnished gold, dark mineral brown.
Accent: spectral teal (#4FB8B0-ish) used ONLY for the thin glow inside the helmet's eye slit. No other glow, no orange.
Lighting: neutral, even, from upper left. No dramatic background lighting.
Readability over detail. The silhouette must read clearly at small size in pure side view.

THE CHARACTER (keep identical in every image): "the Shadow Warden", the echo of an ancient guardian of the Colossi. A tall, broad knight about 1.5 times the height of a man, in heavy weathered plate armor of ash-grey steel with worn gold trim, a tall closed helm with a single narrow horizontal eye slit (faint teal glow inside), a torn dark hooded mantle over the shoulders whose ragged ends dissolve into wisps of black smoke, and long tattered cloth hanging from the belt. Weapon: a long two-handed GLAIVE (a heavy curved single-edged blade on a pole as tall as he is), the blade old and chipped. The silhouette must be unmistakable: tall helm, wide shoulders with the mantle, long glaive.

FRAME RULES: pure side view facing RIGHT. Every frame is 512x512 (strip total 2560x512), placed left to right with no gaps. Same character scale in EVERY frame (the knight is about 280 px tall standing, leaving room above him for the raised glaive). The feet stand on the SAME ground line in every frame: 40 px above the bottom edge of the frame. The hips stay horizontally centered in each frame, except where the motion says otherwise. The glaive must stay fully inside the frame. Flat solid magenta (#FF00FF) background. No shadow on the ground, no text, no frame borders, no motion lines outside the character unless asked.

Using the attached reference sheet, create a horizontal sprite strip of 5 frames of an IDLE loop.
Stance: combat-ready, knees slightly bent, glaive held diagonally in both hands in front of him, blade pointing forward and up.
Frame 1: neutral. Frame 2: shoulders rise slightly (breathing in). Frame 3: highest point, mantle ends drift up. Frame 4: shoulders lower. Frame 5: slightly below neutral, smoke wisps drift.
Only small movements: the feet do not move. Same scale and colors in every frame.
```
Salvar: `assets/source/guardiao_idle_tira.png`

### G3a. Andar — 1ª metade (4 quadros)
Passos lentos e pesados (ele anda devagar: o perigo é o golpe, não a perseguição).
```
STYLE GUIDE — "Ecos do Abismo", a 2D side-scrolling dark fantasy metroidvania.
Mood: ruin, melancholy, mystery, corrupted spirituality. NOT clean medieval fantasy, NOT cartoonish, NOT anime.
Rendering: stylized hand-painted 2D game art, crisp readable silhouette, soft cel-like shading, subtle texture, clean edges suitable for a game sprite. No photorealism, no 3D render look.
Palette (base): ash greys, faded black, aged off-white, worn tarnished gold, dark mineral brown.
Accent: spectral teal (#4FB8B0-ish) used ONLY for the thin glow inside the helmet's eye slit. No other glow, no orange.
Lighting: neutral, even, from upper left. No dramatic background lighting.
Readability over detail. The silhouette must read clearly at small size in pure side view.

THE CHARACTER (keep identical in every image): "the Shadow Warden", the echo of an ancient guardian of the Colossi. A tall, broad knight about 1.5 times the height of a man, in heavy weathered plate armor of ash-grey steel with worn gold trim, a tall closed helm with a single narrow horizontal eye slit (faint teal glow inside), a torn dark hooded mantle over the shoulders whose ragged ends dissolve into wisps of black smoke, and long tattered cloth hanging from the belt. Weapon: a long two-handed GLAIVE (a heavy curved single-edged blade on a pole as tall as he is), the blade old and chipped. The silhouette must be unmistakable: tall helm, wide shoulders with the mantle, long glaive.

FRAME RULES: pure side view facing RIGHT. Every frame is 512x512 (strip total 2048x512), placed left to right with no gaps. Same character scale in EVERY frame (the knight is about 280 px tall standing, leaving room above him for the raised glaive). The feet stand on the SAME ground line in every frame: 40 px above the bottom edge of the frame. The hips stay horizontally centered in each frame, except where the motion says otherwise. The glaive must stay fully inside the frame. Flat solid magenta (#FF00FF) background. No shadow on the ground, no text, no frame borders, no motion lines outside the character unless asked.

Using the attached reference sheet, create a horizontal sprite strip of 4 frames: the FIRST HALF of a slow, heavy WALK cycle to the right.
Glaive held diagonally in both hands as in the idle. Frame 1: right foot forward touching the ground (contact). Frame 2: weight lands on the right foot, body lowest (down). Frame 3: left leg passing under the body (passing). Frame 4: body highest, left foot reaching forward (up).
The mantle swings a little behind. Same scale and colors in every frame.
```
Salvar: `assets/source/guardiao_andar_a_tira.png`

### G3b. Andar — 2ª metade (4 quadros)
Anexe a G1 **e a G3a**.
```
STYLE GUIDE — "Ecos do Abismo", a 2D side-scrolling dark fantasy metroidvania.
Mood: ruin, melancholy, mystery, corrupted spirituality. NOT clean medieval fantasy, NOT cartoonish, NOT anime.
Rendering: stylized hand-painted 2D game art, crisp readable silhouette, soft cel-like shading, subtle texture, clean edges suitable for a game sprite. No photorealism, no 3D render look.
Palette (base): ash greys, faded black, aged off-white, worn tarnished gold, dark mineral brown.
Accent: spectral teal (#4FB8B0-ish) used ONLY for the thin glow inside the helmet's eye slit. No other glow, no orange.
Lighting: neutral, even, from upper left. No dramatic background lighting.
Readability over detail. The silhouette must read clearly at small size in pure side view.

THE CHARACTER (keep identical in every image): "the Shadow Warden", the echo of an ancient guardian of the Colossi. A tall, broad knight about 1.5 times the height of a man, in heavy weathered plate armor of ash-grey steel with worn gold trim, a tall closed helm with a single narrow horizontal eye slit (faint teal glow inside), a torn dark hooded mantle over the shoulders whose ragged ends dissolve into wisps of black smoke, and long tattered cloth hanging from the belt. Weapon: a long two-handed GLAIVE (a heavy curved single-edged blade on a pole as tall as he is), the blade old and chipped. The silhouette must be unmistakable: tall helm, wide shoulders with the mantle, long glaive.

FRAME RULES: pure side view facing RIGHT. Every frame is 512x512 (strip total 2048x512), placed left to right with no gaps. Same character scale in EVERY frame (the knight is about 280 px tall standing, leaving room above him for the raised glaive). The feet stand on the SAME ground line in every frame: 40 px above the bottom edge of the frame. The hips stay horizontally centered in each frame, except where the motion says otherwise. The glaive must stay fully inside the frame. Flat solid magenta (#FF00FF) background. No shadow on the ground, no text, no frame borders, no motion lines outside the character unless asked.

Using the attached reference sheet and the attached first half of the walk, create a horizontal sprite strip of 4 frames: the SECOND HALF of the same walk cycle, mirroring the legs.
Frame 1: left foot forward touching the ground (contact). Frame 2: weight lands on the left foot, body lowest. Frame 3: right leg passing under the body. Frame 4: body highest, right foot reaching forward (this must flow back into frame 1 of the first half).
Same scale, colors, glaive position and ground line as the first half.
```
Salvar: `assets/source/guardiao_andar_b_tira.png`

### G4. Virar (3 quadros)
Um chefe grande que vira de uma vez parece barato; 3 quadros já resolvem.
```
STYLE GUIDE — "Ecos do Abismo", a 2D side-scrolling dark fantasy metroidvania.
Mood: ruin, melancholy, mystery, corrupted spirituality. NOT clean medieval fantasy, NOT cartoonish, NOT anime.
Rendering: stylized hand-painted 2D game art, crisp readable silhouette, soft cel-like shading, subtle texture, clean edges suitable for a game sprite. No photorealism, no 3D render look.
Palette (base): ash greys, faded black, aged off-white, worn tarnished gold, dark mineral brown.
Accent: spectral teal (#4FB8B0-ish) used ONLY for the thin glow inside the helmet's eye slit. No other glow, no orange.
Lighting: neutral, even, from upper left. No dramatic background lighting.
Readability over detail. The silhouette must read clearly at small size in pure side view.

THE CHARACTER (keep identical in every image): "the Shadow Warden", the echo of an ancient guardian of the Colossi. A tall, broad knight about 1.5 times the height of a man, in heavy weathered plate armor of ash-grey steel with worn gold trim, a tall closed helm with a single narrow horizontal eye slit (faint teal glow inside), a torn dark hooded mantle over the shoulders whose ragged ends dissolve into wisps of black smoke, and long tattered cloth hanging from the belt. Weapon: a long two-handed GLAIVE (a heavy curved single-edged blade on a pole as tall as he is), the blade old and chipped. The silhouette must be unmistakable: tall helm, wide shoulders with the mantle, long glaive.

FRAME RULES: pure side view facing RIGHT. Every frame is 512x512 (strip total 1536x512), placed left to right with no gaps. Same character scale in EVERY frame (the knight is about 280 px tall standing, leaving room above him for the raised glaive). The feet stand on the SAME ground line in every frame: 40 px above the bottom edge of the frame. The hips stay horizontally centered in each frame, except where the motion says otherwise. The glaive must stay fully inside the frame. Flat solid magenta (#FF00FF) background. No shadow on the ground, no text, no frame borders, no motion lines outside the character unless asked.

Using the attached reference sheet, create a horizontal sprite strip of 3 frames of the knight TURNING AROUND, from facing RIGHT to facing LEFT.
Frame 1: facing right in the idle stance, head already turning back over the shoulder. Frame 2: body seen almost from the front, glaive held vertically in front of the chest, mantle swinging. Frame 3: facing LEFT in the idle stance (mirror of the idle).
The feet stay on the ground line. Same scale and colors in every frame.
```
Salvar: `assets/source/guardiao_virar_tira.png`

### G5a. Golpe largo — aviso (5 quadros) ⭐
O aviso mais visto da luta. A pose é que avisa: **glaive sobre o ombro de trás, tronco torcido**.
```
STYLE GUIDE — "Ecos do Abismo", a 2D side-scrolling dark fantasy metroidvania.
Mood: ruin, melancholy, mystery, corrupted spirituality. NOT clean medieval fantasy, NOT cartoonish, NOT anime.
Rendering: stylized hand-painted 2D game art, crisp readable silhouette, soft cel-like shading, subtle texture, clean edges suitable for a game sprite. No photorealism, no 3D render look.
Palette (base): ash greys, faded black, aged off-white, worn tarnished gold, dark mineral brown.
Accent: spectral teal (#4FB8B0-ish) used ONLY for the thin glow inside the helmet's eye slit. No other glow, no orange.
Lighting: neutral, even, from upper left. No dramatic background lighting.
Readability over detail. The silhouette must read clearly at small size in pure side view.

THE CHARACTER (keep identical in every image): "the Shadow Warden", the echo of an ancient guardian of the Colossi. A tall, broad knight about 1.5 times the height of a man, in heavy weathered plate armor of ash-grey steel with worn gold trim, a tall closed helm with a single narrow horizontal eye slit (faint teal glow inside), a torn dark hooded mantle over the shoulders whose ragged ends dissolve into wisps of black smoke, and long tattered cloth hanging from the belt. Weapon: a long two-handed GLAIVE (a heavy curved single-edged blade on a pole as tall as he is), the blade old and chipped. The silhouette must be unmistakable: tall helm, wide shoulders with the mantle, long glaive.

FRAME RULES: pure side view facing RIGHT. Every frame is 512x512 (strip total 2560x512), placed left to right with no gaps. Same character scale in EVERY frame (the knight is about 280 px tall standing, leaving room above him for the raised glaive). The feet stand on the SAME ground line in every frame: 40 px above the bottom edge of the frame. The hips stay horizontally centered in each frame, except where the motion says otherwise. The glaive must stay fully inside the frame. Flat solid magenta (#FF00FF) background. No shadow on the ground, no text, no frame borders, no motion lines outside the character unless asked.

Using the attached reference sheet, create a horizontal sprite strip of 5 frames: the WIND-UP of a huge horizontal sweep.
Frame 1: idle stance, starting to pull the glaive back. Frame 2: glaive swinging back over the rear shoulder, torso twisting away from the target. Frame 3: glaive fully back and HIGH over the rear shoulder, blade behind the head, torso twisted far back, front knee bent, front arm reaching forward for balance. Frame 4: same pose as frame 3, held, slightly lower and more tense (this frame is held in game). Frame 5: the very first instant of the swing: weight shifting forward, the glaive starting to come around.
No glow, no color change: the pose alone is the warning. Same scale and colors in every frame.
```
Salvar: `assets/source/guardiao_golpe_largo_aviso_tira.png`

### G5b. Golpe largo — golpe (4 quadros)
Anexe a G1 **e a G5a**. Curto e violento, com um quadro de borrão.
```
STYLE GUIDE — "Ecos do Abismo", a 2D side-scrolling dark fantasy metroidvania.
Mood: ruin, melancholy, mystery, corrupted spirituality. NOT clean medieval fantasy, NOT cartoonish, NOT anime.
Rendering: stylized hand-painted 2D game art, crisp readable silhouette, soft cel-like shading, subtle texture, clean edges suitable for a game sprite. No photorealism, no 3D render look.
Palette (base): ash greys, faded black, aged off-white, worn tarnished gold, dark mineral brown.
Accent: spectral teal (#4FB8B0-ish) used ONLY for the thin glow inside the helmet's eye slit. No other glow, no orange.
Lighting: neutral, even, from upper left. No dramatic background lighting.
Readability over detail. The silhouette must read clearly at small size in pure side view.

THE CHARACTER (keep identical in every image): "the Shadow Warden", the echo of an ancient guardian of the Colossi. A tall, broad knight about 1.5 times the height of a man, in heavy weathered plate armor of ash-grey steel with worn gold trim, a tall closed helm with a single narrow horizontal eye slit (faint teal glow inside), a torn dark hooded mantle over the shoulders whose ragged ends dissolve into wisps of black smoke, and long tattered cloth hanging from the belt. Weapon: a long two-handed GLAIVE (a heavy curved single-edged blade on a pole as tall as he is), the blade old and chipped. The silhouette must be unmistakable: tall helm, wide shoulders with the mantle, long glaive.

FRAME RULES: pure side view facing RIGHT. Every frame is 512x512 (strip total 2048x512), placed left to right with no gaps. Same character scale in EVERY frame (the knight is about 280 px tall standing, leaving room above him for the raised glaive). The feet stand on the SAME ground line in every frame: 40 px above the bottom edge of the frame. The hips stay horizontally centered in each frame, except where the motion says otherwise. The glaive must stay fully inside the frame. Flat solid magenta (#FF00FF) background. No shadow on the ground, no text, no frame borders, no motion lines outside the character unless asked.

Using the attached reference sheet and the attached wind-up strip, create a horizontal sprite strip of 4 frames: the SWEEP itself, continuing exactly from the last frame of the wind-up.
Frame 1: the glaive sweeping forward at waist height, body rotating hard. Frame 2: SMEAR frame: the blade stretched into a long curved blur in front of him, low near the ground (a single pale grey smear arc, no glow). Frame 3: the glaive past the front, blade low and far forward, near the ground. Frame 4: the blade bites into the ground in front of him, both hands on the pole, body leaning forward, small chips of stone flying.
Same scale, colors and ground line.
```
Salvar: `assets/source/guardiao_golpe_largo_golpe_tira.png`

### G5c. Golpe largo — recuperação (4 quadros)
Anexe a G1 **e a G5b**. A **janela de castigo**: lenta e clara.
```
STYLE GUIDE — "Ecos do Abismo", a 2D side-scrolling dark fantasy metroidvania.
Mood: ruin, melancholy, mystery, corrupted spirituality. NOT clean medieval fantasy, NOT cartoonish, NOT anime.
Rendering: stylized hand-painted 2D game art, crisp readable silhouette, soft cel-like shading, subtle texture, clean edges suitable for a game sprite. No photorealism, no 3D render look.
Palette (base): ash greys, faded black, aged off-white, worn tarnished gold, dark mineral brown.
Accent: spectral teal (#4FB8B0-ish) used ONLY for the thin glow inside the helmet's eye slit. No other glow, no orange.
Lighting: neutral, even, from upper left. No dramatic background lighting.
Readability over detail. The silhouette must read clearly at small size in pure side view.

THE CHARACTER (keep identical in every image): "the Shadow Warden", the echo of an ancient guardian of the Colossi. A tall, broad knight about 1.5 times the height of a man, in heavy weathered plate armor of ash-grey steel with worn gold trim, a tall closed helm with a single narrow horizontal eye slit (faint teal glow inside), a torn dark hooded mantle over the shoulders whose ragged ends dissolve into wisps of black smoke, and long tattered cloth hanging from the belt. Weapon: a long two-handed GLAIVE (a heavy curved single-edged blade on a pole as tall as he is), the blade old and chipped. The silhouette must be unmistakable: tall helm, wide shoulders with the mantle, long glaive.

FRAME RULES: pure side view facing RIGHT. Every frame is 512x512 (strip total 2048x512), placed left to right with no gaps. Same character scale in EVERY frame (the knight is about 280 px tall standing, leaving room above him for the raised glaive). The feet stand on the SAME ground line in every frame: 40 px above the bottom edge of the frame. The hips stay horizontally centered in each frame, except where the motion says otherwise. The glaive must stay fully inside the frame. Flat solid magenta (#FF00FF) background. No shadow on the ground, no text, no frame borders, no motion lines outside the character unless asked.

Using the attached reference sheet and the attached sweep strip, create a horizontal sprite strip of 4 frames: the RECOVERY after the sweep, starting from the blade stuck in the ground.
Frame 1: blade stuck in the ground, the knight hunched over it, pulling. Frame 2: pulling harder, one foot braced. Frame 3: the blade comes free, the knight straightening up. Frame 4: back to the idle stance.
Slow, heavy, vulnerable. Same scale, colors and ground line.
```
Salvar: `assets/source/guardiao_golpe_largo_recupera_tira.png`

### G6a. Investida — aviso (4 quadros) ⭐
Bem diferente do golpe largo: **baixo e para a frente**.
```
STYLE GUIDE — "Ecos do Abismo", a 2D side-scrolling dark fantasy metroidvania.
Mood: ruin, melancholy, mystery, corrupted spirituality. NOT clean medieval fantasy, NOT cartoonish, NOT anime.
Rendering: stylized hand-painted 2D game art, crisp readable silhouette, soft cel-like shading, subtle texture, clean edges suitable for a game sprite. No photorealism, no 3D render look.
Palette (base): ash greys, faded black, aged off-white, worn tarnished gold, dark mineral brown.
Accent: spectral teal (#4FB8B0-ish) used ONLY for the thin glow inside the helmet's eye slit. No other glow, no orange.
Lighting: neutral, even, from upper left. No dramatic background lighting.
Readability over detail. The silhouette must read clearly at small size in pure side view.

THE CHARACTER (keep identical in every image): "the Shadow Warden", the echo of an ancient guardian of the Colossi. A tall, broad knight about 1.5 times the height of a man, in heavy weathered plate armor of ash-grey steel with worn gold trim, a tall closed helm with a single narrow horizontal eye slit (faint teal glow inside), a torn dark hooded mantle over the shoulders whose ragged ends dissolve into wisps of black smoke, and long tattered cloth hanging from the belt. Weapon: a long two-handed GLAIVE (a heavy curved single-edged blade on a pole as tall as he is), the blade old and chipped. The silhouette must be unmistakable: tall helm, wide shoulders with the mantle, long glaive.

FRAME RULES: pure side view facing RIGHT. Every frame is 512x512 (strip total 2048x512), placed left to right with no gaps. Same character scale in EVERY frame (the knight is about 280 px tall standing, leaving room above him for the raised glaive). The feet stand on the SAME ground line in every frame: 40 px above the bottom edge of the frame. The hips stay horizontally centered in each frame, except where the motion says otherwise. The glaive must stay fully inside the frame. Flat solid magenta (#FF00FF) background. No shadow on the ground, no text, no frame borders, no motion lines outside the character unless asked.

Using the attached reference sheet, create a horizontal sprite strip of 4 frames: the WIND-UP of a shoulder CHARGE across the arena.
Frame 1: idle stance, lowering the body. Frame 2: crouching low, front shoulder (armored pauldron) pointing forward like a ram, glaive dragged low behind him in one hand. Frame 3: same, lower and more coiled, black smoke gathering around the feet. Frame 4: same pose, held, the back foot digging in (this frame is held in game).
Same scale and colors in every frame.
```
Salvar: `assets/source/guardiao_investida_aviso_tira.png`

### G6b. Investida — corrida (4 quadros, loop)
Anexe a G1 **e a G6a**.
```
STYLE GUIDE — "Ecos do Abismo", a 2D side-scrolling dark fantasy metroidvania.
Mood: ruin, melancholy, mystery, corrupted spirituality. NOT clean medieval fantasy, NOT cartoonish, NOT anime.
Rendering: stylized hand-painted 2D game art, crisp readable silhouette, soft cel-like shading, subtle texture, clean edges suitable for a game sprite. No photorealism, no 3D render look.
Palette (base): ash greys, faded black, aged off-white, worn tarnished gold, dark mineral brown.
Accent: spectral teal (#4FB8B0-ish) used ONLY for the thin glow inside the helmet's eye slit. No other glow, no orange.
Lighting: neutral, even, from upper left. No dramatic background lighting.
Readability over detail. The silhouette must read clearly at small size in pure side view.

THE CHARACTER (keep identical in every image): "the Shadow Warden", the echo of an ancient guardian of the Colossi. A tall, broad knight about 1.5 times the height of a man, in heavy weathered plate armor of ash-grey steel with worn gold trim, a tall closed helm with a single narrow horizontal eye slit (faint teal glow inside), a torn dark hooded mantle over the shoulders whose ragged ends dissolve into wisps of black smoke, and long tattered cloth hanging from the belt. Weapon: a long two-handed GLAIVE (a heavy curved single-edged blade on a pole as tall as he is), the blade old and chipped. The silhouette must be unmistakable: tall helm, wide shoulders with the mantle, long glaive.

FRAME RULES: pure side view facing RIGHT. Every frame is 512x512 (strip total 2048x512), placed left to right with no gaps. Same character scale in EVERY frame (the knight is about 280 px tall standing, leaving room above him for the raised glaive). The feet stand on the SAME ground line in every frame: 40 px above the bottom edge of the frame. The hips stay horizontally centered in each frame, except where the motion says otherwise. The glaive must stay fully inside the frame. Flat solid magenta (#FF00FF) background. No shadow on the ground, no text, no frame borders, no motion lines outside the character unless asked.

Using the attached reference sheet and the attached charge wind-up, create a horizontal sprite strip of 4 frames: a fast CHARGING RUN loop to the right, shoulder first.
Body leaning far forward, pauldron leading, glaive trailing behind in one hand, mantle and smoke streaming back. Long strides: frame 1 right foot down, frame 2 airborne, frame 3 left foot down, frame 4 airborne.
The body may sit slightly forward of center. Same scale, colors and ground line.
```
Salvar: `assets/source/guardiao_investida_corrida_tira.png`

### G6c. Investida — freada (4 quadros)
Anexe a G1 **e a G6b**. Ele derrapa e fica exposto.
```
STYLE GUIDE — "Ecos do Abismo", a 2D side-scrolling dark fantasy metroidvania.
Mood: ruin, melancholy, mystery, corrupted spirituality. NOT clean medieval fantasy, NOT cartoonish, NOT anime.
Rendering: stylized hand-painted 2D game art, crisp readable silhouette, soft cel-like shading, subtle texture, clean edges suitable for a game sprite. No photorealism, no 3D render look.
Palette (base): ash greys, faded black, aged off-white, worn tarnished gold, dark mineral brown.
Accent: spectral teal (#4FB8B0-ish) used ONLY for the thin glow inside the helmet's eye slit. No other glow, no orange.
Lighting: neutral, even, from upper left. No dramatic background lighting.
Readability over detail. The silhouette must read clearly at small size in pure side view.

THE CHARACTER (keep identical in every image): "the Shadow Warden", the echo of an ancient guardian of the Colossi. A tall, broad knight about 1.5 times the height of a man, in heavy weathered plate armor of ash-grey steel with worn gold trim, a tall closed helm with a single narrow horizontal eye slit (faint teal glow inside), a torn dark hooded mantle over the shoulders whose ragged ends dissolve into wisps of black smoke, and long tattered cloth hanging from the belt. Weapon: a long two-handed GLAIVE (a heavy curved single-edged blade on a pole as tall as he is), the blade old and chipped. The silhouette must be unmistakable: tall helm, wide shoulders with the mantle, long glaive.

FRAME RULES: pure side view facing RIGHT. Every frame is 512x512 (strip total 2048x512), placed left to right with no gaps. Same character scale in EVERY frame (the knight is about 280 px tall standing, leaving room above him for the raised glaive). The feet stand on the SAME ground line in every frame: 40 px above the bottom edge of the frame. The hips stay horizontally centered in each frame, except where the motion says otherwise. The glaive must stay fully inside the frame. Flat solid magenta (#FF00FF) background. No shadow on the ground, no text, no frame borders, no motion lines outside the character unless asked.

Using the attached reference sheet and the attached charging run, create a horizontal sprite strip of 4 frames: the SKIDDING STOP after the charge.
Frame 1: feet planted, sliding, body leaning back, dust kicked up in front. Frame 2: still sliding, glaive butt scraping the ground. Frame 3: stopped, off balance, hunched and breathing hard. Frame 4: straightening up into the idle stance.
Same scale, colors and ground line.
```
Salvar: `assets/source/guardiao_investida_freada_tira.png`

### G7a. Corte ascendente — aviso (4 quadros) ⭐ anti-pogo
O golpe que impede o pogo infinito. O aviso: **ele olha para cima**.
```
STYLE GUIDE — "Ecos do Abismo", a 2D side-scrolling dark fantasy metroidvania.
Mood: ruin, melancholy, mystery, corrupted spirituality. NOT clean medieval fantasy, NOT cartoonish, NOT anime.
Rendering: stylized hand-painted 2D game art, crisp readable silhouette, soft cel-like shading, subtle texture, clean edges suitable for a game sprite. No photorealism, no 3D render look.
Palette (base): ash greys, faded black, aged off-white, worn tarnished gold, dark mineral brown.
Accent: spectral teal (#4FB8B0-ish) used ONLY for the thin glow inside the helmet's eye slit. No other glow, no orange.
Lighting: neutral, even, from upper left. No dramatic background lighting.
Readability over detail. The silhouette must read clearly at small size in pure side view.

THE CHARACTER (keep identical in every image): "the Shadow Warden", the echo of an ancient guardian of the Colossi. A tall, broad knight about 1.5 times the height of a man, in heavy weathered plate armor of ash-grey steel with worn gold trim, a tall closed helm with a single narrow horizontal eye slit (faint teal glow inside), a torn dark hooded mantle over the shoulders whose ragged ends dissolve into wisps of black smoke, and long tattered cloth hanging from the belt. Weapon: a long two-handed GLAIVE (a heavy curved single-edged blade on a pole as tall as he is), the blade old and chipped. The silhouette must be unmistakable: tall helm, wide shoulders with the mantle, long glaive.

FRAME RULES: pure side view facing RIGHT. Every frame is 512x512 (strip total 2048x512), placed left to right with no gaps. Same character scale in EVERY frame (the knight is about 280 px tall standing, leaving room above him for the raised glaive). The feet stand on the SAME ground line in every frame: 40 px above the bottom edge of the frame. The hips stay horizontally centered in each frame, except where the motion says otherwise. The glaive must stay fully inside the frame. Flat solid magenta (#FF00FF) background. No shadow on the ground, no text, no frame borders, no motion lines outside the character unless asked.

Using the attached reference sheet, create a horizontal sprite strip of 4 frames: the WIND-UP of a rising upward slash aimed at someone directly ABOVE his head.
Frame 1: idle stance, the helm tilting up, looking straight up. Frame 2: sinking down into a deep crouch, still looking up, the glaive swung low behind the hip, blade pointing back and down. Frame 3: deepest crouch, helm looking up, both hands on the pole, coiled like a spring. Frame 4: same pose, held, trembling with tension (this frame is held in game).
The upward look must be obvious in silhouette. Same scale and colors in every frame.
```
Salvar: `assets/source/guardiao_ascendente_aviso_tira.png`

### G7b. Corte ascendente — golpe (4 quadros)
Anexe a G1 **e a G7a**. A lâmina varre o ar **por cima da cabeça**, de trás para a frente.
```
STYLE GUIDE — "Ecos do Abismo", a 2D side-scrolling dark fantasy metroidvania.
Mood: ruin, melancholy, mystery, corrupted spirituality. NOT clean medieval fantasy, NOT cartoonish, NOT anime.
Rendering: stylized hand-painted 2D game art, crisp readable silhouette, soft cel-like shading, subtle texture, clean edges suitable for a game sprite. No photorealism, no 3D render look.
Palette (base): ash greys, faded black, aged off-white, worn tarnished gold, dark mineral brown.
Accent: spectral teal (#4FB8B0-ish) used ONLY for the thin glow inside the helmet's eye slit. No other glow, no orange.
Lighting: neutral, even, from upper left. No dramatic background lighting.
Readability over detail. The silhouette must read clearly at small size in pure side view.

THE CHARACTER (keep identical in every image): "the Shadow Warden", the echo of an ancient guardian of the Colossi. A tall, broad knight about 1.5 times the height of a man, in heavy weathered plate armor of ash-grey steel with worn gold trim, a tall closed helm with a single narrow horizontal eye slit (faint teal glow inside), a torn dark hooded mantle over the shoulders whose ragged ends dissolve into wisps of black smoke, and long tattered cloth hanging from the belt. Weapon: a long two-handed GLAIVE (a heavy curved single-edged blade on a pole as tall as he is), the blade old and chipped. The silhouette must be unmistakable: tall helm, wide shoulders with the mantle, long glaive.

FRAME RULES: pure side view facing RIGHT. Every frame is 512x512 (strip total 2048x512), placed left to right with no gaps. Same character scale in EVERY frame (the knight is about 280 px tall standing, leaving room above him for the raised glaive). The feet stand on the SAME ground line in every frame: 40 px above the bottom edge of the frame. The hips stay horizontally centered in each frame, except where the motion says otherwise. The glaive must stay fully inside the frame. Flat solid magenta (#FF00FF) background. No shadow on the ground, no text, no frame borders, no motion lines outside the character unless asked.

Using the attached reference sheet and the attached wind-up, create a horizontal sprite strip of 4 frames: the RISING SLASH, continuing from the crouch.
Frame 1: springing up from the crouch, the glaive swinging up from behind. Frame 2: SMEAR frame: the blade a long vertical curved blur rising high above his head (single pale grey smear arc, no glow). Frame 3: the glaive fully extended straight UP above the helm, body stretched tall, on tiptoe. Frame 4: the glaive arcing over the top toward the front, starting to fall.
The glaive in frame 3 is angled slightly forward so it stays inside the frame; keep the ground line. Same scale and colors.
```
Salvar: `assets/source/guardiao_ascendente_golpe_tira.png`

### G7c. Corte ascendente — recuperação (3 quadros)
Anexe a G1 **e a G7b**.
```
STYLE GUIDE — "Ecos do Abismo", a 2D side-scrolling dark fantasy metroidvania.
Mood: ruin, melancholy, mystery, corrupted spirituality. NOT clean medieval fantasy, NOT cartoonish, NOT anime.
Rendering: stylized hand-painted 2D game art, crisp readable silhouette, soft cel-like shading, subtle texture, clean edges suitable for a game sprite. No photorealism, no 3D render look.
Palette (base): ash greys, faded black, aged off-white, worn tarnished gold, dark mineral brown.
Accent: spectral teal (#4FB8B0-ish) used ONLY for the thin glow inside the helmet's eye slit. No other glow, no orange.
Lighting: neutral, even, from upper left. No dramatic background lighting.
Readability over detail. The silhouette must read clearly at small size in pure side view.

THE CHARACTER (keep identical in every image): "the Shadow Warden", the echo of an ancient guardian of the Colossi. A tall, broad knight about 1.5 times the height of a man, in heavy weathered plate armor of ash-grey steel with worn gold trim, a tall closed helm with a single narrow horizontal eye slit (faint teal glow inside), a torn dark hooded mantle over the shoulders whose ragged ends dissolve into wisps of black smoke, and long tattered cloth hanging from the belt. Weapon: a long two-handed GLAIVE (a heavy curved single-edged blade on a pole as tall as he is), the blade old and chipped. The silhouette must be unmistakable: tall helm, wide shoulders with the mantle, long glaive.

FRAME RULES: pure side view facing RIGHT. Every frame is 512x512 (strip total 1536x512), placed left to right with no gaps. Same character scale in EVERY frame (the knight is about 280 px tall standing, leaving room above him for the raised glaive). The feet stand on the SAME ground line in every frame: 40 px above the bottom edge of the frame. The hips stay horizontally centered in each frame, except where the motion says otherwise. The glaive must stay fully inside the frame. Flat solid magenta (#FF00FF) background. No shadow on the ground, no text, no frame borders, no motion lines outside the character unless asked.

Using the attached reference sheet and the attached rising slash, create a horizontal sprite strip of 3 frames: the RECOVERY after the rising slash.
Frame 1: the glaive coming down in front, body off balance, guard open. Frame 2: the butt of the glaive hitting the ground, the knight leaning on it. Frame 3: back to the idle stance.
Same scale, colors and ground line.
```
Salvar: `assets/source/guardiao_ascendente_recupera_tira.png`

### G8a. Mudança de fase — queda (5 quadros)
Com 50% da vida. Ele é invulnerável durante esta cena: o jogador precisa **entender** que mudou.
```
STYLE GUIDE — "Ecos do Abismo", a 2D side-scrolling dark fantasy metroidvania.
Mood: ruin, melancholy, mystery, corrupted spirituality. NOT clean medieval fantasy, NOT cartoonish, NOT anime.
Rendering: stylized hand-painted 2D game art, crisp readable silhouette, soft cel-like shading, subtle texture, clean edges suitable for a game sprite. No photorealism, no 3D render look.
Palette (base): ash greys, faded black, aged off-white, worn tarnished gold, dark mineral brown.
Accent: spectral teal (#4FB8B0-ish) used ONLY for the thin glow inside the helmet's eye slit. No other glow, no orange.
Lighting: neutral, even, from upper left. No dramatic background lighting.
Readability over detail. The silhouette must read clearly at small size in pure side view.

THE CHARACTER (keep identical in every image): "the Shadow Warden", the echo of an ancient guardian of the Colossi. A tall, broad knight about 1.5 times the height of a man, in heavy weathered plate armor of ash-grey steel with worn gold trim, a tall closed helm with a single narrow horizontal eye slit (faint teal glow inside), a torn dark hooded mantle over the shoulders whose ragged ends dissolve into wisps of black smoke, and long tattered cloth hanging from the belt. Weapon: a long two-handed GLAIVE (a heavy curved single-edged blade on a pole as tall as he is), the blade old and chipped. The silhouette must be unmistakable: tall helm, wide shoulders with the mantle, long glaive.

FRAME RULES: pure side view facing RIGHT. Every frame is 512x512 (strip total 2560x512), placed left to right with no gaps. Same character scale in EVERY frame (the knight is about 280 px tall standing, leaving room above him for the raised glaive). The feet stand on the SAME ground line in every frame: 40 px above the bottom edge of the frame. The hips stay horizontally centered in each frame, except where the motion says otherwise. The glaive must stay fully inside the frame. Flat solid magenta (#FF00FF) background. No shadow on the ground, no text, no frame borders, no motion lines outside the character unless asked.

Using the attached reference sheet, create a horizontal sprite strip of 5 frames: the knight is BROKEN for a moment (half of his life lost).
Frame 1: staggering back, the glaive lowered. Frame 2: dropping to one knee, the glaive planted in the ground, holding on to it. Frame 3: kneeling, head bowed, thin cracks appearing across the armor with a faint teal light inside them. Frame 4: more cracks, black smoke starting to seep out of them and from under the mantle. Frame 5: same kneeling pose, the cracks glowing teal more strongly, the smoke thickening around him.
Same scale and ground line.
```
Salvar: `assets/source/guardiao_fase_queda_tira.png`
(Aqui o teal aparece nas rachaduras: é a única exceção ao "teal só no olho".)

### G8b. Mudança de fase — levanta (5 quadros)
Anexe a G1 **e a G8a**.
```
STYLE GUIDE — "Ecos do Abismo", a 2D side-scrolling dark fantasy metroidvania.
Mood: ruin, melancholy, mystery, corrupted spirituality. NOT clean medieval fantasy, NOT cartoonish, NOT anime.
Rendering: stylized hand-painted 2D game art, crisp readable silhouette, soft cel-like shading, subtle texture, clean edges suitable for a game sprite. No photorealism, no 3D render look.
Palette (base): ash greys, faded black, aged off-white, worn tarnished gold, dark mineral brown.
Accent: spectral teal (#4FB8B0-ish) used ONLY for the thin glow inside the helmet's eye slit. No other glow, no orange.
Lighting: neutral, even, from upper left. No dramatic background lighting.
Readability over detail. The silhouette must read clearly at small size in pure side view.

THE CHARACTER (keep identical in every image): "the Shadow Warden", the echo of an ancient guardian of the Colossi. A tall, broad knight about 1.5 times the height of a man, in heavy weathered plate armor of ash-grey steel with worn gold trim, a tall closed helm with a single narrow horizontal eye slit (faint teal glow inside), a torn dark hooded mantle over the shoulders whose ragged ends dissolve into wisps of black smoke, and long tattered cloth hanging from the belt. Weapon: a long two-handed GLAIVE (a heavy curved single-edged blade on a pole as tall as he is), the blade old and chipped. The silhouette must be unmistakable: tall helm, wide shoulders with the mantle, long glaive.

FRAME RULES: pure side view facing RIGHT. Every frame is 512x512 (strip total 2560x512), placed left to right with no gaps. Same character scale in EVERY frame (the knight is about 280 px tall standing, leaving room above him for the raised glaive). The feet stand on the SAME ground line in every frame: 40 px above the bottom edge of the frame. The hips stay horizontally centered in each frame, except where the motion says otherwise. The glaive must stay fully inside the frame. Flat solid magenta (#FF00FF) background. No shadow on the ground, no text, no frame borders, no motion lines outside the character unless asked.

Using the attached reference sheet and the attached kneeling strip, create a horizontal sprite strip of 5 frames: the knight RISES AGAIN, stronger, continuing from the last kneeling frame.
Frame 1: a burst of black smoke explodes outward from the cracks, the mantle flung wide. Frame 2: rising from the knee, pulling the glaive out of the ground. Frame 3: standing tall, the glaive swung to the side, smoke still streaming. Frame 4: a defiant pose: glaive held out to the side, helm raised, the eye slit glowing brighter teal. Frame 5: settling into the idle stance, now with thin teal cracks in the armor and smoke wisps rising off the shoulders.
Same scale and ground line.
```
Salvar: `assets/source/guardiao_fase_levanta_tira.png`

### G9. Revés do combo (fase 2, 4 quadros)
Anexe a G1, a **G8b** (visual da fase 2) **e a G5c**. Vem logo depois do golpe largo, do outro lado.
```
STYLE GUIDE — "Ecos do Abismo", a 2D side-scrolling dark fantasy metroidvania.
Mood: ruin, melancholy, mystery, corrupted spirituality. NOT clean medieval fantasy, NOT cartoonish, NOT anime.
Rendering: stylized hand-painted 2D game art, crisp readable silhouette, soft cel-like shading, subtle texture, clean edges suitable for a game sprite. No photorealism, no 3D render look.
Palette (base): ash greys, faded black, aged off-white, worn tarnished gold, dark mineral brown.
Accent: spectral teal (#4FB8B0-ish) used ONLY for the thin glow inside the helmet's eye slit. No other glow, no orange.
Lighting: neutral, even, from upper left. No dramatic background lighting.
Readability over detail. The silhouette must read clearly at small size in pure side view.

THE CHARACTER (keep identical in every image): "the Shadow Warden", the echo of an ancient guardian of the Colossi. A tall, broad knight about 1.5 times the height of a man, in heavy weathered plate armor of ash-grey steel with worn gold trim, a tall closed helm with a single narrow horizontal eye slit (faint teal glow inside), a torn dark hooded mantle over the shoulders whose ragged ends dissolve into wisps of black smoke, and long tattered cloth hanging from the belt. Weapon: a long two-handed GLAIVE (a heavy curved single-edged blade on a pole as tall as he is), the blade old and chipped. The silhouette must be unmistakable: tall helm, wide shoulders with the mantle, long glaive.

FRAME RULES: pure side view facing RIGHT. Every frame is 512x512 (strip total 2048x512), placed left to right with no gaps. Same character scale in EVERY frame (the knight is about 280 px tall standing, leaving room above him for the raised glaive). The feet stand on the SAME ground line in every frame: 40 px above the bottom edge of the frame. The hips stay horizontally centered in each frame, except where the motion says otherwise. The glaive must stay fully inside the frame. Flat solid magenta (#FF00FF) background. No shadow on the ground, no text, no frame borders, no motion lines outside the character unless asked.

Using the attached reference sheet, create a horizontal sprite strip of 4 frames: a BACKHAND return sweep, starting from the pose with the glaive low and forward (as after a big sweep, but WITHOUT the blade stuck in the ground).
Frame 1: pulling the glaive back across the body, twisting the other way. Frame 2: SMEAR frame: the blade sweeping back at chest height in a long pale grey blur arc. Frame 3: the glaive extended behind him at shoulder height, body fully turned. Frame 4: off balance after the backhand, glaive low behind.
Draw him with the phase-two look of the attached image (thin teal cracks in the armor, smoke wisps). Same scale, colors and ground line.
```
Salvar: `assets/source/guardiao_reves_tira.png`

### G10a. Passo de sombra — afundar (5 quadros)
Fase 2. Ele **derrete para dentro do chão**; o jogo põe a poça onde ele vai sair.
```
STYLE GUIDE — "Ecos do Abismo", a 2D side-scrolling dark fantasy metroidvania.
Mood: ruin, melancholy, mystery, corrupted spirituality. NOT clean medieval fantasy, NOT cartoonish, NOT anime.
Rendering: stylized hand-painted 2D game art, crisp readable silhouette, soft cel-like shading, subtle texture, clean edges suitable for a game sprite. No photorealism, no 3D render look.
Palette (base): ash greys, faded black, aged off-white, worn tarnished gold, dark mineral brown.
Accent: spectral teal (#4FB8B0-ish) used ONLY for the thin glow inside the helmet's eye slit. No other glow, no orange.
Lighting: neutral, even, from upper left. No dramatic background lighting.
Readability over detail. The silhouette must read clearly at small size in pure side view.

THE CHARACTER (keep identical in every image): "the Shadow Warden", the echo of an ancient guardian of the Colossi. A tall, broad knight about 1.5 times the height of a man, in heavy weathered plate armor of ash-grey steel with worn gold trim, a tall closed helm with a single narrow horizontal eye slit (faint teal glow inside), a torn dark hooded mantle over the shoulders whose ragged ends dissolve into wisps of black smoke, and long tattered cloth hanging from the belt. Weapon: a long two-handed GLAIVE (a heavy curved single-edged blade on a pole as tall as he is), the blade old and chipped. The silhouette must be unmistakable: tall helm, wide shoulders with the mantle, long glaive.

FRAME RULES: pure side view facing RIGHT. Every frame is 512x512 (strip total 2560x512), placed left to right with no gaps. Same character scale in EVERY frame (the knight is about 280 px tall standing, leaving room above him for the raised glaive). The feet stand on the SAME ground line in every frame: 40 px above the bottom edge of the frame. The hips stay horizontally centered in each frame, except where the motion says otherwise. The glaive must stay fully inside the frame. Flat solid magenta (#FF00FF) background. No shadow on the ground, no text, no frame borders, no motion lines outside the character unless asked.

Using the attached reference sheet and the attached phase-two image, create a horizontal sprite strip of 5 frames: the knight SINKS INTO HIS OWN SHADOW.
Frame 1: standing, the mantle wrapping around him, a pool of black shadow spreading under his feet. Frame 2: sinking to the knees into the shadow pool, smoke rising. Frame 3: sunk to the waist, only the torso, helm and glaive above the pool. Frame 4: only the helm, the teal eye slit and the tip of the glaive above the pool. Frame 5: only the flat pool of black shadow with a few smoke wisps.
The pool lies on the ground line. Same scale.
```
Salvar: `assets/source/guardiao_sombra_afunda_tira.png`

### G10b. Passo de sombra — emergir (5 quadros)
Anexe a G1 **e a G10a**. Mais lento que o afundar: tempo para o jogador reagir.
```
STYLE GUIDE — "Ecos do Abismo", a 2D side-scrolling dark fantasy metroidvania.
Mood: ruin, melancholy, mystery, corrupted spirituality. NOT clean medieval fantasy, NOT cartoonish, NOT anime.
Rendering: stylized hand-painted 2D game art, crisp readable silhouette, soft cel-like shading, subtle texture, clean edges suitable for a game sprite. No photorealism, no 3D render look.
Palette (base): ash greys, faded black, aged off-white, worn tarnished gold, dark mineral brown.
Accent: spectral teal (#4FB8B0-ish) used ONLY for the thin glow inside the helmet's eye slit. No other glow, no orange.
Lighting: neutral, even, from upper left. No dramatic background lighting.
Readability over detail. The silhouette must read clearly at small size in pure side view.

THE CHARACTER (keep identical in every image): "the Shadow Warden", the echo of an ancient guardian of the Colossi. A tall, broad knight about 1.5 times the height of a man, in heavy weathered plate armor of ash-grey steel with worn gold trim, a tall closed helm with a single narrow horizontal eye slit (faint teal glow inside), a torn dark hooded mantle over the shoulders whose ragged ends dissolve into wisps of black smoke, and long tattered cloth hanging from the belt. Weapon: a long two-handed GLAIVE (a heavy curved single-edged blade on a pole as tall as he is), the blade old and chipped. The silhouette must be unmistakable: tall helm, wide shoulders with the mantle, long glaive.

FRAME RULES: pure side view facing RIGHT. Every frame is 512x512 (strip total 2560x512), placed left to right with no gaps. Same character scale in EVERY frame (the knight is about 280 px tall standing, leaving room above him for the raised glaive). The feet stand on the SAME ground line in every frame: 40 px above the bottom edge of the frame. The hips stay horizontally centered in each frame, except where the motion says otherwise. The glaive must stay fully inside the frame. Flat solid magenta (#FF00FF) background. No shadow on the ground, no text, no frame borders, no motion lines outside the character unless asked.

Using the attached reference sheet and the attached sinking strip, create a horizontal sprite strip of 5 frames: the knight RISES OUT of a shadow pool (the reverse of the attached strip, but slower and more menacing).
Frame 1: a flat pool of black shadow with smoke wisps and the teal eye glowing at its center. Frame 2: the helm and the glaive tip rising out. Frame 3: risen to the waist. Frame 4: risen to the knees, the shadow dripping off the armor. Frame 5: standing in the idle stance, the pool fading.
Same scale and ground line.
```
Salvar: `assets/source/guardiao_sombra_emerge_tira.png`

### G11. Dano (3 quadros)
Chefe não se encolhe a cada golpe: é um tranco curto, tocado por cima de qualquer animação só nos golpes fortes.
```
STYLE GUIDE — "Ecos do Abismo", a 2D side-scrolling dark fantasy metroidvania.
Mood: ruin, melancholy, mystery, corrupted spirituality. NOT clean medieval fantasy, NOT cartoonish, NOT anime.
Rendering: stylized hand-painted 2D game art, crisp readable silhouette, soft cel-like shading, subtle texture, clean edges suitable for a game sprite. No photorealism, no 3D render look.
Palette (base): ash greys, faded black, aged off-white, worn tarnished gold, dark mineral brown.
Accent: spectral teal (#4FB8B0-ish) used ONLY for the thin glow inside the helmet's eye slit. No other glow, no orange.
Lighting: neutral, even, from upper left. No dramatic background lighting.
Readability over detail. The silhouette must read clearly at small size in pure side view.

THE CHARACTER (keep identical in every image): "the Shadow Warden", the echo of an ancient guardian of the Colossi. A tall, broad knight about 1.5 times the height of a man, in heavy weathered plate armor of ash-grey steel with worn gold trim, a tall closed helm with a single narrow horizontal eye slit (faint teal glow inside), a torn dark hooded mantle over the shoulders whose ragged ends dissolve into wisps of black smoke, and long tattered cloth hanging from the belt. Weapon: a long two-handed GLAIVE (a heavy curved single-edged blade on a pole as tall as he is), the blade old and chipped. The silhouette must be unmistakable: tall helm, wide shoulders with the mantle, long glaive.

FRAME RULES: pure side view facing RIGHT. Every frame is 512x512 (strip total 1536x512), placed left to right with no gaps. Same character scale in EVERY frame (the knight is about 280 px tall standing, leaving room above him for the raised glaive). The feet stand on the SAME ground line in every frame: 40 px above the bottom edge of the frame. The hips stay horizontally centered in each frame, except where the motion says otherwise. The glaive must stay fully inside the frame. Flat solid magenta (#FF00FF) background. No shadow on the ground, no text, no frame borders, no motion lines outside the character unless asked.

Using the attached reference sheet, create a horizontal sprite strip of 3 frames of a short HIT REACTION.
Frame 1: idle stance. Frame 2: jolted back a little, helm snapped back, a few flakes of ash and smoke bursting off the armor where he was hit. Frame 3: recovering forward into the idle stance.
Small movement: the feet stay planted. Same scale, colors and ground line.
```
Salvar: `assets/source/guardiao_dano_tira.png`

### G12a. Morte — queda (5 quadros)
Anexe a G1 **e a G8b**.
```
STYLE GUIDE — "Ecos do Abismo", a 2D side-scrolling dark fantasy metroidvania.
Mood: ruin, melancholy, mystery, corrupted spirituality. NOT clean medieval fantasy, NOT cartoonish, NOT anime.
Rendering: stylized hand-painted 2D game art, crisp readable silhouette, soft cel-like shading, subtle texture, clean edges suitable for a game sprite. No photorealism, no 3D render look.
Palette (base): ash greys, faded black, aged off-white, worn tarnished gold, dark mineral brown.
Accent: spectral teal (#4FB8B0-ish) used ONLY for the thin glow inside the helmet's eye slit. No other glow, no orange.
Lighting: neutral, even, from upper left. No dramatic background lighting.
Readability over detail. The silhouette must read clearly at small size in pure side view.

THE CHARACTER (keep identical in every image): "the Shadow Warden", the echo of an ancient guardian of the Colossi. A tall, broad knight about 1.5 times the height of a man, in heavy weathered plate armor of ash-grey steel with worn gold trim, a tall closed helm with a single narrow horizontal eye slit (faint teal glow inside), a torn dark hooded mantle over the shoulders whose ragged ends dissolve into wisps of black smoke, and long tattered cloth hanging from the belt. Weapon: a long two-handed GLAIVE (a heavy curved single-edged blade on a pole as tall as he is), the blade old and chipped. The silhouette must be unmistakable: tall helm, wide shoulders with the mantle, long glaive.

FRAME RULES: pure side view facing RIGHT. Every frame is 512x512 (strip total 2560x512), placed left to right with no gaps. Same character scale in EVERY frame (the knight is about 280 px tall standing, leaving room above him for the raised glaive). The feet stand on the SAME ground line in every frame: 40 px above the bottom edge of the frame. The hips stay horizontally centered in each frame, except where the motion says otherwise. The glaive must stay fully inside the frame. Flat solid magenta (#FF00FF) background. No shadow on the ground, no text, no frame borders, no motion lines outside the character unless asked.

Using the attached reference sheet and the attached phase-two image, create a horizontal sprite strip of 5 frames: the DEFEAT of the knight.
Frame 1: staggering, the cracks in the armor flaring teal. Frame 2: dropping the glaive, which falls to the ground in front of him. Frame 3: falling to both knees. Frame 4: kneeling, head bowed, arms hanging, smoke pouring out of the cracks. Frame 5: kneeling, the edges of the mantle and the armor starting to break into drifting ash and small teal motes of light.
Same scale and ground line. The fallen glaive stays on the ground in frames 2–5.
```
Salvar: `assets/source/guardiao_morte_a_tira.png`

### G12b. Morte — vira eco (5 quadros)
Anexe a G1 **e a G12a**. Termina no elmo caído: o player vê o que sobrou do guardião.
```
STYLE GUIDE — "Ecos do Abismo", a 2D side-scrolling dark fantasy metroidvania.
Mood: ruin, melancholy, mystery, corrupted spirituality. NOT clean medieval fantasy, NOT cartoonish, NOT anime.
Rendering: stylized hand-painted 2D game art, crisp readable silhouette, soft cel-like shading, subtle texture, clean edges suitable for a game sprite. No photorealism, no 3D render look.
Palette (base): ash greys, faded black, aged off-white, worn tarnished gold, dark mineral brown.
Accent: spectral teal (#4FB8B0-ish) used ONLY for the thin glow inside the helmet's eye slit. No other glow, no orange.
Lighting: neutral, even, from upper left. No dramatic background lighting.
Readability over detail. The silhouette must read clearly at small size in pure side view.

THE CHARACTER (keep identical in every image): "the Shadow Warden", the echo of an ancient guardian of the Colossi. A tall, broad knight about 1.5 times the height of a man, in heavy weathered plate armor of ash-grey steel with worn gold trim, a tall closed helm with a single narrow horizontal eye slit (faint teal glow inside), a torn dark hooded mantle over the shoulders whose ragged ends dissolve into wisps of black smoke, and long tattered cloth hanging from the belt. Weapon: a long two-handed GLAIVE (a heavy curved single-edged blade on a pole as tall as he is), the blade old and chipped. The silhouette must be unmistakable: tall helm, wide shoulders with the mantle, long glaive.

FRAME RULES: pure side view facing RIGHT. Every frame is 512x512 (strip total 2560x512), placed left to right with no gaps. Same character scale in EVERY frame (the knight is about 280 px tall standing, leaving room above him for the raised glaive). The feet stand on the SAME ground line in every frame: 40 px above the bottom edge of the frame. The hips stay horizontally centered in each frame, except where the motion says otherwise. The glaive must stay fully inside the frame. Flat solid magenta (#FF00FF) background. No shadow on the ground, no text, no frame borders, no motion lines outside the character unless asked.

Using the attached reference sheet and the attached defeat strip, create a horizontal sprite strip of 5 frames: the kneeling knight DISSOLVES into ash and echo, continuing from the last frame of the attached strip.
Frame 1: half of the body breaking into drifting grey ash and teal motes. Frame 2: only the torso and helm remain, crumbling. Frame 3: only the helm hangs in a cloud of ash. Frame 4: the empty helm falls and lies on the ground next to the fallen glaive, ash drifting up. Frame 5: the empty helm and the glaive lying on the ground, the eye slit dark, a last few teal motes rising.
Same scale and ground line.
```
Salvar: `assets/source/guardiao_morte_b_tira.png`

---

## Integração (agente de código, depois da arte)
- Recorte como o Oco (`tools/art/process_art.py`: fundo magenta, linha do chão comum, escala por tira) →
  `assets/sprites/enemy/guardiao_sheet.png` + `.json`. Em jogo: ~3 tiles de altura (96 px).
- Cena `scenes/enemy/boss_guardiao.tscn` (fora do `EnemyRespawner`, como o provisório), estados: `idle`, `walk`, `turn`,
  `sweep_windup/sweep/sweep_recover`, `charge_windup/charge_run/charge_stop`, `rise_windup/rise/rise_recover`,
  `backhand`, `shadow_sink/shadow_rise`, `phase_down/phase_up`, `hurt` (por cima), `death_a/death_b`.
- Tempos da tabela acima em `@export` (o último quadro do aviso fica parado pelo tempo do aviso). Fase 2: animações 15%
  mais rápidas + rachaduras teal e fumaça por código (shader/partículas), sem gerar tudo de novo.
- Hitbox de cada golpe só nos quadros de golpe (Layer 32), nunca no aviso. Corte ascendente: hitbox acima da cabeça.
- Regra anti-pogo: contar os quiques do player (`pogo_bounced` do `PlayerCombat`) e o tempo acima do chefe.
- Sons por golpe (aviso + golpe), densos e graves, no mesmo estilo dos outros (`gen_sfx.py`) — e a trilha própria do
  chefe (ainda a propor).
- `BossGate` continua igual: abre quando o chefe emite `died`.
