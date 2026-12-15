# Prompts de Arte — Player Feel Pass 1

Prompts prontos para gerar no ChatGPT (imagens) ou no Gemini os assets mínimos do Player Feel Pass 1
(`animation_bible.md` e `art_bible.md`). O agente de código integra os arquivos no Godot depois.

Os prompts estão em **inglês** porque os geradores de imagem seguem melhor instruções em inglês.
As explicações estão em português.

---

## 1. Antes de começar (leia uma vez)

### Por que gerar em etapas
IAs de imagem têm dificuldade em manter **o mesmo personagem** entre imagens diferentes.
Por isso o processo é:
1. Gerar **uma folha de referência de perfil** (Prompt A1) até ficar boa. Ela vira a "âncora".
2. Em todas as gerações seguintes, **anexar a âncora** e colar o bloco de estilo (seção 2).
3. Gerar cada animação como uma **tira horizontal de quadros** (um arquivo por animação).
   Se a tira sair inconsistente, peça um quadro por vez (ver seção 6).

### Ponto de partida que já existe
- `assets/source/ecovagante_referencia_01.jpg`: folha de referência aprovada (perfil, silhueta e 3/4). **Anexe em todas as gerações.**
  (O conceito 3D original, `Meshy_AI_...png`, foi removido do repositório; continua no histórico do git.)
  Mantemos: capuz, máscara de pano, olhos teal brilhantes, armadura de pedra rachada com runa teal no
  peito, manto e saia de tecido rasgados, espada com lâmina teal.
- `assets/chao.png`: textura de pedra cinza-azulada vista de cima. A paleta está certa, mas para
  jogo lateral precisamos de um chão **de perfil** (Prompt C1).

### Medidas e regras técnicas (valem para todos os sprites do personagem)
- Cada quadro: tela **512 × 512 px**, personagem com ~400 px de altura.
- **Pés sempre na mesma linha** (a ~24 px da borda de baixo) em todos os quadros.
- Personagem **olhando para a DIREITA**. O Godot espelha para a esquerda.
- **Fundo sólido e liso magenta `#FF00FF`**, sem sombra no chão, sem cenário, sem gradiente.
  Magenta não aparece no personagem, então dá para recortar fácil. Se a IA entregar fundo
  transparente de verdade, melhor ainda.
- Sem texto, sem números, sem molduras, sem borda entre quadros.
- Tiras: os quadros lado a lado da esquerda para a direita, **mesmo espaçamento**.
  Ex.: 4 quadros = imagem de 2048 × 512.

> Se a IA não respeitar o tamanho exato, tudo bem: o importante é proporção igual entre quadros,
> pés na mesma linha e fundo liso. O recorte e a escala são feitos na integração.

### Onde salvar e como nomear
Padrão do CLAUDE.md: `personagem_acao_frame.png`, tudo minúsculo, sem acento.

| Tipo | Pasta | Exemplo |
|---|---|---|
| Referência | `assets/sprites/player/` | `ecovagante_referencia_01.png` |
| Animação (tira inteira) | `assets/sprites/player/` | `ecovagante_run_tira.png` |
| Animação (quadro solto) | `assets/sprites/player/` | `ecovagante_run_01.png`, `ecovagante_run_02.png`… |
| VFX | `assets/vfx/` | `vfx_slash_01.png` |
| Chão/tiles | `assets/textures/` | `ruinas_chao_01.png` |
| Fundo | `assets/textures/` | `ruinas_fundo_longe_01.png` |

Salve sempre como **PNG de verdade** (o `chao.png` atual é um JPEG renomeado; isso quebra a transparência).

---

## 2. Bloco de estilo (cole no começo de TODO pedido)

```
STYLE GUIDE — "Ecos do Abismo", a 2D side-scrolling dark fantasy metroidvania.
Mood: ruin, melancholy, mystery, corrupted spirituality. NOT clean medieval fantasy, NOT cartoonish, NOT anime.
Rendering: stylized hand-painted 2D game art, crisp readable silhouette, soft cel-like shading, subtle texture, clean edges suitable for a game sprite. No photorealism, no 3D render look.
Palette (base): cold greys, faded black, aged off-white, worn gold, dark mineral brown.
Accent: spectral teal (#3FE0D0-ish) used sparingly for "echo" energy — glowing eyes, chest rune, sword edge.
Lighting: neutral, even, from upper left. No dramatic background lighting.
Readability over detail. The silhouette must read clearly at small size in pure side view.
```

