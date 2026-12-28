# Pântano da Podridão — Assets Faltantes

> **Branch:** `master` · **Atualizado em:** 28/12/2026
> Este documento lista **somente o que ainda falta gerar** para o Pântano.
>
> **Como usar:**
> - **Todos os prompts abaixo já trazem o Style Guide completo embutido** — basta copiar o bloco inteiro e colar na IA geradora.
> - Use os links diretos do GitHub (`Ver no GitHub` / `Baixar direto`) logo acima de cada bloco para baixar as imagens de referência rapidamente.

---

## 1. Assets Visuais Faltantes — Aluno Livre (pós-Rei dos Esporos)

Depois que o jogador derrota o **Rei dos Esporos**, os fungos que controlavam os alunos caem das costas deles: eles ficam **sem olheiras**, com as **roupas limpas e arrumadas** e voltam a estudar normalmente em paz (estilo Vila dos Louva-a-Deus). Precisamos de **2 tiras** do mesmo Aluno, mas **SEM cogumelos, SEM olheiras, com o manto limpo e SEM adaga**:

| Código | Arquivo onde salvar | Quadros | Função |
|---|---|---|---|
| **AL1** | `assets/source/pantano/pantano_aluno_livre_andar_tira.png` | 4 quadros (2048×512) | Aluno caminhando em paz, sem cogumelos, sem olheiras e de manto limpo, lendo seu livro aberto. |
| **AL2** | `assets/source/pantano/pantano_aluno_livre_estudando_tira.png` | 4 quadros (2048×512) | Aluno parado estudando calmamente, sem cogumelos/olheiras, manto limpo, virando página e anotando sem adaga. |

---

