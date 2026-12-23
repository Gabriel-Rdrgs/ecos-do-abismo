# Marta, a Afinadora: arte, forja, voz e som (23/12/2026)

Hoje ela usa a folha da Liriel recolorida, um poste com lanterna, três ícones desenhados por código e um som sintetizado
(`tools/art/build_marta_provisoria.py`). O jogo funciona assim; isto aqui é para trocar.

**Mudança de 23/12 (pedido do dev): a Marta tem forja.** Princípio que pegamos do Hollow Knight: a oficina é um lugar com calor
próprio, e o martelo se ouve antes de se ver quem bate. O desenho é nosso: brasa de **âmbar**, bigorna de **cristal**, martelo de
face teal. A história não muda: ela não molda metal, ela emenda e afina o eco da arma.

**Ordem:** uma conversa para a personagem (MT1 a MT4), outra para a forja (MF1 a MF4) e os ícones (MT5) em qualquer uma. Anexe em
**todos** os pedidos `assets/source/ecovagante_referencia_01.jpg` (o estilo). Do MT2 ao MT4, anexe também a MT1 pronta; do MF2 ao
MF4, a MF1 pronta. Salve em `assets/source/marta/` com o nome do título. Se for gerar só um pouco agora: **MT1, MT2, MF1 e MF2**.

# Personagem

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

THE CHARACTER — Marta, the Tuner: a sturdy woman in her late fifties, once a cutter of memories, who now mends broken weapons.
Broad shoulders, strong forearms, tired steady face, short ash-grey hair tied under a slate-grey cloth. A heavy, scorched
dark-brown leather apron over a faded grey-green work dress with rolled sleeves. Her fingers are wrapped in thin strips of old
linen, with faint teal light in small cracks on her knuckles, like veins of repaired crystal. A tool roll hangs on her belt.
Her tool is a short, heavy hammer: dark iron head with a teal crystal face, worn wooden handle. No armour, no halo, no magic aura.