---

## 3. Personagem — Eco-Vagante

### A1. Folha de referência de perfil (FAÇA PRIMEIRO)
Anexe `assets/source/ecovagante_referencia_01.jpg` (ou o conceito original, se for refazer a referência).

```
[paste STYLE GUIDE]

Using the attached image as the character design reference, create a 2D game character reference sheet of "the Echo-Wanderer": a fragile but persistent wandering soul fragment, part human, part ruin.
Keep from the reference: deep hood, cloth mask over the lower face, two glowing spectral-teal eyes, cracked grey stone armor plates on shoulders, chest and forearms, a teal glowing rune on the chest, torn layered dark-grey cape and long torn skirt/tabard, simple boots, a long sword with a teal glowing edge held in the right hand.
Make the body slimmer and more agile than the reference (a survivor, not a tank). Proportions functional for a 2D platformer: about 6 heads tall.

Show the SAME character three times, side by side, same scale, feet on the same baseline:
1) pure side view facing RIGHT, neutral standing pose, sword lowered;
2) pure side view facing RIGHT, same pose, as a flat dark silhouette only (to check readability);
3) three-quarter view facing right.

Canvas 1536x512. Flat solid magenta (#FF00FF) background. No ground shadow, no text, no labels, no borders.
```
Salvar como `ecovagante_referencia_01.png`. Repita até o **perfil (1)** ficar bom: silhueta clara,
capa e espada legíveis, capuz bem marcado. **Daqui em diante, anexe esta imagem em todos os pedidos.**

### A2. Idle — parado (4 quadros, loop)
```
[paste STYLE GUIDE]

Using the attached reference sheet (use the side view facing right), create a horizontal sprite strip of 4 frames for an IDLE animation loop.
Same character, same scale, same proportions, same colors in every frame. Pure side view facing RIGHT.
The character stands in a slightly guarded stance, sword lowered in the right hand pointing down-forward.
Motion: subtle breathing — chest and shoulders rise slightly in frames 2–3 and return in frame 4; the cape tips sway gently; the teal eyes and chest rune pulse very slightly.
Frames are 512x512 each, placed left to right with no gaps (total 2048x512). Feet on exactly the same baseline in every frame. Flat solid magenta (#FF00FF) background. No ground shadow, no text, no frame borders.
```
Salvar: `ecovagante_idle_tira.png`

### A3. Run — correndo (6 quadros, loop)
```
[paste STYLE GUIDE]

Using the attached reference sheet, create a horizontal sprite strip of 6 frames for a RUN cycle loop.
Same character, scale, proportions and colors in every frame. Pure side view facing RIGHT.
A light, slightly forward-leaning run (agile, not heavy). Classic 6-frame run cycle: contact, down, passing, up, contact (other leg), passing. Sword held low and back in the right hand, cape trailing behind and flowing.
Frames 512x512 each, left to right, no gaps (total 3072x512). Feet baseline consistent (lowest foot touches the same line). Flat solid magenta (#FF00FF) background. No ground shadow, no text, no frame borders.
```
Salvar: `ecovagante_run_tira.png`

### A4. Pulo — subida e queda (4 quadros)
```
[paste STYLE GUIDE]

Using the attached reference sheet, create a horizontal sprite strip of 4 frames for a JUMP, pure side view facing RIGHT, same character, scale and colors.
Frame 1: jump start — crouched anticipation, knees bent, about to push off.
Frame 2: rising — body stretched upward, legs tucked slightly, cape dragging down.
Frame 3: apex/fall start — body neutral, cape floating up.
Frame 4: falling — legs extended down ready to land, arms slightly open for balance, cape and hood flowing upward.
Frames 512x512 each, left to right, no gaps (total 2048x512). Keep the character centered horizontally in each frame. Flat solid magenta (#FF00FF) background. No ground shadow, no text, no frame borders.
```
Salvar: `ecovagante_jump_tira.png`

