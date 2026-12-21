# Prompts de Arte — A Sombra do Eco (URGENTE)

> Decisão do dev (21/12/2026): ao morrer, o Eco fica com a **Sombra do Eco**, que **luta** (regras em
> `docs/01_game_design/diretrizes_hollow_knight.md`, seção 6). Este documento traz os prompts para gerar a arte dela.
> Prompts em **inglês** (o gerador responde melhor). Gere **na ordem**, numa **conversa só**, anexando a referência
> do Eco-Vagante (`assets/source/ecovagante_referencia_01.jpg`) no primeiro pedido e a referência da Sombra (SB1) em
> todos os outros. Salve em `assets/source/sombra/`.

## O conceito
A Sombra é o **eco perdido do próprio Eco-Vagante**. Ela tem a mesma silhueta (capuz, capa, espada), mas é feita de
**cinza e vidro escuro rachado**, com fissuras por onde vaza uma luz teal fraca.
- **Da cintura para baixo:** não tem pernas; a capa vira um **pano de fumaça** em tiras que se desfaz em cinza.
- **No capuz:** vazio, só com **dois pontos teal**.
- **A espada:** uma lâmina **partida**, feita de luz teal, só com metade da lâmina.
- **Movimento:** flutua um pouco acima do chão, curvada, como quem carrega um peso.

**O que NÃO fazer:** nada de mancha preta arredondada com olhos brancos, nem de máscara. A leitura tem que ser "é o
meu personagem, quebrado", não uma criatura nova.

Tamanho: **a mesma escala do Eco-Vagante** (o jogo reduz). Quadros de 512×512, como os outros prompts do player.

| Bloco | O quê | Uso no jogo |
|---|---|---|
| SB1 | Folha de referência | só para guiar as outras |
| SB2 | Parada, flutuando (loop, 6 quadros) | dormindo no lugar da morte, antes de despertar |
| SB3 | Despertar (5 quadros) | quando o jogador chega a ~250 px |
| SB4 | Flutuando para a frente (loop, 4 quadros) | indo na direção do jogador |
| SB5 | Corte de Cinza (6 quadros) | ataque 1: aviso de 0,7 s e corte à frente |
| SB6 | Avanço (5 quadros) | ataque 2: recua e avança em linha reta |
| SB7 | Levando golpe (2 quadros) | quando o jogador acerta |
| SB8 | Desfazendo-se (8 quadros) | vencida: devolve o Eco |
| SB9 | Ícone da mana rachada (HUD) | o terço da barra de mana bloqueado enquanto a Sombra existe |