Create a character reference sheet (2048x1024): the same woman twice, full body, pure side view facing RIGHT. Left: standing
upright, the hammer hanging from her right hand. Right: working, feet apart, leaning slightly forward, the hammer raised to
shoulder height, her other hand held low in front of her as if steadying a blade. Do not draw the blade or the anvil.
Same scale. Solid flat magenta background (#FF00FF). No text, no shadows on the ground.
```

## MT2. `marta_martelando_tira` (6 quadros: longe do jogador)
A bigorna é outra peça (MF2): por isso ela bate "no ar", sempre no mesmo ponto.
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

THE CHARACTER — Marta, the Tuner: a sturdy woman in her late fifties, once a cutter of memories, who now mends broken weapons.
Broad shoulders, strong forearms, tired steady face, short ash-grey hair tied under a slate-grey cloth. A heavy, scorched
dark-brown leather apron over a faded grey-green work dress with rolled sleeves. Her fingers are wrapped in thin strips of old
linen, with faint teal light in small cracks on her knuckles, like veins of repaired crystal. A tool roll hangs on her belt.
Her tool is a short, heavy hammer: dark iron head with a teal crystal face, worn wooden handle. No armour, no halo, no magic aura.

Using the attached reference sheet, create a horizontal sprite strip of 6 frames (total 3072x512) of a WORKING loop: she hammers
something in front of her at waist height. Do NOT draw the anvil or the blade; leave that space empty.
Frame 1: hammer resting low at waist height in front of her. Frame 2: hammer rising to her shoulder. Frame 3: hammer at its highest,
body leaning back a little. Frame 4: the strike, arm straight, hammer head at waist height in front of her, body leaning forward.
Frame 5: the hammer bounces up slightly. Frame 6: she pauses and tilts her head, listening to the ringing.
The hammer lands on exactly the same point in frames 1 and 4. Feet never move.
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

THE CHARACTER — Marta, the Tuner: a sturdy woman in her late fifties, once a cutter of memories, who now mends broken weapons.
Broad shoulders, strong forearms, tired steady face, short ash-grey hair tied under a slate-grey cloth. A heavy, scorched
dark-brown leather apron over a faded grey-green work dress with rolled sleeves. Her fingers are wrapped in thin strips of old
linen, with faint teal light in small cracks on her knuckles, like veins of repaired crystal. A tool roll hangs on her belt.
Her tool is a short, heavy hammer: dark iron head with a teal crystal face, worn wooden handle. No armour, no halo, no magic aura.

Using the attached reference sheet, create a horizontal sprite strip of 3 frames (total 1536x512): she notices someone.
Frame 1: leaning over her work, hammer low, only her eyes and head turned up. Frame 2: straightening her back, the hammer going down
to her side. Frame 3: standing upright, facing RIGHT, hammer hanging from one hand, the other hand wiped on the apron.
Same scale and ground line in every frame. Do not draw the anvil.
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

THE CHARACTER — Marta, the Tuner: a sturdy woman in her late fifties, once a cutter of memories, who now mends broken weapons.
Broad shoulders, strong forearms, tired steady face, short ash-grey hair tied under a slate-grey cloth. A heavy, scorched
dark-brown leather apron over a faded grey-green work dress with rolled sleeves. Her fingers are wrapped in thin strips of old
linen, with faint teal light in small cracks on her knuckles, like veins of repaired crystal. A tool roll hangs on her belt.
Her tool is a short, heavy hammer: dark iron head with a teal crystal face, worn wooden handle. No armour, no halo, no magic aura.

Using the attached reference sheet, create a horizontal sprite strip of 4 frames (total 2048x512) of a TALKING loop: she stands
facing RIGHT, the hammer hanging from one hand. Frame 1: neutral. Frame 2: she raises her free hand, linen-wrapped, palm half open.
Frame 3: she tilts her head, listening. Frame 4: her hand lowers, back to neutral. Feet do not move. Short, practical gestures.
Do not draw the anvil.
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

# Forja

## MF1. `marta_fornalha` (a peça principal, apagada e acesa)
Fica atrás dela, na Praça. Apagada enquanto a Marta não chega; acesa quando ela se muda. A luz que treme é do jogo.
```
STYLE GUIDE — "Ecos do Abismo", a 2D side-scrolling dark fantasy metroidvania (soulslike).
Match the attached reference of the main character EXACTLY in rendering: dark ink outlines, muted desaturated painterly
colors, textured hand-painted shading with deep shadows, tattered and frayed cloth, worn materials.
Mood: ruin, melancholy, mystery, corrupted spirituality. NOT clean medieval fantasy, NOT cartoonish, NOT anime,
NOT cute, NOT warm saturated colors.
Palette (base): cold ash greys, faded black, desaturated grey-green, aged off-white, worn tarnished gold, dark mineral brown.
Lighting: neutral, even, from upper left. No dramatic background lighting.
Readability over detail. The silhouette must read clearly at small size in pure side view.

THE PLACE — Marta's forge. She mends weapons made of soul-light, so it is a smith's forge seen through a dream: old dark stone,
blackened iron, worn wood. The furnace burns lumps of AMBER instead of coal: a small, deep orange glow, the only warm light in
the picture. The anvil is a block of dull teal crystal, chipped by years of work, set on a heavy tree stump with iron bands.
Weathered, heavy, silent, lived-in. Original design, not copied from any existing game.

Create ONE image (2048x1024) with two versions of the same furnace, side by side, same size and same position in each half:
a squat, wide smith's furnace of dark cracked stone blocks with iron bands, an arched mouth facing the viewer, a short crooked
chimney, and a leather bellows attached to its right side. About one and a half times as tall as a person.
Left half: cold and unlit, grey ash in the mouth. Right half: lit, lumps of glowing amber piled in the mouth, deep orange light
only on the inner edge of the arch and the nearest stones.

Pure side view, no perspective, flat bottom edge so it can stand on a floor. Solid flat magenta background (#FF00FF). No ground, no
shadow on the ground, no people, no text.
```

## MF2. `marta_bigorna` (bigorna e ferramentas, 4 peças soltas)
```
STYLE GUIDE — "Ecos do Abismo", a 2D side-scrolling dark fantasy metroidvania (soulslike).
Match the attached reference of the main character EXACTLY in rendering: dark ink outlines, muted desaturated painterly
colors, textured hand-painted shading with deep shadows, tattered and frayed cloth, worn materials.
Mood: ruin, melancholy, mystery, corrupted spirituality. NOT clean medieval fantasy, NOT cartoonish, NOT anime,
NOT cute, NOT warm saturated colors.
Palette (base): cold ash greys, faded black, desaturated grey-green, aged off-white, worn tarnished gold, dark mineral brown.
Lighting: neutral, even, from upper left. No dramatic background lighting.
Readability over detail. The silhouette must read clearly at small size in pure side view.

THE PLACE — Marta's forge. She mends weapons made of soul-light, so it is a smith's forge seen through a dream: old dark stone,
blackened iron, worn wood. The furnace burns lumps of AMBER instead of coal: a small, deep orange glow, the only warm light in
the picture. The anvil is a block of dull teal crystal, chipped by years of work, set on a heavy tree stump with iron bands.
Weathered, heavy, silent, lived-in. Original design, not copied from any existing game.

Create ONE image (2048x1024) with four separate objects in a row, well apart from each other, same scale:
1) the anvil: a chipped block of dull teal crystal shaped roughly like an anvil, on a tree stump with iron bands, waist-high to a
person; 2) a low stone trough with dark water and thin mist, a pair of iron tongs leaning on it; 3) a leaning wooden rack holding
three broken old weapons: a snapped sword, an axe head with no handle, a cracked dagger; 4) a rough wooden crate with dull lumps
of raw amber and a folded leather cloth on top.

