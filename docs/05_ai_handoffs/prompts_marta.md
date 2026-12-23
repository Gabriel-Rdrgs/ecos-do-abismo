# Marta, a Afinadora: arte, forja, voz e som (23/12/2026)

Hoje ela usa a folha da Liriel recolorida, um poste com lanterna, três ícones desenhados por código e um som sintetizado
(`tools/art/build_marta_provisoria.py`). O jogo funciona assim; isto aqui é para trocar.

**Mudança de 23/12 (pedido do dev): a Marta tem forja.** Princípio que pegamos do Hollow Knight: a oficina é um lugar com calor
próprio, e o martelo se ouve antes de se ver quem bate. O desenho é nosso: brasa de **âmbar**, bigorna de **cristal**, martelo de
face teal. A história não muda: ela não molda metal, ela emenda e afina o eco da arma.

**Visual novo (23/12; o primeiro resultado não agradou ao dev).** A Marta antiga era "ferreira robusta de avental": serve em qualquer jogo.
A Liriel e a Elowen funcionam porque cada uma tem **silhueta só dela**, **um brilho só** e **algo que não é deste mundo**. A Marta agora:
- **uns trinta anos**, alta e esguia, cabelo preto comprido com as pontas cor de cinza;
- **o braço direito de cristal**, quebrado e remontado, com as rachaduras preenchidas de **ouro gasto**. É a fala dela em forma de corpo:
  "Rachadura não se tampa. Se preenche.";
- **um manto de lascas** nas costas: as sobras dos cortes que ela fez. Ela carrega o que cortou.

**Ordem:** uma conversa para a personagem (MT1 a MT4), outra para a forja (MF1 a MF4) e os ícones (MT5) em qualquer uma. Anexe em
**todos** os pedidos `assets/source/ecovagante_referencia_01.jpg` (o estilo). Nos da personagem, anexe também
`assets/source/liriel/liriel_referencia.jpg` e `assets/source/elowen/elowen_referencia.jpg`. Do MT2 ao MT4, mais a MT1 nova; do MF2 ao
MF4, a MF1 pronta. Salve em `assets/source/marta/` com o nome do título. Se for gerar só um pouco agora: **MT1, MT2, MF1 e MF2**.

# Personagem

## MT1. `marta_referencia` (folha de referência)
Comece numa **conversa nova**: na antiga, o gerador tende a repetir a Marta anterior. Só siga para a MT2 quando gostar desta. Se o braço
vier como armadura, responda: `The arm is not armor. It is her own arm, made of cracked translucent crystal, repaired with gold.`
```
STYLE GUIDE — "Ecos do Abismo", a 2D side-scrolling dark fantasy metroidvania (soulslike).
Match the attached reference of the main character EXACTLY in rendering: dark ink outlines, muted desaturated painterly
colors, textured hand-painted shading with deep shadows, tattered and frayed cloth, worn materials.
Mood: ruin, melancholy, mystery, corrupted spirituality. NOT clean medieval fantasy, NOT cartoonish, NOT anime,
NOT cute, NOT warm saturated colors.
The attached sheets of Liriel and Elowen are from the SAME game: match their line weight, elegant elongated proportions, layered
ragged clothing and level of detail. She must look like she stands beside them, without copying their clothes or faces.
Palette (base): cold ash greys, faded black, desaturated grey-green, aged off-white, worn tarnished gold, dark mineral brown.
Lighting: neutral, even, from upper left. No dramatic background lighting.
Readability over detail. The silhouette must read clearly at small size in pure side view.

THE CHARACTER (keep identical in every image): "Marta, the Tuner", a tall, lean adult woman of about thirty, once a cutter of
memories, who now mends what broke. Sharp, quiet face, high cheekbones, light-brown skin dusted with ash, dark tired eyes that look
as if she is listening. Long black hair, uneven, tied high and falling down her back, its last third turned ash-white.
HER RIGHT ARM, from the shoulder to the fingertips, IS MADE OF CRYSTAL: dull translucent teal, shattered long ago and put back
together piece by piece, every crack filled with thin seams of worn GOLD. A faint teal light sleeps inside it (the only glow on her).
She wears a long, narrow, high-collared sleeveless coat of faded black leather and charcoal cloth, split at the sides, with scorched,
frayed edges almost touching the ground; a faded rust-brown sash; dark wrapped boots. Her left arm is wrapped in grey cloth.
From her shoulders, down her back, hangs a MANTLE OF SHARDS: rows of small dull crystal splinters tied on threads, uneven lengths,
like a ragged cape of silent chimes. Her hammer has a long thin dark handle and a small heavy head of teal crystal bound in gold.
Silhouette: tall and narrow, long tied hair, ragged fringe of shards behind her, long thin hammer.
Practical, dignified, fully covered. NOT a typical blacksmith: no apron, no bulky body, no rolled sleeves, no headscarf.
Standing height: about 245 px from feet to the top of the head.

Create a character reference sheet, 3 images side by side, same scale (each 512x512, total 1536x512):
1) pure side view facing RIGHT, standing, the crystal arm nearest to the viewer, the hammer held low in the crystal hand, its head
near the ground;
2) the same pose as a flat solid dark silhouette only (to check readability);
3) three-quarter front view to show the face, the crystal arm with its gold seams, the high collar and the mantle of shards behind.
Solid flat magenta background (#FF00FF). No text, no shadows on the ground.
```

