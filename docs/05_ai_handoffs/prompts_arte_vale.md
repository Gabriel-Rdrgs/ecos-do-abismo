# Prompts de arte: Vale dos Colossos (só o que falta)

> Arquivo **gerado** por `tools/art/gen_prompts_vale.py`: para mudar um prompt, edite lá e rode de novo. O que já chegou sai
> daqui sozinho. Layout: `docs/01_game_design/layout_vale.md`; inimigos: `inimigos_vale.md`.

**Falta: 2.** Já chegaram e estão no jogo: 61.

**Como usar**
- Um prompt = uma imagem. O bloco já vem completo: copie inteiro e cole.
- **Anexe as imagens da linha "Anexe", na ordem.** Salve em `assets/source/vale/` com o nome indicado, ou me mande aqui.

**As VW** não têm pressa: enquanto não chegam, com o machado e com as Lâminas a Investida usa a pose do dash.

**Ainda sem prompt:** o Sedento, o Gorm e o Titã. Saem quando a sala de cada um for a próxima.

**Sons que faltam:** `prompts_audio.md`, blocos VP, VG, VC, VS, VE, VK, VV e VI.

---

## VW1. O Eco-Vagante na Investida, com Machado de Asper: `ecovagante_machado_investida_tira.png`

No jogo: 1–2 carrega (laço); 3–4 corre (laço); 5 freia.
**Anexe:** 1. `assets/source/ecovagante_investida_tira.jpg` · 2. `assets/sprites/player/ecovagante_machado_sheet.png`

```
STYLE GUIDE — "Ecos do Abismo", a 2D side-scrolling dark fantasy metroidvania (Soulsvania).
Mood: ruin, melancholy, vastness, silence after something enormous fell. NOT clean medieval fantasy, NOT cartoonish, NOT anime.
Rendering: stylized hand-painted 2D game art, crisp readable silhouettes, soft cel-like shading, subtle texture, thin dark outline. No photorealism, no 3D render look, no pixel art.
Palette: pale grey-green stone, bone white, dry pale grass, cold greys, worn gold only as thin metal trim. Accent ONLY where asked: spectral teal (echo light).
Lighting: soft overcast daylight from the upper left. Seen exactly from the side (no perspective, no top view).

THE CHARACTER: IMAGE 1 is the exact strip to redo: keep the same five poses, the same proportions, cloak, teal light and frame layout. IMAGE 2 is the same character with his other weapon. Change ONLY the weapon: he now carries the heavy two-handed AXE from the attached sheet, held low behind the body with both hands on the shaft.

Using the attached reference image (same character, same scale, same ground line), create a horizontal sprite strip of 5 frames, pure side view facing RIGHT:
Frame 1: crouched low, weapon held back, a thin teal light gathering under the feet.
Frame 2: the same crouch, a little lower, the light brighter, the cloak starting to pull backwards.
Frame 3: running flat out, body leaning far forward, weapon trailing, cloak stretched straight behind.
Frame 4: the same run with the legs swapped, the same height (loops with frame 3).
Frame 5: stopping, both feet forward, body leaning back, cloak thrown ahead.
FRAME RULES: exactly 5 frames, each 400x400 (strip total 2000x400), left to right with no gaps and no borders. He is about 325 px tall when standing. The feet stand on the SAME ground line in every frame, 22 px above the bottom edge. No part of the character may touch or cross the edge of its frame. Same scale in every frame. Flat solid magenta (#FF00FF) background, perfectly flat, no shadow or glow on it. No text, no labels, no border, no ground shadow, no frame numbers, no motion lines, no slash trails, no dust (the game draws its own).
```

---

## VW2. O Eco-Vagante na Investida, com Lâminas Gêmeas: `ecovagante_laminas_investida_tira.png`

No jogo: 1–2 carrega (laço); 3–4 corre (laço); 5 freia.
**Anexe:** 1. `assets/source/ecovagante_investida_tira.jpg` · 2. `assets/sprites/player/ecovagante_laminas_sheet.png`

```
STYLE GUIDE — "Ecos do Abismo", a 2D side-scrolling dark fantasy metroidvania (Soulsvania).
Mood: ruin, melancholy, vastness, silence after something enormous fell. NOT clean medieval fantasy, NOT cartoonish, NOT anime.
Rendering: stylized hand-painted 2D game art, crisp readable silhouettes, soft cel-like shading, subtle texture, thin dark outline. No photorealism, no 3D render look, no pixel art.
Palette: pale grey-green stone, bone white, dry pale grass, cold greys, worn gold only as thin metal trim. Accent ONLY where asked: spectral teal (echo light).
Lighting: soft overcast daylight from the upper left. Seen exactly from the side (no perspective, no top view).

THE CHARACTER: IMAGE 1 is the exact strip to redo: keep the same five poses, the same proportions, cloak, teal light and frame layout. IMAGE 2 is the same character with his other weapon. Change ONLY the weapon: he now carries the TWO short TWIN BLADES from the attached sheet, one in each hand, points backwards.

Using the attached reference image (same character, same scale, same ground line), create a horizontal sprite strip of 5 frames, pure side view facing RIGHT:
Frame 1: crouched low, weapon held back, a thin teal light gathering under the feet.
Frame 2: the same crouch, a little lower, the light brighter, the cloak starting to pull backwards.
Frame 3: running flat out, body leaning far forward, weapon trailing, cloak stretched straight behind.
Frame 4: the same run with the legs swapped, the same height (loops with frame 3).
Frame 5: stopping, both feet forward, body leaning back, cloak thrown ahead.
FRAME RULES: exactly 5 frames, each 400x400 (strip total 2000x400), left to right with no gaps and no borders. He is about 325 px tall when standing. The feet stand on the SAME ground line in every frame, 22 px above the bottom edge. No part of the character may touch or cross the edge of its frame. Same scale in every frame. Flat solid magenta (#FF00FF) background, perfectly flat, no shadow or glow on it. No text, no labels, no border, no ground shadow, no frame numbers, no motion lines, no slash trails, no dust (the game draws its own).
```
