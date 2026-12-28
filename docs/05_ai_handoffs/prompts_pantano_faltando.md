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

## 4. Arte extra pedida no playtest — Entrada do Chefe (Ruínas / Guardião)

### PORTAL_CHEFE_RUINAS.png — Pórtico ornamentado da entrada da arena do Guardião
* **Onde salvar:** `assets/source/ruinas_portico_chefe.png` (substituirá o arco simples da entrada do chefe das Ruínas)
* **Objetivo:** dar peso monumental à porta da arena (estilo portão de chefe de Hollow Knight), com arco de pedra esculpida, correntes partidas, brasão rachado do Colosso e leve névoa/brilho teal saindo por dentro.

```text
STYLE GUIDE — "Ecos do Abismo", a 2D side-scrolling dark fantasy metroidvania. Area: THE ASHEN RUINS, ancient monolithic grey stone ruins under an overcast pale-teal sky, with colossal fallen statues, iron chains, and faded teal-cyan echoes.
Mood: solemn, monumental, ominous anticipation before a major boss fight. NOT cartoonish, NOT anime, NOT bright high-fantasy.
Rendering: stylized hand-painted 2D game art, crisp readable silhouette, detailed carved stone masonry, subtle cracks and moss, clean edges suitable for a game prop. No photorealism, no 3D render look.
Palette: weathered cold grey and charcoal stone, dark iron chains, faint pale teal-cyan runes engraved around the arch, deep shadowed archway interior.
Lighting: soft overcast top-left light, subtle dim teal glow emanating from deep inside the shadowed doorway.

COMPOSITION: pure front-facing 2D side-scroller architectural boss doorway/archway prop (1024x1024), centered horizontally, base resting flat on a straight horizontal ground line at the bottom. Ornate towering stone boss gate with stepped carved pillars on left and right, a weathered cracked crest/medallion at the keystone top, a broken iron chain hanging from one side, and faint glowing teal runes carved along the inner arch frame. The doorway opening in the center is dark shadowed stone depth. Flat solid magenta (#FF00FF) background outside the archway silhouette. No characters, no floor extending past the pillars, no text.
```

---

## 5. Arte extra pedida no playtest — Caule orgânico pintado dos Cogumelos de Pogo

### CAULE_COGUMELO.png — Textura pintada e contínua de caule fúngico para prender os chapéus em paredes e chão
* **Referência obrigatória (baixar e anexar junto ao prompt):** [pantano_chapeu.png](https://github.com/Gabriel-Rdrgs/ecos-do-abismo/blob/master/assets/sprites/world/pantano/pantano_chapeu.png)
* **Onde salvar:** `assets/sprites/world/pantano/pantano_chapeu_caule.png` (o `PantanoCap` já detecta esse arquivo automaticamente no `Line2D` curvo assim que existir!)
* **Objetivo:** substituir o fallback de textura por um caule orgânico pintado na exata paleta bege-oliva fibrosa do chapéu de cogumelo, que se repete perfeitamente (`seamless`) ao longo de curvas de qualquer comprimento.

```text
STYLE GUIDE — "Ecos do Abismo", a 2D side-scrolling dark fantasy metroidvania (Hollow Knight Fungal Wastes inspired). Area: THE ROT SWAMP (Pântano da Podridão), a damp mossy sunken academy overgrown with pale cream-olive giant mushrooms, fibrous fungal stalks, hanging roots, and faint bioluminescent teal spore edges.
Mood: organic, melancholic, lush dark-fantasy decay. NOT cartoonish, NOT anime, NOT neon, NOT 3D render.
Rendering: stylized hand-painted 2D game art with crisp dark ink outlines (#2E2921), painterly fibrous brushstrokes, subtle moss flecks, and warm cream-to-olive-brown shading matching the attached reference mushroom cap (pantano_chapeu.png).
Palette: pale bone-beige lit side (#D4C8AE), warm olive-tan midtone (#A6967C), deep umber shadow edge (#5C5140), dark hand-inked outline, tiny muted moss-green specks (#4A573B) and faint pale-teal rim highlight (#7DD8C8).

COMPOSITION: a single HORIZONTAL seamless-tiling 2D game sprite strip (1024x256) of a thick organic mushroom stalk lying straight horizontally from the far left edge to the far right edge, so the left and right ends connect seamlessly when tiled along a curved Line2D in Godot. Include subtle fibrous vertical-grain striations along the stalk length, slight organic knots/ridges, and tiny delicate moss tufts hugging the lower shadowed edge, matching the exact stalk texture and ink weight of the attached reference mushroom (pantano_chapeu.png). Flat solid magenta (#FF00FF) background above and below the stalk, with the stalk touching cleanly from the left border to the right border. No mushroom cap, no text, no drop shadow.
```