### A5. Ataque leve — espada (4 quadros)
O timing (anticipation → active → recovery) precisa ser fácil de ler: ele vai ser sincronizado com a hitbox.
```
[paste STYLE GUIDE]

Using the attached reference sheet, create a horizontal sprite strip of 4 frames for a LIGHT SWORD ATTACK, pure side view facing RIGHT, same character, scale and colors.
Frame 1 (anticipation): sword pulled back and up behind the shoulder, body coiled, weight on the back foot.
Frame 2 (active): fast horizontal slash forward at chest height, arm fully extended, sword pointing straight forward to the right, front foot stepping forward.
Frame 3 (active, follow-through): sword continues past the front, slightly downward, cape whipping forward.
Frame 4 (recovery): returning to a guarded stance, sword lowered.
The sword reach in frame 2 should extend clearly in front of the body (about half the character height).
Do NOT draw the slash trail effect (it is a separate VFX). Frames 512x512 each, left to right, no gaps (total 2048x512). Feet baseline consistent. Flat solid magenta (#FF00FF) background. No ground shadow, no text, no frame borders.
```
Salvar: `ecovagante_attack_tira.png`

### A6. Dash (3 quadros)
```
[paste STYLE GUIDE]

Using the attached reference sheet, create a horizontal sprite strip of 3 frames for a quick horizontal DASH (evasive burst), pure side view facing RIGHT, same character, scale and colors.
Frame 1: start — body low and leaning strongly forward, back foot pushing.
Frame 2: dash — body almost horizontal-leaning, compact silhouette, cape and hood stretched straight back, a faint teal shimmer on the body edges (very subtle).
Frame 3: stop — feet braking, body coming back upright, cape still trailing.
Do NOT draw speed lines or trail (separate VFX). Frames 512x512 each, left to right, no gaps (total 1536x512). Feet baseline consistent. Flat solid magenta (#FF00FF) background. No ground shadow, no text, no frame borders.
```
Salvar: `ecovagante_dash_tira.png`

### A7. Cast — conjurar o Dardo de Eco (4 quadros)
Precisa ser visualmente diferente do ataque físico (`animation_bible.md`).
```
[paste STYLE GUIDE]

Using the attached reference sheet, create a horizontal sprite strip of 4 frames for casting a spell ("Echo Dart"), pure side view facing RIGHT, same character, scale and colors.
The sword stays lowered in the right hand; the spell is cast with the LEFT (free) hand.
Frame 1: left hand pulled to the chest rune, rune glows brighter teal.
Frame 2: channeling — teal energy gathers in the left palm, eyes glow brighter.
Frame 3: release — left arm thrust fully forward, open palm facing right at chest height.
Frame 4: recovery — arm lowering, glow fading back to normal.
Keep the teal glow small and contained (no big flashes; the projectile is a separate VFX). Frames 512x512 each, left to right, no gaps (total 2048x512). Feet baseline consistent. Flat solid magenta (#FF00FF) background. No ground shadow, no text, no frame borders.
```
Salvar: `ecovagante_cast_tira.png`

### A8. Dano e morte (prioridade menor — pode ficar para depois)
```
[paste STYLE GUIDE]

Using the attached reference sheet, create a horizontal sprite strip of 6 frames, pure side view facing RIGHT, same character, scale and colors.
Frames 1–2 (HURT): recoiling backward from a hit — head and torso snapped back, one foot lifted, cape flaring.
Frames 3–6 (DEATH): the character drops to the knees (3), collapses forward (4), and the body dissolves into drifting spectral-teal echo particles and grey ash (5–6), leaving only the torn cape falling (6).
Frames 512x512 each, left to right, no gaps (total 3072x512). Feet baseline consistent. Flat solid magenta (#FF00FF) background. No text, no frame borders.
```
Salvar: `ecovagante_hurt_death_tira.png`

---

## 4. VFX (efeitos)

Para VFX **não** precisa anexar a referência. Fundo **preto puro `#000000`** (no Godot o efeito
será somado à cena e o preto some).

### B1. Corte da espada (slash)
```
[paste STYLE GUIDE]

Create a horizontal sprite strip of 4 frames of a sword SLASH effect for a 2D side-view game, swinging from left-back to right-front (horizontal crescent arc, opening to the RIGHT).
Frame 1: thin arc appearing; frames 2–3: full bright crescent, pale off-white core with spectral-teal edges; frame 4: arc breaking into fading fragments.
Frames 256x256 each, left to right, no gaps (total 1024x256). Pure black (#000000) background. No character, no sword, no text.
```
Salvar: `vfx_slash_tira.png`

### B2. Rastro do dash
```
[paste STYLE GUIDE]

Create a horizontal sprite strip of 4 frames of a DASH TRAIL effect for a 2D side-view game: a horizontal streak of ghostly spectral-teal afterimage and grey dust, stretched to the LEFT (the character moves to the right).
Frame 1: strong streak; frames 2–4: streak thins and fades into small particles.
Frames 256x128 each, left to right, no gaps (total 1024x128). Pure black (#000000) background. No character, no text.
```
Salvar: `vfx_dash_tira.png`

