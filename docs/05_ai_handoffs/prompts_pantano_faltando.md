# Pântano da Podridão — Inventário Consolidado de Prompts de Assets Faltantes

> **Branch:** `feat/pantano` · **Atualizado em:** 26/12/2026
> Documento central que reúne **tudo o que ainda falta gerar** para o Pântano, separado por **Visual**, **Áudio (Efeitos, Voz e Música)** e **Vídeo / Cutscene**.
>
> **Como usar:**
> - **Todos os prompts abaixo já trazem o Style Guide completo embutido** — basta copiar o bloco inteiro e colar na IA geradora.
> - Quando um prompt pedir **imagens de referência**, use os links diretos do GitHub (`Ver no GitHub` / `Baixar direto`) logo acima do bloco.
> - Todo prompt de **som** já termina com a duração exata.

---

## 1. Assets Visuais (Imagens / Sprites)

| Grupo | Status | Onde salvar | Observação |
|---|---|---|---|
| Terreno, franjas, lodo, boca, chapéu, anéis, grade | **Concluído (0 faltando)** | `assets/source/pantano/` | Todos entregues e integrados (`prompts_arte_pantano_faltando.md` = 0). |
| Fundos externos (C0–C5) e internos (CI1–CI4) | **Concluído (0 faltando)** | `assets/source/pantano/` | Estufa (CI1), Torre (CI2) e Canal (CI4) já integrados; Auditório (CI3) espera M8. |
| Peças de cenário e decorações | **Concluído (0 faltando)** | `assets/source/pantano/` | Trono e Portão da arena esperam M8. |
| Inimigos comuns (4) e Elite (Primeira da Turma) | **Concluído (0 faltando)** | `assets/source/pantano/` | Todos no jogo com folhas processadas e retratos de Vestígios. |
| Chefe (Rei dos Esporos) + Coroa + Pulo Duplo (3 armas) | **Concluído (0 faltando)** | `assets/source/pantano/` | Brutos entregues; serão processados na etapa da M8 + Pulo Duplo. |
| **NPC Ivo** (sprite sentado na sala de aula da M5) | **Pendente (etapa NPCs)** | `assets/source/pantano/pantano_ivo.png` | Prompt completo com Style Guide + referências abaixo. |

---

