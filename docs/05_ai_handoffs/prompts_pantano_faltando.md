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
| **NPC Ivo — referência (`IV1`)** | **Concluído (26/12)** | `assets/source/pantano/pantano_ivo.jpg` → `assets/sprites/npc/ivo.png` | Referência aprovada e sprite estático recortado. |
| **NPC Ivo — tiras animadas (`IV2`–`IV3`)** | **Pendente** | `assets/source/pantano/pantano_ivo_*_tira.jpg` | 2 tiras de 4 quadros (lendo e falando), prompts completos abaixo. |

---

### IV2. `pantano_ivo_lendo_tira.jpg` — Ivo escrevendo/lendo (4 quadros, idle em laço)
* **Onde salvar:** `assets/source/pantano/pantano_ivo_lendo_tira.jpg`
* **Anexar estas imagens de referência (clique para abrir ou baixar direto pelo GitHub):**
  1. **Ivo (referência oficial — manter idêntico!):** [Ver no GitHub](https://github.com/Gabriel-Rdrgs/ecos-do-abismo/blob/feat/pantano/assets/source/pantano/pantano_ivo.jpg) · [Baixar direto](https://raw.githubusercontent.com/Gabriel-Rdrgs/ecos-do-abismo/feat/pantano/assets/source/pantano/pantano_ivo.jpg)
  2. **Elowen lendo (exemplo de tira 4 quadros de NPC):** [Ver no GitHub](https://github.com/Gabriel-Rdrgs/ecos-do-abismo/blob/feat/pantano/assets/source/elowen/elowen_lendo_tira.jpg) · [Baixar direto](https://raw.githubusercontent.com/Gabriel-Rdrgs/ecos-do-abismo/feat/pantano/assets/source/elowen/elowen_lendo_tira.jpg)

```text
STYLE GUIDE — "Ecos do Abismo", a 2D side-scrolling dark fantasy metroidvania. Area: THE ROTTING MARSH, a drowned academy of Oracles sunk into a bog, where young Oracles learned to edit memories and the most devoted tried it on themselves: where a memory was taken out, fungus grew.
Mood: stifling and pitiful: everything is damp, slow and half alive, and every monster was a student who wanted to get it right. Ruin, melancholy, mystery. NOT clean medieval fantasy, NOT cartoonish, NOT anime, NOT a cute mushroom forest.
Rendering: stylized hand-painted 2D game art, crisp readable silhouette, soft cel-like shading, subtle texture, clean edges suitable for a game sprite. No photorealism, no 3D render look.
Palette (base): desaturated moss-olive and peat brown, cold grey academy stone, faded black, aged off-white paper and robes, worn tarnished brass/gold on fittings.
Lighting: neutral, even, from upper left. Readability over detail.

FRAME RULES: horizontal 4-frame sprite strip (2048x512), 4 equal 512x512 frames left to right with no gaps or borders. Pure side view facing RIGHT. Same character, chair, and desk scale and exact same ground line (40px above bottom edge) in EVERY frame. Keep the chair and desk completely still across all 4 frames — only Ivo moves subtly. Flat solid magenta (#FF00FF) background. No ground shadow, no text, no frame numbers, no motion lines.

THE CHARACTER (keep 100% identical to the attached Ivo reference — same hood with small moss/lichen, white braid, tired bearded face, tattered charcoal robe with scrolls and brass astrolabe at belt, wooden chair, wooden desk with open ink-stained notebooks and inkwell):
ANIMATION — Idle reading/writing loop (4 frames):
Frame 1: hunched over the open notebook, stylus touching the page, breathing in slightly.
Frame 2: stylus glides smoothly a short stroke across the page, head tilted slightly lower.
Frame 3: pauses writing, lifts stylus slightly off the paper to dip or hesitate, shoulders settle gently.
Frame 4: lowers stylus back onto the page, returning smoothly toward Frame 1 for a seamless loop.
```

---

### IV3. `pantano_ivo_falando_tira.jpg` — Ivo falando com o jogador (4 quadros, em laço)
* **Onde salvar:** `assets/source/pantano/pantano_ivo_falando_tira.jpg`
* **Anexar estas imagens de referência (clique para abrir ou baixar direto pelo GitHub):**
  1. **Ivo (referência oficial — manter idêntico!):** [Ver no GitHub](https://github.com/Gabriel-Rdrgs/ecos-do-abismo/blob/feat/pantano/assets/source/pantano/pantano_ivo.jpg) · [Baixar direto](https://raw.githubusercontent.com/Gabriel-Rdrgs/ecos-do-abismo/feat/pantano/assets/source/pantano/pantano_ivo.jpg)
  2. **Elowen falando (exemplo de tira 4 quadros de NPC):** [Ver no GitHub](https://github.com/Gabriel-Rdrgs/ecos-do-abismo/blob/feat/pantano/assets/source/elowen/elowen_falando_tira.jpg) · [Baixar direto](https://raw.githubusercontent.com/Gabriel-Rdrgs/ecos-do-abismo/feat/pantano/assets/source/elowen/elowen_falando_tira.jpg)

```text
STYLE GUIDE — "Ecos do Abismo", a 2D side-scrolling dark fantasy metroidvania. Area: THE ROTTING MARSH, a drowned academy of Oracles sunk into a bog, where young Oracles learned to edit memories and the most devoted tried it on themselves: where a memory was taken out, fungus grew.
Mood: stifling and pitiful: everything is damp, slow and half alive, and every monster was a student who wanted to get it right. Ruin, melancholy, mystery. NOT clean medieval fantasy, NOT cartoonish, NOT anime, NOT a cute mushroom forest.
Rendering: stylized hand-painted 2D game art, crisp readable silhouette, soft cel-like shading, subtle texture, clean edges suitable for a game sprite. No photorealism, no 3D render look.
Palette (base): desaturated moss-olive and peat brown, cold grey academy stone, faded black, aged off-white paper and robes, worn tarnished brass/gold on fittings.
Lighting: neutral, even, from upper left. Readability over detail.

FRAME RULES: horizontal 4-frame sprite strip (2048x512), 4 equal 512x512 frames left to right with no gaps or borders. Pure side view facing RIGHT. Same character, chair, and desk scale and exact same ground line (40px above bottom edge) in EVERY frame. Keep the chair and desk completely still across all 4 frames — only Ivo moves. Flat solid magenta (#FF00FF) background. No ground shadow, no text, no frame numbers, no motion lines.

THE CHARACTER (keep 100% identical to the attached Ivo reference — same hood with small moss/lichen, white braid, tired bearded face, tattered charcoal robe with scrolls and brass astrolabe at belt, wooden chair, wooden desk with open ink-stained notebooks and inkwell):
ANIMATION — Talking calmly while seated (4 frames):
Frame 1: lifts his head gently from the notebook looking forward to the right, calm tired expression, hand resting near the page.
Frame 2: speaks softly, mouth slightly open, gestures modestly with the hand holding the stylus.
Frame 3: nods slowly while speaking, stylus hand lowers slightly toward the open book.
Frame 4: mouth closes gently in a weary half-sigh, head still raised, looping smoothly back to Frame 1.
```

---

## 2. Assets Sonoros (Efeitos PA, Voz e Música M7)

Todos os IDs `pantano_*` já estão ligados no `AudioManager`. Conforme você gerar os arquivos restantes abaixo, salve em `assets/source/audio_ia/efeitos/pantano/` (efeitos) e `assets/source/audio_ia/musica/` (música M7).

> **Lista completa de inimigos e chefe (PA-F, PA-S, PA-A, PA-L, PA-P, PA-R e música M7):** [Abrir `prompts_audio.md` (seção PA) no GitHub](https://github.com/Gabriel-Rdrgs/ecos-do-abismo/blob/feat/pantano/docs/05_ai_handoffs/prompts_audio.md)

### 2.1 Área e Ambiente (PA1–PA7) — **CONCLUÍDOS E INTEGRADOS (26/12)**

| ID | Arquivo integrado | Duração | Status |
|---|---|---|---|
| `pantano_inspira` | `assets/audio/sfx/ia_pantano_inspira.wav` (PA1) | 2,0 s | **Integrado** |
| `pantano_expira` | `assets/audio/sfx/ia_pantano_expira.wav` (PA2) | 4,0 s | **Integrado** |
| `pantano_mud` | `assets/audio/sfx/ia_pantano_mud.wav` (PA3) | 0,8 s | **Integrado** |
| `pantano_cap` | `assets/audio/sfx/ia_pantano_cap.wav` (PA4) | 0,5 s | **Integrado** |
| `pantano_aneis` | `assets/audio/sfx/ia_pantano_aneis.wav` (PA5) | 1,2 s | **Integrado** |
| `pantano_lift` | `assets/audio/sfx/ia_pantano_lift.wav` (PA6) | 2,5 s | **Integrado** |
| Loop ambiente | `assets/audio/ambience/pantano_leito.wav` (PA7) | 20,0 s (laço) | **Integrado** |

---

### 2.2 Quadro de Vozes de NPCs do Pântano — **CONCLUÍDO E INTEGRADO (26/12)**

| Código | NPC | Onde fica | Arquivos integrados | Status |
|---|---|---|---|---|
| **VN10** | **Ivo** | M5 — Torre dos Alunos (sala de aula) | `assets/audio/voz/ivo_1.wav` .. `ivo_6.wav` (`NpcVoice`) | **Integrado (26/12)** |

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
1. **Curto prazo (fechar o Ivo):** Tiras animadas **IV2** (`pantano_ivo_lendo_tira.jpg`) e **IV3** (`pantano_ivo_falando_tira.jpg`) acima (anexando `pantano_ivo.jpg` + exemplo da Elowen).
2. **Para o chefe (M8 + Rei dos Esporos):** Música **M7** (2 fases) e efeitos **PA-R** (em [prompts_audio.md](https://github.com/Gabriel-Rdrgs/ecos-do-abismo/blob/feat/pantano/docs/05_ai_handoffs/prompts_audio.md)).
3. **Polimento de combate:** efeitos individuais dos inimigos **PA-F, PA-S, PA-A, PA-L, PA-P** (em [prompts_audio.md](https://github.com/Gabriel-Rdrgs/ecos-do-abismo/blob/feat/pantano/docs/05_ai_handoffs/prompts_audio.md)).
