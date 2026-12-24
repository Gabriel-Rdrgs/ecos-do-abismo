# Pântano: Rei dos Esporos

> Só o que **falta** gerar. **Um bloco = uma imagem:** copie o bloco inteiro e cole. Antes de cada bloco está o que anexar.
> Salve em `assets/source/pantano/` com o nome do título e me avise. Regras, ordem e checklist: `../prompts_arte_pantano.md`.


Chefe em duas fases: **sentado e fundido ao trono** (fase 1) e **de pé** (fase 2). O trono é a peça P4 (separado):
nas tiras da fase 1, desenhe **só o Rei sentado, sem o trono**, com as raízes descendo até a linha do chão (o jogo põe
o trono atrás). Aparáveis em **teal** (esporo teal, raiz, cetro); não aparáveis em **laranja** (chuva, pisão, salto,
sacudida). O lampejo branco antes do cetro e da raiz o jogo desenha. Células de **768 × 768**.

### R2 Sentado, respirando (fase 1): `pantano_rei_seated_idle_tira.png`

4 quadros, no jogo: **laço**. Anexe `pantano_rei_referencia.png`.

```
STYLE GUIDE — "Ecos do Abismo", a 2D side-scrolling dark fantasy metroidvania. Area: THE ROTTING MARSH, a drowned academy of Oracles sunk into a bog, where young Oracles learned to edit memories and the most devoted tried it on themselves: where a memory was taken out, fungus grew.
Mood: stifling and pitiful: everything is damp, slow and half alive, and every monster was a student who wanted to get it right. Ruin, melancholy, mystery. NOT clean medieval fantasy, NOT cartoonish, NOT anime, NOT a cute mushroom forest.
Rendering: stylized hand-painted 2D game art, crisp readable silhouette, soft cel-like shading, subtle texture, clean edges suitable for a game sprite. No photorealism, no 3D render look.
Palette (base): desaturated moss-olive and peat brown (the dominant color of the area), cold grey academy stone, faded black, aged off-white paper and robes, worn gold only on old fittings. Accents only where asked: a sickly pale yellow-green for spores, spectral TEAL for echoes and parryable attacks, igneous ORANGE only for attacks that cannot be parried.
Lighting: neutral, even, from upper left.
Readability over detail. The silhouette must read clearly at small size in pure side view.

THE CHARACTER (keep identical in every image): "the Spore King", once the Rector of the drowned academy, the first Oracle to erase his own memory; his students copied him. A large, heavy, stooped figure in the rotten remains of a long dark academic gown with a worn gold chain of office. His head is lost under a huge WIDE, JAGGED MUSHROOM CAP that reads as a CROWN: peat-brown on top with pale yellow-green gills, its rim cut in points. Under the cap only darkness and two faint pale eyes. Pale fungus grows over his shoulders and back. In his right hand, the Rector's long STAFF of office, overgrown with fungus (his scepter). When seated, thick ROOTS run from his legs and back into the throne. He breathes the whole marsh: his chest and cap swell and shrink slowly.

Using the attached reference image (same character, same scale, same ground line), create a horizontal sprite strip of 4 frames, pure side view facing RIGHT:
Frame 1: seated (no throne drawn), roots from his legs and back going down to the ground line, the cap relaxed.
Frame 2: chest and cap swelling slowly.
Frame 3: at the fullest breath, a few spores drifting up.
Frame 4: breathing out (loops with frame 1).
FRAME RULES: exactly 4 frames, each 768x768 (strip total 3072x768), left to right with no gaps and no borders. Standing, he is about 700 px tall (seated, about 520 px). His feet (or the base of the throne roots) stay on the SAME ground line in every frame, 60 px above the bottom edge, and the body stays horizontally centered. Same scale in every frame. Flat solid magenta (#FF00FF) background. No ground shadow, no text, no frame numbers, no motion lines, no sparks or effects (the game draws its own).
```

### R3 Incha (aviso da chuva, 0,6 s): `pantano_rei_swell_tira.png`

2 quadros, no jogo: **uma vez, segura o quadro 2**. Anexe `pantano_rei_referencia.png` + uma tira já aprovada deste personagem (se já houver).

```
STYLE GUIDE — "Ecos do Abismo", a 2D side-scrolling dark fantasy metroidvania. Area: THE ROTTING MARSH, a drowned academy of Oracles sunk into a bog, where young Oracles learned to edit memories and the most devoted tried it on themselves: where a memory was taken out, fungus grew.
Mood: stifling and pitiful: everything is damp, slow and half alive, and every monster was a student who wanted to get it right. Ruin, melancholy, mystery. NOT clean medieval fantasy, NOT cartoonish, NOT anime, NOT a cute mushroom forest.
Rendering: stylized hand-painted 2D game art, crisp readable silhouette, soft cel-like shading, subtle texture, clean edges suitable for a game sprite. No photorealism, no 3D render look.
Palette (base): desaturated moss-olive and peat brown (the dominant color of the area), cold grey academy stone, faded black, aged off-white paper and robes, worn gold only on old fittings. Accents only where asked: a sickly pale yellow-green for spores, spectral TEAL for echoes and parryable attacks, igneous ORANGE only for attacks that cannot be parried.
Lighting: neutral, even, from upper left.
Readability over detail. The silhouette must read clearly at small size in pure side view.

THE CHARACTER (keep identical in every image): "the Spore King", once the Rector of the drowned academy, the first Oracle to erase his own memory; his students copied him. A large, heavy, stooped figure in the rotten remains of a long dark academic gown with a worn gold chain of office. His head is lost under a huge WIDE, JAGGED MUSHROOM CAP that reads as a CROWN: peat-brown on top with pale yellow-green gills, its rim cut in points. Under the cap only darkness and two faint pale eyes. Pale fungus grows over his shoulders and back. In his right hand, the Rector's long STAFF of office, overgrown with fungus (his scepter). When seated, thick ROOTS run from his legs and back into the throne. He breathes the whole marsh: his chest and cap swell and shrink slowly.

Using the attached reference image (same character, same scale, same ground line), create a horizontal sprite strip of 2 frames, pure side view facing RIGHT:
Frame 1: seated, the cap starting to swell, head tilting back.
Frame 2: the cap HUGELY swollen, the gills glowing ORANGE.
FRAME RULES: exactly 2 frames, each 768x768 (strip total 1536x768), left to right with no gaps and no borders. Standing, he is about 700 px tall (seated, about 520 px). His feet (or the base of the throne roots) stay on the SAME ground line in every frame, 60 px above the bottom edge, and the body stays horizontally centered. Same scale in every frame. Flat solid magenta (#FF00FF) background. No ground shadow, no text, no frame numbers, no motion lines, no sparks or effects (the game draws its own).
```

### R4 Lança a chuva: `pantano_rei_rain_tira.png`

3 quadros, no jogo: **uma vez**. Anexe `pantano_rei_referencia.png` + uma tira já aprovada deste personagem (se já houver).

