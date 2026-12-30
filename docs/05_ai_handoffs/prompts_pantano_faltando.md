# Pântano da Podridão — Assets Faltantes

> **Branch:** `master` · **Atualizado em:** 28/12/2026
> Este documento lista **somente o que ainda falta gerar** para o Pântano.

---

## 1. Assets Visuais — **0 faltando (100% concluído)**

Todas as artes do Pântano — incluindo a Libélula do Brejo, o Ivo (`IV1–IV3`) e o **Aluno Livre pós-Rei (`AL1–AL2`: sem cogumelos, sem olheiras e de manto limpo, em `assets/sprites/enemy/pantano_aluno_livre_sheet.png`)** — já estão integradas no jogo!

---

## 2. Assets Sonoros — **0 faltando (100% concluído)**

Já no jogo: **PA1–PA7**, **M5**, **VN10**, os efeitos **PA-F**, **PA-S**, **PA-U**, **PA-L**, **PA-P**, **PA-R1–R13**, **PA-B**, **PA-AGUA**, **PA-PROP**, e a música **M7** em duas fases.

Os últimos **3 efeitos únicos** (`ia_pantano_rei_morte.wav`, `ia_pantano_agua_passo.wav`, `ia_pantano_prop_quebra.wav`) já foram sintetizados, importados e ligados no `AudioManager`, `PantanoWater` e `BreakableProp` (`books`). Caso queira trocá-los no futuro por gravações do ElevenLabs, os prompts ficam guardados abaixo como referência opcional:

### PA-R12 — Morte do Rei dos Esporos (`PA-R12_rei_morte.wav`)
* **Onde toca:** na derrota do Rei dos Esporos (M8), quando a respiração do Pântano para para sempre e a coroa cai.
```text
Dark fantasy boss defeat sound effect: a giant ancient fungal king exhaling one final deep, hollow sigh that slowly collapses into eerie stillness, followed by a brittle woody crown cracking and settling onto damp stone, with a faint melancholic resonant chime like freed spores drifting like snow. No voices, no music, clean reverb tail. Duration: 3.5 seconds.
```

### PA-AGUA — Passos e respingos na água rasa (`PA-AGUA_passo.wav`)
* **Onde toca:** ao correr ou pousar nos trechos de água rasa do Pântano (`PantanoWater`).
```text
Subtle 2D platformer footstep splash in shallow mossy swamp water, soft damp water droplets and light ripple, quiet and organic, not loud or cartoonish, clean dry recording for game SFX. Duration: 0.6 seconds.
```

### PA-PROP — Pilha de livros / folhagem fúngica quebrando (`PA-PROP_quebra.wav`)
* **Onde toca:** ao golpear pilhas de livros úmidos (`BreakableProp`) espalhadas pela Academia e Estufas.
```text
Short tactile 2D metroidvania prop break sound effect: a small stack of damp old parchment books slashed apart by a sword, crisp fluttering paper pages scattering with a soft muffled wooden thud and mossy dust puff. Clean game SFX, no reverb tail. Duration: 0.8 seconds.
```

---

## 3. Vídeo / Cutscene — **Visão do Pântano ("O Primeiro Edito")**

