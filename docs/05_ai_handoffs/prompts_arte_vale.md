# Prompts de arte: Vale dos Colossos (só o que falta)

> Arquivo **gerado** por `tools/art/gen_prompts_vale.py`: para mudar um prompt, edite lá e rode de novo. O que já chegou sai
> daqui sozinho. Layout: `docs/01_game_design/layout_vale.md`; inimigos: `inimigos_vale.md`.

**Falta: 1.** Já chegaram e estão no jogo: 50.

**Como usar**
- Um prompt = uma imagem. O bloco já vem completo: copie inteiro e cole.
- **Anexe as imagens da linha "Anexe", na ordem.** Salve em `assets/source/vale/` com o nome indicado, ou me mande aqui.

**A VZ3** não tem pressa: é para o chefe. A mesma perna veio na frente duas vezes, então **não anexe a VZ2** (o gerador copiava a
pose dela): só a referência, numa conversa nova.

**Ainda sem prompt:** o Sedento, o chefe Veloz, o Gorm e o Titã. Saem quando a sala de cada um for a próxima.

**Sons que faltam:** `prompts_audio.md`, blocos VP, VG, VC, VS, VE e VK.

---

## VZ3. Corrida, segunda metade: `veloz_corrida_b_tira.png`

No jogo: a Passada, quadros 4 a 6.
**Anexe:** 1. `assets/source/vale/veloz_referencia.jpg`

```
STYLE GUIDE — "Ecos do Abismo", a 2D side-scrolling dark fantasy metroidvania (Soulsvania).
Mood: ruin, melancholy, vastness, silence after something enormous fell. NOT clean medieval fantasy, NOT cartoonish, NOT anime.
Rendering: stylized hand-painted 2D game art, crisp readable silhouettes, soft cel-like shading, subtle texture, thin dark outline. No photorealism, no 3D render look, no pixel art.
Palette: pale grey-green stone, bone white, dry pale grass, cold greys, worn gold only as thin metal trim. Accent ONLY where asked: spectral teal (echo light).
Lighting: soft overcast daylight from the upper left. Seen exactly from the side (no perspective, no top view).

THE CHARACTER (keep identical in every image): "the Swift Colossus", an echo of light, the memory of a giant who runs forever. Same people as the attached stone Colossi (long braided hair, robe with thin gold trim, broad shoulder plates), but built for running: LEAN, long legs, bare feet, the robe torn at the knees and pulled back by the wind, no belt tabard. He is made of translucent pale teal-white light, brighter at the outline and almost empty inside, dissolving into streaks behind him. The face is calm and looking straight ahead, never at the viewer.

Using the attached reference image (same character, same scale, same ground line), create a horizontal sprite strip of 3 frames, pure side view facing RIGHT:
Frame 1: the FAR leg (the one half hidden behind the robe, darker) stretched far AHEAD, heel about to strike the ground; the NEAR leg (closest to the viewer, in front of the robe hem) stretched far BEHIND; NEAR arm swinging forward, far arm back.
Frame 2: the whole weight falls on the bent FAR leg, body at its LOWEST; the NEAR leg still behind, knee bent, foot in the air.
Frame 3: passing pose, the NEAR knee swinging forward in front of the far leg, body rising (loops back to the first strip).
FRAME RULES: exactly 3 frames, each 640x768 (strip total 1920x768), left to right with no gaps and no borders. He is about 640 px tall. The body stays horizontally centered and the ground line is 40 px above the bottom edge. No part of the character may touch or cross the edge of its frame. Same scale in every frame. Flat solid magenta (#FF00FF) background, perfectly flat, no shadow or glow on it. No text, no labels, no border, no ground shadow, no frame numbers, no motion lines, no slash trails, no dust (the game draws its own).
```
