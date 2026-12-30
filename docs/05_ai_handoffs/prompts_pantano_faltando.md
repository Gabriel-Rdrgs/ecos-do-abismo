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

## 3. Vídeo / Cutscene (Aguardando proposta)

| Momento | Status | Observação |
|---|---|---|
| **Visão do Pântano** (o Reitor apagando a própria memória) | **Aguardando proposta** | Será proposta ao dev antes de gerar quadros/vídeos. |
| **Morte do Rei dos Esporos** (a respiração para para sempre) | **Na cena da M8** | Sem vídeo obrigatório — acontece dentro da arena (esporos caindo como neve + coroa solta). |

---

## 4. Artes extras do playtest — integradas (28/12)

Todas as 4 artes extras pedidas no playtest já foram recortadas e integradas no jogo:
- `PORTAL_CHEFE_RUINAS.png` → `assets/sprites/world/ruinas/ruinas_portico_chefe.png`
- `CAULE_COGUMELO.png` → `assets/sprites/world/pantano/pantano_chapeu_caule.png`
- `PISO_SELADO_RUNAS.png` → `assets/sprites/world/ruinas/ruinas_piso_selado.png`
- `ARMAS_QUEBRADAS_ANTESSALA.png` → `assets/sprites/world/ruinas/ruinas_armas_quebradas.png`



