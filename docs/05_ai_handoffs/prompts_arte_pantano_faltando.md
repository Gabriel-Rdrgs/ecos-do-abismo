# Pântano: só os prompts que faltam

O que já chegou não está aqui. Um bloco = uma imagem: copie o bloco inteiro e cole. Salve em `assets/source/pantano/` com o nome do título e avise.

A folha da Libélula, o cuspe e a poça já estão no jogo (`assets/sprites/enemy/pantano_libelula.png`, `pantano_cuspe.png`, `assets/sprites/world/pantano/pantano_poca.png`). Os blocos abaixo ficam só se for preciso gerar de novo.

## LB1. `pantano_libelula_referencia.png`

Anexe: nada.

```
STYLE GUIDE — "Ecos do Abismo", a 2D side-scrolling dark fantasy metroidvania. Area: THE ROTTING MARSH, a drowned academy of Oracles sunk into a bog, where young Oracles learned to edit memories and the most devoted tried it on themselves: where a memory was taken out, fungus grew.
Mood: stifling and pitiful: everything is damp, slow and half alive, and every monster was a student who wanted to get it right. Ruin, melancholy, mystery. NOT clean medieval fantasy, NOT cartoonish, NOT anime, NOT a cute mushroom forest.
Rendering: stylized hand-painted 2D game art, crisp readable silhouette, soft cel-like shading, subtle texture, clean edges suitable for a game sprite. No photorealism, no 3D render look.
Palette (base): desaturated moss-olive and peat brown (the dominant color of the area), cold grey academy stone, faded black, aged off-white paper and robes, worn gold only on old fittings. Accents only where asked: a sickly pale yellow-green for spores, spectral TEAL for echoes and parryable attacks, igneous ORANGE only for attacks that cannot be parried.
Lighting: neutral, even, from upper left.
Readability over detail. The silhouette must read clearly at small size in pure side view.

Create a CHARACTER REFERENCE of one creature, full body, pure side view, facing RIGHT, centered, generous empty margin:
A LARGE marsh dragonfly, about twice the length of a person, an animal of the bog, not a student and not a person. Long segmented abdomen, four narrow wings like wet glass with torn edges, huge dull compound eyes, thin legs tucked under the body. Moss-olive and peat brown, a little sickly yellow-green dust on the wing edges. Sad, heavy, half rotten. No smile, no cute face, no saddle, no rider.
Flat solid magenta (#FF00FF) background. No ground shadow, no text, no frame.
```

## LB2. `pantano_libelula_voo_tira.png`

Anexe: `pantano_libelula_referencia.png`.

```
STYLE GUIDE — "Ecos do Abismo", a 2D side-scrolling dark fantasy metroidvania. Area: THE ROTTING MARSH, a drowned academy of Oracles sunk into a bog, where young Oracles learned to edit memories and the most devoted tried it on themselves: where a memory was taken out, fungus grew.
Mood: stifling and pitiful: everything is damp, slow and half alive. Ruin, melancholy, mystery. NOT clean medieval fantasy, NOT cartoonish, NOT anime, NOT a cute mushroom forest.
Rendering: stylized hand-painted 2D game art, crisp readable silhouette, soft cel-like shading, subtle texture, clean edges suitable for a game sprite. No photorealism, no 3D render look.
Palette (base): desaturated moss-olive and peat brown, cold grey academy stone, faded black, aged off-white. Accents only where asked: sickly pale yellow-green for spores, spectral TEAL for echoes and parryable attacks, igneous ORANGE only for attacks that cannot be parried.
Lighting: neutral, even, from upper left.
Readability over detail. The silhouette must read clearly at small size in pure side view.

The attached image is the approved reference: keep the same dragonfly, same proportions, same colors.
Animation strip of 4 frames in one row, each frame 320x192 (total 1280x192), pure side view, facing RIGHT, hovering in place. Wings beat: up, middle, down, middle. Body stays at the same height in every frame.
Same scale in every frame. Flat solid magenta (#FF00FF) background. No ground shadow, no text, no frame numbers, no motion lines.
```