```
STYLE GUIDE — "Ecos do Abismo", a 2D side-scrolling dark fantasy metroidvania. Area: THE ROTTING MARSH, a drowned academy of Oracles sunk into a bog, where young Oracles learned to edit memories and the most devoted tried it on themselves: where a memory was taken out, fungus grew.
Mood: stifling and pitiful: everything is damp, slow and half alive, and every monster was a student who wanted to get it right. Ruin, melancholy, mystery. NOT clean medieval fantasy, NOT cartoonish, NOT anime, NOT a cute mushroom forest.
Rendering: stylized hand-painted 2D game art, crisp readable silhouette, soft cel-like shading, subtle texture, clean edges suitable for a game sprite. No photorealism, no 3D render look.
Palette (base): desaturated moss-olive and peat brown (the dominant color of the area), cold grey academy stone, faded black, aged off-white paper and robes, worn gold only on old fittings. Accents only where asked: a sickly pale yellow-green for spores, spectral TEAL for echoes and parryable attacks, igneous ORANGE only for attacks that cannot be parried.
Lighting: neutral, even, from upper left.
Readability over detail. The silhouette must read clearly at small size in pure side view.

THE CHARACTER (keep identical in every image): "the Spore King", once the Rector of the drowned academy, the first Oracle to erase his own memory; his students copied him. A large, heavy, stooped figure in the rotten remains of a long dark academic gown with a worn gold chain of office. His head is lost under a huge WIDE, JAGGED MUSHROOM CAP that reads as a CROWN: peat-brown on top with pale yellow-green gills, its rim cut in points. Under the cap only darkness and two faint pale eyes. Pale fungus grows over his shoulders and back. In his right hand, the Rector's long STAFF of office, overgrown with fungus (his scepter). When seated, thick ROOTS run from his legs and back into the throne. He breathes the whole marsh: his chest and cap swell and shrink slowly.

Using the attached reference image (same character, same scale, same ground line), create a horizontal sprite strip of 3 frames, pure side view facing RIGHT:
Frame 1: seated, the cap snapping forward and up.
Frame 2: the cap flattened, spores bursting upward from the gills (the balls leave here; do not draw them).
Frame 3: settling back.
FRAME RULES: exactly 3 frames, each 768x768 (strip total 2304x768), left to right with no gaps and no borders. Standing, he is about 700 px tall (seated, about 520 px). His feet (or the base of the throne roots) stay on the SAME ground line in every frame, 60 px above the bottom edge, and the body stays horizontally centered. Same scale in every frame. Flat solid magenta (#FF00FF) background. No ground shadow, no text, no frame numbers, no motion lines, no sparks or effects (the game draws its own).
```

### R5 Esporo teal (aviso 0,5 s e lançamento): `pantano_rei_teal_tira.png`

3 quadros, no jogo: **1–2 aviso (segura o 2), 3 lança**. Anexe `pantano_rei_referencia.png` + uma tira já aprovada deste personagem (se já houver).

```
STYLE GUIDE — "Ecos do Abismo", a 2D side-scrolling dark fantasy metroidvania. Area: THE ROTTING MARSH, a drowned academy of Oracles sunk into a bog, where young Oracles learned to edit memories and the most devoted tried it on themselves: where a memory was taken out, fungus grew.
Mood: stifling and pitiful: everything is damp, slow and half alive, and every monster was a student who wanted to get it right. Ruin, melancholy, mystery. NOT clean medieval fantasy, NOT cartoonish, NOT anime, NOT a cute mushroom forest.
Rendering: stylized hand-painted 2D game art, crisp readable silhouette, soft cel-like shading, subtle texture, clean edges suitable for a game sprite. No photorealism, no 3D render look.
Palette (base): desaturated moss-olive and peat brown (the dominant color of the area), cold grey academy stone, faded black, aged off-white paper and robes, worn gold only on old fittings. Accents only where asked: a sickly pale yellow-green for spores, spectral TEAL for echoes and parryable attacks, igneous ORANGE only for attacks that cannot be parried.
Lighting: neutral, even, from upper left.
Readability over detail. The silhouette must read clearly at small size in pure side view.

THE CHARACTER (keep identical in every image): "the Spore King", once the Rector of the drowned academy, the first Oracle to erase his own memory; his students copied him. A large, heavy, stooped figure in the rotten remains of a long dark academic gown with a worn gold chain of office. His head is lost under a huge WIDE, JAGGED MUSHROOM CAP that reads as a CROWN: peat-brown on top with pale yellow-green gills, its rim cut in points. Under the cap only darkness and two faint pale eyes. Pale fungus grows over his shoulders and back. In his right hand, the Rector's long STAFF of office, overgrown with fungus (his scepter). When seated, thick ROOTS run from his legs and back into the throne. He breathes the whole marsh: his chest and cap swell and shrink slowly.

Using the attached reference image (same character, same scale, same ground line), create a horizontal sprite strip of 3 frames, pure side view facing RIGHT:
Frame 1: seated, raising the staff, the cap glowing faintly TEAL.
Frame 2: the cap glowing bright TEAL, a single spore forming at the gills.
Frame 3: the staff pointing forward (the spore leaves here; do not draw it).
FRAME RULES: exactly 3 frames, each 768x768 (strip total 2304x768), left to right with no gaps and no borders. Standing, he is about 700 px tall (seated, about 520 px). His feet (or the base of the throne roots) stay on the SAME ground line in every frame, 60 px above the bottom edge, and the body stays horizontally centered. Same scale in every frame. Flat solid magenta (#FF00FF) background. No ground shadow, no text, no frame numbers, no motion lines, no sparks or effects (the game draws its own).
```

### R6 Inspira (2 s, a respiração da área): `pantano_rei_inhale_tira.png`

2 quadros, no jogo: **laço durante a inspiração**. Anexe `pantano_rei_referencia.png` + uma tira já aprovada deste personagem (se já houver).

```
STYLE GUIDE — "Ecos do Abismo", a 2D side-scrolling dark fantasy metroidvania. Area: THE ROTTING MARSH, a drowned academy of Oracles sunk into a bog, where young Oracles learned to edit memories and the most devoted tried it on themselves: where a memory was taken out, fungus grew.
Mood: stifling and pitiful: everything is damp, slow and half alive, and every monster was a student who wanted to get it right. Ruin, melancholy, mystery. NOT clean medieval fantasy, NOT cartoonish, NOT anime, NOT a cute mushroom forest.
Rendering: stylized hand-painted 2D game art, crisp readable silhouette, soft cel-like shading, subtle texture, clean edges suitable for a game sprite. No photorealism, no 3D render look.
Palette (base): desaturated moss-olive and peat brown (the dominant color of the area), cold grey academy stone, faded black, aged off-white paper and robes, worn gold only on old fittings. Accents only where asked: a sickly pale yellow-green for spores, spectral TEAL for echoes and parryable attacks, igneous ORANGE only for attacks that cannot be parried.
Lighting: neutral, even, from upper left.
Readability over detail. The silhouette must read clearly at small size in pure side view.

THE CHARACTER (keep identical in every image): "the Spore King", once the Rector of the drowned academy, the first Oracle to erase his own memory; his students copied him. A large, heavy, stooped figure in the rotten remains of a long dark academic gown with a worn gold chain of office. His head is lost under a huge WIDE, JAGGED MUSHROOM CAP that reads as a CROWN: peat-brown on top with pale yellow-green gills, its rim cut in points. Under the cap only darkness and two faint pale eyes. Pale fungus grows over his shoulders and back. In his right hand, the Rector's long STAFF of office, overgrown with fungus (his scepter). When seated, thick ROOTS run from his legs and back into the throne. He breathes the whole marsh: his chest and cap swell and shrink slowly.

Using the attached reference image (same character, same scale, same ground line), create a horizontal sprite strip of 2 frames, pure side view facing RIGHT:
Frame 1: seated, the cap CLOSING down over his head, chest swelling enormously, roots tense.
Frame 2: the same, swollen a little more (loops with frame 1).
FRAME RULES: exactly 2 frames, each 768x768 (strip total 1536x768), left to right with no gaps and no borders. Standing, he is about 700 px tall (seated, about 520 px). His feet (or the base of the throne roots) stay on the SAME ground line in every frame, 60 px above the bottom edge, and the body stays horizontally centered. Same scale in every frame. Flat solid magenta (#FF00FF) background. No ground shadow, no text, no frame numbers, no motion lines, no sparks or effects (the game draws its own).
```

### R7 Expira (a névoa): `pantano_rei_exhale_tira.png`

3 quadros, no jogo: **uma vez, depois segura o 3**. Anexe `pantano_rei_referencia.png` + uma tira já aprovada deste personagem (se já houver).