---
### SB0. Style guide
```
STYLE GUIDE — "Ecos do Abismo", a 2D side-scrolling dark fantasy metroidvania.
Mood: ruin, melancholy, mystery, corrupted spirituality. NOT clean medieval fantasy, NOT cartoonish, NOT anime.
Rendering: stylized hand-painted 2D game art, crisp readable silhouette, soft cel-like shading, subtle texture, clean edges suitable for a game sprite. No photorealism, no 3D render look.
Palette (base): faded black, ash greys, dark smoky blue-grey, a few aged off-white ash flecks.
Accent: spectral teal (#3FE0D0-ish) ONLY for the two eye points inside the hood, the thin cracks in the body and the broken blade of light. No other glow, no orange, no gold.
Lighting: neutral, even, from upper left. No dramatic background lighting.
Readability over detail. The silhouette must read clearly at small size in pure side view.

THE CHARACTER (keep identical in every image): "the Echo Shade", the lost echo of the attached hero (the Eco-Vagante). It has EXACTLY the hero's upper silhouette: the same deep hood, the same shoulder cape and the same posture, but its body is made of dark ash and cracked smoky black glass, with thin glowing teal fissures running through the chest and arms. The hood is EMPTY inside: pure darkness with two small teal eye points. It has NO legs: below the waist the cape becomes long, tattered ribbons of smoke-cloth that fade into drifting ash. It floats about 40 px above the ground, slightly hunched, as if carrying a weight. In its right hand it holds a BROKEN sword made of teal light: only the hilt and the lower half of the blade exist, the edge of the break is jagged. Small flakes of ash drift off its shoulders and the cape ends. It must read as "the hero, broken and hollow", NOT as a round black blob, NOT as a mask, NOT as a new creature.

FRAME RULES: pure side view facing RIGHT. Every frame is 512x512, placed left to right with no gaps. Same character scale in EVERY frame (the same height as the hero in the attached reference: about 400 px from the bottom of the smoke-cloth to the top of the hood). The bottom of the smoke-cloth floats on the SAME line in every frame: 40 px above the bottom edge of the frame. The character stays horizontally centered. Everything stays fully inside the frame. Paint everything fully OPAQUE (the game adds the transparency). Flat solid magenta (#FF00FF) background. No ground shadow, no text, no frame borders, no motion lines, no slash effects.
```
### SB1. Folha de referência (FAÇA PRIMEIRO)
```
STYLE GUIDE — "Ecos do Abismo", a 2D side-scrolling dark fantasy metroidvania.
Mood: ruin, melancholy, mystery, corrupted spirituality. NOT clean medieval fantasy, NOT cartoonish, NOT anime.
Rendering: stylized hand-painted 2D game art, crisp readable silhouette, soft cel-like shading, subtle texture, clean edges suitable for a game sprite. No photorealism, no 3D render look.
Palette (base): faded black, ash greys, dark smoky blue-grey, a few aged off-white ash flecks.
Accent: spectral teal (#3FE0D0-ish) ONLY for the two eye points inside the hood, the thin cracks in the body and the broken blade of light. No other glow, no orange, no gold.
Lighting: neutral, even, from upper left. No dramatic background lighting.
Readability over detail. The silhouette must read clearly at small size in pure side view.

THE CHARACTER (keep identical in every image): "the Echo Shade", the lost echo of the attached hero (the Eco-Vagante). It has EXACTLY the hero's upper silhouette: the same deep hood, the same shoulder cape and the same posture, but its body is made of dark ash and cracked smoky black glass, with thin glowing teal fissures running through the chest and arms. The hood is EMPTY inside: pure darkness with two small teal eye points. It has NO legs: below the waist the cape becomes long, tattered ribbons of smoke-cloth that fade into drifting ash. It floats about 40 px above the ground, slightly hunched, as if carrying a weight. In its right hand it holds a BROKEN sword made of teal light: only the hilt and the lower half of the blade exist, the edge of the break is jagged. Small flakes of ash drift off its shoulders and the cape ends. It must read as "the hero, broken and hollow", NOT as a round black blob, NOT as a mask, NOT as a new creature.

FRAME RULES: pure side view facing RIGHT. Every frame is 512x512, placed left to right with no gaps. Same character scale in EVERY frame (the same height as the hero in the attached reference: about 400 px from the bottom of the smoke-cloth to the top of the hood). The bottom of the smoke-cloth floats on the SAME line in every frame: 40 px above the bottom edge of the frame. The character stays horizontally centered. Everything stays fully inside the frame. Paint everything fully OPAQUE (the game adds the transparency). Flat solid magenta (#FF00FF) background. No ground shadow, no text, no frame borders, no motion lines, no slash effects.

Using the attached reference sheet of the hero, create a character reference sheet of THE CHARACTER, 3 images side by side, same scale (each panel 512x512, total 1536x512):
1) pure side view facing RIGHT, floating, broken sword held low;
2) the same pose as a flat solid dark silhouette only (to check readability);
3) three-quarter front view of the same shade, to show the empty hood, the teal eye points, the cracks and the broken blade.
```
Salvar: `assets/source/sombra/sombra_referencia.png`

### SB2. Parada, flutuando (6 quadros, loop)
```
[cole o STYLE GUIDE, THE CHARACTER e FRAME RULES do SB1]

Using the attached reference sheet of the Echo Shade, create a horizontal sprite strip of 6 frames (total 3072x512) of a DORMANT IDLE loop: the shade floats in place with its head bowed low and its arms hanging, the broken sword pointing down, as if asleep or mourning. The eye points are DIM (almost off). The smoke-cloth ribbons sway slowly and a few ash flakes drift up. Frames 1-6: a slow up-and-down bob of about 8 px (up on 1-3, down on 4-6) and the ribbons waving. Small movements only. Same scale and colors in every frame.
```
Salvar: `assets/source/sombra/sombra_parada_tira.png`

### SB3. Despertar (5 quadros)
```
[cole o STYLE GUIDE, THE CHARACTER e FRAME RULES do SB1]

Using the attached reference sheet, create a horizontal sprite strip of 5 frames (total 2560x512) of the shade WAKING UP, facing RIGHT.
Frame 1: same as the dormant pose: head bowed, eyes dim.
Frame 2: the head starts to rise, the teal cracks brighten slightly.
Frame 3: the head snaps up, the two eye points light up bright teal, the shoulders tense.
Frame 4: the body straightens and leans forward, the broken sword lifts to the guard position in front of the chest, the smoke-cloth flares back.
Frame 5: combat-ready floating pose, slightly crouched forward, sword at guard (this pose will loop into the next strip).
Same scale and colors in every frame.
```
Salvar: `assets/source/sombra/sombra_despertar_tira.png`

### SB4. Flutuando para a frente (4 quadros, loop)
```
[cole o STYLE GUIDE, THE CHARACTER e FRAME RULES do SB1]

Using the attached reference sheet, create a horizontal sprite strip of 4 frames (total 2048x512) of the shade DRIFTING FORWARD, facing RIGHT, in its combat-ready pose (leaning forward, broken sword at guard). The smoke-cloth ribbons stream backwards (to the left) more than in the idle, the body bobs slightly, ash flakes trail behind. Frames 1-4: a smooth loop of the ribbons streaming and the body bobbing about 6 px. Same scale and colors in every frame.
```
Salvar: `assets/source/sombra/sombra_flutuando_tira.png`