## MT2. `marta_martelando_tira` (6 quadros: longe do jogador)
A bigorna é outra peça (MF2): por isso ela bate "no ar", sempre no mesmo ponto.
```
STYLE GUIDE — "Ecos do Abismo", a 2D side-scrolling dark fantasy metroidvania (soulslike).
Match the attached reference of the main character EXACTLY in rendering: dark ink outlines, muted desaturated painterly
colors, textured hand-painted shading with deep shadows, tattered and frayed cloth, worn materials.
Mood: ruin, melancholy, mystery, corrupted spirituality. NOT clean medieval fantasy, NOT cartoonish, NOT anime,
NOT cute, NOT warm saturated colors.
The attached sheets of Liriel and Elowen are from the SAME game: match their line weight, elegant elongated proportions, layered
ragged clothing and level of detail. She must look like she stands beside them, without copying their clothes or faces.
Palette (base): cold ash greys, faded black, desaturated grey-green, aged off-white, worn tarnished gold, dark mineral brown.
Lighting: neutral, even, from upper left. No dramatic background lighting.
Readability over detail. The silhouette must read clearly at small size in pure side view.

FRAME RULES: pure side view facing RIGHT. Every frame is 512x512, placed left to right with no gaps. Same character
scale in EVERY frame. The feet (or knees, or stool) stand on the SAME ground line in every frame: 40 px above the
bottom edge of the frame. The character stays horizontally centered in each frame. Everything stays fully inside the
frame. Flat solid magenta (#FF00FF) background. No shadow on the ground, no text, no frame borders, no motion lines.

THE CHARACTER (keep identical in every image): "Marta, the Tuner", a tall, lean adult woman of about thirty, once a cutter of
memories, who now mends what broke. Sharp, quiet face, high cheekbones, light-brown skin dusted with ash, dark tired eyes that look
as if she is listening. Long black hair, uneven, tied high and falling down her back, its last third turned ash-white.
HER RIGHT ARM, from the shoulder to the fingertips, IS MADE OF CRYSTAL: dull translucent teal, shattered long ago and put back
together piece by piece, every crack filled with thin seams of worn GOLD. A faint teal light sleeps inside it (the only glow on her).
She wears a long, narrow, high-collared sleeveless coat of faded black leather and charcoal cloth, split at the sides, with scorched,
frayed edges almost touching the ground; a faded rust-brown sash; dark wrapped boots. Her left arm is wrapped in grey cloth.
From her shoulders, down her back, hangs a MANTLE OF SHARDS: rows of small dull crystal splinters tied on threads, uneven lengths,
like a ragged cape of silent chimes. Her hammer has a long thin dark handle and a small heavy head of teal crystal bound in gold.
Silhouette: tall and narrow, long tied hair, ragged fringe of shards behind her, long thin hammer.
Practical, dignified, fully covered. NOT a typical blacksmith: no apron, no bulky body, no rolled sleeves, no headscarf.
Standing height: about 245 px from feet to the top of the head.

Using the attached reference sheet, create a horizontal sprite strip of 6 frames (total 3072x512) of a WORKING loop: she tunes
something in front of her at waist height, with slow, precise, almost ceremonial hammer blows. The crystal arm holds the hammer. Do NOT draw the anvil or the blade; leave that space empty.
Frame 1: hammer resting low at waist height in front of her. Frame 2: hammer rising to her shoulder. Frame 3: hammer at its highest,
body leaning back a little. Frame 4: the strike, arm straight, hammer head at waist height in front of her, body leaning forward.
Frame 5: the hammer bounces up slightly. Frame 6: she pauses, eyes closed, head tilted, listening to the
ringing. The mantle of shards sways slightly, half a beat behind her body.
The hammer lands on exactly the same point in frames 1 and 4. Feet never move.
```