```
STYLE GUIDE — "Ecos do Abismo", a 2D side-scrolling dark fantasy metroidvania. Area: THE ROTTING MARSH, a drowned academy of Oracles sunk into a bog, where young Oracles learned to edit memories and the most devoted tried it on themselves: where a memory was taken out, fungus grew.
Mood: stifling and pitiful: everything is damp, slow and half alive, and every monster was a student who wanted to get it right. Ruin, melancholy, mystery. NOT clean medieval fantasy, NOT cartoonish, NOT anime, NOT a cute mushroom forest.
Rendering: stylized hand-painted 2D game art, crisp readable silhouette, soft cel-like shading, subtle texture, clean edges suitable for a game sprite. No photorealism, no 3D render look.
Palette (base): desaturated moss-olive and peat brown (the dominant color of the area), cold grey academy stone, faded black, aged off-white paper and robes, worn gold only on old fittings. Accents only where asked: a sickly pale yellow-green for spores, spectral TEAL for echoes and parryable attacks, igneous ORANGE only for attacks that cannot be parried.
Lighting: neutral, even, from upper left.
Readability over detail. The silhouette must read clearly at small size in pure side view.

THE CHARACTER (keep identical in every image): "the Spore King", once the Rector of the drowned academy, the first Oracle to erase his own memory; his students copied him. A large, heavy, stooped figure in the rotten remains of a long dark academic gown with a worn gold chain of office. His head is lost under a huge WIDE, JAGGED MUSHROOM CAP that reads as a CROWN: peat-brown on top with pale yellow-green gills, its rim cut in points. Under the cap only darkness and two faint pale eyes. Pale fungus grows over his shoulders and back. In his right hand, the Rector's long STAFF of office, overgrown with fungus (his scepter). When seated, thick ROOTS run from his legs and back into the throne. He breathes the whole marsh: his chest and cap swell and shrink slowly.

Using the attached reference image (same character, same scale, same ground line), create a horizontal sprite strip of 3 frames, pure side view facing RIGHT:
Frame 1: seated, the cap bursting open.
Frame 2: leaning forward, a heavy breath pouring out from under the cap (do not draw the mist).
Frame 3: slumped forward, emptied, slowly breathing.
FRAME RULES: exactly 3 frames, each 768x768 (strip total 2304x768), left to right with no gaps and no borders. Standing, he is about 700 px tall (seated, about 520 px). His feet (or the base of the throne roots) stay on the SAME ground line in every frame, 60 px above the bottom edge, and the body stays horizontally centered. Same scale in every frame. Flat solid magenta (#FF00FF) background. No ground shadow, no text, no frame numbers, no motion lines, no sparks or effects (the game draws its own).
```

### R8 Chama a raiz (aviso, segura): `pantano_rei_root_call_tira.png`

2 quadros, no jogo: **uma vez, segura o quadro 2 (0,4–1,0 s, tremendo)**. Anexe `pantano_rei_referencia.png` + uma tira já aprovada deste personagem (se já houver).

```
STYLE GUIDE — "Ecos do Abismo", a 2D side-scrolling dark fantasy metroidvania. Area: THE ROTTING MARSH, a drowned academy of Oracles sunk into a bog, where young Oracles learned to edit memories and the most devoted tried it on themselves: where a memory was taken out, fungus grew.
Mood: stifling and pitiful: everything is damp, slow and half alive, and every monster was a student who wanted to get it right. Ruin, melancholy, mystery. NOT clean medieval fantasy, NOT cartoonish, NOT anime, NOT a cute mushroom forest.
Rendering: stylized hand-painted 2D game art, crisp readable silhouette, soft cel-like shading, subtle texture, clean edges suitable for a game sprite. No photorealism, no 3D render look.
Palette (base): desaturated moss-olive and peat brown (the dominant color of the area), cold grey academy stone, faded black, aged off-white paper and robes, worn gold only on old fittings. Accents only where asked: a sickly pale yellow-green for spores, spectral TEAL for echoes and parryable attacks, igneous ORANGE only for attacks that cannot be parried.
Lighting: neutral, even, from upper left.
Readability over detail. The silhouette must read clearly at small size in pure side view.

THE CHARACTER (keep identical in every image): "the Spore King", once the Rector of the drowned academy, the first Oracle to erase his own memory; his students copied him. A large, heavy, stooped figure in the rotten remains of a long dark academic gown with a worn gold chain of office. His head is lost under a huge WIDE, JAGGED MUSHROOM CAP that reads as a CROWN: peat-brown on top with pale yellow-green gills, its rim cut in points. Under the cap only darkness and two faint pale eyes. Pale fungus grows over his shoulders and back. In his right hand, the Rector's long STAFF of office, overgrown with fungus (his scepter). When seated, thick ROOTS run from his legs and back into the throne. He breathes the whole marsh: his chest and cap swell and shrink slowly.

Using the attached reference image (same character, same scale, same ground line), create a horizontal sprite strip of 2 frames, pure side view facing RIGHT:
Frame 1: seated, one hand pressing down on his knee, roots tightening.
Frame 2: gripping hard, the roots in his legs glowing TEAL, the whole body trembling still.
FRAME RULES: exactly 2 frames, each 768x768 (strip total 1536x768), left to right with no gaps and no borders. Standing, he is about 700 px tall (seated, about 520 px). His feet (or the base of the throne roots) stay on the SAME ground line in every frame, 60 px above the bottom edge, and the body stays horizontally centered. Same scale in every frame. Flat solid magenta (#FF00FF) background. No ground shadow, no text, no frame numbers, no motion lines, no sparks or effects (the game draws its own).
```

### R9 Sacudida (perto do trono): `pantano_rei_shake_tira.png`

3 quadros, no jogo: **uma vez**. Anexe `pantano_rei_referencia.png` + uma tira já aprovada deste personagem (se já houver).

```
STYLE GUIDE — "Ecos do Abismo", a 2D side-scrolling dark fantasy metroidvania. Area: THE ROTTING MARSH, a drowned academy of Oracles sunk into a bog, where young Oracles learned to edit memories and the most devoted tried it on themselves: where a memory was taken out, fungus grew.
Mood: stifling and pitiful: everything is damp, slow and half alive, and every monster was a student who wanted to get it right. Ruin, melancholy, mystery. NOT clean medieval fantasy, NOT cartoonish, NOT anime, NOT a cute mushroom forest.
Rendering: stylized hand-painted 2D game art, crisp readable silhouette, soft cel-like shading, subtle texture, clean edges suitable for a game sprite. No photorealism, no 3D render look.
Palette (base): desaturated moss-olive and peat brown (the dominant color of the area), cold grey academy stone, faded black, aged off-white paper and robes, worn gold only on old fittings. Accents only where asked: a sickly pale yellow-green for spores, spectral TEAL for echoes and parryable attacks, igneous ORANGE only for attacks that cannot be parried.
Lighting: neutral, even, from upper left.
Readability over detail. The silhouette must read clearly at small size in pure side view.

THE CHARACTER (keep identical in every image): "the Spore King", once the Rector of the drowned academy, the first Oracle to erase his own memory; his students copied him. A large, heavy, stooped figure in the rotten remains of a long dark academic gown with a worn gold chain of office. His head is lost under a huge WIDE, JAGGED MUSHROOM CAP that reads as a CROWN: peat-brown on top with pale yellow-green gills, its rim cut in points. Under the cap only darkness and two faint pale eyes. Pale fungus grows over his shoulders and back. In his right hand, the Rector's long STAFF of office, overgrown with fungus (his scepter). When seated, thick ROOTS run from his legs and back into the throne. He breathes the whole marsh: his chest and cap swell and shrink slowly.

Using the attached reference image (same character, same scale, same ground line), create a horizontal sprite strip of 3 frames, pure side view facing RIGHT:
Frame 1: seated, hunching down, the cap rim glowing ORANGE.
Frame 2: shaking violently, spores bursting off his shoulders.
Frame 3: settling back.
FRAME RULES: exactly 3 frames, each 768x768 (strip total 2304x768), left to right with no gaps and no borders. Standing, he is about 700 px tall (seated, about 520 px). His feet (or the base of the throne roots) stay on the SAME ground line in every frame, 60 px above the bottom edge, and the body stays horizontally centered. Same scale in every frame. Flat solid magenta (#FF00FF) background. No ground shadow, no text, no frame numbers, no motion lines, no sparks or effects (the game draws its own).
```