### AL1. `pantano_aluno_livre_andar_tira.png` — Aluno Livre caminhando lendo (4 quadros, laço)
* **Onde salvar:** `assets/source/pantano/pantano_aluno_livre_andar_tira.png`
* **Anexar estas imagens de referência (clique para abrir ou baixar direto pelo GitHub):**
  1. **Aluno Enlouquecido (referência oficial — manter o mesmo rosto/silhueta e livro, mas REMOVER cogumelos, olheiras, rasgos/sujeira do manto e a adaga!):** [Ver no GitHub](https://github.com/Gabriel-Rdrgs/ecos-do-abismo/blob/master/assets/source/pantano/pantano_aluno_referencia.png) · [Baixar direto](https://raw.githubusercontent.com/Gabriel-Rdrgs/ecos-do-abismo/master/assets/source/pantano/pantano_aluno_referencia.png)
  2. **Tira de caminhada atual (referência de escala e linha do chão):** [Ver no GitHub](https://github.com/Gabriel-Rdrgs/ecos-do-abismo/blob/master/assets/source/pantano/pantano_aluno_walk_tira.png) · [Baixar direto](https://raw.githubusercontent.com/Gabriel-Rdrgs/ecos-do-abismo/master/assets/source/pantano/pantano_aluno_walk_tira.png)

```text
STYLE GUIDE — "Ecos do Abismo", a 2D side-scrolling dark fantasy metroidvania. Area: THE ROTTING MARSH, a drowned academy of Oracles sunk into a bog, where young Oracles learned to edit memories and the most devoted tried it on themselves: where a memory was taken out, fungus grew.
Mood: quiet relief, scholarly dignity restored, calm and sane. NOT cartoonish, NOT anime, NOT overly bright or glossy.
Rendering: stylized hand-painted 2D game art, crisp readable silhouette, soft cel-like shading, subtle texture, clean edges suitable for a game sprite. No photorealism, no 3D render look.
Palette (base): clean dark charcoal-slate academy robes with neat muted olive/brass trim, clean aged off-white paper, natural rested skin tone, tarnished brass clasps.
Lighting: neutral, even, from upper left. Readability over detail.

FRAME RULES: horizontal 4-frame sprite strip (2048x512), 4 equal 512x512 frames left to right with no gaps or borders. Pure side view facing RIGHT. Same character height, proportions, and exact same ground line (40px above bottom edge) in EVERY frame, matching the attached walk strip scale. Flat solid magenta (#FF00FF) background. No ground shadow, no text, no frame numbers, no motion lines.

THE CHARACTER (based on the attached Oracle student reference — keep the same person, hooded scholar silhouette, belt, boots, and open thick leather notebook, BUT apply these clear changes):
1. COMPLETELY REMOVE all mushrooms, shelf-fungi, spores, and fungal growths from the back, shoulders, and hood.
2. CLEAN, RESTED FACE: NO dark circles, NO eye bags, NO hollow exhausted shadows under the eyes — calm, clear, healthy rested expression.
3. CLEAN, NEAT ROBES: the hooded academy robe, hem, sleeves, and boots are CLEAN and INTACT — NO mud stains, NO moss, NO tattered rips or dirt.
4. REMOVE the dagger/weapon completely. Upright, relaxed, sane posture holding the open book calmly.

ANIMATION — Peaceful walking while reading loop (4 frames):
Frame 1: left foot forward, right foot back, calm steady stride, rested face gently focused on the open book held at chest height.
Frame 2: passing pose, weight balanced over the front foot, clean robe hem swaying softly, head tilted slightly as reading.
Frame 3: right foot forward, left foot back, calm steady stride, right hand lightly tracing a line on the open page.
Frame 4: passing pose returning smoothly toward Frame 1 for a seamless calm walking loop.
```

---

### AL2. `pantano_aluno_livre_estudando_tira.png` — Aluno Livre parado estudando (4 quadros, laço)
* **Onde salvar:** `assets/source/pantano/pantano_aluno_livre_estudando_tira.png`
* **Anexar estas imagens de referência (clique para abrir ou baixar direto pelo GitHub):**
  1. **Aluno Enlouquecido (referência oficial — manter a mesma pessoa e livro, REMOVER cogumelos, olheiras, sujeira/rasgos do manto e a adaga!):** [Ver no GitHub](https://github.com/Gabriel-Rdrgs/ecos-do-abismo/blob/master/assets/source/pantano/pantano_aluno_referencia.png) · [Baixar direto](https://raw.githubusercontent.com/Gabriel-Rdrgs/ecos-do-abismo/master/assets/source/pantano/pantano_aluno_referencia.png)
  2. **Tira de relendo atual (referência de escala e postura parada):** [Ver no GitHub](https://github.com/Gabriel-Rdrgs/ecos-do-abismo/blob/master/assets/source/pantano/pantano_aluno_reread_tira.png) · [Baixar direto](https://raw.githubusercontent.com/Gabriel-Rdrgs/ecos-do-abismo/master/assets/source/pantano/pantano_aluno_reread_tira.png)

```text
STYLE GUIDE — "Ecos do Abismo", a 2D side-scrolling dark fantasy metroidvania. Area: THE ROTTING MARSH, a drowned academy of Oracles sunk into a bog, where young Oracles learned to edit memories and the most devoted tried it on themselves: where a memory was taken out, fungus grew.
Mood: quiet relief, scholarly dignity restored, calm and sane. NOT cartoonish, NOT anime, NOT overly bright or glossy.
Rendering: stylized hand-painted 2D game art, crisp readable silhouette, soft cel-like shading, subtle texture, clean edges suitable for a game sprite. No photorealism, no 3D render look.
Palette (base): clean dark charcoal-slate academy robes with neat muted olive/brass trim, clean aged off-white paper, natural rested skin tone, tarnished brass clasps.
Lighting: neutral, even, from upper left. Readability over detail.

FRAME RULES: horizontal 4-frame sprite strip (2048x512), 4 equal 512x512 frames left to right with no gaps or borders. Pure side view facing RIGHT. Same character height, proportions, and exact same ground line (40px above bottom edge) in EVERY frame, matching the attached student strips. Flat solid magenta (#FF00FF) background. No ground shadow, no text, no frame numbers, no motion lines.

THE CHARACTER (keep 100% identical to AL1 — same hooded academy scholar, belt, boots, and open thick notebook):
1. ZERO mushrooms, spores, or fungal growths anywhere on the back, shoulders, or hood.
2. CLEAN, RESTED FACE: NO dark circles or eye bags under the eyes — calm, focused, rested expression.
3. CLEAN, NEAT, INTACT ROBES: no mud, no moss, no rips or tattered hems.
4. NO dagger/weapon — holding the open book in one hand and a simple clean quill/stylus in the other.

ANIMATION — Calm idle studying loop (4 frames):
Frame 1: standing upright and relaxed, reading the open book intently, quill resting near the edge of the page.
Frame 2: gently turns a page with his free hand, shoulders rising slightly in a quiet breath.
Frame 3: lowers the quill to jot a small neat note on the fresh page, nodding slowly in understanding.
Frame 4: lifts the quill slightly and settles back into calm reading, looping seamlessly to Frame 1.
```

---

## 2. Assets Sonoros — **integrados (26/12)**

Já no jogo: **PA1–PA7**, **M5**, **VN10**, os efeitos **PA-F**, **PA-S**, **PA-U**, **PA-L**, **PA-P**, **PA-R1–R11 e R13**, **PA-B**, e a música **M7** em duas fases.

Falta só a decisão do dev sobre a morte do Rei: usar o som guardado `S3_ability_get_v2_reserva.wav` (e não gerar o PA-R12) ou pedir o PA-R12. Até lá, a morte toca a neve de esporos (PA-R11).

---

## 3. Vídeo / Cutscene (Aguardando proposta)

| Momento | Status | Observação |
|---|---|---|
| **Visão do Pântano** (o Reitor apagando a própria memória) | **Aguardando proposta** | Será proposta ao dev antes de gerar quadros/vídeos. |
| **Morte do Rei dos Esporos** (a respiração para para sempre) | **Na cena da M8** | Sem vídeo obrigatório — acontece dentro da arena (esporos caindo como neve + coroa solta). |