> Proposta aprovada em [proposta_visao_pantano.md](https://github.com/Gabriel-Rdrgs/ecos-do-abismo/blob/master/docs/01_game_design/proposta_visao_pantano.md).
> **Frase final:** *"Quem salta sobre o que pesa, sobe mais alto."*
> **Salvar imagens em:** `assets/source/pantano/visao/` · **Salvar áudios em:** `assets/source/audio_ia/efeitos/`

### Downloads Rápidos de Referência (GitHub)
| Referência | Para quais prompts | GitHub | Download direto |
|---|---|---|---|
| **Rei dos Esporos** (`pantano_rei_sheet.png`) | `VP1`, `VP2`, `VP4` | [Ver no GitHub](https://github.com/Gabriel-Rdrgs/ecos-do-abismo/blob/master/assets/sprites/enemy/pantano_rei_sheet.png) | [Baixar imagem](https://raw.githubusercontent.com/Gabriel-Rdrgs/ecos-do-abismo/master/assets/sprites/enemy/pantano_rei_sheet.png) |
| **Aluno Livre** (`pantano_aluno_livre_sheet.png`) | `VP1`, `VP3` | [Ver no GitHub](https://github.com/Gabriel-Rdrgs/ecos-do-abismo/blob/master/assets/sprites/enemy/pantano_aluno_livre_sheet.png) | [Baixar imagem](https://raw.githubusercontent.com/Gabriel-Rdrgs/ecos-do-abismo/master/assets/sprites/enemy/pantano_aluno_livre_sheet.png) |
| **Eco-Vagante** (`ecovagante_sheet.png`) | `VP5` | [Ver no GitHub](https://github.com/Gabriel-Rdrgs/ecos-do-abismo/blob/master/assets/sprites/player/ecovagante_sheet.png) | [Baixar imagem](https://raw.githubusercontent.com/Gabriel-Rdrgs/ecos-do-abismo/master/assets/sprites/player/ecovagante_sheet.png) |

### 3.1 Imagens de Partida da Visão (`VP1`–`VP5`, 16:9 — 1920×1080)

#### VP1. A Sala de Aula Viva (`visao_pantano_1_aula.png`)
**Anexe:** `pantano_rei_sheet.png` e `pantano_aluno_livre_sheet.png`
```text
STYLE GUIDE — "Ecos do Abismo", a 2D dark fantasy metroidvania cutscene illustration (16:9 widescreen, 1920x1080).
Mood: melancholy, quiet solemnity, stillness before tragedy. NOT clean medieval fantasy, NOT cartoonish, NOT anime.
Rendering: painterly hand-painted 2D dark fantasy illustration with textured brushwork, dramatic chiaroscuro, atmospheric dust in soft light beams, crisp readable silhouettes. No photorealism, no 3D render look, no pixel art.
Palette: deep olive charcoal shadows, damp aged stone, muted moss green, faded parchment cream, dull weathered wood, soft pale overcast light through tall arched windows. No bright saturated colors.

SCENE: Inside an ancient sunken academy lecture hall BEFORE any fungus grew. Rows of hooded young scholars in clean dark-grey academic robes sit quietly at old wooden desks seen from behind. At the front podium stands the tall elderly Rector (same silhouette as the Spore King in the reference, but still human and clean without mushrooms), holding a carved wooden rector staff and looking silently down at an open notebook on his lectern. Soft shafts of pale dusty light fall through tall stone windows. No text, no borders, no watermark.
```

#### VP2. O Gesto do Reitor (`visao_pantano_2_pagina.png`)
**Anexe:** a imagem gerada em **`VP1`** (`visao_pantano_1_aula.png`)
```text
STYLE GUIDE — "Ecos do Abismo", a 2D dark fantasy metroidvania cutscene illustration (16:9 widescreen, 1920x1080).
Mood: quiet sorrow, tragic temptation, heavy stillness. NOT clean medieval fantasy, NOT cartoonish, NOT anime.
Rendering: painterly hand-painted 2D illustration with textured brushwork, dramatic chiaroscuro, soft rim light. No photorealism, no 3D render look, no pixel art.
Palette: deep olive-charcoal shadows, weathered wood, aged parchment, cold slate greys. Strong single accent: a faint, fragile pale spectral-teal glow along the torn edge of one parchment page.

SCENE: Intimate close-up on the elderly Rector's weathered hands over an open old notebook on a dark wooden lectern. His fingers are slowly tearing out a single glowing pale parchment page; a delicate thread of pale spectral-teal memory light stretches from the spine of the book as the page lifts upward like ash. Deep melancholy shadow over the desk. No text, no readable words on the page, no borders, no watermark.
```

#### VP3. Os Alunos Copiam (`visao_pantano_3_alunos.png`)
**Anexe:** **`VP1`** (`visao_pantano_1_aula.png`) e **`VP2`** (`visao_pantano_2_pagina.png`)
```text
STYLE GUIDE — "Ecos do Abismo", a 2D dark fantasy metroidvania cutscene illustration (16:9 widescreen, 1920x1080).
Mood: eerie conformity, hollow grief, quiet tragedy. NOT clean medieval fantasy, NOT cartoonish, NOT anime.
Rendering: painterly hand-painted 2D illustration with textured brushwork, dramatic chiaroscuro, atmospheric depth. No photorealism, no 3D render look, no pixel art.
Palette: dark olive charcoal, damp stone grey, muted slate cloaks, pale ghostly parchment and faint spectral-teal wisps rising toward darkness.

SCENE: Wide side-angled view of the academy hall from VP1, now dimmer and colder. Dozens of hooded scholars at their wooden desks are all repeating the Rector's gesture in unison, tearing glowing pale pages from their notebooks. Scores of faint luminous pages drift slowly upward toward the dark vaulted ceiling like pale moths, while the students' heads bow lower and heavier into shadow. No text, no borders, no watermark.
```

#### VP4. O Vazio se Enche (`visao_pantano_4_fungo.png`)
**Anexe:** `pantano_rei_sheet.png` e **`VP1`** (`visao_pantano_1_aula.png`)
```text
STYLE GUIDE — "Ecos do Abismo", a 2D dark fantasy metroidvania cutscene illustration (16:9 widescreen, 1920x1080).
Mood: decay, suffocating stillness, tragic transformation. NOT clean medieval fantasy, NOT cartoonish, NOT anime.
Rendering: painterly hand-painted 2D illustration with textured brushwork, dramatic chiaroscuro, misty atmospheric layering. No photorealism, no 3D render look, no pixel art.
Palette: dark swamp olive, decayed bark brown, damp slate stone, sickly pale sage-green mist, muted bioluminescent pale-green spore glow.

SCENE: The elderly Rector now slumped motionless upon a mossy carved stone throne in the darkened academy hall. From the hollow space along his shoulders, back, and bowed head, the first pale-green fungal caps and mossy roots are blooming outward like a crooked crown, while a slow heavy breath of pale green mist begins spilling out across the stone floor. No text, no borders, no watermark.
```

#### VP5. O Salto Sobre o Peso (`visao_pantano_5_salto.png`)
**Anexe:** `ecovagante_sheet.png`
```text
STYLE GUIDE — "Ecos do Abismo", a 2D dark fantasy metroidvania cutscene illustration (16:9 widescreen, 1920x1080).
Mood: quiet resolve, fragile hope rising above heaviness, poetic grace. NOT clean medieval fantasy, NOT cartoonish, NOT anime.
Rendering: painterly hand-painted 2D illustration with textured brushwork, dramatic dark backdrop, crisp glowing silhouette accents. No photorealism, no 3D render look, no pixel art.
Palette: deep charcoal-olive darkness below, dense pale-green mist pooling at the bottom edge, dark tattered cloak of the Eco-Vagante, crisp luminous spectral-teal accent rings.

SCENE: Centered poetic silhouette composition in darkness. Below lies a heavy sea of pale swamp mist. Rising effortlessly upward above the mist is the small cloaked Eco-Vagante (matching the reference silhouette, cloak fluttering downward), mid-air in a graceful second leap. Directly beneath his feet expand two crisp concentric rings of luminous spectral-teal light, with a few drifting glowing spore motes trailing upward. No text, no borders, no watermark.
```

---

### 3.2 Prompts de Vídeo (Image-to-Video, 4–6 s por plano)
*Use cada imagem `VP1`–`VP5` como quadro inicial, sempre com movimento lento, sutil e cinematográfico (sem cortes, sem texto):*

- **VPV1 (usando `VP1`, 5 s):** `Slow subtle camera push-in through the quiet sunlit academy hall; tiny dust motes drift slowly in the pale window beams; the elderly Rector gently lowers his head over the open notebook; students remain completely still. Painterly 2D hand-painted animation style, calm melancholic pace, no sudden movement.`
- **VPV2 (usando `VP2`, 5 s):** `Slow close-up 2D hand-painted animation: the elderly hands gently finish tearing the glowing pale page from the notebook; the thin spectral-teal thread snaps softly and the luminous page floats slowly upward out of frame as shadow deepens over the desk. Quiet, solemn, no camera shake.`
- **VPV3 (usando `VP3`, 5 s):** `Slow painterly 2D animation: dozens of faint glowing parchment pages drift slowly upward toward the dark vaulted ceiling like pale snow in reverse while the seated scholars gently bow their heads lower in quiet unison. Minimal slow camera drift.`
- **VPV4 (usando `VP4`, 5 s):** `Slow atmospheric 2D hand-painted animation: pale fungal caps along the slumped Rector's shoulders gently swell and open as a heavy, eerie veil of pale-green mist exhales slowly outward from the throne and rolls toward the camera. Dark, solemn, gradual.`
- **VPV5 (usando `VP5`, 5 s):** `Slow poetic 2D hand-painted animation: the cloaked Eco-Vagante rises gracefully upward above the heavy swamp mist below; two luminous spectral-teal rings expand and shimmer beneath his feet while tiny glowing motes drift upward in his wake. Smooth, weightless, ethereal.`

---

### 3.3 Efeitos Sonoros da Visão (ElevenLabs Sound Effects — `VPA1`–`VPA5`)
- **VPA1 (`VPA1_visao_aula.wav`):** `Quiet cavernous ancient stone library ambience, faint dusty silence with one soft slow human breath, melancholic and still, clean film SFX. Duration: 4.5 seconds.`
- **VPA2 (`VPA2_visao_rasgo.wav`):** `Single crisp slow sound of one old thick parchment page being carefully torn from a leather-bound book, followed by a faint delicate glassy resonance fading immediately into eerie silence. Duration: 3.0 seconds.`
- **VPA3 (`VPA3_visao_coro_paginas.wav`):** `Multiple soft distant sounds of old parchment pages tearing one after another in a large hollow stone hall, fluttering gently upward like dry leaves, melancholic and haunting. Duration: 4.5 seconds.`
- **VPA4 (`VPA4_visao_fungo.wav`):** `Creepy organic damp mossy wood creaking and softly blooming, swelling into a deep slow hollow exhale of thick mist echoing through a dark stone chamber. Duration: 4.5 seconds.`
- **VPA5 (`VPA5_visao_salto.wav`):** `Weightless ethereal double-jump resonance: a soft rising airy whoosh paired with two clean luminous glassy bell-like harmonic ripples lifting upward out of darkness, hopeful and delicate. Duration: 3.5 seconds.`

---

## 4. Artes extras do playtest — integradas (28/12)

Todas as 4 artes extras pedidas no playtest já foram recortadas e integradas no jogo:
- `PORTAL_CHEFE_RUINAS.png` → `assets/sprites/world/ruinas/ruinas_portico_chefe.png`
- `CAULE_COGUMELO.png` → `assets/sprites/world/pantano/pantano_chapeu_caule.png`
- `PISO_SELADO_RUNAS.png` → `assets/sprites/world/ruinas/ruinas_piso_selado.png`
- `ARMAS_QUEBRADAS_ANTESSALA.png` → `assets/sprites/world/ruinas/ruinas_armas_quebradas.png`