## MT3. `marta_levanta_tira` (3 quadros: percebe o jogador)
```
STYLE GUIDE — "Ecos do Abismo", a 2D side-scrolling dark fantasy metroidvania (soulslike).
Match the attached reference of the main character EXACTLY in rendering: dark ink outlines, muted desaturated painterly
colors, textured hand-painted shading with deep shadows, tattered and frayed cloth, worn materials.
Mood: ruin, melancholy, mystery, corrupted spirituality. NOT clean medieval fantasy, NOT cartoonish, NOT anime,
NOT cute, NOT warm saturated colors.
The attached sheets of Liriel and Elowen are from the SAME game: match their line weight, elegant elongated proportions, layered
ragged clothing and level of detail. She must look like she stands beside them, without copying their clothes or faces.
Palette (base): cold ash greys, faded black, desaturated grey-green, aged off-white, worn tarnished gold, dark mineral brown.
Lighting: neutral, even, from upper left. No dramatic background lighting.
Readability over detail. The silhouette must read clearly at small size in pure side view.

FRAME RULES: pure side view facing RIGHT. Every frame is 512x512, placed left to right with no gaps. Same character
scale in EVERY frame. The feet (or knees, or stool) stand on the SAME ground line in every frame: 40 px above the
bottom edge of the frame. The character stays horizontally centered in each frame. Everything stays fully inside the
frame. Flat solid magenta (#FF00FF) background. No shadow on the ground, no text, no frame borders, no motion lines.

THE CHARACTER (keep identical in every image): "Marta, the Tuner", a tall, lean adult woman of about thirty, once a cutter of
memories, who now mends what broke. Sharp, quiet face, high cheekbones, light-brown skin dusted with ash, dark tired eyes that look
as if she is listening. Long black hair, uneven, tied high and falling down her back, its last third turned ash-white.
HER RIGHT ARM, from the shoulder to the fingertips, IS MADE OF CRYSTAL: dull translucent teal, shattered long ago and put back
together piece by piece, every crack filled with thin seams of worn GOLD. A faint teal light sleeps inside it (the only glow on her).
She wears a long, narrow, high-collared sleeveless coat of faded black leather and charcoal cloth, split at the sides, with scorched,
frayed edges almost touching the ground; a faded rust-brown sash; dark wrapped boots. Her left arm is wrapped in grey cloth.
From her shoulders, down her back, hangs a MANTLE OF SHARDS: rows of small dull crystal splinters tied on threads, uneven lengths,
like a ragged cape of silent chimes. Her hammer has a long thin dark handle and a small heavy head of teal crystal bound in gold.
Silhouette: tall and narrow, long tied hair, ragged fringe of shards behind her, long thin hammer.
Practical, dignified, fully covered. NOT a typical blacksmith: no apron, no bulky body, no rolled sleeves, no headscarf.
Standing height: about 245 px from feet to the top of the head.

Using the attached reference sheet, create a horizontal sprite strip of 3 frames (total 1536x512): she notices someone.
Frame 1: leaning over her work, hammer low, only her eyes and head turned up. Frame 2: straightening her back, the hammer going down
to her side. Frame 3: standing upright, facing RIGHT, the hammer
resting upright beside her like a staff, the light in her crystal arm a little brighter.
Same scale and ground line in every frame. Do not draw the anvil.
```

