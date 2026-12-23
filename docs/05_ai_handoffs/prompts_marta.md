# Marta, a Afinadora: arte, voz e som (23/12/2026)

Hoje ela usa a folha da Liriel recolorida, três ícones desenhados por código e um som sintetizado
(`tools/art/build_marta_provisoria.py`). O jogo funciona assim; isto aqui é para trocar. Uma conversa só para as imagens,
na ordem. Anexe em **todos** os pedidos `assets/source/ecovagante_referencia_01.jpg` (o estilo) e, do MT2 em diante, também a
MT1 pronta. Salve em `assets/source/marta/` com o nome do título. Os prompts já vão completos: copie e cole.

## MT1. `marta_referencia` (folha de referência)
```
STYLE GUIDE — "Ecos do Abismo", a 2D side-scrolling dark fantasy metroidvania (soulslike).
Match the attached reference of the main character EXACTLY in rendering: dark ink outlines, muted desaturated painterly
colors, textured hand-painted shading with deep shadows, tattered and frayed cloth, worn materials.
Mood: ruin, melancholy, mystery, corrupted spirituality. NOT clean medieval fantasy, NOT cartoonish, NOT anime,
NOT cute, NOT warm saturated colors.
Palette (base): cold ash greys, faded black, desaturated grey-green, aged off-white, worn tarnished gold, dark mineral brown.
Lighting: neutral, even, from upper left. No dramatic background lighting.
Readability over detail. The silhouette must read clearly at small size in pure side view.

THE CHARACTER — Marta, the Tuner: a sturdy woman in her late fifties, once a cutter of memories, who now mends what broke.
Strong forearms, tired steady face, short ash-grey hair tied under a slate-grey cloth. A heavy, worn dark-brown leather
apron over a faded grey-green work dress with rolled sleeves. Her fingers are wrapped in thin strips of old linen, with faint
teal light in small cracks on her knuckles, like veins of repaired crystal. A tool roll hangs on her belt.
She is not a blacksmith: no anvil, no hammer, no fire, no metal armour. No halo, no magic aura.

Create a character reference sheet (2048x1024): the same woman twice, full body, standing in pure side view facing RIGHT, and
kneeling on one knee in pure side view facing RIGHT, sorting small teal crystal shards on a cloth on the ground.
Same scale. Solid flat magenta background (#FF00FF). No text, no shadows on the ground.
```

## MT2. `marta_emendando_tira` (4 quadros: longe do jogador)
```
STYLE GUIDE — "Ecos do Abismo", a 2D side-scrolling dark fantasy metroidvania (soulslike).
Match the attached reference of the main character EXACTLY in rendering: dark ink outlines, muted desaturated painterly
colors, textured hand-painted shading with deep shadows, tattered and frayed cloth, worn materials.
Mood: ruin, melancholy, mystery, corrupted spirituality. NOT clean medieval fantasy, NOT cartoonish, NOT anime,
NOT cute, NOT warm saturated colors.
Palette (base): cold ash greys, faded black, desaturated grey-green, aged off-white, worn tarnished gold, dark mineral brown.
Lighting: neutral, even, from upper left. No dramatic background lighting.
Readability over detail. The silhouette must read clearly at small size in pure side view.

FRAME RULES: pure side view facing RIGHT. Every frame is 512x512, placed left to right with no gaps. Same character
scale in EVERY frame. The feet (or knees, or stool) stand on the SAME ground line in every frame: 40 px above the
bottom edge of the frame. The character stays horizontally centered in each frame. Everything stays fully inside the
frame. Flat solid magenta (#FF00FF) background. No shadow on the ground, no text, no frame borders, no motion lines.

THE CHARACTER — Marta, the Tuner: a sturdy woman in her late fifties, once a cutter of memories, who now mends what broke.
Strong forearms, tired steady face, short ash-grey hair tied under a slate-grey cloth. A heavy, worn dark-brown leather
apron over a faded grey-green work dress with rolled sleeves. Her fingers are wrapped in thin strips of old linen, with faint
teal light in small cracks on her knuckles, like veins of repaired crystal. A tool roll hangs on her belt.
She is not a blacksmith: no anvil, no hammer, no fire, no metal armour. No halo, no magic aura.

Using the attached reference sheet, create a horizontal sprite strip of 4 frames (total 2048x512) of an IDLE loop: she kneels
facing RIGHT over a cloth with small teal crystal shards. Frame 1: she holds two shards close together. Frame 2: they touch, a
faint teal glint between them. Frame 3: she lifts them to her ear and listens, eyes closed. Frame 4: back towards frame 1.
Small movements. The cloth stays in the same place in every frame.
```