### R10 Troca de fase: arranca as raízes: `pantano_rei_rise_tira.png`

4 quadros, no jogo: **uma vez (2 s)**. Anexe `pantano_rei_referencia.png` + uma tira já aprovada deste personagem (se já houver).

```
STYLE GUIDE — "Ecos do Abismo", a 2D side-scrolling dark fantasy metroidvania. Area: THE ROTTING MARSH, a drowned academy of Oracles sunk into a bog, where young Oracles learned to edit memories and the most devoted tried it on themselves: where a memory was taken out, fungus grew.
Mood: stifling and pitiful: everything is damp, slow and half alive, and every monster was a student who wanted to get it right. Ruin, melancholy, mystery. NOT clean medieval fantasy, NOT cartoonish, NOT anime, NOT a cute mushroom forest.
Rendering: stylized hand-painted 2D game art, crisp readable silhouette, soft cel-like shading, subtle texture, clean edges suitable for a game sprite. No photorealism, no 3D render look.
Palette (base): desaturated moss-olive and peat brown (the dominant color of the area), cold grey academy stone, faded black, aged off-white paper and robes, worn gold only on old fittings. Accents only where asked: a sickly pale yellow-green for spores, spectral TEAL for echoes and parryable attacks, igneous ORANGE only for attacks that cannot be parried.
Lighting: neutral, even, from upper left.
Readability over detail. The silhouette must read clearly at small size in pure side view.

THE CHARACTER (keep identical in every image): "the Spore King", once the Rector of the drowned academy, the first Oracle to erase his own memory; his students copied him. A large, heavy, stooped figure in the rotten remains of a long dark academic gown with a worn gold chain of office. His head is lost under a huge WIDE, JAGGED MUSHROOM CAP that reads as a CROWN: peat-brown on top with pale yellow-green gills, its rim cut in points. Under the cap only darkness and two faint pale eyes. Pale fungus grows over his shoulders and back. In his right hand, the Rector's long STAFF of office, overgrown with fungus (his scepter). When seated, thick ROOTS run from his legs and back into the throne. He breathes the whole marsh: his chest and cap swell and shrink slowly.

Using the attached reference image (same character, same scale, same ground line), create a horizontal sprite strip of 4 frames, pure side view facing RIGHT:
Frame 1: seated, gripping the armrests (not drawn), roots straining.
Frame 2: tearing his legs free, roots snapping.
Frame 3: half standing, torn roots hanging from his back and legs.
Frame 4: standing at full height for the first time, the staff planted.
FRAME RULES: exactly 4 frames, each 768x768 (strip total 3072x768), left to right with no gaps and no borders. Standing, he is about 700 px tall (seated, about 520 px). His feet (or the base of the throne roots) stay on the SAME ground line in every frame, 60 px above the bottom edge, and the body stays horizontally centered. Same scale in every frame. Flat solid magenta (#FF00FF) background. No ground shadow, no text, no frame numbers, no motion lines, no sparks or effects (the game draws its own).
```

### R11 De pé, parado (fase 2): `pantano_rei_stand_idle_tira.png`

4 quadros, no jogo: **laço**. Anexe `pantano_rei_referencia.png` + uma tira já aprovada deste personagem (se já houver).

```
STYLE GUIDE — "Ecos do Abismo", a 2D side-scrolling dark fantasy metroidvania. Area: THE ROTTING MARSH, a drowned academy of Oracles sunk into a bog, where young Oracles learned to edit memories and the most devoted tried it on themselves: where a memory was taken out, fungus grew.
Mood: stifling and pitiful: everything is damp, slow and half alive, and every monster was a student who wanted to get it right. Ruin, melancholy, mystery. NOT clean medieval fantasy, NOT cartoonish, NOT anime, NOT a cute mushroom forest.
Rendering: stylized hand-painted 2D game art, crisp readable silhouette, soft cel-like shading, subtle texture, clean edges suitable for a game sprite. No photorealism, no 3D render look.
Palette (base): desaturated moss-olive and peat brown (the dominant color of the area), cold grey academy stone, faded black, aged off-white paper and robes, worn gold only on old fittings. Accents only where asked: a sickly pale yellow-green for spores, spectral TEAL for echoes and parryable attacks, igneous ORANGE only for attacks that cannot be parried.
Lighting: neutral, even, from upper left.
Readability over detail. The silhouette must read clearly at small size in pure side view.

THE CHARACTER (keep identical in every image): "the Spore King", once the Rector of the drowned academy, the first Oracle to erase his own memory; his students copied him. A large, heavy, stooped figure in the rotten remains of a long dark academic gown with a worn gold chain of office. His head is lost under a huge WIDE, JAGGED MUSHROOM CAP that reads as a CROWN: peat-brown on top with pale yellow-green gills, its rim cut in points. Under the cap only darkness and two faint pale eyes. Pale fungus grows over his shoulders and back. In his right hand, the Rector's long STAFF of office, overgrown with fungus (his scepter). When seated, thick ROOTS run from his legs and back into the throne. He breathes the whole marsh: his chest and cap swell and shrink slowly.

Using the attached reference image (same character, same scale, same ground line), create a horizontal sprite strip of 4 frames, pure side view facing RIGHT:
Frame 1: standing, torn roots hanging, breathing heavily.
Frame 2: the cap rising with the breath.
Frame 3: at the fullest breath.
Frame 4: breathing out.
FRAME RULES: exactly 4 frames, each 768x768 (strip total 3072x768), left to right with no gaps and no borders. Standing, he is about 700 px tall (seated, about 520 px). His feet (or the base of the throne roots) stay on the SAME ground line in every frame, 60 px above the bottom edge, and the body stays horizontally centered. Same scale in every frame. Flat solid magenta (#FF00FF) background. No ground shadow, no text, no frame numbers, no motion lines, no sparks or effects (the game draws its own).
```

### R12 Andando: `pantano_rei_walk_tira.png`

4 quadros, no jogo: **laço**. Anexe `pantano_rei_referencia.png` + uma tira já aprovada deste personagem (se já houver).

```
STYLE GUIDE — "Ecos do Abismo", a 2D side-scrolling dark fantasy metroidvania. Area: THE ROTTING MARSH, a drowned academy of Oracles sunk into a bog, where young Oracles learned to edit memories and the most devoted tried it on themselves: where a memory was taken out, fungus grew.
Mood: stifling and pitiful: everything is damp, slow and half alive, and every monster was a student who wanted to get it right. Ruin, melancholy, mystery. NOT clean medieval fantasy, NOT cartoonish, NOT anime, NOT a cute mushroom forest.
Rendering: stylized hand-painted 2D game art, crisp readable silhouette, soft cel-like shading, subtle texture, clean edges suitable for a game sprite. No photorealism, no 3D render look.
Palette (base): desaturated moss-olive and peat brown (the dominant color of the area), cold grey academy stone, faded black, aged off-white paper and robes, worn gold only on old fittings. Accents only where asked: a sickly pale yellow-green for spores, spectral TEAL for echoes and parryable attacks, igneous ORANGE only for attacks that cannot be parried.
Lighting: neutral, even, from upper left.
Readability over detail. The silhouette must read clearly at small size in pure side view.

THE CHARACTER (keep identical in every image): "the Spore King", once the Rector of the drowned academy, the first Oracle to erase his own memory; his students copied him. A large, heavy, stooped figure in the rotten remains of a long dark academic gown with a worn gold chain of office. His head is lost under a huge WIDE, JAGGED MUSHROOM CAP that reads as a CROWN: peat-brown on top with pale yellow-green gills, its rim cut in points. Under the cap only darkness and two faint pale eyes. Pale fungus grows over his shoulders and back. In his right hand, the Rector's long STAFF of office, overgrown with fungus (his scepter). When seated, thick ROOTS run from his legs and back into the throne. He breathes the whole marsh: his chest and cap swell and shrink slowly.

Using the attached reference image (same character, same scale, same ground line), create a horizontal sprite strip of 4 frames, pure side view facing RIGHT:
Frame 1: a slow heavy step with the left foot, the staff as a cane.
Frame 2: passing pose.
Frame 3: a slow heavy step with the right foot.
Frame 4: passing pose again.
FRAME RULES: exactly 4 frames, each 768x768 (strip total 3072x768), left to right with no gaps and no borders. Standing, he is about 700 px tall (seated, about 520 px). His feet (or the base of the throne roots) stay on the SAME ground line in every frame, 60 px above the bottom edge, and the body stays horizontally centered. Same scale in every frame. Flat solid magenta (#FF00FF) background. No ground shadow, no text, no frame numbers, no motion lines, no sparks or effects (the game draws its own).
```