Pure side view, no perspective, flat bottom edge so it can stand on a floor. Solid flat magenta background (#FF00FF). No ground, no
shadow on the ground, no people, no text.
```

## MF3. `marta_abrigo` (o telhado da oficina, atrás de tudo)
```
STYLE GUIDE — "Ecos do Abismo", a 2D side-scrolling dark fantasy metroidvania (soulslike).
Match the attached reference of the main character EXACTLY in rendering: dark ink outlines, muted desaturated painterly
colors, textured hand-painted shading with deep shadows, tattered and frayed cloth, worn materials.
Mood: ruin, melancholy, mystery, corrupted spirituality. NOT clean medieval fantasy, NOT cartoonish, NOT anime,
NOT cute, NOT warm saturated colors.
Palette (base): cold ash greys, faded black, desaturated grey-green, aged off-white, worn tarnished gold, dark mineral brown.
Lighting: neutral, even, from upper left. No dramatic background lighting.
Readability over detail. The silhouette must read clearly at small size in pure side view.

THE PLACE — Marta's forge. She mends weapons made of soul-light, so it is a smith's forge seen through a dream: old dark stone,
blackened iron, worn wood. The furnace burns lumps of AMBER instead of coal: a small, deep orange glow, the only warm light in
the picture. The anvil is a block of dull teal crystal, chipped by years of work, set on a heavy tree stump with iron bands.
Weathered, heavy, silent, lived-in. Original design, not copied from any existing game.

Create ONE image (2048x1024): the shelter of the forge, an open lean-to seen from the front in pure side view. Two crooked dark
wooden posts and a sagging slate roof patched with cloth, one side leaning on a broken stone column. Hanging under the roof beam:
a few old blades, small shards of teal crystal tied with string, and an iron hook with a chain. Between the posts there is NOTHING:
fill that opening with the same magenta, so the furnace can be placed behind it. About twice as tall as a person and three times
as wide.

Pure side view, no perspective, flat bottom edge so it can stand on a floor. Solid flat magenta background (#FF00FF). No ground, no
shadow on the ground, no people, no text.
```

## MF4. `marta_oficina_mina` (o canto dela na Mina, antes de mudar)
Na Mina ela trabalha com o que sobrou: pequeno, improvisado, quase apagado. O contraste com a Praça conta a mudança.
```
STYLE GUIDE — "Ecos do Abismo", a 2D side-scrolling dark fantasy metroidvania (soulslike).
Match the attached reference of the main character EXACTLY in rendering: dark ink outlines, muted desaturated painterly
colors, textured hand-painted shading with deep shadows, tattered and frayed cloth, worn materials.
Mood: ruin, melancholy, mystery, corrupted spirituality. NOT clean medieval fantasy, NOT cartoonish, NOT anime,
NOT cute, NOT warm saturated colors.
Palette (base): cold ash greys, faded black, desaturated grey-green, aged off-white, worn tarnished gold, dark mineral brown.
Lighting: neutral, even, from upper left. No dramatic background lighting.
Readability over detail. The silhouette must read clearly at small size in pure side view.

THE PLACE — Marta's forge. She mends weapons made of soul-light, so it is a smith's forge seen through a dream: old dark stone,
blackened iron, worn wood. The furnace burns lumps of AMBER instead of coal: a small, deep orange glow, the only warm light in
the picture. The anvil is a block of dull teal crystal, chipped by years of work, set on a heavy tree stump with iron bands.
Weathered, heavy, silent, lived-in. Original design, not copied from any existing game.

Create ONE image (1024x1024) of a poor, improvised version of this forge, one single object group: a small ring of cave stones with
two or three glowing pieces of amber inside, a cracked slab of dull teal crystal on a broken mine-cart wheel used as an anvil, and a
torn blanket and a small bundle beside it. Low to the ground, at most waist-high to a person. Sad, temporary, careful.

Pure side view, no perspective, flat bottom edge so it can stand on a floor. Solid flat magenta background (#FF00FF). No ground, no
shadow on the ground, no people, no text.
```

# Voz e som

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

## MS3. Martelada na bigorna de cristal, 1,2 segundo (`MS3_marta_martelo`)
Toca a cada batida dela e se ouve de longe: é assim que se acha a Marta. **Gere 3 variações** (`_1`, `_2`, `_3`).
```
A single heavy hammer blow on a thick block of crystal: a dull, solid, low impact first, then a muted glassy ring with a low pitch that decays naturally in a wide stone hall. Weighty, calm, patient work. Not a bright metal clang, no sparkle, no music, only one hit. 1.2 seconds.
```

## MS4. Brasa da fornalha, 8 segundos, em laço (`MS4_marta_fornalha`)
```
The quiet steady sound of a small furnace burning resin: a low soft roar, slow occasional crackles, one distant breath of leather bellows. Warm, close, dark, constant level so it can loop, no wind, no voices, no music. 8 seconds.
```
