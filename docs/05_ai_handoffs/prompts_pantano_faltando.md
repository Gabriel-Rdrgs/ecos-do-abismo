# Pântano da Podridão — Assets Faltantes

> **Branch:** `feat/pantano` · **Atualizado em:** 26/12/2026
> Este documento lista **somente o que ainda falta gerar** para o Pântano.

---

## 1. Assets Visuais — **0 faltando (100% concluído)**

A Libélula do Brejo, o cuspe e a poça de esporos também já estão integrados (26/12).

Todas as artes do Pântano já foram entregues e integradas no repositório:
- Terreno, franjas, lodo, boca de névoa, chapéu de cogumelo, anéis do Pulo Duplo, grade do canal (`assets/sprites/world/pantano/`).
- Fundos externos (C0–C5) e internos (CI1–CI4), peças de cenário e decorações.
- 4 inimigos comuns + Elite (A Primeira da Turma) + Chefe (Rei dos Esporos + coroa) + medalhão e tiras do Pulo Duplo.
- **NPC Ivo (`IV1`, `IV2` lendo, `IV3` falando):** folha animada 4×3 integrada em `assets/sprites/npc/ivo.png` + `scripts/npc/ivo_sheet.gd`.

---

## 2. Assets Sonoros Faltantes (Efeitos e Música)

Já integrados (removidos da fila): **PA1–PA7** (área e loop ambiente), **M5** (música da área) e **VN10** (6 murmúrios da voz do Ivo em `assets/audio/voz/ivo_1..6.wav`).

Todos os prompts restantes (já com duração exata) estão limpos na seção **PA** de [`prompts_audio.md` (abrir no GitHub)](https://github.com/Gabriel-Rdrgs/ecos-do-abismo/blob/feat/pantano/docs/05_ai_handoffs/prompts_audio.md#pa-p%C3%A2ntano-da-podrid%C3%A3o-featpantano-2312):

| Prioridade | Grupo | Códigos faltando | Onde salvar |
|---|---|---|---|
| **1. Alta (Chefe)** | **Música do Rei dos Esporos** | **M7** (`M7_rei_esporos`, 2 fases no mesmo tom/andamento) | `assets/source/audio_ia/musica/` |
| **1. Alta (Chefe)** | **Efeitos do Rei dos Esporos** | **PA-R1** até **PA-R11** (despertar, respiração, raiz, chuva, cetro, pisão, salto, fase 2, neve de esporos) | `assets/source/audio_ia/efeitos/pantano/` |
| **2. Média (Elite)** | **A Primeira da Turma** | **PA-P1** até **PA-P5** (régua, página, avanço, contra-ataque, livro caindo) | `assets/source/audio_ia/efeitos/pantano/` |
| **3. Polimento** | **Fungo Cuspidor** | **PA-F1** até **PA-F5** | `assets/source/audio_ia/efeitos/pantano/` |
| **3. Polimento** | **Sapo Saltador** | **PA-S1** até **PA-S5** | `assets/source/audio_ia/efeitos/pantano/` |
| **3. Polimento** | **Aluno Enlouquecido** | **PA-A1** até **PA-A5** | `assets/source/audio_ia/efeitos/pantano/` |
| **3. Polimento** | **Folhas Soltas** | **PA-L1** até **PA-L4** | `assets/source/audio_ia/efeitos/pantano/` |
| **3. Polimento** | **Libélula do Brejo** | **PA-B1** até **PA-B3** | `assets/source/audio_ia/efeitos/pantano/` |

---

## 3. Vídeo / Cutscene (Aguardando proposta)

| Momento | Status | Observação |
|---|---|---|
| **Visão do Pântano** (o Reitor apagando a própria memória) | **Aguardando proposta** | Será proposta ao dev antes de gerar quadros/vídeos. |
| **Morte do Rei dos Esporos** (a respiração para para sempre) | **Na cena da M8** | Sem vídeo obrigatório — acontece dentro da arena (esporos caindo como neve + coroa solta). |