### R13 Ergue o cetro (segura): `pantano_rei_scepter_raise_tira.png`

2 quadros, no jogo: **uma vez, segura o quadro 2 (0,4–1,1 s)**. Anexe `pantano_rei_referencia.png` + uma tira já aprovada deste personagem (se já houver).

```
STYLE GUIDE — "Ecos do Abismo", a 2D side-scrolling dark fantasy metroidvania. Area: THE ROTTING MARSH, a drowned academy of Oracles sunk into a bog, where young Oracles learned to edit memories and the most devoted tried it on themselves: where a memory was taken out, fungus grew.
Mood: stifling and pitiful: everything is damp, slow and half alive, and every monster was a student who wanted to get it right. Ruin, melancholy, mystery. NOT clean medieval fantasy, NOT cartoonish, NOT anime, NOT a cute mushroom forest.
Rendering: stylized hand-painted 2D game art, crisp readable silhouette, soft cel-like shading, subtle texture, clean edges suitable for a game sprite. No photorealism, no 3D render look.
Palette (base): desaturated moss-olive and peat brown (the dominant color of the area), cold grey academy stone, faded black, aged off-white paper and robes, worn gold only on old fittings. Accents only where asked: a sickly pale yellow-green for spores, spectral TEAL for echoes and parryable attacks, igneous ORANGE only for attacks that cannot be parried.
Lighting: neutral, even, from upper left.
Readability over detail. The silhouette must read clearly at small size in pure side view.

THE CHARACTER (keep identical in every image): "the Spore King", once the Rector of the drowned academy, the first Oracle to erase his own memory; his students copied him. A large, heavy, stooped figure in the rotten remains of a long dark academic gown with a worn gold chain of office. His head is lost under a huge WIDE, JAGGED MUSHROOM CAP that reads as a CROWN: peat-brown on top with pale yellow-green gills, its rim cut in points. Under the cap only darkness and two faint pale eyes. Pale fungus grows over his shoulders and back. In his right hand, the Rector's long STAFF of office, overgrown with fungus (his scepter). When seated, thick ROOTS run from his legs and back into the throne. He breathes the whole marsh: his chest and cap swell and shrink slowly.

Using the attached reference image (same character, same scale, same ground line), create a horizontal sprite strip of 2 frames, pure side view facing RIGHT:
Frame 1: lifting the staff with both hands.
Frame 2: the staff HIGH above his head, its fungus glowing TEAL, the body trembling still.
FRAME RULES: exactly 2 frames, each 768x768 (strip total 1536x768), left to right with no gaps and no borders. Standing, he is about 700 px tall (seated, about 520 px). His feet (or the base of the throne roots) stay on the SAME ground line in every frame, 60 px above the bottom edge, and the body stays horizontally centered. Same scale in every frame. Flat solid magenta (#FF00FF) background. No ground shadow, no text, no frame numbers, no motion lines, no sparks or effects (the game draws its own).
```

### R14 O cetro desce: `pantano_rei_scepter_strike_tira.png`

3 quadros, no jogo: **uma vez**. Anexe `pantano_rei_referencia.png` + uma tira já aprovada deste personagem (se já houver).

```
STYLE GUIDE — "Ecos do Abismo", a 2D side-scrolling dark fantasy metroidvania. Area: THE ROTTING MARSH, a drowned academy of Oracles sunk into a bog, where young Oracles learned to edit memories and the most devoted tried it on themselves: where a memory was taken out, fungus grew.
Mood: stifling and pitiful: everything is damp, slow and half alive, and every monster was a student who wanted to get it right. Ruin, melancholy, mystery. NOT clean medieval fantasy, NOT cartoonish, NOT anime, NOT a cute mushroom forest.
Rendering: stylized hand-painted 2D game art, crisp readable silhouette, soft cel-like shading, subtle texture, clean edges suitable for a game sprite. No photorealism, no 3D render look.
Palette (base): desaturated moss-olive and peat brown (the dominant color of the area), cold grey academy stone, faded black, aged off-white paper and robes, worn gold only on old fittings. Accents only where asked: a sickly pale yellow-green for spores, spectral TEAL for echoes and parryable attacks, igneous ORANGE only for attacks that cannot be parried.
Lighting: neutral, even, from upper left.
Readability over detail. The silhouette must read clearly at small size in pure side view.

THE CHARACTER (keep identical in every image): "the Spore King", once the Rector of the drowned academy, the first Oracle to erase his own memory; his students copied him. A large, heavy, stooped figure in the rotten remains of a long dark academic gown with a worn gold chain of office. His head is lost under a huge WIDE, JAGGED MUSHROOM CAP that reads as a CROWN: peat-brown on top with pale yellow-green gills, its rim cut in points. Under the cap only darkness and two faint pale eyes. Pale fungus grows over his shoulders and back. In his right hand, the Rector's long STAFF of office, overgrown with fungus (his scepter). When seated, thick ROOTS run from his legs and back into the throne. He breathes the whole marsh: his chest and cap swell and shrink slowly.

Using the attached reference image (same character, same scale, same ground line), create a horizontal sprite strip of 3 frames, pure side view facing RIGHT:
Frame 1: the staff coming down in a wide arc in front of him.
Frame 2: the staff hitting the ground far in front.
Frame 3: pulling the staff back up.
FRAME RULES: exactly 3 frames, each 768x768 (strip total 2304x768), left to right with no gaps and no borders. Standing, he is about 700 px tall (seated, about 520 px). His feet (or the base of the throne roots) stay on the SAME ground line in every frame, 60 px above the bottom edge, and the body stays horizontally centered. Same scale in every frame. Flat solid magenta (#FF00FF) background. No ground shadow, no text, no frame numbers, no motion lines, no sparks or effects (the game draws its own).
```

### R15 Aviso do pisão (0,45 s): `pantano_rei_stomp_windup_tira.png`

2 quadros, no jogo: **uma vez, segura o quadro 2**. Anexe `pantano_rei_referencia.png` + uma tira já aprovada deste personagem (se já houver).

```
STYLE GUIDE — "Ecos do Abismo", a 2D side-scrolling dark fantasy metroidvania. Area: THE ROTTING MARSH, a drowned academy of Oracles sunk into a bog, where young Oracles learned to edit memories and the most devoted tried it on themselves: where a memory was taken out, fungus grew.
Mood: stifling and pitiful: everything is damp, slow and half alive, and every monster was a student who wanted to get it right. Ruin, melancholy, mystery. NOT clean medieval fantasy, NOT cartoonish, NOT anime, NOT a cute mushroom forest.
Rendering: stylized hand-painted 2D game art, crisp readable silhouette, soft cel-like shading, subtle texture, clean edges suitable for a game sprite. No photorealism, no 3D render look.
Palette (base): desaturated moss-olive and peat brown (the dominant color of the area), cold grey academy stone, faded black, aged off-white paper and robes, worn gold only on old fittings. Accents only where asked: a sickly pale yellow-green for spores, spectral TEAL for echoes and parryable attacks, igneous ORANGE only for attacks that cannot be parried.
Lighting: neutral, even, from upper left.
Readability over detail. The silhouette must read clearly at small size in pure side view.

THE CHARACTER (keep identical in every image): "the Spore King", once the Rector of the drowned academy, the first Oracle to erase his own memory; his students copied him. A large, heavy, stooped figure in the rotten remains of a long dark academic gown with a worn gold chain of office. His head is lost under a huge WIDE, JAGGED MUSHROOM CAP that reads as a CROWN: peat-brown on top with pale yellow-green gills, its rim cut in points. Under the cap only darkness and two faint pale eyes. Pale fungus grows over his shoulders and back. In his right hand, the Rector's long STAFF of office, overgrown with fungus (his scepter). When seated, thick ROOTS run from his legs and back into the throne. He breathes the whole marsh: his chest and cap swell and shrink slowly.

Using the attached reference image (same character, same scale, same ground line), create a horizontal sprite strip of 2 frames, pure side view facing RIGHT:
Frame 1: slowly lifting one huge foot.
Frame 2: the foot HIGH, the cap rim flashing ORANGE, leaning back.
FRAME RULES: exactly 2 frames, each 768x768 (strip total 1536x768), left to right with no gaps and no borders. Standing, he is about 700 px tall (seated, about 520 px). His feet (or the base of the throne roots) stay on the SAME ground line in every frame, 60 px above the bottom edge, and the body stays horizontally centered. Same scale in every frame. Flat solid magenta (#FF00FF) background. No ground shadow, no text, no frame numbers, no motion lines, no sparks or effects (the game draws its own).
```

