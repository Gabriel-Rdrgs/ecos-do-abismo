# Prompts de Assets Faltantes — Vale dos Colossos

Documento central e organizado com **todos os assets pendentes** (arte, efeitos sonoros, música e vídeo) para concluir o **Vale dos Colossos Caídos** (salas C1 a C7).

> **Como usar:**
> - **Arte:** cada bloco já traz o **STYLE GUIDE completo** dentro dele — é só copiar e colar direto na IA.
> - **Referências com link direto:** clique em **Baixar imagem** (ou **Ver no GitHub**) para pegar a referência sem precisar procurar nas pastas.
> - **Sons (ElevenLabs):** prompts em inglês, sempre **terminando com a duração** (ex.: `0.6 seconds.`), conforme `audio_bible.md`.
> - **Pasta de destino:** salve as artes geradas em `assets/source/vale/` e os áudios em `assets/source/audio_ia/efeitos/` (ou `musica/`).

---

## Índice e Status Geral

| Categoria | Bloco | Qtd. | Status | Onde vai no jogo |
|---|---|---:|---|---|
| **Arte** | `VW1–VW2` Investida (Machado e Lâminas) | 2 | `[x]` Integrado | Folhas do player (`ecovagante_machado_sheet.png` e `ecovagante_laminas_sheet.png`, linha 22) |
| **Arte** | `ZS1–ZS8` Elite **O Sedento** | 8 | `[x]` Integrado | Folha 6×6 `vale_sedento_sheet.png`, `sedento_poca_ambar.png` e `sedento_retrato.png` |
| **Arte** | `ZG1–ZG2` NPC **Gorm** (Mestre do Impacto) | 2 | `[x]` Integrado | Folha 4×2 `assets/sprites/npc/vale_gorm_sheet.png` (`ValeGorm`) |
| **Arte** | `ZT1` NPC **Titã Remanescente** (Olho) | 1 | `[x]` Integrado | Tira 4×1 `assets/sprites/world/vale/tita_olho_sheet.png` (`ValeTita`) |
| **Arte (UI)** | `ZT2` Capa definitiva da música `M6` (Vale) | 1 | `[x]` Integrado | `assets/ui/extras/capas/beneath_withered_crowns.png` (512×512) |
| **Som (SFX)** | `Z1–Z8` Elite **O Sedento** | 8 | `[x]` Integrado | `AudioManager` (`ia_sedento_*.wav`) |
| **Som (SFX)** | `VP`, `VG`, `VC`, `VS`, `VE`, `VK`, `VV`, `VI` | 38 | `[ ]` Pendente | Prompts prontos em [prompts_audio.md](https://github.com/Gabriel-Rdrgs/ecos-do-abismo/blob/master/docs/05_ai_handoffs/prompts_audio.md) |
| **Música** | `M8` Chefe **Eco do Colosso Veloz** (2 fases) | 1 | `[x]` Integrado | `veloz_fase1.ogg` / `veloz_fase2.ogg` (128 BPM) + `extras/veloz.ogg` |
| **Vídeo** | Cutscenes / Visões do Vale | 0 | `—` Sem pendência | Nenhum vídeo obrigatório pendente no Vale hoje |

---

## Downloads Rápidos das Imagens de Referência (GitHub)

| Referência | Para quais prompts | GitHub | Download direto |
|---|---|---|---|
| **Carniceiro de Pedra** (`vale_carniceiro_sheet.png`) | `ZS1` (O Sedento) | [Ver no GitHub](https://github.com/Gabriel-Rdrgs/ecos-do-abismo/blob/master/assets/sprites/enemy/vale_carniceiro_sheet.png) | [Baixar imagem](https://raw.githubusercontent.com/Gabriel-Rdrgs/ecos-do-abismo/master/assets/sprites/enemy/vale_carniceiro_sheet.png) |
| **Eco-Vagante** (`ecovagante_sheet.png`) | `ZG1` (Gorm — proporção/estilo) | [Ver no GitHub](https://github.com/Gabriel-Rdrgs/ecos-do-abismo/blob/master/assets/sprites/player/ecovagante_sheet.png) | [Baixar imagem](https://raw.githubusercontent.com/Gabriel-Rdrgs/ecos-do-abismo/master/assets/sprites/player/ecovagante_sheet.png) |
| **Colossos do Vale** (`vale_colossos.png`) | `ZT1` (Olho do Titã) e `ZT2` (Capa M6) | [Ver no GitHub](https://github.com/Gabriel-Rdrgs/ecos-do-abismo/blob/master/assets/sprites/world/vale/parallax/vale_colossos.png) | [Baixar imagem](https://raw.githubusercontent.com/Gabriel-Rdrgs/ecos-do-abismo/master/assets/sprites/world/vale/parallax/vale_colossos.png) |

---

## Parte 1 — Arte (Sprites e Cenário)

### 1.1 Eco-Vagante — Investida com Machado e Lâminas (`VW1–VW2`) — ✅ Integrado (26/12)
As tiras `VW1` (`ecovagante_machado_investida_tira.jpg`) e `VW2` (`ecovagante_laminas_investida_tira.jpg`) foram processadas por `tools/levels/vale/processar_investida.py` na linha 22 das folhas `ecovagante_machado_sheet.png` e `ecovagante_laminas_sheet.png` (`sheet_rows = 23`).

---

### 1.2 Elite — O Sedento (C6 Ombro) — `ZS1` a `ZS8` — ✅ Integrado (26/12)

#### ZS1. Parado e Andando: `sedento_andar_tira.png`
**Anexe:** `vale_carniceiro_sheet.png` — [Ver no GitHub](https://github.com/Gabriel-Rdrgs/ecos-do-abismo/blob/master/assets/sprites/enemy/vale_carniceiro_sheet.png) · [Baixar imagem](https://raw.githubusercontent.com/Gabriel-Rdrgs/ecos-do-abismo/master/assets/sprites/enemy/vale_carniceiro_sheet.png)
```text
STYLE GUIDE — "Ecos do Abismo", a 2D side-scrolling dark fantasy metroidvania (Soulsvania).
Mood: ruin, melancholy, corrupted vitality, heavy predatory weight. NOT clean medieval fantasy, NOT cartoonish, NOT anime.
Rendering: stylized hand-painted 2D game art, crisp readable silhouettes, soft cel-like shading, subtle stone texture, thin dark outline. No photorealism, no 3D render look, no pixel art.
Palette: pale grey-green cracked stone, bone white, dry pale grass tones, cold dark greys, worn gold only as thin trim. Strong accent: glowing fiery amber-orange light bleeding through deep cracks in the hide and dripping from the jaws.
Lighting: soft overcast daylight from the upper left, warm amber internal glow from the cracks. Pure side view facing RIGHT (no perspective, no top view).

THE CREATURE: An elite, ox-sized mutated version of the quadruped stone beast in the attached reference. Much heavier shoulders, jagged cracked stone carapace, molten amber glowing inside the fissures and drooling from its heavy grinding jaws.

Create a horizontal sprite strip of 6 frames, pure side view facing RIGHT:
Frames 1 to 6: heavy, prowling quadruped walk cycle (6-frame loop), head lowered, jaw slightly open with faint amber glow, shoulders shifting with massive weight.
FRAME RULES: exactly 6 frames, each 480x360 (strip total 2880x360), left to right with no gaps and no borders. All feet stand on the SAME ground line 20 px above the bottom edge. No part touches the frame edges. Same scale in every frame. Flat solid magenta (#FF00FF) background, perfectly flat, no shadow or glow on the magenta. No text, no labels, no borders, no ground shadow.
```

#### ZS2. Mordida Dupla (com pausa): `sedento_mordida_tira.png`
**Anexe:** a imagem gerada em **`ZS1`** (`sedento_andar_tira.png`)
```text
STYLE GUIDE — "Ecos do Abismo", a 2D side-scrolling dark fantasy metroidvania (Soulsvania).
Mood: ruin, melancholy, corrupted vitality, heavy predatory weight. NOT clean medieval fantasy, NOT cartoonish, NOT anime.
Rendering: stylized hand-painted 2D game art, crisp readable silhouettes, soft cel-like shading, subtle stone texture, thin dark outline. No photorealism, no 3D render look, no pixel art.
Palette: pale grey-green cracked stone, bone white, cold dark greys. Strong accent: glowing fiery amber-orange light inside deep cracks in the hide, plus brief pale spectral-teal glint on the fangs only where asked.
Lighting: soft overcast daylight from the upper left, warm amber internal glow from the cracks. Pure side view facing RIGHT (no perspective, no top view).

THE CREATURE: Match the exact ox-sized quadruped stone beast, proportions, cracked stone hide, and glowing amber fissures from the attached reference (ZS1).

Create a horizontal sprite strip of 6 frames (each 480x360, strip total 2880x360), pure side view facing RIGHT:
Frame 1: first bite windup — head pulled back, jaws wide open, brief pale spectral-teal glint on the fangs.
Frame 2: first bite snap — lunging forward, jaws clamping shut.
Frame 3: tense hold/growl — crouched low, body trembling, amber cracks pulsing brighter, jaws half-open.
Frame 4: hold frame 2 — slightly lower, coiled to strike (loops with frame 3).
Frame 5: second heavy bite windup — rearing shoulders up, wide ferocious gape, pale spectral-teal glint on the fangs.
Frame 6: second heavy bite slam — full-body forward lunge, jaws snapping shut violently.
FRAME RULES: exactly 6 frames, each 480x360 (strip total 2880x360), left to right with no gaps and no borders. Same ground line 20 px above bottom, same scale in every frame. Flat solid magenta (#FF00FF) background, perfectly flat, no shadows, no text, no borders, no effects bleeding onto magenta.
```

#### ZS3. Bote e Farejar Âmbar (não aparável): `sedento_bote_tira.png`
**Anexe:** a imagem gerada em **`ZS1`** (`sedento_andar_tira.png`)
```text
STYLE GUIDE — "Ecos do Abismo", a 2D side-scrolling dark fantasy metroidvania (Soulsvania).
Mood: ruin, melancholy, corrupted vitality, heavy predatory weight. NOT clean medieval fantasy, NOT cartoonish, NOT anime.
Rendering: stylized hand-painted 2D game art, crisp readable silhouettes, soft cel-like shading, subtle stone texture, thin dark outline. No photorealism, no 3D render look, no pixel art.
Palette: pale grey-green cracked stone, bone white, cold dark greys. Strong accent: intense fiery orange-amber glow flaring through the cracked spine and jaws.
Lighting: soft overcast daylight from the upper left, warm amber internal glow from the cracks. Pure side view facing RIGHT (no perspective, no top view).

THE CREATURE: Match the exact ox-sized quadruped stone beast, proportions, cracked stone hide, and glowing amber fissures from the attached reference (ZS1).

Create a horizontal sprite strip of 4 frames (each 480x360, strip total 1920x360), pure side view facing RIGHT:
Frame 1: sniffing/coiling warning — snout raised briefly sensing amber, body compressed low, fiery orange-amber glow flaring intensely along the spine cracks.
Frame 2: deep crouch — haunches coiled tight, claws digging in, intense orange glow.
Frame 3: mid-air pounce — body stretched horizontally leaping forward, jaws wide, front claws extended.
Frame 4: landing impact — front paws slamming down, heavy hunched recovery posture.
FRAME RULES: exactly 4 frames, each 480x360 (strip total 1920x360), left to right with no gaps and no borders. Ground line 20 px above bottom (frame 3 slightly lifted mid-leap), same scale in every frame. Flat solid magenta (#FF00FF) background, perfectly flat, no text, no borders, no ground shadow, no glow bleeding onto magenta.
```

#### ZS4. Lamber Poça de Âmbar: `sedento_lamber_tira.png`
**Anexe:** a imagem gerada em **`ZS1`** (`sedento_andar_tira.png`)
```text
STYLE GUIDE — "Ecos do Abismo", a 2D side-scrolling dark fantasy metroidvania (Soulsvania).
Mood: ruin, melancholy, corrupted vitality, heavy predatory weight. NOT clean medieval fantasy, NOT cartoonish, NOT anime.
Rendering: stylized hand-painted 2D game art, crisp readable silhouettes, soft cel-like shading, subtle stone texture, thin dark outline. No photorealism, no 3D render look, no pixel art.
Palette: pale grey-green cracked stone, bone white, cold dark greys. Strong accent: warm fiery amber-orange glow inside the throat and cracked hide.
Lighting: soft overcast daylight from the upper left, warm amber internal glow from the cracks. Pure side view facing RIGHT (no perspective, no top view).

THE CREATURE: Match the exact ox-sized quadruped stone beast, proportions, cracked stone hide, and glowing amber fissures from the attached reference (ZS1).

Create a horizontal sprite strip of 3 frames (each 480x360, strip total 1440x360), pure side view facing RIGHT:
Frame 1: lowering head all the way to the ground, neck exposed and vulnerable.
Frame 2: lapping amber off the ground line, throat glowing warm amber (loops with frame 3).
Frame 3: swallowing, amber pulse travelling along the neck fissures toward the shoulders.
FRAME RULES: exactly 3 frames, each 480x360 (strip total 1440x360), left to right with no gaps and no borders. Same ground line 20 px above bottom, same scale in every frame. Flat solid magenta (#FF00FF) background, perfectly flat, no text, no borders, no puddle drawn on ground, no ground shadow.
```

#### ZS5. Dano e Atordoado: `sedento_atordoado_tira.png`
**Anexe:** a imagem gerada em **`ZS1`** (`sedento_andar_tira.png`)
```text
STYLE GUIDE — "Ecos do Abismo", a 2D side-scrolling dark fantasy metroidvania (Soulsvania).
Mood: ruin, melancholy, corrupted vitality, heavy predatory weight. NOT clean medieval fantasy, NOT cartoonish, NOT anime.
Rendering: stylized hand-painted 2D game art, crisp readable silhouettes, soft cel-like shading, subtle stone texture, thin dark outline. No photorealism, no 3D render look, no pixel art.
Palette: pale grey-green cracked stone, bone white, cold dark greys. Accent: dim, weakened fiery amber-orange glow inside the cracks.
Lighting: soft overcast daylight from the upper left. Pure side view facing RIGHT (no perspective, no top view).

THE CREATURE: Match the exact ox-sized quadruped stone beast, proportions, cracked stone hide, and glowing amber fissures from the attached reference (ZS1).

Create a horizontal sprite strip of 4 frames (each 480x360, strip total 1920x360), pure side view facing RIGHT:
Frame 1: hurt recoil — head thrown back, stone chips loosening.
Frame 2: posture broken — collapsing onto front knees, jaw slack.
Frame 3: stunned loop 1 — slumped heavy on front elbows, head hanging low, amber glow dimmed.
Frame 4: stunned loop 2 — heavy ragged breath while slumped (loops with frame 3).
FRAME RULES: exactly 4 frames, each 480x360 (strip total 1920x360), left to right with no gaps and no borders. Ground line 20 px above bottom, same scale in every frame. Flat solid magenta (#FF00FF) background, perfectly flat, no text, no borders, no ground shadow.
```

#### ZS6. Morte: `sedento_morte_tira.png`
**Anexe:** a imagem gerada em **`ZS1`** (`sedento_andar_tira.png`)
```text
STYLE GUIDE — "Ecos do Abismo", a 2D side-scrolling dark fantasy metroidvania (Soulsvania).
Mood: ruin, melancholy, stillness after collapse. NOT clean medieval fantasy, NOT cartoonish, NOT anime.
Rendering: stylized hand-painted 2D game art, crisp readable silhouettes, soft cel-like shading, subtle stone texture, thin dark outline. No photorealism, no 3D render look, no pixel art.
Palette: pale grey-green cracked stone, bone white, cold dark greys, ash. Accent: fiery amber-orange light flaring once in frame 1 then extinguishing completely into cold rock by frame 4.
Lighting: soft overcast daylight from the upper left. Pure side view facing RIGHT (no perspective, no top view).

THE CREATURE: Match the exact ox-sized quadruped stone beast, proportions, cracked stone hide, and glowing amber fissures from the attached reference (ZS1).

Create a horizontal sprite strip of 4 frames (each 480x360, strip total 1920x360), pure side view facing RIGHT:
Frame 1: collapsing sideways, amber cracks over-brightening as the stone carapace splits.
Frame 2: falling heavily onto its flank, chunks of grey stone detaching.
Frame 3: amber light extinguishing into dark ash and dull cooled rock.
Frame 4: lifeless cracked stone carcass resting flat on the ground line.
FRAME RULES: exactly 4 frames, each 480x360 (strip total 1920x360), left to right with no gaps and no borders. Ground line 20 px above bottom, same scale in every frame. Flat solid magenta (#FF00FF) background, perfectly flat, no text, no borders, no ground shadow.
```

#### ZS7. Poça de Âmbar: `sedento_poca_ambar.png`
**Anexe:** nenhuma imagem obrigatória (opcional: `ZS1` para combinar o tom do âmbar).
```text
STYLE GUIDE — "Ecos do Abismo", a 2D side-scrolling dark fantasy metroidvania (Soulsvania).
Mood: ruin, melancholy, corrupted vitality. NOT clean medieval fantasy, NOT cartoonish, NOT anime.
Rendering: stylized hand-painted 2D game art, crisp readable silhouette, soft cel-like shading, subtle texture, thin dark outline. No photorealism, no 3D render look, no pixel art.
Palette: molten fiery amber-orange and warm gold core, dark crusted charcoal-stone rim.
Lighting: soft overcast daylight from the upper left plus warm internal amber glow. Pure side view (no perspective, no top view).

Create a single wide flat puddle of glowing molten amber resin seen from the side (192x64 px): thick viscous orange-gold liquid with a bright warm core, dark crusted rim, and two tiny rising bubbles.
FRAME RULES: single sprite 192x64 px, flat bottom resting on the ground line, flat solid magenta (#FF00FF) background, perfectly flat, no glow bleeding into magenta, no text, no borders, no ground shadow.
```

#### ZS8. Retrato dos Vestígios: `sedento_retrato.png`
**Anexe:** a imagem gerada em **`ZS1`** (`sedento_andar_tira.png`)
```text
STYLE GUIDE — "Ecos do Abismo", dark fantasy oil-and-ink codex illustration for a Soulsvania bestiary.
Mood: ruin, melancholy, solemn tragedy, corrupted hunger. NOT clean medieval fantasy, NOT cartoonish, NOT anime.
Rendering: painterly hand-painted 2D illustration with textured brushwork, dramatic chiaroscuro, crisp ink-like accents. No photorealism, no 3D render look, no pixel art.
Palette: pale grey-green cracked stone, bone white, deep charcoal shadows, warm glowing amber-orange light weeping from hollow eyes and stone jaws.
Lighting: moody directional rim light from upper left and warm amber glow from within the cracks.

Portrait bust (512x512 square) of the elite stone beast from the attached reference (ZS1), three-quarter side view: massive cracked pale-stone snout and horned brow, warm amber light weeping from its hollow eyes and stone jaws, emerging from deep charcoal shadow. No text, no frame, no border, no watermark.
```

---

### 1.3 NPC — Gorm, o Mestre do Impacto (C5 Rosto de Pedra) — `ZG1–ZG2` — ✅ Integrado (26/12)

#### ZG1. Gorm Parado (na boca do Colosso): `gorm_idle_tira.png`
**Anexe (opcional, para escala e estilo):** `ecovagante_sheet.png` — [Ver no GitHub](https://github.com/Gabriel-Rdrgs/ecos-do-abismo/blob/master/assets/sprites/player/ecovagante_sheet.png) · [Baixar imagem](https://raw.githubusercontent.com/Gabriel-Rdrgs/ecos-do-abismo/master/assets/sprites/player/ecovagante_sheet.png)
```text
STYLE GUIDE — "Ecos do Abismo", a 2D side-scrolling dark fantasy metroidvania (Soulsvania).
Mood: ruin, melancholy, vastness, quiet endurance. NOT clean medieval fantasy, NOT cartoonish, NOT anime.
Rendering: stylized hand-painted 2D game art, crisp readable silhouettes, soft cel-like shading, subtle stone and cloth texture, thin dark outline. No photorealism, no 3D render look, no pixel art.
Palette: pale grey-green stone, weathered bone, worn dark leather, cold greys, dull oxidized bronze trim. No bright saturated colors.
Lighting: soft overcast daylight from the upper left. Pure side view facing LEFT (no perspective, no top view).

THE CHARACTER: Gorm, an old stocky master warrior and stone-carver of the Valley, slightly taller and broader than the player in the reference (~80 px in-game), broad shoulders, draped in a heavy tattered stone-grey cloak, carrying a massive blunt stone-breaking maul resting on the ground beside him, weathered masked helm with a single horizontal visor slit.

Create a horizontal sprite strip of 4 frames (each 360x360, strip total 1440x360), pure side view facing LEFT:
Frames 1 to 4: calm idle breathing loop, leaning slightly on his heavy stone maul, tattered cloak gently stirring in the valley wind.
FRAME RULES: exactly 4 frames, each 360x360 (strip total 1440x360), left to right with no gaps and no borders. All feet stand on the SAME ground line 20 px above the bottom edge. No part touches the frame edges. Same scale in every frame. Flat solid magenta (#FF00FF) background, perfectly flat, no text, no labels, no borders, no ground shadow.
```

#### ZG2. Gorm Demonstrando o Impacto: `gorm_impacto_tira.png`
**Anexe:** a imagem gerada em **`ZG1`** (`gorm_idle_tira.png`)
```text
STYLE GUIDE — "Ecos do Abismo", a 2D side-scrolling dark fantasy metroidvania (Soulsvania).
Mood: ruin, melancholy, heavy grounded strength. NOT clean medieval fantasy, NOT cartoonish, NOT anime.
Rendering: stylized hand-painted 2D game art, crisp readable silhouettes, soft cel-like shading, subtle texture, thin dark outline. No photorealism, no 3D render look, no pixel art.
Palette: pale grey-green stone, weathered bone, worn dark leather, cold greys, dull oxidized bronze trim. Accent ONLY in frame 2: faint pale spectral-teal resonance around the maul head.
Lighting: soft overcast daylight from the upper left. Pure side view facing LEFT (no perspective, no top view).

THE CHARACTER: Match Gorm's exact design, proportions, tattered stone-grey cloak, masked helm, and heavy stone maul from the attached reference (ZG1).

Create a horizontal sprite strip of 4 frames (each 360x360, strip total 1440x360), pure side view facing LEFT:
Frame 1: raising the heavy stone maul high overhead with both hands, knees bent.
Frame 2: peak hold, faint pale spectral-teal resonance gathering around the maul head.
Frame 3: smashing the maul straight down onto the ground line with full body weight.
Frame 4: grounded follow-through, cloak settling after the heavy slam.
FRAME RULES: exactly 4 frames, each 360x360 (strip total 1440x360), left to right with no gaps and no borders. Same ground line 20 px above bottom, same scale in every frame. Flat solid magenta (#FF00FF) background, perfectly flat, no ground cracks or dust (the game draws its own), no text, no borders, no ground shadow.
```

---

### 1.4 NPC — O Titã Remanescente (C5) e Capa M6 — `ZT1–ZT2` — ✅ Integrado (26/12)

#### ZT1. Olho do Titã (Fechado e Abrindo): `tita_olho_tira.png`
**Anexe (opcional, para cor/textura da pedra):** `vale_colossos.png` — [Ver no GitHub](https://github.com/Gabriel-Rdrgs/ecos-do-abismo/blob/master/assets/sprites/world/vale/parallax/vale_colossos.png) · [Baixar imagem](https://raw.githubusercontent.com/Gabriel-Rdrgs/ecos-do-abismo/master/assets/sprites/world/vale/parallax/vale_colossos.png)
```text
STYLE GUIDE — "Ecos do Abismo", a 2D side-scrolling dark fantasy metroidvania (Soulsvania).
Mood: ruin, melancholy, vastness, ancient solemn stillness. NOT clean medieval fantasy, NOT cartoonish, NOT anime.
Rendering: stylized hand-painted 2D game art, crisp readable silhouettes, soft cel-like shading, subtle weathered stone texture, thin dark outline. No photorealism, no 3D render look, no pixel art.
Palette: pale weathered grey-green stone, bone white dust, ancient moss cracks, deep cold shadow. Accent ONLY inside the iris when open: soft spectral-teal light.
Lighting: soft overcast daylight from the upper left, gentle spectral-teal glow from within the opened eye. Flat orthographic 2D wall-embedded view (no perspective distortion).

Create a horizontal sprite strip of 4 frames (each 512x320, strip total 2048x320) showing a colossal ancient stone eye carved into a giant weathered cliff face:
Frame 1: stone eyelid completely closed and sealed with dust and fine cracks, dormant.
Frame 2: eyelid cracking slightly open, a thin sliver of dim spectral-teal light peeking through.
Frame 3: eye half-open, pale ancient stone iris glowing softly spectral-teal, melancholic and tired.
Frame 4: eye fully open, serene melancholic spectral-teal gaze looking slightly downward toward a tiny traveler.
FRAME RULES: exactly 4 frames, each 512x320 (strip total 2048x320), left to right with no gaps and no borders. Same exact position and scale of the stone eye rim in all 4 frames. Flat solid magenta (#FF00FF) background around the outer stone rim, perfectly flat, no glow bleeding onto magenta, no text, no borders.
```

#### ZT2. Capa Definitiva da Música do Vale (`M6`): `capa_m6_vale.png`
**Anexe (opcional, para paleta do Vale):** `vale_colossos.png` — [Ver no GitHub](https://github.com/Gabriel-Rdrgs/ecos-do-abismo/blob/master/assets/sprites/world/vale/parallax/vale_colossos.png) · [Baixar imagem](https://raw.githubusercontent.com/Gabriel-Rdrgs/ecos-do-abismo/master/assets/sprites/world/vale/parallax/vale_colossos.png)
```text
STYLE GUIDE — "Ecos do Abismo", dark fantasy hand-painted soundtrack album cover (1024x1024 square).
Mood: ruin, melancholy, vastness, silence after something enormous fell. NOT clean medieval fantasy, NOT cartoonish, NOT anime.
Rendering: stylized hand-painted 2D illustration, rich painterly brushwork, atmospheric mist, crisp monumental silhouettes. No photorealism, no 3D render look, no pixel art.
Palette: pale grey-green weathered stone, bone white, dry pale grass, cold overcast greys, faint worn gold dust, and a delicate spectral-teal accent only on tiny fading footprints.
Lighting: soft overcast daylight filtering through high pale clouds from the upper left.

SCENE: A vast silent valley under pale overcast skies where the weathered stone heads and hands of fallen colossi lie half-buried in dry pale grass, tiny spectral-teal footprints fading across a broken stone arm, distant mist and wind sweeping across the horizon. Melancholic, monumental, painterly brushwork. No text, no title, no logo, no borders, no watermark.
```

---

## Parte 2 — Efeitos Sonoros (ElevenLabs)

> **Regra da `audio_bible.md`:** todos os prompts terminam com a duração exata. Materiais: pedra rachada, âmbar quente/vidro grosso, respiração pesada de fera. Sem bipes nem sons eletrônicos.

### 2.1 Elite — O Sedento (C6 Ombro) — `Z1` a `Z8`

#### Z1. `Z1_sedento_warn` · **0,5 s** · força 0,7
```text
Heavy low guttural stone-beast snarl with grinding rock jaws opening wide and a faint sharp glassy chime, dark fantasy creature attack telegraph, dry hall reverb, 0.5 seconds.
```

#### Z2. `Z2_sedento_mordida` · **0,45 s** · força 0,7
```text
Violent heavy stone jaws snapping shut with cracking rock impact and deep bone crunch, dark fantasy beast bite, weighty and dry, 0.45 seconds.
```

#### Z3. `Z3_sedento_bote_warn` · **0,6 s** · força 0,7
```text
Heavy quadruped scraping stone claws on rock floor while inhaling a deep resonant fiery amber rumble, menacing unparryable beast lunge telegraph, 0.6 seconds.
```

#### Z4. `Z4_sedento_bote` · **0,55 s** · força 0,7
```text
Massive heavy stone beast leaping through the air with rushing wind whoosh and heavy four-paw rock slam landing, dark fantasy, 0.55 seconds.
```

#### Z5. `Z5_sedento_farejar_warn` · **0,5 s** · força 0,7
```text
Sharp predatory wet sniff followed immediately by a crackling fiery amber hiss and low feral growl, dark fantasy monster reacting to healing resin, 0.5 seconds.
```

#### Z6. `Z6_sedento_lamber` · **1,5 s** · força 0,6
```text
Slow heavy wet lapping of thick warm resin from a stone floor with soft bubbling amber crackle and deep contented guttural breathing, dark fantasy creature healing, 1.5 seconds.
```

#### Z7. `Z7_sedento_cura` · **0,8 s** · força 0,6
```text
Warm thick amber resin igniting inside cracked stone with a deep resonant hum and glowing ember swell, dark fantasy vitality absorption, 0.8 seconds.
```

#### Z8. `Z8_sedento_morte` · **2,2 s** · força 0,6
```text
Massive stone beast collapsing heavily onto rock floor, outer stone shell cracking apart with falling rubble while an inner fiery amber hiss dies out into cold silence, 2.2 seconds.
```

---

### 2.2 Demais blocos de efeitos do Vale (já escritos em `prompts_audio.md`)
Os prompts completos abaixo já existem em [prompts_audio.md (no GitHub)](https://github.com/Gabriel-Rdrgs/ecos-do-abismo/blob/master/docs/05_ai_handoffs/prompts_audio.md) (linhas 852–1030), prontos para geração:
- `[ ]` **Passada e pedras (`VP1`–`VP6`):** pegada, tremor, passo, esteira, pedra rolando, pedra quebrando.
- `[ ]` **Gralha de Cal (`VG1`–`VG4`):** voz, aviso mergulho, mergulho, morte.
- `[ ]` **Carniceiro de Pedra (`VC1`–`VC6`):** aviso, mordida, rosnado, terceira mordida, dano, morte.
- `[ ]` **Seguidor (`VS1`–`VS4`):** aviso, corrida, batida na parede, morte.
- `[ ]` **Eco de Colosso (`VE1`–`VE3`):** aviso braço, impacto braço, morte.
- `[ ]` **Peito Aberto (`VK1`–`VK2`):** batida do coração, costelas fechando.
- `[ ]` **Eco do Colosso Veloz (`VV1`–`VV9`) e Investida (`VI1`–`VI3`):** mão, palma, agachar, correr, bater, punho, freada, ajoelhar, mão dada, carga/pronta/corrida da Investida.

---

## Parte 3 — Música (Gemini) e Sons Guardados

### 3.1 M8. Chefe — Eco do Colosso Veloz (2 fases) — `M8_veloz`
> **Uso:** C4 Leito do Veloz. Mesmo tom e andamento nas duas fases (128 BPM, Ré menor), para o `BossMusic` trocar no tempo forte quando ele encolhe na metade da vida. Inclui de forma sutil o motivo de 4 notas do Tema do Eco (`M0`).

```text
Dark fantasy orchestral boss battle theme for a 2D soulslike metroidvania, "Ecos do Abismo". Key of D minor, steady 128 BPM, ~2 minutes 40 seconds, structured in two seamless phases at the exact same tempo and key for game looping:
Phase 1 (0:00 to 1:15): monumental and vast — distant low brass horns, deep slow-accented war drums on the heavy beats, sweeping dry wind textures, grave cellos playing a solemn tragic ostinato as a fallen stone giant runs across the horizon.
Transition (1:15 to 1:20): a sudden breathless drop and sharp percussive crack as the giant shrinks.
Phase 2 (1:20 to 2:40): relentless, desperate and fast-paced — driving staccato strings, urgent snare and frame-drum rhythms, fierce brass swells, weaving a brief melancholic 4-note solo cello leitmotif over the storm, ending cleanly on the downbeat for looping.
Mood: melancholy, ancient grandeur, tragic speed, NOT heroic fantasy, NOT electronic, NO vocals or pop drums.
```

### 3.2 Sugestão de Som Guardado (`audio_bible.md` §2.4)
Antes de gerar som novo para o **despertar do olho do Titã** na C5 (quando o Veloz para), temos na reserva:
- **`S3_ability_get_v2_reserva.wav`** — [Ver no GitHub](https://github.com/Gabriel-Rdrgs/ecos-do-abismo/blob/master/assets/source/audio_ia/efeitos/reserva/S3_ability_get_v2_reserva.wav) (15 s: inspiração curta, baque sub-grave enorme em 1,0 s e coro/vidro crescendo até 13 s). Ele encaixa perfeitamente no momento em que o Titã abre o olho!

---

## Parte 4 — Vídeos / Cutscenes
- Não há vídeos pendentes para as salas atuais (C1–C7) do Vale dos Colossos. Caso você decida adicionar uma visão própria do Titã ou do Veloz depois, os prompts de vídeo entrarão nesta seção.