## MT4. `marta_falando_tira` (4 quadros: conversa)
```
STYLE GUIDE — "Ecos do Abismo", a 2D side-scrolling dark fantasy metroidvania (soulslike).
Match the attached reference of the main character EXACTLY in rendering: dark ink outlines, muted desaturated painterly
colors, textured hand-painted shading with deep shadows, tattered and frayed cloth, worn materials.
Mood: ruin, melancholy, mystery, corrupted spirituality. NOT clean medieval fantasy, NOT cartoonish, NOT anime,
NOT cute, NOT warm saturated colors.
The attached sheets of Liriel and Elowen are from the SAME game: match their line weight, elegant elongated proportions, layered
ragged clothing and level of detail. She must look like she stands beside them, without copying their clothes or faces.
Palette (base): cold ash greys, faded black, desaturated grey-green, aged off-white, worn tarnished gold, dark mineral brown.
Lighting: neutral, even, from upper left. No dramatic background lighting.
Readability over detail. The silhouette must read clearly at small size in pure side view.

FRAME RULES: pure side view facing RIGHT. Every frame is 512x512, placed left to right with no gaps. Same character
scale in EVERY frame. The feet (or knees, or stool) stand on the SAME ground line in every frame: 40 px above the
bottom edge of the frame. The character stays horizontally centered in each frame. Everything stays fully inside the
frame. Flat solid magenta (#FF00FF) background. No shadow on the ground, no text, no frame borders, no motion lines.

THE CHARACTER (keep identical in every image): "Marta, the Tuner", a tall, lean adult woman of about thirty, once a cutter of
memories, who now mends what broke. Sharp, quiet face, high cheekbones, light-brown skin dusted with ash, dark tired eyes that look
as if she is listening. Long black hair, uneven, tied high and falling down her back, its last third turned ash-white.
HER RIGHT ARM, from the shoulder to the fingertips, IS MADE OF CRYSTAL: dull translucent teal, shattered long ago and put back
together piece by piece, every crack filled with thin seams of worn GOLD. A faint teal light sleeps inside it (the only glow on her).
She wears a long, narrow, high-collared sleeveless coat of faded black leather and charcoal cloth, split at the sides, with scorched,
frayed edges almost touching the ground; a faded rust-brown sash; dark wrapped boots. Her left arm is wrapped in grey cloth.
From her shoulders, down her back, hangs a MANTLE OF SHARDS: rows of small dull crystal splinters tied on threads, uneven lengths,
like a ragged cape of silent chimes. Her hammer has a long thin dark handle and a small heavy head of teal crystal bound in gold.
Silhouette: tall and narrow, long tied hair, ragged fringe of shards behind her, long thin hammer.
Practical, dignified, fully covered. NOT a typical blacksmith: no apron, no bulky body, no rolled sleeves, no headscarf.
Standing height: about 245 px from feet to the top of the head.

Using the attached reference sheet, create a horizontal sprite strip of 4 frames (total 2048x512) of a TALKING loop: she stands
facing RIGHT, the hammer resting beside her like a staff. Frame 1: neutral. Frame 2: she raises her crystal hand, fingers half open, as if feeling
a sound in the air.
Frame 3: she tilts her head, listening. Frame 4: the crystal hand lowers, back to neutral. Feet do not move. Short, practical gestures.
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
A woman of about thirty with a low, calm, slightly husky voice. She speaks in short, plain, unhurried phrases, softly, as if she were listening to something else at the same time. Dry, precise, kind without showing it, perfect audio quality.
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
