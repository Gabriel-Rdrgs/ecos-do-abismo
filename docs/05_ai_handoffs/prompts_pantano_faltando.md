# Pântano da Podridão — Assets Faltantes

> **Branch:** `master` · **Atualizado em:** 28/12/2026
> Este documento lista **somente o que ainda falta gerar** para o Pântano.

---

## 1. Assets Visuais — **0 faltando (100% concluído)**

Todas as artes do Pântano — incluindo a Libélula do Brejo, o Ivo (`IV1–IV3`) e o **Aluno Livre pós-Rei (`AL1–AL2`: sem cogumelos, sem olheiras e de manto limpo, em `assets/sprites/enemy/pantano_aluno_livre_sheet.png`)** — já estão integradas no jogo!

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

---

## 4. Artes extras do playtest — Antessala do Chefe das Ruínas (Piso com Runas + Armas Quebradas)

*(Já integrados: `PORTAL_CHEFE_RUINAS.png` → `assets/sprites/world/ruinas/ruinas_portico_chefe.png` e `CAULE_COGUMELO.png` → `assets/sprites/world/pantano/pantano_chapeu_caule.png`.)*

### PISO_SELADO_RUNAS.png — Laje de pedra selada com runas entalhadas (`SealedFloor`)
* **Referência obrigatória (baixar e anexar junto ao prompt):** [ruinas_portico_chefe.png](https://github.com/Gabriel-Rdrgs/ecos-do-abismo/blob/master/assets/sprites/world/ruinas/ruinas_portico_chefe.png)
* **Onde salvar:** `assets/sprites/world/ruinas/ruinas_piso_selado.png`
* **Objetivo:** substituir o retângulo geométrico de código por uma tampa/laje de pedra antiga pintada à mão, chanfrada, rachada e com runas dourado-gasto / teal entalhadas no topo, combinando com o pórtico do chefe.

```text
STYLE GUIDE — "Ecos do Abismo", a 2D side-scrolling dark fantasy metroidvania (Hollow Knight inspired). Area: THE ASHEN RUINS, ancient monolithic grey stone ruins under an overcast pale-teal sky, with colossal fallen statues, iron chains, and faded teal-cyan echoes.
Mood: solemn, weathered, ancient sealed stone trapdoor. NOT cartoonish, NOT anime, NOT neon, NOT 3D render.
Rendering: stylized hand-painted 2D game art with crisp dark ink outlines (#1C1E22), painterly chiseled stone brushwork, fine cracks, subtle moss in crevices, matching the exact stone material and ink weight of the attached reference boss archway (ruinas_portico_chefe.png).
Palette: cold weathered slate-grey stone (#4A4F57 to #6B717A), deep charcoal bevel shadows (#25282E), worn antique muted gold and faint pale-teal carved runes (#8C784C / #72B8B0).

COMPOSITION: a single HORIZONTAL 2D side-scroller stone floor slab / sealed hatch prop (1024x256), viewed strictly from the side (edge-on platform slab, slightly beveled top surface visible), centered horizontally and spanning cleanly left-to-right. Heavy ancient monolithic stone cover with chiseled beveled edges, subtle hairline fractures, iron corner clasps, and ancient mystical runes carved in a neat row across the front face of the slab. Flat solid magenta (#FF00FF) background all around the slab. No characters, no ground extending beyond the slab, no text, no drop shadow.
```

### ARMAS_QUEBRADAS_ANTESSALA.png — Pilha de armas quebradas e escudo rachado na antessala do chefe (`BrokenWeapons`)
* **Referência obrigatória (baixar e anexar junto ao prompt):** [ruinas_portico_chefe.png](https://github.com/Gabriel-Rdrgs/ecos-do-abismo/blob/master/assets/sprites/world/ruinas/ruinas_portico_chefe.png)
* **Onde salvar:** `assets/sprites/world/ruinas/ruinas_armas_quebradas.png`
* **Objetivo:** substituir as linhas geométricas de `BrokenWeapons` por um prop pintado à mão de espadas partidas cravadas na pedra, cabo caído e escudo rachado de guerreiros derrotados antes da entrada do Guardião.

```text
STYLE GUIDE — "Ecos do Abismo", a 2D side-scrolling dark fantasy metroidvania (Hollow Knight inspired). Area: THE ASHEN RUINS, ancient monolithic grey stone ruins under an overcast pale-teal sky, with weathered steel, cracked stone, and solemn battlefield remnants.
Mood: somber, atmospheric warning before a boss fight (fallen warriors' weapons). NOT cartoonish, NOT anime, NOT bright high-fantasy, NOT 3D render.
Rendering: stylized hand-painted 2D game art with crisp dark ink outlines (#1C1E22), painterly brushed cold steel, chipped blades, weathered leather hilts, subtle dust and stone pebbles at the base, matching the exact dark-fantasy rendering and ink weight of the attached reference archway (ruinas_portico_chefe.png).
Palette: cold tarnished steel (#7E848E and #484C54), dark mineral-brown leather grips (#4A3A2B), worn antique brass crossguards (#87724A), cold grey rubble pebbles.

COMPOSITION: a single 2D side-scroller horizontal floor decoration cluster (1024x512), resting flat on a straight invisible ground line at the bottom: two broken medieval broadswords embedded at contrasting angles in small stone rubble (one taller tilted blade snapped mid-way, one shorter stub), a snapped sword lying flat on the ground in two pieces, and a dented, cracked metal heater shield leaning half-buried on the right side. Compact, readable silhouette suitable to sit on a flat stone floor in front of a boss gate. Flat solid magenta (#FF00FF) background all around. No characters, no floor slab extending underneath, no text, no drop shadow.
```