### B3. Dardo de Eco (projétil) + brilho do cast
```
[paste STYLE GUIDE]

Create a horizontal sprite strip of 6 frames for a 2D side-view game spell, "Echo Dart":
Frames 1–4: the projectile flying to the RIGHT — a small sharp dart of spectral-teal light with a pale white core and a short wispy trail behind it to the left; the trail flickers slightly between frames (loop).
Frames 5–6: impact — the dart bursts into a small ring of teal shards and fades.
Frames 128x128 each, left to right, no gaps (total 768x128). Pure black (#000000) background. No text.
```
Salvar: `vfx_eco_dart_tira.png`

### B4. Faísca de acerto (hit)
```
[paste STYLE GUIDE]

Create a horizontal sprite strip of 3 frames of a HIT SPARK effect for a 2D game: a short sharp burst of pale off-white and worn-gold sparks with a few grey stone chips, expanding outward then vanishing.
Frames 128x128 each, left to right, no gaps (total 384x128). Pure black (#000000) background. No text.
```
Salvar: `vfx_hit_tira.png`

---

## 5. Cenário — Ruínas Cinzentas (provisório)

Anexe `assets/chao.png` para manter a mesma pedra e paleta.

### C1. Chão de perfil (tile que se repete na horizontal)
```
[paste STYLE GUIDE]

Using the attached stone texture as color and material reference, create a 2D SIDE-VIEW ground tile for a side-scrolling platformer: ancient cracked grey stone blocks of the "Grey Ruins".
The top 15% is a walkable edge: worn, slightly chipped stone with a thin pale highlight and some grey dust (this is where the character walks). Below it, large cracked stone blocks fading into darkness toward the bottom.
The tile MUST be seamless horizontally (left and right edges match perfectly). Size 512x256. Flat, even lighting. No perspective (pure side view), no plants, no characters, no text.
```
Salvar: `ruinas_chao_01.png`

### C2. Fundo distante (parallax)
```
[paste STYLE GUIDE]

Create a wide 2D side-scrolling background of the "Grey Ruins": colossal broken statues and cracked monumental stone architecture in the far distance, silent and melancholic, faint spectral-teal echo motes floating in the air, cold grey fog.
Very low contrast and desaturated so gameplay stays readable in front of it. No ground in the foreground, no characters, no text.
Seamless horizontally. Size 2304x648.
```
Salvar: `ruinas_fundo_longe_01.png`

---

## 6. Quando a IA errar — frases de correção

Cole na mesma conversa:
- Personagem mudou: `Keep the character EXACTLY as in the attached reference sheet: same hood, mask, armor plates, cape shape and colors. Only the pose changes.`
- Virou de frente: `Pure side view (profile) facing RIGHT. The camera is exactly at the character's side, no three-quarter angle.`
- Fundo errado: `The background must be a single flat solid color #FF00FF, no gradient, no texture, no shadow on the ground.`
- Tamanhos diferentes entre quadros: `All frames must use the same character scale, and the feet must touch the same horizontal line in every frame.`
- A tira não funciona de jeito nenhum: peça **um quadro por vez**: `Create only frame 2 of the RUN cycle: passing pose ... single 512x512 image.` e salve como `ecovagante_run_02.png`.
- Ficou realista/3D demais: `Less realistic: stylized hand-painted 2D game art, simpler shapes, fewer tiny details, clean readable silhouette.`

---

## 7. Checklist antes de mandar para integração
- [ ] Personagem olhando para a direita em todos os quadros
- [ ] Mesma escala e pés na mesma linha
- [ ] Fundo liso (magenta para personagem, preto para VFX)
- [ ] PNG de verdade, nome no padrão, na pasta certa
- [ ] Silhueta legível quando você diminui a imagem para ~100 px de altura

### Ordem recomendada
1. A1 (referência) → 2. A2 idle → 3. A3 run → 4. A5 ataque → 5. A6 dash → 6. A7 cast → 7. A4 pulo
→ 8. B1–B4 VFX → 9. C1 chão → 10. C2 fundo → 11. A8 dano/morte.

Pode mandar para integração aos poucos: com **idle + run** já dá para começar o AnimationPlayer.
