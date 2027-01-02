# Prompts de Arte e Voz — Brás, o Invicto (Refeito do Zero)

> **Objetivo:** Trazer o **Brás, o Invicto** 100% para o tom sombrio, melancólico e pintado à mão de *Ecos do Abismo* — **ZERO estilo chibi/cartoon**. O humor dele funciona justamente pelo contraste: ele pertence visualmente ao mesmo mundo arruinado (4,5 cabeças de altura, proporção humana realista/sóbria, armadura herdada e amassada, paleta fria e desbotada), mas mantém uma postura pomposa e teimosa mesmo quando está em apuros.
>
> **Onde salvar as artes geradas:** `assets/source/npc/bras/` com os nomes indicados em cada item.
> **Fundo:** sempre **magenta chapado (`#FF00FF`)** para recorte limpo pelo script (exceto o ícone, que também pode ser magenta `#FF00FF`).

---

## Imagens de Referência do Estilo (baixe pelo GitHub e anexe no Gemini junto do B1)
Para garantir que a proporção, o traço e a paleta do Brás casem perfeitamente com o jogo, anexe 1 ou 2 destas referências ao gerar o **B1**:
- **Eco-Vagante (proporção e silhueta):** [player_sheet.png](https://github.com/Gabriel-Rdrgs/ecos-do-abismo/blob/master/assets/sprites/player/player_sheet.png)
- **Lanterneiro da Vila (tom sombrio da Vila):** [vila_lanterneiro_sheet.png](https://github.com/Gabriel-Rdrgs/ecos-do-abismo/blob/master/assets/sprites/enemy/vila_lanterneiro_sheet.png)
- **Marta / NPC do Santuário (escala de NPC):** [marta.png](https://github.com/Gabriel-Rdrgs/ecos-do-abismo/blob/master/assets/sprites/npc/marta.png)

> Depois de aprovar o **B1 (`bras_referencia_01.png`)**, anexe o **próprio B1** em todos os prompts de animação (**B2–B5**) para manter o personagem 100% idêntico!

---

## B1. Folha de Referência do Personagem (FAÇA PRIMEIRO)
Salvar: `assets/source/npc/bras/bras_referencia_01.png`
```text
STYLE GUIDE — "Ecos do Abismo", a 2D side-scrolling dark fantasy metroidvania.
Mood: ruin, melancholy, mystery, corrupted spirituality. NOT clean medieval fantasy, NOT cartoonish, NOT anime, NOT chibi.
Rendering: stylized hand-painted 2D game art, crisp readable silhouette, soft cel-like shading, subtle oil-paint texture, clean edges suitable for a game sprite. No photorealism, no 3D render look.
Lighting: neutral, even, from upper left. No dramatic background lighting.
Readability over detail. The silhouette must read clearly at small size in pure side view.

Palette (base): cold slate greys, tarnished iron, faded charcoal black, aged off-white cloth, weathered dark leather. Accent: muted dried-rust crimson ONLY on his tattered shoulder cloak and crooked helmet plume. No bright saturated colors, no teal.

THE CHARACTER (keep identical in every image): "Brás, the Undefeated", a stubborn, proud, slightly scrawny wandering knight in a ruined dark world (about 4.5 to 5 heads tall — grounded realistic-somber dark fantasy proportions matching the attached references, NEVER chibi or big-headed). He wears a dented, slightly oversized tarnished iron sallet helmet with a narrow dark visor slit (no face visible) and a small crooked faded rust-red plume on top; battered iron cuirass with straps and scratches slightly loose on his thin frame; ragged faded rust-crimson cloak draped unevenly over one shoulder; worn dark leather gloves and heavy boots. In his right hand, a notched, weathered iron broadsword resting lazily across his shoulder. Proud, puffed-chest posture despite his battered gear.

Create a 2D game character reference sheet of "Brás, the Undefeated". Show the SAME character three times, same scale, feet on the same baseline: 1) pure side view facing RIGHT, sword resting on shoulder, left hand proudly on hip; 2) the same pose as a flat dark silhouette (sword and cloak included); 3) three-quarter view facing right.
Canvas 1536x512, character about 300 px tall. Flat solid magenta (#FF00FF) background. No ground shadow, no text, no labels, no borders.
```

---

## B2. Animação: Parado / Orgulhoso (`idle`, 4 quadros, loop)
Anexar: `bras_referencia_01.png` · Salvar: `assets/source/npc/bras/bras_idle_tira.png`
```text
STYLE GUIDE — "Ecos do Abismo", a 2D side-scrolling dark fantasy metroidvania.
Mood: ruin, melancholy, mystery, corrupted spirituality. NOT clean medieval fantasy, NOT cartoonish, NOT anime, NOT chibi.
Rendering: stylized hand-painted 2D game art, crisp readable silhouette, soft cel-like shading, subtle oil-paint texture, clean edges suitable for a game sprite. No photorealism, no 3D render look.
Lighting: neutral, even, from upper left. No dramatic background lighting.
Readability over detail. Pure side view facing RIGHT.

Palette (base): cold slate greys, tarnished iron, faded charcoal black, aged off-white cloth, weathered dark leather. Accent: muted dried-rust crimson ONLY on his tattered cloak and crooked helmet plume.
THE CHARACTER (exact match to the attached reference sheet): "Brás, the Undefeated", grounded 4.5-heads-tall dark fantasy proportions, dented iron helmet with narrow dark slit and small crooked rust-red plume, battered loose iron cuirass, ragged rust-crimson cloak, notched iron broadsword resting across his right shoulder, left hand on hip.

Create a horizontal 4-frame looping IDLE sprite strip in pure side view facing RIGHT. Feet planted firmly on the EXACT same ground baseline in all 4 frames, evenly spaced across 4 equal cells:
Frame 1: neutral proud stance, chest slightly out.
Frame 2: inhaling deeply, chest puffed higher, helmet tilting slightly back, plume swaying gently.
Frame 3: peak proud breath, cloak edge drifting softly in the breeze.
Frame 4: exhaling back toward neutral stance to loop seamlessly with Frame 1.
Canvas 1024x256 (4 cells of 256x256), character ~190 px tall, feet near the bottom of each cell. Flat solid magenta (#FF00FF) background. No ground shadow, no text, no grid lines.
```

---

## B3. Animação: Falando / Ditando Preceitos (`talk`, 4 quadros, loop)
Anexar: `bras_referencia_01.png` · Salvar: `assets/source/npc/bras/bras_talk_tira.png`
```text
STYLE GUIDE — "Ecos do Abismo", a 2D side-scrolling dark fantasy metroidvania.
Mood: ruin, melancholy, mystery, corrupted spirituality. NOT clean medieval fantasy, NOT cartoonish, NOT anime, NOT chibi.
Rendering: stylized hand-painted 2D game art, crisp readable silhouette, soft cel-like shading, subtle oil-paint texture, clean edges suitable for a game sprite. No photorealism, no 3D render look.
Lighting: neutral, even, from upper left. No dramatic background lighting.
Readability over detail. Pure side view facing RIGHT.

Palette (base): cold slate greys, tarnished iron, faded charcoal black, aged off-white cloth, weathered dark leather. Accent: muted dried-rust crimson ONLY on his tattered cloak and crooked helmet plume.
THE CHARACTER (exact match to the attached reference sheet): "Brás, the Undefeated", grounded 4.5-heads-tall dark fantasy proportions, dented iron helmet with narrow dark slit and crooked rust-red plume, battered iron cuirass, ragged rust-crimson cloak, notched iron broadsword resting on right shoulder.

Create a horizontal 4-frame looping TALKING sprite strip in pure side view facing RIGHT, lecturing proudly. Feet planted on the EXACT same ground baseline in all 4 frames:
Frame 1: leaning slightly forward, left gloved hand raised with index finger pointing upward as if stating a grand precept.
Frame 2: helmet nodding emphatically, left hand gesturing outward, cloak shifting slightly.
Frame 3: chest puffed proudly, left hand sweeping toward his own breastplate boasting.
Frame 4: lowering hand halfway back toward the lecture gesture to loop smoothly with Frame 1.
Canvas 1024x256 (4 cells of 256x256), character ~190 px tall, feet near the bottom of each cell. Flat solid magenta (#FF00FF) background. No ground shadow, no text, no grid lines.
```

---

## B4. Animação: Preso na Armadilha (`trapped`, 4 quadros, loop)
Anexar: `bras_referencia_01.png` · Salvar: `assets/source/npc/bras/bras_trapped_tira.png`
```text
STYLE GUIDE — "Ecos do Abismo", a 2D side-scrolling dark fantasy metroidvania.
Mood: ruin, melancholy, mystery, corrupted spirituality. NOT clean medieval fantasy, NOT cartoonish, NOT anime, NOT chibi.
Rendering: stylized hand-painted 2D game art, crisp readable silhouette, soft cel-like shading, subtle oil-paint texture, clean edges suitable for a game sprite. No photorealism, no 3D render look.
Lighting: neutral, even, from upper left. No dramatic background lighting.
Readability over detail. Pure side view facing RIGHT.

Palette (base): cold slate greys, tarnished iron, faded charcoal black, aged off-white cloth, weathered dark leather. Accent: muted dried-rust crimson ONLY on his tattered cloak and crooked helmet plume.
THE CHARACTER (exact match to the attached reference sheet): "Brás, the Undefeated", grounded 4.5-heads-tall dark fantasy proportions, dented iron helmet with crooked rust-red plume, battered iron cuirass, ragged rust-crimson cloak, sword still clutched awkwardly by his side.

Create a horizontal 4-frame looping TRAPPED sprite strip in pure side view facing RIGHT. IMPORTANT: He is grounded ON THE FLOOR (sitting/kneeling stuck in place, NEVER floating in mid-air), trying to tug himself free with stubborn dignity. Do NOT draw ropes/crystals/roots on him (those are separate overlay props):
Frame 1: hunched seated/crouched firmly on the ground, shoulders pulled tight, leaning back slightly.
Frame 2: straining forward, pulling his shoulders and elbows outward to break free, plume trembling.
Frame 3: leaning back with a stubborn grunt, boots braced against the floor.
Frame 4: settling briefly back into the crouched stuck posture to loop with Frame 1.
Canvas 1024x256 (4 cells of 256x256), character grounded at the bottom baseline of every cell. Flat solid magenta (#FF00FF) background. No ground shadow, no text, no grid lines.
```

---

## B5. Animação: Soltando-se e Compondo a Pose (`free`, 4 quadros, toca uma vez)
Anexar: `bras_referencia_01.png` · Salvar: `assets/source/npc/bras/bras_free_tira.png`
```text
STYLE GUIDE — "Ecos do Abismo", a 2D side-scrolling dark fantasy metroidvania.
Mood: ruin, melancholy, mystery, corrupted spirituality. NOT clean medieval fantasy, NOT cartoonish, NOT anime, NOT chibi.
Rendering: stylized hand-painted 2D game art, crisp readable silhouette, soft cel-like shading, subtle oil-paint texture, clean edges suitable for a game sprite. No photorealism, no 3D render look.
Lighting: neutral, even, from upper left. No dramatic background lighting.
Readability over detail. Pure side view facing RIGHT.

Palette (base): cold slate greys, tarnished iron, faded charcoal black, aged off-white cloth, weathered dark leather. Accent: muted dried-rust crimson ONLY on his tattered cloak and crooked helmet plume.
THE CHARACTER (exact match to the attached reference sheet): "Brás, the Undefeated", grounded 4.5-heads-tall dark fantasy proportions, dented iron helmet with crooked rust-red plume, battered iron cuirass, ragged rust-crimson cloak, notched iron broadsword.

Create a horizontal 4-frame ONE-SHOT recovery sprite strip in pure side view facing RIGHT, transitioning from freed to proud stance. Ground baseline identical in all 4 frames:
Frame 1: stumbling backward slightly onto one knee as the trap breaks, cloak flaring behind him.
Frame 2: pushing himself quickly upright onto both boots, hoisting the sword back up.
Frame 3: adjusting his crooked iron helmet with his left hand while brushing dust from his cloak.
Frame 4: snapping smoothly into his proud idle stance (sword across right shoulder, left hand on hip, chest puffed out).
Canvas 1024x256 (4 cells of 256x256), character ~190 px tall at Frame 4, feet on the exact same baseline. Flat solid magenta (#FF00FF) background. No ground shadow, no text, no grid lines.
```

---

## B6. Props de Armadilha Pintados (Substituem Qualquer Efeito Genérico)
Cada armadilha fica desenhada exatamente sobre o corpo agachado do Brás (no chão) e estilhaça quando o jogador golpeia:

### B6a. Cordas e Estaca da Vila
Salvar: `assets/source/npc/bras/bras_armadilha_cordas.png`
```text
STYLE GUIDE — "Ecos do Abismo", a 2D side-scrolling dark fantasy metroidvania.
Mood: ruin, melancholy, mystery. NOT cartoonish, NOT anime.
Rendering: stylized hand-painted 2D game prop, crisp silhouette, oil-paint texture, clean edges.
Lighting: neutral, even, from upper left.

Palette: weathered hemp brown, damp grey-brown wood, rusty iron peg.
Create a single 2D game foreground trap overlay prop: a tangled snare of thick frayed hemp ropes coiled around a crooked wooden stake driven into the ground, with loose rope loops in the center designed to wrap around a seated knight. Pure side view, bottom flat on the ground baseline.
Canvas 256x256. Flat solid magenta (#FF00FF) background. No ground shadow, no characters, no text.
```

### B6b. Casulo de Cristal das Cavernas
Salvar: `assets/source/npc/bras/bras_armadilha_cristal.png`
```text
STYLE GUIDE — "Ecos do Abismo", a 2D side-scrolling dark fantasy metroidvania.
Mood: ruin, melancholy, mystery. NOT cartoonish, NOT anime.
Rendering: stylized hand-painted 2D game prop, crisp silhouette, oil-paint texture, clean edges.
Lighting: neutral, even, from upper left.

Palette: cold pale cyan-blue translucent quartz, dark slate rock base, faint inner frost cracks.
Create a single 2D game foreground trap overlay prop: a jagged cluster of semi-translucent pale blue crystal shards erupting from the ground in a cage-like hollow arch, cracked across the middle so a trapped figure inside remains partially visible. Pure side view, flat base on the ground baseline.
Canvas 256x256. Flat solid magenta (#FF00FF) background. No ground shadow, no characters, no text.
```

### B6c. Raízes do Pântano
Salvar: `assets/source/npc/bras/bras_armadilha_raizes.png`
```text
STYLE GUIDE — "Ecos do Abismo", a 2D side-scrolling dark fantasy metroidvania.
Mood: ruin, melancholy, mystery. NOT cartoonish, NOT anime.
Rendering: stylized hand-painted 2D game prop, crisp silhouette, oil-paint texture, clean edges.
Lighting: neutral, even, from upper left.

Palette: dark bog brown, damp olive moss, muted sickly pale-green spore flecks.
Create a single 2D game foreground trap overlay prop: a gnarled tangle of thick wet swamp roots and mossy vines coiling upward from the ground like a cage, leaving gaps in the center so a trapped figure behind them stays readable. Pure side view, flat base on the ground baseline.
Canvas 256x256. Flat solid magenta (#FF00FF) background. No ground shadow, no characters, no text.
```

---

## B7. Ícone do Inventário — Preceitos de Brás (Refeito no Tom do Jogo)
Salvar: `assets/source/npc/bras/preceitos_de_bras.png`
```text
STYLE GUIDE — "Ecos do Abismo", a 2D side-scrolling dark fantasy metroidvania.
Mood: ruin, melancholy, mystery. NOT cartoonish, NOT clean medieval fantasy.
Rendering: stylized hand-painted 2D RPG inventory icon (Dark Souls / Hollow Knight item art), rich oil-paint texture, crisp silhouette.

Palette: dark cracked weathered leather, aged yellowed parchment, tarnished iron clasp, muted rust-red ribbon bookmark.
Create a single 2D inventory item icon: a battered pocket notebook titled by wear rather than text — dark cracked leather cover tied shut with a frayed hemp cord, stuffed with crooked stained parchment pages sticking out, a tiny rust-red wax seal cracked on the corner. No readable text, no letters.
Canvas 256x256. Flat solid magenta (#FF00FF) background. No frame, no drop shadow.
```

---

## Vozes do Brás (ElevenLabs — Opcional, mesmo formato dos outros NPCs)

### Voice Design (gerar 1º no ElevenLabs Voice Design)
| Campo | Valor |
|---|---|
| **Nome** | `Bras_O_Invicto` |
| **Voice Design Prompt (EN)** | `A theatrical, slightly nasal, overly proud middle-aged Brazilian-Portuguese male voice echoing subtly inside a metal helmet. Pompous, stubborn, comically dignified even when embarrassed, raspy worn-down tone fitting a dark fantasy world.` |

### Falas curtas de reação (resmungos / entradas estilo Hollow Knight — salvar em `assets/audio/sfx/npc/`)
| ID | Arquivo | Texto / Intenção (PT-BR) | Duração |
|---|---|---|---|
| `bras_grunhido` | `bras_grunhido.wav` | *"Hmpf! Eu tenho tudo sob controle!"* (abafado dentro do elmo, se debatendo) | ~2.0 s |
| `bras_solto` | `bras_solto.wav` | *"Ah! Exatamente como eu planejei!"* (estufando o peito com orgulho) | ~2.2 s |
| `bras_preceito` | `bras_preceito.wav` | *"Preste bem atenção, novato..."* (tom solene e exagerado) | ~2.0 s |
| `bras_santuario` | `bras_santuario.wav` | *"Heh... mais uma vitória para a minha lenda."* | ~2.4 s |
