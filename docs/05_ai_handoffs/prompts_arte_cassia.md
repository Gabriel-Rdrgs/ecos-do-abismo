# Prompts de Arte e Voz — Cássia, a Que Voltou Antes (Rival Duelista)

> **Objetivo:** Gerar a folha completa de animações pintadas à mão da nossa rival **Cássia, a Que Voltou Antes** (encontro-teste nas Cavernas `K8` e reencontros futuros), 100% no **STYLE GUIDE oficial** de *Ecos do Abismo* — silhueta esguia, melancólica e letal (estilo Hornet encontrando Lady Maria / Dark Souls), com estocadas ágeis, mergulho aéreo diagonal e o gesto marcante de embainhar o sabre aos 50% de vida.
>
> **Onde salvar as artes geradas:** `assets/source/enemy/cassia/` com os nomes indicados em cada item.
> **Fundo:** sempre **magenta chapado (`#FF00FF`)** para recorte limpo pelo script.

---

## Imagens de Referência do Estilo (baixe pelo GitHub e anexe no Gemini junto do C1)
Para garantir que proporção, traço, paleta e iluminação casem perfeitamente com o jogo, anexe 1 ou 2 destas referências ao gerar o **C1**:
- **Eco-Vagante (proporção e silhueta esguia):** [player_sheet.png](https://github.com/Gabriel-Rdrgs/ecos-do-abismo/blob/master/assets/sprites/player/player_sheet.png)
- **Lapidário das Cavernas (duelista ágil da mesma área):** [cavernas_lapidario_sheet.png](https://github.com/Gabriel-Rdrgs/ecos-do-abismo/blob/master/assets/sprites/enemy/cavernas_lapidario_sheet.png)
- **Última Vigília (referência de capa e lâmina fina):** [vila_vigilia_sheet.png](https://github.com/Gabriel-Rdrgs/ecos-do-abismo/blob/master/assets/sprites/enemy/vila_vigilia_sheet.png)

> Depois de aprovar o **C1 (`cassia_referencia_01.png`)**, anexe o **próprio C1** em todas as tiras de animação (**C2–C9**) para manter a personagem 100% idêntica!

---

## C1. Folha de Referência da Personagem (FAÇA PRIMEIRO)
Salvar: `assets/source/enemy/cassia/cassia_referencia_01.png`
```text
STYLE GUIDE — "Ecos do Abismo", a 2D side-scrolling dark fantasy metroidvania.
Mood: ruin, melancholy, mystery, corrupted spirituality. NOT clean medieval fantasy, NOT cartoonish, NOT anime, NOT chibi.
Rendering: stylized hand-painted 2D game art, crisp readable silhouette, soft cel-like shading, subtle oil-paint texture, clean edges suitable for a game sprite. No photorealism, no 3D render look.
Lighting: neutral, even, from upper left. No dramatic background lighting.
Readability over detail. The silhouette must read clearly at small size in pure side view.

Palette (base): cold slate grey, charcoal black leather, tarnished silver-iron, weathered pale bone-white. Accent: deep muted wine-burgundy ONLY on her long tattered duelist scarf/half-cloak, and a subtle pale cold-teal glint on the edge of her thin saber. No bright saturated colors.

THE CHARACTER (keep identical in every image): "Cássia, She Who Returned Before", a tall, slender, disciplined veteran female duelist (about 5.5 heads tall — slightly taller and leaner than the player, grounded dark fantasy proportions). She wears a cracked pale porcelain-and-iron half-mask covering her upper face with narrow dark eye slits, dark windswept hair tied loosely back, a fitted weathered dark leather duelist coat over slate-grey mail, tall dark boots, and a long ragged wine-burgundy scarf/half-cloak trailing dramatically behind her shoulders. Weapon: a long, narrow, slightly curved silver-iron saber held in her right hand, with a worn scabbard at her left hip. Calm, lethal fencing posture.

Create a 2D game boss reference sheet of "Cássia, She Who Returned Before". Show the SAME character three times, same scale, feet on the same baseline: 1) pure side view facing RIGHT, calm fencing guard stance with saber held angled forward; 2) the same pose as a flat dark silhouette (scarf and saber included); 3) three-quarter view facing right.
Canvas 1536x512, character about 320 px tall. Flat solid magenta (#FF00FF) background. No ground shadow, no text, no labels, no borders.
```

---

## C2. Guarda / Parada (`idle`, 4 quadros, loop)
Anexar: `cassia_referencia_01.png` · Salvar: `assets/source/enemy/cassia/cassia_idle_tira.png`
```text
STYLE GUIDE — "Ecos do Abismo", a 2D side-scrolling dark fantasy metroidvania.
Mood: ruin, melancholy, mystery. NOT cartoonish, NOT anime, NOT chibi.
Rendering: stylized hand-painted 2D game art, crisp readable silhouette, soft cel-like shading, subtle oil-paint texture, clean edges.
Lighting: neutral, even, from upper left. Pure side view facing RIGHT.

THE CHARACTER (exact match to attached C1 reference): "Cássia, She Who Returned Before", slender 5.5-heads-tall dark fantasy duelist, cracked pale half-mask, dark leather coat, long ragged wine-burgundy scarf, long narrow silver-iron saber.

Create a horizontal 4-frame looping IDLE fencing guard sprite strip in pure side view facing RIGHT. Feet planted on the EXACT same ground baseline in all 4 frames:
Frame 1: poised fencing guard, saber angled forward, scarf resting low.
Frame 2: calm inhale, shoulders lifting slightly, scarf billowing gently behind.
Frame 3: peak poised breath, saber tip steady, scarf rippling softly.
Frame 4: settling smoothly back toward Frame 1.
Canvas 1024x256 (4 cells of 256x256), character ~200 px tall, feet near bottom of each cell. Flat solid magenta (#FF00FF) background. No ground shadow, no text, no grid lines.
```

---

## C3. Corrida / Perseguição Ágil (`run`, 6 quadros, loop)
Anexar: `cassia_referencia_01.png` · Salvar: `assets/source/enemy/cassia/cassia_run_tira.png`
```text
STYLE GUIDE — "Ecos do Abismo", a 2D side-scrolling dark fantasy metroidvania.
Mood: ruin, melancholy, mystery. NOT cartoonish, NOT anime.
Rendering: stylized hand-painted 2D game art, crisp readable silhouette, soft cel-like shading, subtle oil-paint texture, clean edges.
Lighting: neutral, even, from upper left. Pure side view facing RIGHT.

THE CHARACTER (exact match to attached C1 reference): "Cássia, She Who Returned Before", slender dark fantasy duelist, cracked pale half-mask, dark leather coat, long ragged wine-burgundy scarf trailing straight back, narrow saber held low and back while sprinting.

Create a horizontal 6-frame looping agile RUN sprite strip in pure side view facing RIGHT. Ground baseline identical in all 6 frames:
Frame 1: right foot contact, body leaning forward into a predatory glide, saber trailing behind.
Frame 2: right leg passing under, coat and burgundy scarf streaming back.
Frame 3: right push-off, left knee driving forward.
Frame 4: left foot contact, mirrored stride.
Frame 5: left leg passing under, low athletic center of gravity.
Frame 6: left push-off transitioning smoothly back to Frame 1.
Canvas 1536x256 (6 cells of 256x256), character ~195 px tall, feet near bottom of each cell. Flat solid magenta (#FF00FF) background. No ground shadow, no text, no grid lines.
```

---

## C4. Estocada Veloz — Preparo + Avanço (`thrust`, 4 quadros — aparável com parry)
Anexar: `cassia_referencia_01.png` · Salvar: `assets/source/enemy/cassia/cassia_thrust_tira.png`
```text
STYLE GUIDE — "Ecos do Abismo", a 2D side-scrolling dark fantasy metroidvania.
Mood: ruin, melancholy, mystery. NOT cartoonish, NOT anime.
Rendering: stylized hand-painted 2D game art, crisp readable silhouette, soft cel-like shading, subtle oil-paint texture, clean edges.
Lighting: neutral, even, from upper left. Pure side view facing RIGHT.

THE CHARACTER (exact match to attached C1 reference): "Cássia, She Who Returned Before", slender dark fantasy duelist, cracked pale half-mask, dark leather coat, long burgundy scarf, narrow silver-iron saber.

Create a horizontal 4-frame ONE-SHOT FENCING THRUST sprite strip in pure side view facing RIGHT, ground baseline identical:
Frame 1 (Telegraph/Windup): coiled low, right arm drawn far back with saber held perfectly horizontal at hip level, left arm extended forward for balance.
Frame 2 (Peak Telegraph): coiled tighter, scarf pulled taut behind, saber tip trembling ready to strike.
Frame 3 (Lunge Strike): full explosive horizontal fencing lunge forward, body stretched long and low, saber thrust straight ahead horizontally.
Frame 4 (Follow-through): holding the extended lunge briefly as scarf whips forward past her shoulder.
Canvas 1024x256 (4 cells of 256x256), character feet on ground baseline. Flat solid magenta (#FF00FF) background. No ground shadow, no text, no grid lines.
```

---

## C5. Corte Duplo Rápido (`slash`, 4 quadros — aparável com parry)
Anexar: `cassia_referencia_01.png` · Salvar: `assets/source/enemy/cassia/cassia_slash_tira.png`
```text
STYLE GUIDE — "Ecos do Abismo", a 2D side-scrolling dark fantasy metroidvania.
Mood: ruin, melancholy, mystery. NOT cartoonish, NOT anime.
Rendering: stylized hand-painted 2D game art, crisp readable silhouette, soft cel-like shading, subtle oil-paint texture, clean edges.
Lighting: neutral, even, from upper left. Pure side view facing RIGHT.

THE CHARACTER (exact match to attached C1 reference): "Cássia, She Who Returned Before", slender dark fantasy duelist, cracked pale half-mask, dark leather coat, long burgundy scarf, narrow silver-iron saber.

Create a horizontal 4-frame ONE-SHOT DOUBLE SLASH sprite strip in pure side view facing RIGHT, ground baseline identical:
Frame 1: saber raised high behind her head in a crisp overhead windup, stepping forward.
Frame 2: fast diagonal downward slash cutting forward in front of her, coat flaring.
Frame 3: fluid reverse windup low on her left side, pivoting hips for the second cut.
Frame 4: sharp upward-forward rising slash finishing high, scarf sweeping in an arc.
Canvas 1024x256 (4 cells of 256x256), character feet on ground baseline. Flat solid magenta (#FF00FF) background. No ground shadow, no text, no grid lines.
```

---

## C6. Salto e Mergulho Aéreo Diagonal (`dive`, 4 quadros — golpe laranja não aparável)
Anexar: `cassia_referencia_01.png` · Salvar: `assets/source/enemy/cassia/cassia_dive_tira.png`
```text
STYLE GUIDE — "Ecos do Abismo", a 2D side-scrolling dark fantasy metroidvania.
Mood: ruin, melancholy, mystery. NOT cartoonish, NOT anime.
Rendering: stylized hand-painted 2D game art, crisp readable silhouette, soft cel-like shading, subtle oil-paint texture, clean edges.
Lighting: neutral, even, from upper left. Pure side view facing RIGHT.

THE CHARACTER (exact match to attached C1 reference): "Cássia, She Who Returned Before", slender dark fantasy duelist, cracked pale half-mask, dark leather coat, long burgundy scarf, narrow silver-iron saber.

Create a horizontal 4-frame ONE-SHOT AERIAL DIVE ATTACK sprite strip in pure side view facing RIGHT:
Frame 1 (Leap): acrobatic upward back-vault in mid-air, knees tucked, scarf trailing below.
Frame 2 (Air Aim/Hold): suspended in mid-air leaning diagonally downward-right (~45 degrees), saber drawn back near her shoulder aiming at the ground ahead.
Frame 3 (Diagonal Dive): streaking straight down-right at 45 degrees like a spear, saber pointed straight forward-down, body taut and streamlined, scarf streaming straight behind.
Frame 4 (Heavy Landing): one-knee three-point landing on the ground baseline, saber planted slightly behind, coat flaring outward from impact.
Canvas 1024x256 (4 cells of 256x256). Flat solid magenta (#FF00FF) background. No ground shadow, no text, no grid lines.
```

---

## C7. Recuo Acrobático + Atordoada/Parry (`react`, 4 quadros)
Anexar: `cassia_referencia_01.png` · Salvar: `assets/source/enemy/cassia/cassia_react_tira.png`
```text
STYLE GUIDE — "Ecos do Abismo", a 2D side-scrolling dark fantasy metroidvania.
Mood: ruin, melancholy, mystery. NOT cartoonish, NOT anime.
Rendering: stylized hand-painted 2D game art, crisp readable silhouette, soft cel-like shading, subtle oil-paint texture, clean edges.
Lighting: neutral, even, from upper left. Pure side view facing RIGHT.

THE CHARACTER (exact match to attached C1 reference): "Cássia, She Who Returned Before", slender dark fantasy duelist, cracked pale half-mask, dark leather coat, long burgundy scarf, narrow silver-iron saber.

Create a horizontal 4-frame reaction sprite strip in pure side view facing RIGHT (2 backstep poses + 2 parried/staggered poses), ground baseline aligned:
Frame 1 (Backstep): nimble backward hop off the ground, boots angled back, saber held defensively across chest.
Frame 2 (Backstep Land): light balanced landing sliding backward on boots, ready to counter.
Frame 3 (Parried/Stagger): knocked slightly backward off-balance after a parry, saber arm thrown wide open, head tilted back.
Frame 4 (Stunned/Kneeling): down on one knee breathing hard, left hand bracing the ground, vulnerable for a brief moment.
Canvas 1024x256 (4 cells of 256x256). Flat solid magenta (#FF00FF) background. No ground shadow, no text, no grid lines.
```

---

## C8. Desfecho — Embainhando o Sabre aos 50% HP (`yield`, 4 quadros, toca uma vez)
Anexar: `cassia_referencia_01.png` · Salvar: `assets/source/enemy/cassia/cassia_yield_tira.png`
```text
STYLE GUIDE — "Ecos do Abismo", a 2D side-scrolling dark fantasy metroidvania.
Mood: ruin, melancholy, mystery. NOT cartoonish, NOT anime.
Rendering: stylized hand-painted 2D game art, crisp readable silhouette, soft cel-like shading, subtle oil-paint texture, clean edges.
Lighting: neutral, even, from upper left. Pure side view facing RIGHT.

THE CHARACTER (exact match to attached C1 reference): "Cássia, She Who Returned Before", slender dark fantasy duelist, cracked pale half-mask, dark leather coat, long burgundy scarf, narrow silver-iron saber and scabbard at her left hip.

Create a horizontal 4-frame ONE-SHOT SHEATHING SABER sprite strip in pure side view facing RIGHT, ground baseline identical in all 4 frames:
Frame 1: stepping back and raising her left hand smoothly to halt the duel, saber lowered.
Frame 2: guiding the tip of the saber cleanly into the mouth of the scabbard at her left hip.
Frame 3: sliding the blade all the way home into the scabbard with calm finality, head tilted slightly down.
Frame 4: standing tall and composed, hand resting lightly on the sheathed hilt, burgundy scarf drifting softly in the cavern breeze.
Canvas 1024x256 (4 cells of 256x256), feet firmly on the bottom baseline. Flat solid magenta (#FF00FF) background. No ground shadow, no text, no grid lines.
```

---

## Voz da Cássia (ElevenLabs — Opcional)

### Voice Design (gerar 1º no ElevenLabs Voice Design)
| Campo | Valor |
|---|---|
| **Nome** | `Cassia_Duelista` |
| **Voice Design Prompt (EN)** | `A calm, sharp, weathered Brazilian-Portuguese female voice in her late 20s or early 30s. Controlled, unsentimental, disciplined duelist tone with quiet melancholy underneath — never shrill or theatrical, crisp diction like someone who survived the abyss alone.` |

### Falas curtas de combate e desfecho (salvar em `assets/audio/sfx/enemy/`)
| ID | Arquivo | Texto / Intenção (PT-BR) | Duração |
|---|---|---|---|
| `cassia_aviso` | `cassia_aviso.wav` | *"Mostre a guarda."* (firme, antes da estocada) | ~1.5 s |
| `cassia_mergulho` | `cassia_mergulho.wav` | *"Tarde demais!"* (seco e veloz no salto aéreo) | ~1.4 s |
| `cassia_parry` | `cassia_parry.wav` | *"Tsc... bom reflexo."* (curto, surpresa contida ao ser aparada) | ~1.6 s |
| `cassia_chega` | `cassia_chega.wav` | *"...Chega. Você não recuou."* (calmo, embainhando a lâmina) | ~2.3 s |
