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

### 2.2 Quadro de Vozes de NPCs do Pântano (ElevenLabs — **Voice Design → Text to Speech**)

> **Como gerar (igual a Liriel, Elowen, Cálamo e Marta):**
> 1. **Primeiro, crie a voz** no **Voice Design** do ElevenLabs colando o **Bloco 1 (Descrição)** e salve a voz com o nome do NPC.
> 2. **Depois, gere as falas** em **Text to Speech** usando a voz salva e colando o **Bloco 2 (Texto em língua inventada — 3 falas curtas + 3 falas longas, separadas por linha em branco)**. Sem duração fixa: aqui quem manda é o texto.
> 3. **Salve o áudio final** em `assets/source/audio_ia/vozes/` com o nome da tabela abaixo (`build_npc_voices.py` corta automaticamente as 6 falas nas pausas).

| Código | NPC | Onde fica | Arquivo alvo | Referências de tom (GitHub) | Status |
|---|---|---|---|---|---|
| **VN10** | **Ivo** | M5 — Torre dos Alunos (sala de aula) | `assets/source/audio_ia/vozes/VN10_ivo.mp3` | [Elowen (`VN2`)](https://github.com/Gabriel-Rdrgs/ecos-do-abismo/blob/feat/pantano/assets/source/audio_ia/vozes/VN2_elowen.mp3) · [Cálamo (`VN3`)](https://github.com/Gabriel-Rdrgs/ecos-do-abismo/blob/feat/pantano/assets/source/audio_ia/vozes/VN3_calamo.mp3) · [Marta (`VN9`)](https://github.com/Gabriel-Rdrgs/ecos-do-abismo/blob/feat/pantano/assets/source/audio_ia/vozes/VN9_marta.mp3) | **Faltando gerar** |

#### VN10. Voz do Ivo (`VN10_ivo.mp3`)

1. **Passo 1 — Descrição (ElevenLabs → Voice Design):**
```text
VOICE STYLE GUIDE — "Ecos do Abismo" (dark gothic 2D metroidvania). Hushed, grounded, melancholic, dry studio recording, no music, no reverb, perfect audio quality.
A quiet, tired middle-aged male scholar in his late forties with a dry, slightly raspy, softly-spoken voice. He speaks slowly and evenly, as if reading aloud to himself in an empty damp library, weary yet calm and gentle, with small pauses between thoughts.
```

2. **Passo 2 — Texto das 6 falas (ElevenLabs → Text to Speech, usando a voz salva acima):**
```text
Hm. Selva.

Tori, nen.

Kela morn?

Vendo saril, lom teppa narun.

Ah, melor dan, silta kove daren poldo.

Taren, nom veldi sar, lena moru, hm, kalen.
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
1. **Curto prazo (para a próxima etapa, M8 + Rei):** Música **M7** (Rei dos Esporos) e efeitos **PA-R**.
2. **Quando entrar o Ivo (M5):** Arte **IV1** (`pantano_ivo.png`, anexando as 4 referências acima) e voz **VN10** (`VN10_ivo.mp3`, usando o quadro de 2 passos acima).
3. **Polimento de combate:** efeitos individuais dos inimigos **PA-F, PA-S, PA-A, PA-L, PA-P** (em [prompts_audio.md](https://github.com/Gabriel-Rdrgs/ecos-do-abismo/blob/feat/pantano/docs/05_ai_handoffs/prompts_audio.md)).