## MT3. `marta_levanta_tira` (3 quadros: percebe o jogador)
```
STYLE GUIDE — "Ecos do Abismo", a 2D side-scrolling dark fantasy metroidvania (soulslike).
Match the attached reference of the main character EXACTLY in rendering: dark ink outlines, muted desaturated painterly
colors, textured hand-painted shading with deep shadows, tattered and frayed cloth, worn materials.
Mood: ruin, melancholy, mystery, corrupted spirituality. NOT clean medieval fantasy, NOT cartoonish, NOT anime,
NOT cute, NOT warm saturated colors.
Palette (base): cold ash greys, faded black, desaturated grey-green, aged off-white, worn tarnished gold, dark mineral brown.
Lighting: neutral, even, from upper left. No dramatic background lighting.
Readability over detail. The silhouette must read clearly at small size in pure side view.

FRAME RULES: pure side view facing RIGHT. Every frame is 512x512, placed left to right with no gaps. Same character
scale in EVERY frame. The feet (or knees, or stool) stand on the SAME ground line in every frame: 40 px above the
bottom edge of the frame. The character stays horizontally centered in each frame. Everything stays fully inside the
frame. Flat solid magenta (#FF00FF) background. No shadow on the ground, no text, no frame borders, no motion lines.

THE CHARACTER — Marta, the Tuner: a sturdy woman in her late fifties, once a cutter of memories, who now mends what broke.
Strong forearms, tired steady face, short ash-grey hair tied under a slate-grey cloth. A heavy, worn dark-brown leather
apron over a faded grey-green work dress with rolled sleeves. Her fingers are wrapped in thin strips of old linen, with faint
teal light in small cracks on her knuckles, like veins of repaired crystal. A tool roll hangs on her belt.
She is not a blacksmith: no anvil, no hammer, no fire, no metal armour. No halo, no magic aura.

Using the attached reference sheet and the attached idle strip, create a horizontal sprite strip of 3 frames (total 1536x512):
she notices someone. Frame 1: kneeling as in the idle strip, head turned up. Frame 2: rising, one hand on her knee, the shards
going into her apron pocket. Frame 3: standing upright, facing RIGHT, hands wiped on the apron.
Same scale and ground line in every frame.
```

## MT4. `marta_falando_tira` (4 quadros: conversa)
```
STYLE GUIDE — "Ecos do Abismo", a 2D side-scrolling dark fantasy metroidvania (soulslike).
Match the attached reference of the main character EXACTLY in rendering: dark ink outlines, muted desaturated painterly
colors, textured hand-painted shading with deep shadows, tattered and frayed cloth, worn materials.
Mood: ruin, melancholy, mystery, corrupted spirituality. NOT clean medieval fantasy, NOT cartoonish, NOT anime,
NOT cute, NOT warm saturated colors.
Palette (base): cold ash greys, faded black, desaturated grey-green, aged off-white, worn tarnished gold, dark mineral brown.
Lighting: neutral, even, from upper left. No dramatic background lighting.
Readability over detail. The silhouette must read clearly at small size in pure side view.

FRAME RULES: pure side view facing RIGHT. Every frame is 512x512, placed left to right with no gaps. Same character
scale in EVERY frame. The feet (or knees, or stool) stand on the SAME ground line in every frame: 40 px above the
bottom edge of the frame. The character stays horizontally centered in each frame. Everything stays fully inside the
frame. Flat solid magenta (#FF00FF) background. No shadow on the ground, no text, no frame borders, no motion lines.

THE CHARACTER — Marta, the Tuner: a sturdy woman in her late fifties, once a cutter of memories, who now mends what broke.
Strong forearms, tired steady face, short ash-grey hair tied under a slate-grey cloth. A heavy, worn dark-brown leather
apron over a faded grey-green work dress with rolled sleeves. Her fingers are wrapped in thin strips of old linen, with faint
teal light in small cracks on her knuckles, like veins of repaired crystal. A tool roll hangs on her belt.
She is not a blacksmith: no anvil, no hammer, no fire, no metal armour. No halo, no magic aura.

Using the attached reference sheet, create a horizontal sprite strip of 4 frames (total 2048x512) of a TALKING loop: she stands
facing RIGHT. Frame 1: neutral, arms at her sides. Frame 2: she raises a small crystal tuning fork at chest height. Frame 3: she
tilts her head towards it, listening. Frame 4: she lowers it, back to neutral. Feet do not move. Short, practical gestures.
```

