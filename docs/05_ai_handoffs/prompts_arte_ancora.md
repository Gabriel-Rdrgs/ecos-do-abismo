# Prompts de Arte — Âncora de Eco (descanso)

Artes da sequência de descanso na Âncora de Eco (GDD 7.5). A sequência já funciona no jogo
com **arte provisória**: o personagem usa um quadro da tira de morte como "ajoelhado" e o
despertar da Âncora usa partículas simples + o anel de luz do descanso. Estas artes substituem isso.

Os prompts estão em **inglês** porque os geradores de imagem seguem melhor instruções em inglês.
As explicações estão em português. Cada bloco já vem **completo**: copie a caixa cinza inteira e cole.

---

## 1. A sequência no jogo

| Momento | Tempo | O que aparece hoje | Arte nova |
|---|---|---|---|
| Aperta E | 0,4 s | Eco-Vagante abaixa (quadros 37–38 da folha) | **R1**, quadros 1–4 |
| 1ª vez: a Âncora desperta | 1,1 s | pontos teal se juntam sobre o altar | **R2**, quadros 1–3 |
| A chama nasce / pulsa | 0,5 s | chama cresce, clarão, anel de luz | **R2**, quadros 4–6 |
| Letreiro (só na 1ª vez) | 1,6 s | "Âncora de Eco desperta" | — (é texto) |
| Menu aberto | — | ajoelhado parado | **R1**, quadros 5–6 (respirando) |
| Levantar | 0,35 s | volta ao idle | **R1**, quadros 4 → 1 (de trás para frente) |

---

## 2. Passo a passo

1. Gere a **R1** anexando `assets/source/ecovagante_referencia_01.jpg` (o personagem).
2. Gere a **R2** anexando `assets/source/altar_descanso_01.jpg` (o altar) e `assets/source/vfx_chama_eco_tira.jpg` (a chama), para a luz combinar.
3. Use uma **conversa nova** para cada bloco. Me mande as imagens aqui: eu recorto e integro.

Fundos:
- **Personagem (R1): magenta liso `#FF00FF`.**
- **Efeito de luz (R2): preto puro `#000000`.**

---

## 3. Os prompts

### R1. Eco-Vagante ajoelhando na Âncora (6 quadros)
```
STYLE GUIDE — "Ecos do Abismo", a 2D side-scrolling dark fantasy metroidvania.
Mood: ruin, melancholy, mystery, corrupted spirituality. NOT clean medieval fantasy, NOT cartoonish, NOT anime.
Rendering: stylized hand-painted 2D game art, crisp readable silhouette, soft cel-like shading, subtle texture, clean edges suitable for a game sprite. No photorealism, no 3D render look.
Palette (base): cold greys, faded black, aged off-white, worn gold, dark mineral brown.
Accent: spectral teal (#3FE0D0-ish) for the eyes, chest rune and sword edge.
Lighting: neutral, even, from upper left. No dramatic background lighting.
Readability over detail. The silhouette must read clearly at small size in pure side view.

Using the attached character reference sheet, create a horizontal sprite strip of 6 frames of the character KNEELING TO REST at a sacred shrine, pure side view facing RIGHT, same character, scale and colors. The shrine itself is NOT drawn (it stands just in front of the character, to the right).
Frame 1: standing, starting to lower the head; the sword hangs in the right hand.
Frame 2: bending the knees, the sword turns point-down.
Frame 3: the left knee touches the ground; the sword point is planted in the ground beside him, right hand on the hilt.
Frame 4: fully kneeling on one knee, head bowed, the left hand reaching forward toward the shrine; the chest rune glows a little brighter teal.
Frame 5: same kneeling pose, resting, a calm breath in (shoulders slightly up), cloak settled.
Frame 6: same as frame 5, breath out (shoulders slightly down). Frames 5 and 6 will loop.
Frames 512x512 each, left to right, no gaps (total 3072x512). Standing character about 400 px tall, feet/knee on the same baseline in every frame. Flat solid magenta (#FF00FF) background. No ground shadow, no text, no frame borders.
```
Salvar: `ecovagante_descanso_tira.png`

### R2. Despertar da Âncora (6 quadros) — efeito de luz
```
STYLE GUIDE — "Ecos do Abismo", a 2D side-scrolling dark fantasy metroidvania.
Rendering: stylized hand-painted 2D game art, soft glow, clean shapes. No photorealism.
Accent: spectral TEAL (#3FE0D0-ish) with a pale white-teal core.

Using the attached shrine and flame images as color reference, create a horizontal sprite strip of 6 frames of a SPIRIT FLAME AWAKENING on top of a stone shrine, for a 2D side-view game, played once.
Frame 1: a few faint teal motes scattered in a wide circle, drifting inward.
Frame 2: the motes spiral closer to the center, leaving short thin light trails.
Frame 3: the motes gather into a small bright teal core at the bottom center.
Frame 4: the core bursts upward into a tall teal flame with a soft ring of light expanding around it.
Frame 5: the flame settles to medium height, the ring fades outward.
Frame 6: a calm, steady small teal flame (similar to the attached flame), only a faint glow around it.
The flame base is at the same point (bottom center) in every frame. No shrine, no character, no text.
Frames 256x256 each, left to right, no gaps (total 1536x256). Pure black (#000000) background.
```
Salvar: `vfx_ancora_despertar_tira.png`

---

## 4. Frases de correção
- "Keep the exact same character design as the reference; do not add armor pieces or change the helmet."
- "Keep the knee and feet on the same baseline in every frame; do not shrink the character."
- "Make the background a single flat #FF00FF magenta, with no gradient or shadow."
- "Keep the flame base fixed at the bottom center of every frame."
