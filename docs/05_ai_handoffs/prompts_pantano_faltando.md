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

## 2. Assets Sonoros — **integrados (26/12)**

Já no jogo: **PA1–PA7**, **M5**, **VN10**, os efeitos **PA-F**, **PA-S**, **PA-U**, **PA-L**, **PA-P**, **PA-R1–R11 e R13**, **PA-B**, e a música **M7** em duas fases.

Falta só a decisão do dev sobre a morte do Rei: usar o som guardado `S3_ability_get_v2_reserva.wav` (e não gerar o PA-R12) ou pedir o PA-R12. Até lá, a morte toca a neve de esporos (PA-R11).

---

## 3. Vídeo / Cutscene (Aguardando proposta)

| Momento | Status | Observação |
|---|---|---|
| **Visão do Pântano** (o Reitor apagando a própria memória) | **Aguardando proposta** | Será proposta ao dev antes de gerar quadros/vídeos. |
| **Morte do Rei dos Esporos** (a respiração para para sempre) | **Na cena da M8** | Sem vídeo obrigatório — acontece dentro da arena (esporos caindo como neve + coroa solta). |