### SB5. Corte de Cinza (6 quadros)
```
[cole o STYLE GUIDE, THE CHARACTER e FRAME RULES do SB1]

Using the attached reference sheet, create a horizontal sprite strip of 6 frames (total 3072x512) of the shade's ASH SLASH attack, facing RIGHT. The wind-up must be very readable (it is the warning the player reacts to).
Frame 1: it stops and pulls back, the broken sword raised high behind the head with both hands.
Frame 2: full wind-up: the body arched back, the broken blade of light glowing MUCH brighter teal, the eye points flaring.
Frame 3: (hold) the same wind-up, the blade at its brightest, ash swirling up around it.
Frame 4: the slash: a fast downward-forward arc, the body lunging forward, the smoke-cloth whipping back.
Frame 5: impact pose: the broken blade low in front, the body fully extended forward.
Frame 6: recovery: pulling back up toward the guard pose, the glow fading.
No slash trail or effect (the game draws its own). Same scale and colors in every frame.
```
Salvar: `assets/source/sombra/sombra_corte_tira.png`

### SB6. Avanço (5 quadros)
```
[cole o STYLE GUIDE, THE CHARACTER e FRAME RULES do SB1]

Using the attached reference sheet, create a horizontal sprite strip of 5 frames (total 2560x512) of the shade's LUNGE attack, facing RIGHT.
Frame 1: it draws back: the body stretches backwards (to the left), the broken sword pointed forward at chest height, the smoke-cloth bunching up.
Frame 2: (warning hold) even more stretched back, the eye points and the cracks glowing brighter.
Frame 3: the lunge: the body shoots forward, stretched long and thin like a streak of smoke, the sword thrust straight ahead.
Frame 4: the lunge continues: the body still stretched, ash streaming behind in a straight line.
Frame 5: it stops and snaps back into the combat-ready pose.
No motion lines (the game adds trails). Same scale and colors in every frame; in frames 3-4 the body may be longer than usual but must stay inside the frame.
```
Salvar: `assets/source/sombra/sombra_avanco_tira.png`

### SB7. Levando golpe (2 quadros)
```
[cole o STYLE GUIDE, THE CHARACTER e FRAME RULES do SB1]

Using the attached reference sheet, create a horizontal sprite strip of 2 frames (total 1024x512) of the shade being HIT, facing RIGHT.
Frame 1: the body recoils backwards (to the left), a burst of ash and black glass shards breaking off the chest, the cracks flashing bright teal.
Frame 2: it recovers half-way toward the combat-ready pose, a few shards still falling.
Same scale and colors in every frame.
```
Salvar: `assets/source/sombra/sombra_golpe_tira.png`

### SB8. Desfazendo-se (8 quadros)
```
[cole o STYLE GUIDE, THE CHARACTER e FRAME RULES do SB1]

Using the attached reference sheet, create a horizontal sprite strip of 8 frames (total 4096x512) of the shade DISSOLVING after being defeated, facing RIGHT. It must feel like relief, not a violent death: the lost echo returning home.
Frame 1: the shade freezes, arms open, head tilted up, all the cracks glowing bright teal.
Frame 2: the cracks widen, light leaking out.
Frame 3: the broken sword shatters into small teal fragments.
Frame 4: the lower smoke-cloth dissolves into ash drifting upward.
Frame 5: the arms and the cape crumble into ash and glass flakes floating up.
Frame 6: only the hood and the chest remain, glowing.
Frame 7: the hood collapses into a small swirl of teal light and ash.
Frame 8: a few last ash flakes and a small teal spark rising (almost empty frame).
Same scale in every frame; everything stays inside the frame.
```
Salvar: `assets/source/sombra/sombra_desfaz_tira.png`

### SB9. Ícone da mana rachada (HUD)
```
[cole o STYLE GUIDE do SB1]

Create a small HUD element for a game, on a flat solid magenta (#FF00FF) background, 512x128, centered:
a short horizontal segment of a mana bar (the right third of a bar), shaped as a cracked dark glass tube with a worn tarnished metal frame. The glass is EMPTY, dark grey and cracked across, with a few ash flakes stuck inside and a faint, dim teal glow deep in the cracks (as if the energy was taken away). Flat, readable, no text, no shadow.
```
Salvar: `assets/source/sombra/sombra_mana_rachada.png`

---

## Depois de gerar (para o agente de código)
- Recortar as tiras como as do player (fundo magenta → transparente) e montar uma folha `assets/sprites/enemy/sombra_sheet.png`
  com o `.json` de células, no mesmo fluxo de `tools/art/process_art.py` (ou um script irmão).
- No jogo, a Sombra é desenhada com **transparência ~75%**, **modo aditivo nas fissuras** (se der) e partículas de
  cinza próprias. O teal só nos olhos, nas fissuras e na lâmina.
- Enquanto a arte não chega: silhueta do player (folha atual), escurecida (`modulate` cinza-azulado escuro, alfa 0,7),
  sem pernas visíveis (cortar com um gradiente de fumaça).
