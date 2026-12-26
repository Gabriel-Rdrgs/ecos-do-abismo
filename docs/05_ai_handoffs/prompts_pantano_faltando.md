# Pântano da Podridão — Inventário Consolidado de Prompts de Assets Faltantes

> **Branch:** `feat/pantano` · **Atualizado em:** 25/12/2026
> Documento central que reúne **tudo o que ainda falta gerar** para o Pântano, separado por **Visual**, **Áudio (Efeitos e Música)** e **Vídeo / Cutscene**.
>
> **Regras de ouro:**
> - Prompts de **arte/vídeo** sempre em **inglês**, na paleta do Pântano (cinzas frios, verde-musgo podre, turfa escura, acento teal espectral para eco e laranja para perigo).
> - Prompts de **som** sempre com a **duração no título e no fim** (ex.: `0.6 seconds.`).

---

## 1. Assets Visuais (Imagens / Sprites)

| Grupo | Status | Onde salvar | Observação |
|---|---|---|---|
| Terreno, franjas, lodo, boca, chapéu, anéis, grade | **Concluído (0 faltando)** | `assets/source/pantano/` | Todos entregues e integrados (`prompts_arte_pantano_faltando.md` = 0). |
| Fundos externos (C0–C5) e internos (CI1–CI4) | **Concluído (0 faltando)** | `assets/source/pantano/` | Estufa (CI1), Torre (CI2) e Canal (CI4) já integrados; Auditório (CI3) espera M8. |
| Peças de cenário e decorações | **Concluído (0 faltando)** | `assets/source/pantano/` | Trono e Portão da arena esperam M8. |
| Inimigos comuns (4) e Elite (Primeira da Turma) | **Concluído (0 faltando)** | `assets/source/pantano/` | Todos no jogo com folhas processadas e retratos de Vestígios. |
| Chefe (Rei dos Esporos) + Coroa + Pulo Duplo (3 armas) | **Concluído (0 faltando)** | `assets/source/pantano/` | Brutos entregues; serão processados na etapa da M8 + Pulo Duplo. |
| **NPC Ivo** (retrato/sprite sentado na sala de aula da M5) | **Pendente (etapa NPCs)** | `assets/source/pantano/pantano_ivo.png` | Prompt pronto abaixo para gerar quando for fazer o Ivo. |

### Prompt Visual Pendente — IV1. `pantano_ivo.png` (NPC Ivo sentado na carteira da M5)
> **Onde salvar:** `assets/source/pantano/pantano_ivo.png`
> **Fundo:** sólido magenta `#FF00FF` para recorte limpo.

```text
2D dark hand-painted gothic metroidvania character sprite, side view facing right, full body seated on a weathered wooden academy desk. An older melancholic scholar oracle named Ivo in a tattered faded charcoal-grey and moss-stained student robe, thin hunched posture, holding an open damp notebook on his lap and a worn stylus in one hand, small pale lichen growing gently on his shoulder, dim hooded face with tired calm eyes, no bright neon, muted cold grey, rotten olive moss, aged off-white paper and tarnished bronze palette, crisp silhouette readable at 64px game height, solid flat magenta background #FF00FF, no ground shadow, no text.
```

---

## 2. Assets Sonoros (Efeitos PA + Música M7)

Todos os IDs `pantano_*` já estão ligados no `AudioManager` com **sons provisórios/emprestados**. Conforme você gerar os arquivos abaixo, salve em `assets/source/audio_ia/efeitos/pantano/` (efeitos) e `assets/source/audio_ia/musica/` (música M7) para trocarmos apenas a fonte no `AudioManager`.

> **Prompts detalhados completos (com parâmetros de força):** ver também `docs/05_ai_handoffs/prompts_audio.md` (seção **PA**, a partir da linha 852).

### 2.1 Área e Ambiente (PA1–PA7)

| ID | Arquivo alvo | Duração | Status |
|---|---|---|---|
| `pantano_inspira` | `PA1_pantano_inspira` | 2.0 s | Provisório (`cine_whoosh`) |
| `pantano_expira` | `PA2_pantano_expira` | 4.0 s | Provisório (`cine_rumble`) |
| `pantano_mud` | `PA3_pantano_lodo` | 0.8 s | Provisório (`rec_rubble`) |
| `pantano_cap` | `PA4_pantano_chapeu` | 0.5 s | Provisório (`pogo_soft`) |
| `pantano_aneis` | `PA5_pantano_aneis` | 1.2 s | Aguardando Pulo Duplo |
| `pantano_lift` | `PA6_pantano_monta_cargas` | 2.5 s | Provisório (elevador padrão) |
| Loop ambiente | `PA7_pantano_leito` | 20.0 s (loop) | Provisório (vento + gotas) |

* **PA1 — Respiração: Inspira (2.0 s):**
  `Deep hollow subterranean inhale through damp stone vents, distant wet air pulling inward across a fungal swamp, ominous low resonance, dark atmospheric foley, no music, 2.0 seconds.`
* **PA2 — Respiração: Expira (4.0 s):**
  `Heavy wet exhale of spore mist hissing out of mossy stone floor vents, low damp rumble fading into soft bubbling haze, dark gothic swamp foley, no music, 4.0 seconds.`
* **PA3 — Lodo Podre (0.8 s):**
  `Thick heavy mud splash and wet suction squelch as a body sinks into rotten bog mire, dark organic foley, no cartoon sound, 0.8 seconds.`
* **PA4 — Chapéu de Cogumelo / Pogo (0.5 s):**
  `Elastic hollow damp mushroom cap bounce with a soft woody thump and light spore puff when struck by a blade, organic dark fantasy foley, 0.5 seconds.`

### 2.2 Inimigos Comuns e Elite (PA-F, PA-S, PA-A, PA-L, PA-P)
* **Status:** Todos os 27 IDs de inimigos já estão ativos no `AudioManager` com sons emprestados. Os prompts completos de cada golpe (Fungo, Sapo, Aluno, Folhas Soltas e Primeira da Turma) estão organizados na seção **PA** de `docs/05_ai_handoffs/prompts_audio.md` — todos terminam com a duração exata.

### 2.3 Chefe: Rei dos Esporos — Música M7 (2 fases) e Efeitos (PA-R)
* **Música da área (M5 — "Beneath the Dripping Bough"):** **Concluída e no jogo.**
* **Música do chefe (M7 — Rei dos Esporos):** **Faltando gerar** (prompt completo em `docs/05_ai_handoffs/prompts_audio.md`, seção PA-M7 — 2 fases no mesmo tom e andamento: fase 1 lenta e litúrgica no trono; fase 2 pesada e opressiva quando ele levanta).
* **Efeitos do Rei (PA-R):** prompts completos em `docs/05_ai_handoffs/prompts_audio.md` (seção PA-R: inchar, chuva, esporo teal, raiz + lampejo, cetro, pisão, troca de fase e morte).

### 2.4 Voz do NPC Ivo (Voice Design — ElevenLabs)
* **Status:** **Faltando gerar** (1 geração contínua com ~6 murmúrios curtos e longos em língua inventada, sem palavras reconhecíveis, como os outros NPCs em `audio_bible.md` 2.5).
* **Prompt — `VOZ_ivo` (12.0 s):**
  `Quiet tired middle-aged male scholar murmuring six short unintelligible softly-spoken phrases in a calm invented language, dry raspy voice of someone reading alone in a damp library, brief pauses between phrases, melancholic, no real words, no music, 12.0 seconds.`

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
3. **Quando entrar o Ivo (M5):** Arte **IV1** (`pantano_ivo.png`) e voz **VOZ_ivo**.