### R16 Pisão: `pantano_rei_stomp_tira.png`

3 quadros, no jogo: **uma vez, depois segura o 3 (a janela, 1,2 s)**. Anexe `pantano_rei_referencia.png` + uma tira já aprovada deste personagem (se já houver).

```
STYLE GUIDE — "Ecos do Abismo", a 2D side-scrolling dark fantasy metroidvania. Area: THE ROTTING MARSH, a drowned academy of Oracles sunk into a bog, where young Oracles learned to edit memories and the most devoted tried it on themselves: where a memory was taken out, fungus grew.
Mood: stifling and pitiful: everything is damp, slow and half alive, and every monster was a student who wanted to get it right. Ruin, melancholy, mystery. NOT clean medieval fantasy, NOT cartoonish, NOT anime, NOT a cute mushroom forest.
Rendering: stylized hand-painted 2D game art, crisp readable silhouette, soft cel-like shading, subtle texture, clean edges suitable for a game sprite. No photorealism, no 3D render look.
Palette (base): desaturated moss-olive and peat brown (the dominant color of the area), cold grey academy stone, faded black, aged off-white paper and robes, worn gold only on old fittings. Accents only where asked: a sickly pale yellow-green for spores, spectral TEAL for echoes and parryable attacks, igneous ORANGE only for attacks that cannot be parried.
Lighting: neutral, even, from upper left.
Readability over detail. The silhouette must read clearly at small size in pure side view.

THE CHARACTER (keep identical in every image): "the Spore King", once the Rector of the drowned academy, the first Oracle to erase his own memory; his students copied him. A large, heavy, stooped figure in the rotten remains of a long dark academic gown with a worn gold chain of office. His head is lost under a huge WIDE, JAGGED MUSHROOM CAP that reads as a CROWN: peat-brown on top with pale yellow-green gills, its rim cut in points. Under the cap only darkness and two faint pale eyes. Pale fungus grows over his shoulders and back. In his right hand, the Rector's long STAFF of office, overgrown with fungus (his scepter). When seated, thick ROOTS run from his legs and back into the throne. He breathes the whole marsh: his chest and cap swell and shrink slowly.

Using the attached reference image (same character, same scale, same ground line), create a horizontal sprite strip of 3 frames, pure side view facing RIGHT:
Frame 1: the foot slamming down, mud bursting out to both sides.
Frame 2: both feet planted, body shaking.
Frame 3: stuck in place, panting, head low.
FRAME RULES: exactly 3 frames, each 768x768 (strip total 2304x768), left to right with no gaps and no borders. Standing, he is about 700 px tall (seated, about 520 px). His feet (or the base of the throne roots) stay on the SAME ground line in every frame, 60 px above the bottom edge, and the body stays horizontally centered. Same scale in every frame. Flat solid magenta (#FF00FF) background. No ground shadow, no text, no frame numbers, no motion lines, no sparks or effects (the game draws its own).
```

### R17 Agacha e salta (até a galeria): `pantano_rei_jump_tira.png`

4 quadros, no jogo: **1 segura 0,5 s, 2–3 no ar, 4 pousa**. Anexe `pantano_rei_referencia.png` + uma tira já aprovada deste personagem (se já houver).

```
STYLE GUIDE — "Ecos do Abismo", a 2D side-scrolling dark fantasy metroidvania. Area: THE ROTTING MARSH, a drowned academy of Oracles sunk into a bog, where young Oracles learned to edit memories and the most devoted tried it on themselves: where a memory was taken out, fungus grew.
Mood: stifling and pitiful: everything is damp, slow and half alive, and every monster was a student who wanted to get it right. Ruin, melancholy, mystery. NOT clean medieval fantasy, NOT cartoonish, NOT anime, NOT a cute mushroom forest.
Rendering: stylized hand-painted 2D game art, crisp readable silhouette, soft cel-like shading, subtle texture, clean edges suitable for a game sprite. No photorealism, no 3D render look.
Palette (base): desaturated moss-olive and peat brown (the dominant color of the area), cold grey academy stone, faded black, aged off-white paper and robes, worn gold only on old fittings. Accents only where asked: a sickly pale yellow-green for spores, spectral TEAL for echoes and parryable attacks, igneous ORANGE only for attacks that cannot be parried.
Lighting: neutral, even, from upper left.
Readability over detail. The silhouette must read clearly at small size in pure side view.

THE CHARACTER (keep identical in every image): "the Spore King", once the Rector of the drowned academy, the first Oracle to erase his own memory; his students copied him. A large, heavy, stooped figure in the rotten remains of a long dark academic gown with a worn gold chain of office. His head is lost under a huge WIDE, JAGGED MUSHROOM CAP that reads as a CROWN: peat-brown on top with pale yellow-green gills, its rim cut in points. Under the cap only darkness and two faint pale eyes. Pale fungus grows over his shoulders and back. In his right hand, the Rector's long STAFF of office, overgrown with fungus (his scepter). When seated, thick ROOTS run from his legs and back into the throne. He breathes the whole marsh: his chest and cap swell and shrink slowly.

Using the attached reference image (same character, same scale, same ground line), create a horizontal sprite strip of 4 frames, pure side view facing RIGHT:
Frame 1: crouching low, legs loaded, the cap glowing ORANGE.
Frame 2: leaping up, torn roots trailing.
Frame 3: at the top of the leap, about to fall.
Frame 4: landing heavily, knees bent.
FRAME RULES: exactly 4 frames, each 768x768 (strip total 3072x768), left to right with no gaps and no borders. Standing, he is about 700 px tall (seated, about 520 px). His feet (or the base of the throne roots) stay on the SAME ground line in every frame, 60 px above the bottom edge, and the body stays horizontally centered. Same scale in every frame. Flat solid magenta (#FF00FF) background. No ground shadow, no text, no frame numbers, no motion lines, no sparks or effects (the game draws its own).
```

### R18 Levou golpe: `pantano_rei_hurt_tira.png`

2 quadros, no jogo: **uma vez**. Anexe `pantano_rei_referencia.png` + uma tira já aprovada deste personagem (se já houver).