## LB3. `pantano_libelula_aviso_tira.png`

Anexe: `pantano_libelula_referencia.png`.

```
STYLE GUIDE — "Ecos do Abismo", a 2D side-scrolling dark fantasy metroidvania. Area: THE ROTTING MARSH, a drowned academy of Oracles sunk into a bog, where young Oracles learned to edit memories and the most devoted tried it on themselves: where a memory was taken out, fungus grew.
Mood: stifling and pitiful: everything is damp, slow and half alive. Ruin, melancholy, mystery. NOT clean medieval fantasy, NOT cartoonish, NOT anime, NOT a cute mushroom forest.
Rendering: stylized hand-painted 2D game art, crisp readable silhouette, soft cel-like shading, subtle texture, clean edges suitable for a game sprite. No photorealism, no 3D render look.
Palette (base): desaturated moss-olive and peat brown, cold grey academy stone, faded black, aged off-white. Accents only where asked: sickly pale yellow-green for spores, spectral TEAL for echoes and parryable attacks, igneous ORANGE only for attacks that cannot be parried.
Lighting: neutral, even, from upper left.
Readability over detail. The silhouette must read clearly at small size in pure side view.

The attached image is the approved reference: keep the same dragonfly, same proportions, same colors.
Animation strip of 4 frames in one row, each frame 320x192 (total 1280x192), pure side view, facing RIGHT. The attack telegraph: the body holds and a thin igneous ORANGE edge runs along the head, but the wings KEEP BEATING, a different wing position in every frame (up, back, down, rising). This dive cannot be parried, so the warning is ORANGE, never teal.
Same scale in every frame. Flat solid magenta (#FF00FF) background. No ground shadow, no text, no frame numbers, no motion lines.
```

## LB4. `pantano_libelula_mergulho_tira.png`

Anexe: `pantano_libelula_referencia.png`.

```
STYLE GUIDE — "Ecos do Abismo", a 2D side-scrolling dark fantasy metroidvania. Area: THE ROTTING MARSH, a drowned academy of Oracles sunk into a bog, where young Oracles learned to edit memories and the most devoted tried it on themselves: where a memory was taken out, fungus grew.
Mood: stifling and pitiful: everything is damp, slow and half alive. Ruin, melancholy, mystery. NOT clean medieval fantasy, NOT cartoonish, NOT anime, NOT a cute mushroom forest.
Rendering: stylized hand-painted 2D game art, crisp readable silhouette, soft cel-like shading, subtle texture, clean edges suitable for a game sprite. No photorealism, no 3D render look.
Palette (base): desaturated moss-olive and peat brown, cold grey academy stone, faded black, aged off-white. Accents only where asked: sickly pale yellow-green for spores, spectral TEAL for echoes and parryable attacks, igneous ORANGE only for attacks that cannot be parried.
Lighting: neutral, even, from upper left.
Readability over detail. The silhouette must read clearly at small size in pure side view.

The attached image is the approved reference: keep the same dragonfly, same proportions, same colors.
Animation strip of 4 frames in one row, each frame 320x192 (total 1280x192), pure side view, facing RIGHT. The dive: body tilted down and forward, legs pointed ahead, and the wings KEEP BEATING, a different wing position in every frame. The orange edge from the telegraph stays visible.
Same scale in every frame. Flat solid magenta (#FF00FF) background. No ground shadow, no text, no frame numbers, no motion lines.
```

## LB5. `pantano_libelula_morte_tira.png`

Anexe: `pantano_libelula_referencia.png`.

