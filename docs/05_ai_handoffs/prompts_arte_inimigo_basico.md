# Prompts de Arte — Primeiro inimigo (Ruínas Cinzentas)

Prompts para gerar no ChatGPT ou no Gemini a arte do `EnemyBasic` (`scenes/enemy/enemy_basic.tscn`).
Hoje ele é um placeholder feito de polígonos: capuz cinza-escuro com olhos laranja.
Siga as mesmas regras técnicas da seção 1 de `prompts_arte_player_feel_1.md`:
- tela 512 × 512 por quadro;
- pés na mesma linha em todos os quadros;
- olhando para a **direita**;
- fundo magenta liso `#FF00FF`;
- sem texto.

Cole o **STYLE GUIDE** (seção 2 do mesmo documento) no começo de todo pedido.

---

## 0. Decisão de design (do desenvolvedor)

O GDD não diz qual é o inimigo comum das Ruínas Cinzentas. **Proposta** (troque se quiser):

**Oco Cinzento**: a casca de um soldado da era dos Colossos. O eco dele foi devorado pelo Abismo e só
sobrou a carapaça de pedra e pano, movida por uma brasa laranja dentro do peito. Ele é o "eco que
falhou", um espelho do jogador. Por isso usa o laranja ígneo do Abismo, e não o teal do Eco.

Por que esse conceito funciona no jogo:
- **Silhueta** larga e curvada, diferente do Eco-Vagante, que é magro e ereto. O jogador distingue os dois num relance.
- **Laranja = perigo.** O aviso do golpe (windup) já é laranja no código. A arte reforça isso: a brasa do peito se acende antes do ataque.
- Ele **combina com o bioma**: pedra colossal rachada e estátuas quebradas (GDD 3.2).

Medida no jogo: cerca de **58 px** de altura, um pouco menor que o player (64 px). Na tela de 512 px,
desenhe-o com cerca de 360 px de altura.

---

## 1. Folha de referência (FAÇA PRIMEIRO)

```
[paste STYLE GUIDE]

Character reference sheet for an enemy: "Hollow Grey" (Oco Cinzento), the empty husk of an ancient soldier.
Three views side by side on one canvas: pure side view facing RIGHT, solid black silhouette of the same side view, 3/4 front view.
Body: hunched, heavy, broad shoulders, slightly shorter than a man; posture bent forward like a tired statue.
Armor: cracked grey stone plates fused with rotten faded-black cloth; a torn hood; no face, only a dark hollow under the hood with two small glowing ember-orange eyes.
Chest: a crack in the breastplate with a faint ember-orange glow inside (the Abyss consuming it).
Weapon: a short, heavy broken stone blade held in the right hand, chipped, no glow.
Colors: cold greys, faded black, dark mineral brown; ember orange (#FF7A1F-ish) ONLY on eyes and chest crack. No teal anywhere.
Flat solid magenta background #FF00FF, no floor shadow, no text.
```

Salve como `assets/sprites/enemy/oco_referencia_01.png`. Anexe essa imagem em todos os pedidos seguintes.

---

## 2. Animações (uma tira por animação)

Comece todo pedido com:

```
[paste STYLE GUIDE]
Use the attached reference sheet. Same character, same proportions, same colors. Pure side view facing RIGHT.
Horizontal strip of N frames, equal spacing, feet on the same baseline in every frame, flat magenta #FF00FF background, no text, no frame borders.
```

| Arquivo | Quadros | Texto que vem depois do bloco acima |
|---|---|---|
| `oco_walk_tira.png` | 6 | `Slow heavy walk cycle, 6 frames, looping. Dragging steps, shoulders swaying, blade held low.` |
| `oco_windup_tira.png` | 3 | `Attack wind-up, 3 frames: raises the stone blade back over the shoulder, body leans back, the chest crack and eyes glow brighter orange each frame. Clear telegraph.` |
| `oco_attack_tira.png` | 3 | `Fast heavy overhead slash forward, 3 frames: strike, impact with blade extended forward at chest height, follow-through.` |
| `oco_recover_tira.png` | 2 | `Recovery after the slash, 2 frames: blade stuck low in front, body bent over, glow fading. Looks vulnerable.` |
| `oco_hurt_tira.png` | 2 | `Hit reaction, 2 frames: knocked back, stone chips flying, head jerked back.` |
| `oco_death_tira.png` | 5 | `Death, 5 frames: the orange glow goes out, the husk cracks and crumbles into a pile of stone and cloth.` |

Se uma tira sair inconsistente, peça um quadro por vez (seção 6 do documento do player).

---

## 3. Por que essas animações

Elas seguem os estados da IA em `enemy_basic.gd`:
- PATROL e CHASE usam `walk`.
- WINDUP usa `windup`.
- ATTACK usa `attack`.
- RECOVER usa `recover`.
- Levar dano usa `hurt`.
- Morrer usa `death`.

O `windup` é o mais importante: é ele que diz ao jogador "dê o dash agora".

Depois de gerar, envie as imagens. O agente de código:
1. recorta o fundo;
2. monta a folha (`tools/art/process_art.py`);
3. troca os polígonos por `Sprite2D` + `AnimationPlayer`.