```
STYLE GUIDE — "Ecos do Abismo", a 2D side-scrolling dark fantasy metroidvania. Area: THE ROTTING MARSH, a drowned academy of Oracles sunk into a bog, where young Oracles learned to edit memories and the most devoted tried it on themselves: where a memory was taken out, fungus grew.
Mood: stifling and pitiful: everything is damp, slow and half alive, and every monster was a student who wanted to get it right. Ruin, melancholy, mystery. NOT clean medieval fantasy, NOT cartoonish, NOT anime, NOT a cute mushroom forest.
Rendering: stylized hand-painted 2D game art, crisp readable silhouette, soft cel-like shading, subtle texture, clean edges suitable for a game sprite. No photorealism, no 3D render look.
Palette (base): desaturated moss-olive and peat brown (the dominant color of the area), cold grey academy stone, faded black, aged off-white paper and robes, worn gold only on old fittings. Accents only where asked: a sickly pale yellow-green for spores, spectral TEAL for echoes and parryable attacks, igneous ORANGE only for attacks that cannot be parried.
Lighting: neutral, even, from upper left.
Readability over detail. The silhouette must read clearly at small size in pure side view.

THE CHARACTER (keep identical in every image): "the Spore King", once the Rector of the drowned academy, the first Oracle to erase his own memory; his students copied him. A large, heavy, stooped figure in the rotten remains of a long dark academic gown with a worn gold chain of office. His head is lost under a huge WIDE, JAGGED MUSHROOM CAP that reads as a CROWN: peat-brown on top with pale yellow-green gills, its rim cut in points. Under the cap only darkness and two faint pale eyes. Pale fungus grows over his shoulders and back. In his right hand, the Rector's long STAFF of office, overgrown with fungus (his scepter). When seated, thick ROOTS run from his legs and back into the throne. He breathes the whole marsh: his chest and cap swell and shrink slowly.

Using the attached reference image (same character, same scale, same ground line), create a horizontal sprite strip of 2 frames, pure side view facing RIGHT:
Frame 1: standing, a recoil, the cap jolting back, spores puffing.
Frame 2: back to almost the normal pose.
FRAME RULES: exactly 2 frames, each 768x768 (strip total 1536x768), left to right with no gaps and no borders. Standing, he is about 700 px tall (seated, about 520 px). His feet (or the base of the throne roots) stay on the SAME ground line in every frame, 60 px above the bottom edge, and the body stays horizontally centered. Same scale in every frame. Flat solid magenta (#FF00FF) background. No ground shadow, no text, no frame numbers, no motion lines, no sparks or effects (the game draws its own).
```

### R19 Postura quebrada (de joelhos): `pantano_rei_stun_tira.png`

4 quadros, no jogo: **1–2 uma vez, 3–4 em laço**. Anexe `pantano_rei_referencia.png` + uma tira já aprovada deste personagem (se já houver).

```
STYLE GUIDE — "Ecos do Abismo", a 2D side-scrolling dark fantasy metroidvania. Area: THE ROTTING MARSH, a drowned academy of Oracles sunk into a bog, where young Oracles learned to edit memories and the most devoted tried it on themselves: where a memory was taken out, fungus grew.
Mood: stifling and pitiful: everything is damp, slow and half alive, and every monster was a student who wanted to get it right. Ruin, melancholy, mystery. NOT clean medieval fantasy, NOT cartoonish, NOT anime, NOT a cute mushroom forest.
Rendering: stylized hand-painted 2D game art, crisp readable silhouette, soft cel-like shading, subtle texture, clean edges suitable for a game sprite. No photorealism, no 3D render look.
Palette (base): desaturated moss-olive and peat brown (the dominant color of the area), cold grey academy stone, faded black, aged off-white paper and robes, worn gold only on old fittings. Accents only where asked: a sickly pale yellow-green for spores, spectral TEAL for echoes and parryable attacks, igneous ORANGE only for attacks that cannot be parried.
Lighting: neutral, even, from upper left.
Readability over detail. The silhouette must read clearly at small size in pure side view.

THE CHARACTER (keep identical in every image): "the Spore King", once the Rector of the drowned academy, the first Oracle to erase his own memory; his students copied him. A large, heavy, stooped figure in the rotten remains of a long dark academic gown with a worn gold chain of office. His head is lost under a huge WIDE, JAGGED MUSHROOM CAP that reads as a CROWN: peat-brown on top with pale yellow-green gills, its rim cut in points. Under the cap only darkness and two faint pale eyes. Pale fungus grows over his shoulders and back. In his right hand, the Rector's long STAFF of office, overgrown with fungus (his scepter). When seated, thick ROOTS run from his legs and back into the throne. He breathes the whole marsh: his chest and cap swell and shrink slowly.

Using the attached reference image (same character, same scale, same ground line), create a horizontal sprite strip of 4 frames, pure side view facing RIGHT:
Frame 1: the guard breaks: the staff knocked aside.
Frame 2: falling to his knees, the cap drooping.
Frame 3: dazed: on his knees, swaying slightly to the left.
Frame 4: dazed: on his knees, swaying slightly to the right.
FRAME RULES: exactly 4 frames, each 768x768 (strip total 3072x768), left to right with no gaps and no borders. Standing, he is about 700 px tall (seated, about 520 px). His feet (or the base of the throne roots) stay on the SAME ground line in every frame, 60 px above the bottom edge, and the body stays horizontally centered. Same scale in every frame. Flat solid magenta (#FF00FF) background. No ground shadow, no text, no frame numbers, no motion lines, no sparks or effects (the game draws its own).
```

### R20 Atordoado no trono (fase 1, esporos devolvidos): `pantano_rei_seated_stun_tira.png`

2 quadros, no jogo: **laço**. Anexe `pantano_rei_referencia.png` + uma tira já aprovada deste personagem (se já houver).

```
STYLE GUIDE — "Ecos do Abismo", a 2D side-scrolling dark fantasy metroidvania. Area: THE ROTTING MARSH, a drowned academy of Oracles sunk into a bog, where young Oracles learned to edit memories and the most devoted tried it on themselves: where a memory was taken out, fungus grew.
Mood: stifling and pitiful: everything is damp, slow and half alive, and every monster was a student who wanted to get it right. Ruin, melancholy, mystery. NOT clean medieval fantasy, NOT cartoonish, NOT anime, NOT a cute mushroom forest.
Rendering: stylized hand-painted 2D game art, crisp readable silhouette, soft cel-like shading, subtle texture, clean edges suitable for a game sprite. No photorealism, no 3D render look.
Palette (base): desaturated moss-olive and peat brown (the dominant color of the area), cold grey academy stone, faded black, aged off-white paper and robes, worn gold only on old fittings. Accents only where asked: a sickly pale yellow-green for spores, spectral TEAL for echoes and parryable attacks, igneous ORANGE only for attacks that cannot be parried.
Lighting: neutral, even, from upper left.
Readability over detail. The silhouette must read clearly at small size in pure side view.

THE CHARACTER (keep identical in every image): "the Spore King", once the Rector of the drowned academy, the first Oracle to erase his own memory; his students copied him. A large, heavy, stooped figure in the rotten remains of a long dark academic gown with a worn gold chain of office. His head is lost under a huge WIDE, JAGGED MUSHROOM CAP that reads as a CROWN: peat-brown on top with pale yellow-green gills, its rim cut in points. Under the cap only darkness and two faint pale eyes. Pale fungus grows over his shoulders and back. In his right hand, the Rector's long STAFF of office, overgrown with fungus (his scepter). When seated, thick ROOTS run from his legs and back into the throne. He breathes the whole marsh: his chest and cap swell and shrink slowly.

Using the attached reference image (same character, same scale, same ground line), create a horizontal sprite strip of 2 frames, pure side view facing RIGHT:
Frame 1: seated, slumped sideways, the cap tilted, dazed.
Frame 2: the same, swaying the other way.
FRAME RULES: exactly 2 frames, each 768x768 (strip total 1536x768), left to right with no gaps and no borders. Standing, he is about 700 px tall (seated, about 520 px). His feet (or the base of the throne roots) stay on the SAME ground line in every frame, 60 px above the bottom edge, and the body stays horizontally centered. Same scale in every frame. Flat solid magenta (#FF00FF) background. No ground shadow, no text, no frame numbers, no motion lines, no sparks or effects (the game draws its own).
```

### R21 Morte, parte 1: `pantano_rei_death1_tira.png`

4 quadros, no jogo: **uma vez**. Anexe `pantano_rei_referencia.png` + uma tira já aprovada deste personagem (se já houver).