### IV1. `pantano_ivo.png` — NPC Ivo sentado na sala de aula da M5
* **Onde salvar:** `assets/source/pantano/pantano_ivo.png`
* **Anexar estas imagens de referência (clique para abrir ou baixar direto pelo GitHub):**
  1. **Elowen (proporção e traço de NPC do jogo):** [Ver no GitHub](https://github.com/Gabriel-Rdrgs/ecos-do-abismo/blob/feat/pantano/assets/source/elowen/elowen_referencia.jpg) · [Baixar direto](https://raw.githubusercontent.com/Gabriel-Rdrgs/ecos-do-abismo/feat/pantano/assets/source/elowen/elowen_referencia.jpg)
  2. **Liriel (estilo e escala de NPC):** [Ver no GitHub](https://github.com/Gabriel-Rdrgs/ecos-do-abismo/blob/feat/pantano/assets/sprites/npc/liriel.png) · [Baixar direto](https://raw.githubusercontent.com/Gabriel-Rdrgs/ecos-do-abismo/feat/pantano/assets/sprites/npc/liriel.png)
  3. **Aluno Enlouquecido (manto da academia do Pântano):** [Ver no GitHub](https://github.com/Gabriel-Rdrgs/ecos-do-abismo/blob/feat/pantano/assets/source/pantano/pantano_aluno_referencia.png) · [Baixar direto](https://raw.githubusercontent.com/Gabriel-Rdrgs/ecos-do-abismo/feat/pantano/assets/source/pantano/pantano_aluno_referencia.png)
  4. **Carteira da academia (móvel onde ele está sentado):** [Ver no GitHub](https://github.com/Gabriel-Rdrgs/ecos-do-abismo/blob/feat/pantano/assets/sprites/world/pantano/pantano_carteira.png) · [Baixar direto](https://raw.githubusercontent.com/Gabriel-Rdrgs/ecos-do-abismo/feat/pantano/assets/sprites/world/pantano/pantano_carteira.png)

```text
STYLE GUIDE — "Ecos do Abismo", a 2D side-scrolling dark fantasy metroidvania. Area: THE ROTTING MARSH, a drowned academy of Oracles sunk into a bog, where young Oracles learned to edit memories and the most devoted tried it on themselves: where a memory was taken out, fungus grew.
Mood: stifling and pitiful: everything is damp, slow and half alive, and every monster was a student who wanted to get it right. Ruin, melancholy, mystery. NOT clean medieval fantasy, NOT cartoonish, NOT anime, NOT a cute mushroom forest.
Rendering: stylized hand-painted 2D game art, crisp readable silhouette, soft cel-like shading, subtle texture, clean edges suitable for a game sprite. No photorealism, no 3D render look.
Palette (base): desaturated moss-olive and peat brown (the dominant color of the area), cold grey academy stone, faded black, aged off-white paper and robes, worn gold only on old fittings. Accents only where asked: a sickly pale yellow-green for spores, spectral TEAL for echoes and parryable attacks, igneous ORANGE only for attacks that cannot be parried.
Lighting: neutral, even, from upper left.
Readability over detail. The silhouette must read clearly at small size in pure side view.

MATCH THE ATTACHED REFERENCES: keep the exact NPC art style, line weight, shading and proportions of Elowen and Liriel, wearing the same faded Oracle academy robe design as the attached Maddened Student, seated at the same weathered wooden desk from the attached desk reference.

THE CHARACTER: Ivo, an older melancholic scholar Oracle who stayed behind in the flooded classroom repeating the same lesson. Thin hunched posture, wearing a tattered charcoal-grey and moss-stained academy student robe with small pale lichen growing gently on his shoulder, dim hooded face with tired calm eyes (still lucid, not monstrous). He sits in pure side view facing right at the weathered wooden academy desk, holding an open damp off-white notebook in one hand and a worn metal scribe stylus in the other, head tilted down toward the page.

Framing: single full-body standing/seated character + desk prop, centered with comfortable margin, readable at 64px game height. Flat solid magenta (#FF00FF) background. No ground shadow, no text, no frame numbers, no motion lines, no sparks or effects (the game draws its own).
```

---

## 2. Assets Sonoros (Efeitos PA, Voz e Música M7)

Todos os IDs `pantano_*` já estão ligados no `AudioManager` com **sons provisórios/emprestados**. Conforme você gerar os arquivos abaixo, salve em `assets/source/audio_ia/efeitos/pantano/` (efeitos), `assets/source/audio_ia/vozes/` (voz do Ivo) e `assets/source/audio_ia/musica/` (música M7).

> **Lista completa de inimigos e chefe (PA-F, PA-S, PA-A, PA-L, PA-P, PA-R e música M7):** [Abrir `prompts_audio.md` (seção PA) no GitHub](https://github.com/Gabriel-Rdrgs/ecos-do-abismo/blob/feat/pantano/docs/05_ai_handoffs/prompts_audio.md)

### 2.1 Área e Ambiente (PA1–PA7) — Style Guide Sonoro embutido em cada bloco

| ID | Arquivo alvo | Duração | Força | Status |
|---|---|---|---|---|
| `pantano_inspira` | `PA1_pantano_inspira` | 2,0 s | 0,6 | Provisório (`cine_whoosh`) |
| `pantano_expira` | `PA2_pantano_expira` | 4,0 s | 0,6 | Provisório (`cine_rumble`) |
| `pantano_mud` | `PA3_pantano_lodo` | 0,8 s | 0,7 | Provisório (`rec_rubble`) |
| `pantano_cap` | `PA4_pantano_chapeu` | 0,5 s | 0,7 | Provisório (`pogo_soft`) |
| `pantano_aneis` | `PA5_pantano_aneis` | 1,2 s | 0,5 | Aguardando Pulo Duplo |
| `pantano_lift` | `PA6_pantano_monta_cargas` | 2,5 s | 0,7 | Provisório (elevador padrão) |
| Loop ambiente | `PA7_pantano_leito` | 20,0 s (laço) | 0,5 | Provisório (vento + gotas) |

#### PA1. `PA1_pantano_inspira` · id `pantano_inspira` · **2,0 s** · força 0,6
```text
AUDIO STYLE GUIDE — "Ecos do Abismo" (dark gothic 2D metroidvania, Rotting Marsh). Physical organic foley: damp stone, mud, wet wood, hollow fungal resonance. Melancholic, grounded, no video-game beeps, no cartoon sounds, no sci-fi synths, no music, no voice.
SOUND: Deep hollow subterranean inhale through damp mossy stone vents, distant wet air pulling inward across a fungal swamp, ominous low resonance, dark atmospheric foley. 2.0 seconds.
```

#### PA2. `PA2_pantano_expira` · id `pantano_expira` · **4,0 s** · força 0,6
```text
AUDIO STYLE GUIDE — "Ecos do Abismo" (dark gothic 2D metroidvania, Rotting Marsh). Physical organic foley: damp stone, mud, wet wood, hollow fungal resonance. Melancholic, grounded, no video-game beeps, no cartoon sounds, no sci-fi synths, no music, no voice.
SOUND: Heavy wet exhale of spore mist hissing out of mossy stone floor vents, low damp rumble fading into soft bubbling haze, dark gothic swamp foley. 4.0 seconds.
```

#### PA3. `PA3_pantano_lodo` · id `pantano_mud` · **0,8 s** · força 0,7
```text
AUDIO STYLE GUIDE — "Ecos do Abismo" (dark gothic 2D metroidvania, Rotting Marsh). Physical organic foley: damp stone, mud, wet wood, hollow fungal resonance. Melancholic, grounded, no video-game beeps, no cartoon sounds, no sci-fi synths, no music, no voice.
SOUND: A body plunging into thick toxic bog sludge: a heavy wet slap, a sucking gulp, angry bubbles bursting with a faint acid sizzle. Close, dry. 0.8 seconds.
```

#### PA4. `PA4_pantano_chapeu` · id `pantano_cap` · **0,5 s** · força 0,7
```text
AUDIO STYLE GUIDE — "Ecos do Abismo" (dark gothic 2D metroidvania, Rotting Marsh). Physical organic foley: damp stone, mud, wet wood, hollow fungal resonance. Melancholic, grounded, no video-game beeps, no cartoon sounds, no sci-fi synths, no music, no voice.
SOUND: A boot bouncing off a big springy mushroom cap: a soft rubbery thump, a short elastic wobble, a puff of spores. Close, dry, light. No cartoon boing. 0.5 seconds.
```

#### PA5. `PA5_pantano_aneis` · id `pantano_aneis` · **1,2 s** · força 0,5
```text
AUDIO STYLE GUIDE — "Ecos do Abismo" (dark gothic 2D metroidvania, Rotting Marsh). Physical organic foley + spectral echo resonance (soft glass bell echoing faintly). Melancholic, grounded, no video-game beeps, no music, no voice.
SOUND: Two soft glowing mushroom rings humming one after the other, the second a little higher: a faint airy glass tone echoing twice, damp and gentle. Very quiet. 1.2 seconds.
```

#### PA6. `PA6_pantano_monta_cargas` · id `pantano_lift` · **2,5 s** · força 0,7
```text
AUDIO STYLE GUIDE — "Ecos do Abismo" (dark gothic 2D metroidvania, Rotting Marsh). Physical organic foley: rusty iron, old chains, wet creaking timber. Melancholic, grounded, no video-game beeps, no music, no voice.
SOUND: A rusty iron lever forced down, a jammed chain snapping free, then a heavy wooden lift rattling down a damp stone tower shaft on old chains, creaking. 2.5 seconds.
```

#### PA7. `PA7_pantano_leito` · loop da área · **20,0 s** (**ligar opção Loop**) · força 0,5
```text
AUDIO STYLE GUIDE — "Ecos do Abismo" (dark gothic 2D metroidvania, Rotting Marsh). Physical organic ambient bed: damp stillness, slow water, wet wood, subtle bog life. Melancholic, grounded, no music, no voice.
SOUND: Still swamp at dusk, seamless loop: slow bubbles rising in thick water, distant frogs, insects buzzing low, a drip from leaves, a far creak of wet wood. Calm, heavy, humid. 20.0 seconds.
```

---

### 2.2 Voz do NPC Ivo (Voice Design — ElevenLabs)
* **Onde salvar:** `assets/source/audio_ia/vozes/VN9_ivo.mp3` (ou `.wav`)
* **Referência de tom (vozes já aprovadas no GitHub):**
  * [Elowen (`VN2_elowen.mp3`)](https://github.com/Gabriel-Rdrgs/ecos-do-abismo/blob/feat/pantano/assets/source/audio_ia/vozes/VN2_elowen.mp3) · [Cálamo (`VN3_calamo.mp3`)](https://github.com/Gabriel-Rdrgs/ecos-do-abismo/blob/feat/pantano/assets/source/audio_ia/vozes/VN3_calamo.mp3)

#### VOZ_ivo · **12,0 s**
```text
VOICE STYLE GUIDE — "Ecos do Abismo" (dark gothic 2D metroidvania). Not dubbing: short murmurs in a calm invented language with no recognizable real words, matching the hushed melancholic tone of Elowen and Cálamo. Quiet, natural, no music, no sound effects.
VOICE: Quiet tired middle-aged male scholar murmuring six short unintelligible softly-spoken phrases in a calm invented language, dry raspy voice of someone reading alone in a damp library, brief pauses between phrases, melancholic, no real words, no music. 12.0 seconds.
```

---

### 2.3 Inimigos, Chefe (PA-F..PA-R) e Música do Rei (M7)
* **Música da área (M5 — "Beneath the Dripping Bough"):** **Concluída e no jogo.**
* **Música do chefe (M7 — Rei dos Esporos):** **Faltando gerar** (2 fases no mesmo tom e andamento — prompt completo em [prompts_audio.md](https://github.com/Gabriel-Rdrgs/ecos-do-abismo/blob/feat/pantano/docs/05_ai_handoffs/prompts_audio.md)).
* **Efeitos dos inimigos e do Rei (PA-F, PA-S, PA-A, PA-L, PA-P, PA-R):** todos os 27 IDs de inimigos já rodam com sons emprestados; prompts individuais com duração em [prompts_audio.md](https://github.com/Gabriel-Rdrgs/ecos-do-abismo/blob/feat/pantano/docs/05_ai_handoffs/prompts_audio.md).

---

## 3. Assets de Vídeo / Cutscene

| Momento | Status | Observação |
|---|---|---|
| **Visão do Pântano** (memória do Reitor apagando a própria lembrança) | **Aguardando proposta própria** | Conforme `revisao_pantano.md`, a visão e a cena de morte do Rei serão propostas ao dev antes de gerar os quadros/vídeos. |
| **Cena de morte do Rei dos Esporos** (a respiração para para sempre) | **Aguardando M8** | Será feita dentro da cena da M8 (sem vídeo obrigatório; esporos caindo como neve e coroa solta já têm arte). |

---

## Resumo Rápido de Prioridade para o Dev
1. **Curto prazo (já melhora M1–M7 e M9 agora):** Efeitos **PA1–PA4** (respiração, lodo, chapéu) e **PA7** (ambiente do Pântano).
2. **Médio prazo (para a próxima etapa, M8 + Rei):** Música **M7** (Rei dos Esporos) e efeitos **PA-R**.
3. **Quando entrar o Ivo (M5):** Arte **IV1** (`pantano_ivo.png`, anexando as 4 referências acima) e voz **VOZ_ivo**.