## MT5. `marta_icones` (3 ícones numa imagem)
```
STYLE GUIDE — "Ecos do Abismo", a 2D side-scrolling dark fantasy metroidvania (soulslike).
Match the attached reference of the main character EXACTLY in rendering: dark ink outlines, muted desaturated painterly
colors, textured hand-painted shading with deep shadows, tattered and frayed cloth, worn materials.
Mood: ruin, melancholy, mystery, corrupted spirituality. NOT clean medieval fantasy, NOT cartoonish, NOT anime,
NOT cute, NOT warm saturated colors.
Palette (base): cold ash greys, faded black, desaturated grey-green, aged off-white, worn tarnished gold, dark mineral brown.
Lighting: neutral, even, from upper left. No dramatic background lighting.
Readability over detail. The silhouette must read clearly at small size in pure side view.

Create ONE image (1536x512) with three separate inventory icons in a row, each centred in its own 512x512 area, big and readable
at 32 pixels, dark ink outline:
1) a broken shard of dull teal crystal, uneven, with a flat cut on one side and a small chip next to it;
2) a rarer shard, long and symmetrical, pale aged white with a thin worn-gold light inside, no cut marks;
3) an old tuning fork carved from teal crystal, with a short dark wooden handle wrapped in worn brass wire.
Solid flat magenta background (#FF00FF). No text, no frames, no circles behind the icons.
```

## MT6. Lanterna do lugar dela, `marta_lanterna` (opcional; hoje é um poste desenhado por código)
```
STYLE GUIDE — "Ecos do Abismo", a 2D side-scrolling dark fantasy metroidvania (soulslike).
Match the attached reference of the main character EXACTLY in rendering: dark ink outlines, muted desaturated painterly
colors, textured hand-painted shading with deep shadows, tattered and frayed cloth, worn materials.
Mood: ruin, melancholy, mystery, corrupted spirituality. NOT clean medieval fantasy, NOT cartoonish, NOT anime,
NOT cute, NOT warm saturated colors.
Palette (base): cold ash greys, faded black, desaturated grey-green, aged off-white, worn tarnished gold, dark mineral brown.
Lighting: neutral, even, from upper left. No dramatic background lighting.
Readability over detail. The silhouette must read clearly at small size in pure side view.

Create ONE image (1024x1024) with two versions of the same object, side by side, same scale: a tall crooked iron post with a small
hanging lantern, chips of teal crystal tied to it with string. Left: unlit, cold. Right: lit, a small warm amber flame inside.
Pure side view. Solid flat magenta background (#FF00FF). No ground, no text.
```

## VN9. Voz, `VN9_marta` (ElevenLabs, **Voice Design**)
O passo a passo é o das outras vozes (histórico do Git de `prompts_faltando.md`, commit 40ccab0): crie a voz com o bloco 1, salve,
e gere o áudio com o bloco 2 em *Text to Speech*. Sem duração: aqui quem manda é o texto.
1. Descrição:
```
A sturdy craftswoman in her late fifties with a low, dry, slightly rough voice. She speaks in short, plain, unhurried phrases, as if her hands were busy. Kind without showing it, perfect audio quality.
```

2. Texto:
```
Mm. Torr.

Dagu, hem.

Oru vask?

Hadda morun, tol bekka drem.

Eh, varro dun, salk ombe terrun haldo.

Gorra, tem uldo bar, kenna dovre, mm, olun.
```

## MS1. Afinar, 2 segundos (`MS1_marta_afina`)
Toca quando a arma sobe de nível, no menu: tem de soar bem repetido.
```
A crystal tuning fork is struck once, softly. A second, slightly detuned note joins it and slowly slides until both become one pure, warm, low tone, then it fades. Intimate, dry, dark, no melody, no music, no sparkle, no high-pitched chime. 2 seconds.
```

## MS2. Pegar uma Lasca de Eco, 0,8 segundo (`MS2_lasca_pega`)
Hoje usa o som comum de item.
```
A small shard of crystal is picked up from stone: a tiny dull glass tick, then a very short, quiet hum that sounds like the end of a whispered word. Dark, close, dry, no music, no sparkle. 0.8 seconds.
```