```
STYLE GUIDE — "Ecos do Abismo", a 2D side-scrolling dark fantasy metroidvania. Area: THE ROTTING MARSH, a drowned academy of Oracles sunk into a bog, where young Oracles learned to edit memories and the most devoted tried it on themselves: where a memory was taken out, fungus grew.
Mood: stifling and pitiful: everything is damp, slow and half alive, and every monster was a student who wanted to get it right. Ruin, melancholy, mystery. NOT clean medieval fantasy, NOT cartoonish, NOT anime, NOT a cute mushroom forest.
Rendering: stylized hand-painted 2D game art, crisp readable silhouette, soft cel-like shading, subtle texture, clean edges suitable for a game sprite. No photorealism, no 3D render look.
Palette (base): desaturated moss-olive and peat brown (the dominant color of the area), cold grey academy stone, faded black, aged off-white paper and robes, worn gold only on old fittings. Accents only where asked: a sickly pale yellow-green for spores, spectral TEAL for echoes and parryable attacks, igneous ORANGE only for attacks that cannot be parried.
Lighting: neutral, even, from upper left.
Readability over detail. The silhouette must read clearly at small size in pure side view.

THE CHARACTER (keep identical in every image): "the Spore King", once the Rector of the drowned academy, the first Oracle to erase his own memory; his students copied him. A large, heavy, stooped figure in the rotten remains of a long dark academic gown with a worn gold chain of office. His head is lost under a huge WIDE, JAGGED MUSHROOM CAP that reads as a CROWN: peat-brown on top with pale yellow-green gills, its rim cut in points. Under the cap only darkness and two faint pale eyes. Pale fungus grows over his shoulders and back. In his right hand, the Rector's long STAFF of office, overgrown with fungus (his scepter). When seated, thick ROOTS run from his legs and back into the throne. He breathes the whole marsh: his chest and cap swell and shrink slowly.

Using the attached reference image (same character, same scale, same ground line), create a horizontal sprite strip of 4 frames, pure side view facing RIGHT:
Frame 1: on his knees, he stops breathing: the cap freezes.
Frame 2: the cap cracking along its rim.
Frame 3: his hands open, the staff falling.
Frame 4: he lifts his head as if trying to remember something.
FRAME RULES: exactly 4 frames, each 768x768 (strip total 3072x768), left to right with no gaps and no borders. Standing, he is about 700 px tall (seated, about 520 px). His feet (or the base of the throne roots) stay on the SAME ground line in every frame, 60 px above the bottom edge, and the body stays horizontally centered. Same scale in every frame. Flat solid magenta (#FF00FF) background. No ground shadow, no text, no frame numbers, no motion lines, no sparks or effects (the game draws its own).
```

### R22 Morte, parte 2 (o fungo cai como neve): `pantano_rei_death2_tira.png`

4 quadros, no jogo: **uma vez**. Anexe `pantano_rei_referencia.png` + uma tira já aprovada deste personagem (se já houver).

```
STYLE GUIDE — "Ecos do Abismo", a 2D side-scrolling dark fantasy metroidvania. Area: THE ROTTING MARSH, a drowned academy of Oracles sunk into a bog, where young Oracles learned to edit memories and the most devoted tried it on themselves: where a memory was taken out, fungus grew.
Mood: stifling and pitiful: everything is damp, slow and half alive, and every monster was a student who wanted to get it right. Ruin, melancholy, mystery. NOT clean medieval fantasy, NOT cartoonish, NOT anime, NOT a cute mushroom forest.
Rendering: stylized hand-painted 2D game art, crisp readable silhouette, soft cel-like shading, subtle texture, clean edges suitable for a game sprite. No photorealism, no 3D render look.
Palette (base): desaturated moss-olive and peat brown (the dominant color of the area), cold grey academy stone, faded black, aged off-white paper and robes, worn gold only on old fittings. Accents only where asked: a sickly pale yellow-green for spores, spectral TEAL for echoes and parryable attacks, igneous ORANGE only for attacks that cannot be parried.
Lighting: neutral, even, from upper left.
Readability over detail. The silhouette must read clearly at small size in pure side view.

THE CHARACTER (keep identical in every image): "the Spore King", once the Rector of the drowned academy, the first Oracle to erase his own memory; his students copied him. A large, heavy, stooped figure in the rotten remains of a long dark academic gown with a worn gold chain of office. His head is lost under a huge WIDE, JAGGED MUSHROOM CAP that reads as a CROWN: peat-brown on top with pale yellow-green gills, its rim cut in points. Under the cap only darkness and two faint pale eyes. Pale fungus grows over his shoulders and back. In his right hand, the Rector's long STAFF of office, overgrown with fungus (his scepter). When seated, thick ROOTS run from his legs and back into the throne. He breathes the whole marsh: his chest and cap swell and shrink slowly.

Using the attached reference image (same character, same scale, same ground line), create a horizontal sprite strip of 4 frames, pure side view facing RIGHT:
Frame 1: the cap drying out, turning grey.
Frame 2: the whole body crumbling into pale flakes.
Frame 3: the flakes falling slowly like snow, the gown collapsing.
Frame 4: only the empty gown, the gold chain and the staff on the ground (the cap is NOT drawn: it is a separate piece).
FRAME RULES: exactly 4 frames, each 768x768 (strip total 3072x768), left to right with no gaps and no borders. Standing, he is about 700 px tall (seated, about 520 px). His feet (or the base of the throne roots) stay on the SAME ground line in every frame, 60 px above the bottom edge, and the body stays horizontally centered. Same scale in every frame. Flat solid magenta (#FF00FF) background. No ground shadow, no text, no frame numbers, no motion lines, no sparks or effects (the game draws its own).
```

### R23 A coroa solta: `pantano_rei_coroa.png`

Peça separada (o jogo a deixa cair na morte e ela fica no chão da M8 para sempre). Anexe `pantano_rei_referencia.png` + uma tira já aprovada deste personagem (se já houver).

```
STYLE GUIDE — "Ecos do Abismo", a 2D side-scrolling dark fantasy metroidvania. Area: THE ROTTING MARSH, a drowned academy of Oracles sunk into a bog, where young Oracles learned to edit memories and the most devoted tried it on themselves: where a memory was taken out, fungus grew.
Mood: stifling and pitiful: everything is damp, slow and half alive, and every monster was a student who wanted to get it right. Ruin, melancholy, mystery. NOT clean medieval fantasy, NOT cartoonish, NOT anime, NOT a cute mushroom forest.
Rendering: stylized hand-painted 2D game art, crisp readable silhouette, soft cel-like shading, subtle texture, clean edges suitable for a game sprite. No photorealism, no 3D render look.
Palette (base): desaturated moss-olive and peat brown (the dominant color of the area), cold grey academy stone, faded black, aged off-white paper and robes, worn gold only on old fittings. Accents only where asked: a sickly pale yellow-green for spores, spectral TEAL for echoes and parryable attacks, igneous ORANGE only for attacks that cannot be parried.
Lighting: neutral, even, from upper left.
Readability over detail. The silhouette must read clearly at small size in pure side view.

THE CHARACTER (keep identical in every image): "the Spore King", once the Rector of the drowned academy, the first Oracle to erase his own memory; his students copied him. A large, heavy, stooped figure in the rotten remains of a long dark academic gown with a worn gold chain of office. His head is lost under a huge WIDE, JAGGED MUSHROOM CAP that reads as a CROWN: peat-brown on top with pale yellow-green gills, its rim cut in points. Under the cap only darkness and two faint pale eyes. Pale fungus grows over his shoulders and back. In his right hand, the Rector's long STAFF of office, overgrown with fungus (his scepter). When seated, thick ROOTS run from his legs and back into the throne. He breathes the whole marsh: his chest and cap swell and shrink slowly.

Using the attached reference image, paint ONLY the King's mushroom CAP-CROWN, without the King, in two cells of 768x768 side by side (total 1536x768), pure side view: 1) the cap as he wears it, alive, peat-brown with pale yellow-green gills, its rim cut in points, upright and centered; 2) the SAME cap after his death, dried out and grey, lying tilted on the ground line 60 px above the bottom edge, one point of the rim broken off. Same scale as the reference. Flat solid magenta (#FF00FF) background. No text, no shadow.
```