```
STYLE GUIDE — "Ecos do Abismo", a 2D side-scrolling dark fantasy metroidvania. Area: THE ROTTING MARSH, a drowned academy of Oracles sunk into a bog, where young Oracles learned to edit memories and the most devoted tried it on themselves: where a memory was taken out, fungus grew.
Mood: stifling and pitiful: everything is damp, slow and half alive. Ruin, melancholy, mystery. NOT clean medieval fantasy, NOT cartoonish, NOT anime, NOT a cute mushroom forest.
Rendering: stylized hand-painted 2D game art, crisp readable silhouette, soft cel-like shading, subtle texture, clean edges suitable for a game sprite. No photorealism, no 3D render look.
Palette (base): desaturated moss-olive and peat brown, cold grey academy stone, faded black, aged off-white. Accents only where asked: sickly pale yellow-green for spores, spectral TEAL for echoes and parryable attacks, igneous ORANGE only for attacks that cannot be parried.
Lighting: neutral, even, from upper left.
Readability over detail. The silhouette must read clearly at small size in pure side view.

The attached image is the approved reference: keep the same dragonfly, same proportions, same colors.
Animation strip of 4 frames in one row, each frame 320x192 (total 1280x192), pure side view, facing RIGHT. Death: the wings tear, the body drops and curls, then only a wet husk remains. No blood spray.
Same scale in every frame. Flat solid magenta (#FF00FF) background. No ground shadow, no text, no frame numbers, no motion lines.
```

## E3. `pantano_cuspe.png`

Anexe: nada. Hoje o cuspe do Fungo e a chuva do Rei ainda são desenho de código.

```
STYLE GUIDE — "Ecos do Abismo", a 2D side-scrolling dark fantasy metroidvania. Area: THE ROTTING MARSH, a drowned academy of Oracles sunk into a bog, where young Oracles learned to edit memories and the most devoted tried it on themselves: where a memory was taken out, fungus grew.
Mood: stifling and pitiful: everything is damp, slow and half alive. Ruin, melancholy, mystery. NOT clean medieval fantasy, NOT cartoonish, NOT anime, NOT a cute mushroom forest.
Rendering: stylized hand-painted 2D game art, crisp readable silhouette, soft cel-like shading, subtle texture, clean edges suitable for a game sprite. No photorealism, no 3D render look.
Palette (base): desaturated moss-olive and peat brown, cold grey academy stone, faded black, aged off-white. Accents only where asked: sickly pale yellow-green for spores, spectral TEAL for echoes and parryable attacks, igneous ORANGE only for attacks that cannot be parried.
Lighting: neutral, even, from upper left.
Readability over detail. The silhouette must read clearly at small size in pure side view.

Paint one spore lump, about 48x48, seen from the side: a wet yellow-green gob with a thin igneous ORANGE rim, because this shot cannot be parried. No teal.
Flat solid magenta (#FF00FF) background. No ground shadow, no text.
```

## E4. `pantano_poca.png`

Anexe: nada.

```
STYLE GUIDE — "Ecos do Abismo", a 2D side-scrolling dark fantasy metroidvania. Area: THE ROTTING MARSH, a drowned academy of Oracles sunk into a bog, where young Oracles learned to edit memories and the most devoted tried it on themselves: where a memory was taken out, fungus grew.
Mood: stifling and pitiful: everything is damp, slow and half alive. Ruin, melancholy, mystery. NOT clean medieval fantasy, NOT cartoonish, NOT anime, NOT a cute mushroom forest.
Rendering: stylized hand-painted 2D game art, crisp readable silhouette, soft cel-like shading, subtle texture, clean edges suitable for a game sprite. No photorealism, no 3D render look.
Palette (base): desaturated moss-olive and peat brown, cold grey academy stone, faded black, aged off-white. Accents only where asked: sickly pale yellow-green for spores, spectral TEAL for echoes and parryable attacks, igneous ORANGE only for attacks that cannot be parried.
Lighting: neutral, even, from upper left.
Readability over detail. The silhouette must read clearly at small size in pure side view.

Paint one small toxic puddle, about 96x32, seen from the side, sitting on the ground line: peat brown mud with a sickly yellow-green surface and a thin igneous ORANGE rim. No teal.
Flat solid magenta (#FF00FF) background. No text.
```
