# Prompts de arte — Machado de Ásper (a arma do player)

**Status (18/12): tudo gerado e integrado** (`tools/levels/vila/process_axe_art.py` → `ecovagante_machado_sheet.png`,
`machado_asper_icone.png`, `machado_asper_emblema.png`). Falta só: a misericórdia do machado contra o **Guardião** (hoje usa
a do chão; regra de 16/12: cada chefe ganha a sua junto com ele) e os sons do machado.

**Caminho B (decisão do dev, 16/12; `planejamento_futuro.md` 3.4):**
- linhas de **movimento** (parado, correr, pular, dash, magia, dano, cura, descanso): **editar** as tiras que já temos,
  trocando só a espada pelo machado. O corpo fica idêntico;
- linhas de **ataque** (leve, cima, baixo, pogo, pesado, parry, misericórdia): **geradas do zero**, porque o corpo se
  move diferente com uma arma pesada.

**Lore que guia a arte:** o Eco-Vagante não carrega o machado de verdade. Ele **aprende a forma** dele. Na mão do player,
o machado é **espectral**: o mesmo teal translúcido e brilhante da espada, com o **formato** do Machado de Ásper. Isso
quer dizer barbado, de uma lâmina, cabo longo enfaixado em tiras de pano gasto e um anel de pequenas figuras gravado na
cabeça. O machado de verdade (de ferro e madeira) só aparece no ícone do inventário.

Os prompts estão em **inglês** (o gerador segue melhor); as explicações, em português. Copie o bloco inteiro.
Salve tudo em `assets/source/` (as tiras do player ficam lá, junto das da espada) com o nome indicado.

## Ordem recomendada
1. **A2** (o emblema da tela "NOVA ARMA") e **A1** (o ícone): aparecem logo ao puxar.
2. **AX1–AX3** (golpe leve 1 e 2, pesado): o que o jogador mais vê.
3. **AX4–AX7** (cima, baixo/pogo, parry, misericórdia).
4. **AM1–AM8** (movimento editado).

## Lista

| # | Asset | Onde entra |
|---|---|---|
| A1 | Ícone: o machado de verdade (ferro, madeira, pano) | Inventário (Objetos), tela da Âncora > Arma |
| A2 | Emblema: o machado espectral (teal) num medalhão | tela "NOVA ARMA" |
| AX1 | Golpe leve 1 (largo, de lado) | `axe_attack` |
| AX2 | Golpe leve 2 (gira o corpo e volta) | 2º golpe do combo |
| AX3 | Golpe pesado: por cima da cabeça, afunda no chão | `attack_heavy` da folha do machado |
| AX4 | Golpe para cima (arco alto e lento) | `attack_up` |
| AX5 | Golpe para baixo no ar + pogo | `attack_down`, `pogo` |
| AX6 | Parry (guarda com o cabo, aparou ×2, errou ×2) | `parry` |
| AX7 | Misericórdia: chão e voadores (2 tiras) | `mercy_*` do machado |
| AM1–AM8 | Movimento: as tiras da espada com o machado | linhas 0–8 da folha do machado |

---

## Bloco de estilo (já incluído em cada prompt)

```
STYLE GUIDE — "Ecos do Abismo", a 2D side-scrolling dark fantasy metroidvania.
Mood: ruin, melancholy, mystery, corrupted spirituality. NOT clean medieval fantasy, NOT cartoonish, NOT anime.
Rendering: stylized hand-painted 2D game art, crisp readable silhouette, soft cel-like shading, subtle texture, clean edges suitable for a game sprite. No photorealism, no 3D render look.
Palette (base): cold greys, faded black, aged off-white, worn gold, dark mineral brown.
Accent: spectral teal (#3FE0D0-ish) for the eyes, chest rune and the weapon.
Lighting: neutral, even, from upper left. No dramatic background lighting.
Readability over detail. The silhouette must read clearly at small size in pure side view.
```

**A forma do machado (repetida nos prompts):** *a long-hafted single-bladed bearded axe: one heavy crescent-bearded
blade on one side, a short square poll on the other, a long straight haft wrapped in strips of worn cloth with two
loose ends hanging, and a small ring of tiny engraved figures around the head.*

---

## A1 — Ícone do machado (o objeto de verdade)
Anexe `assets/sprites/world/vila/pedra_machado.png` (o mesmo machado, cravado na pedra).
```
STYLE GUIDE — "Ecos do Abismo", a 2D side-scrolling dark fantasy metroidvania.
Mood: ruin, melancholy, mystery, corrupted spirituality. NOT clean medieval fantasy, NOT cartoonish, NOT anime.
Rendering: stylized hand-painted 2D game art, crisp readable silhouette, soft cel-like shading, subtle texture, clean edges. No photorealism, no 3D render look.
Palette: cold greys, faded black, aged off-white, worn gold, dark mineral brown.
Lighting: neutral, even, from upper left.

Using the attached image (the same axe stuck in a stone), paint the axe ALONE as an inventory icon: a long-hafted single-bladed bearded axe, one heavy crescent-bearded blade with a chipped edge and old rust, a short square poll, a long straight wooden haft wrapped in strips of worn off-white cloth with two loose ends hanging, and a small ring of tiny engraved figures around the head. Real iron and wood, NO glow. Lying diagonally, blade at the upper right, the whole axe visible, centered, filling about 85% of the canvas.
Canvas 512x512. Flat solid magenta (#FF00FF) background. No shadow, no text, no border.
```
Salvar: `assets/source/vila/machado_asper_icone.png`.

## A2 — Emblema da tela "NOVA ARMA" (o machado espectral)
Anexe `assets/ui/habilidades/habilidade_dash.png` (o estilo dos medalhões) e o A1.
```
STYLE GUIDE — "Ecos do Abismo", a 2D side-scrolling dark fantasy metroidvania.
Mood: ruin, melancholy, mystery, corrupted spirituality. NOT clean medieval fantasy, NOT cartoonish, NOT anime.
Rendering: stylized hand-painted 2D game art, soft cel-like shading, subtle texture, clean edges. No photorealism.
Palette: faded black, cold greys, worn gold; accent spectral teal (#3FE0D0-ish).

Using the attached medallion (for the frame style) and the attached axe icon (for the shape), paint a round medallion emblem: a worn dark stone disc with a thin worn-gold rim. In the center, the same long-hafted bearded axe, but made of translucent spectral teal light, as if remembered rather than real: glowing edges, faint inner wisps, the cloth strips on the haft drawn as thin teal ribbons, the ring of tiny engraved figures still visible on the head. Axe diagonal, blade at the upper right.
Canvas 1024x1024, the medallion filling about 90%. Flat solid magenta (#FF00FF) background. No text.
```
Salvar: `assets/source/vila/machado_asper_emblema.png`.

---

## Ataques (gerados do zero)

Anexe a referência do personagem (`assets/source/ecovagante_referencia_01.jpg`) e a tira equivalente da espada (dita em
cada prompt), para a escala e o traço baterem. Todas as tiras: personagem em pé com **cerca de 400 px**, linha do chão
igual em todos os quadros, **sem rastro nem efeito de corte** (o jogo desenha), fundo magenta liso.

### AX1 — Golpe leve 1 (largo, de lado)
Anexe também `assets/source/ecovagante_attack_tira.jpg`.
```
STYLE GUIDE — "Ecos do Abismo", a 2D side-scrolling dark fantasy metroidvania.
Mood: ruin, melancholy, mystery, corrupted spirituality. NOT clean medieval fantasy, NOT cartoonish, NOT anime.
Rendering: stylized hand-painted 2D game art, crisp readable silhouette, soft cel-like shading, subtle texture, clean edges suitable for a game sprite. No photorealism, no 3D render look.
Palette (base): cold greys, faded black, aged off-white, worn gold, dark mineral brown.
Accent: spectral teal (#3FE0D0-ish) for the eyes, chest rune and the weapon.
Lighting: neutral, even, from upper left.

Using the attached character reference and the attached sword attack strip (same scale and style), create a horizontal sprite strip of 5 frames of the character swinging a HEAVY TWO-HANDED AXE in a wide horizontal arc, pure side view facing RIGHT. The axe is made of translucent spectral teal light: a long-hafted single-bladed bearded axe with the haft wrapped in thin teal ribbons and a ring of tiny engraved figures on the head.
Frame 1: wind-up: both hands low on the haft, axe pulled back behind the right hip, body twisted away, knees bent, weight on the back foot.
Frame 2: the axe starts to come around at waist height, the body begins to turn.
Frame 3: impact: axe fully forward at waist height, arms straight, front foot planted, cloak swinging.
Frame 4: follow-through: the axe continues past the front, the heavy head pulling the body slightly forward.
Frame 5: the weight of the head stops the swing; the character holds it, ready to swing back.
Frames 512x512 each, left to right, no gaps (total 2560x512). Standing character about 400 px tall; the ground line is the same in every frame. No slash effect or motion trail. Flat solid magenta (#FF00FF) background. No shadow, no text, no frame borders.
```
Salvar: `assets/source/ecovagante_machado_golpe1_tira.jpg`.

### AX2 — Golpe leve 2 (gira o corpo e volta)
Anexe também o AX1.
```
STYLE GUIDE — "Ecos do Abismo", a 2D side-scrolling dark fantasy metroidvania.
Mood: ruin, melancholy, mystery, corrupted spirituality. NOT clean medieval fantasy, NOT cartoonish, NOT anime.
Rendering: stylized hand-painted 2D game art, crisp readable silhouette, soft cel-like shading, subtle texture, clean edges suitable for a game sprite. No photorealism, no 3D render look.
Palette (base): cold greys, faded black, aged off-white, worn gold, dark mineral brown.
Accent: spectral teal (#3FE0D0-ish) for the eyes, chest rune and the weapon.
Lighting: neutral, even, from upper left.

Using the attached character reference and the attached first axe swing (same scale, same spectral teal axe), create a horizontal sprite strip of 5 frames of the SECOND swing of the combo: the character uses the momentum of the first swing and spins the body around for a rising backhand arc, pure side view, ending facing RIGHT.
Frame 1: start from the end of the first swing (axe forward and low), the back foot pivots.
Frame 2: the body spins, the back briefly toward the viewer, the axe sweeping low behind.
Frame 3: the axe comes around rising from low to chest height, both arms extended.
Frame 4: impact at chest height in front, the head of the axe slightly higher than the hands.
Frame 5: heavy recovery: the axe drops toward the ground in front, the character catches the weight with bent knees.
Frames 512x512 each, left to right, no gaps (total 2560x512). Standing character about 400 px tall; the ground line is the same in every frame. No slash effect or motion trail. Flat solid magenta (#FF00FF) background. No shadow, no text, no frame borders.
```
Salvar: `assets/source/ecovagante_machado_golpe2_tira.jpg`.

### AX3 — Golpe pesado (por cima da cabeça, afunda no chão)
Anexe também `assets/source/ecovagante_golpe_pesado_tira.jpg`.
```
STYLE GUIDE — "Ecos do Abismo", a 2D side-scrolling dark fantasy metroidvania.
Mood: ruin, melancholy, mystery, corrupted spirituality. NOT clean medieval fantasy, NOT cartoonish, NOT anime.
Rendering: stylized hand-painted 2D game art, crisp readable silhouette, soft cel-like shading, subtle texture, clean edges suitable for a game sprite. No photorealism, no 3D render look.
Palette (base): cold greys, faded black, aged off-white, worn gold, dark mineral brown.
Accent: spectral teal (#3FE0D0-ish) for the eyes, chest rune and the weapon.
Lighting: neutral, even, from upper left.

Using the attached character reference and the attached heavy sword strip (same scale), create a horizontal sprite strip of 6 frames of an OVERHEAD AXE SLAM that buries the blade in the ground, pure side view facing RIGHT. Same spectral teal bearded axe.
Frame 1: wind-up start: both hands on the haft, axe lifted over the right shoulder.
Frame 2: full wind-up: axe raised high above and behind the head, back arched, the axe glowing brighter.
Frame 3: the slam coming down in front, body bending forward.
Frame 4: impact: the axe head buried in the ground one step in front, both arms straight down, knees deeply bent, a small crack and a few stone chips at the blade (no big effect).
Frame 5: still bent over, pulling the axe out of the ground with effort.
Frame 6: recovery: the axe back on the right shoulder, returning toward the idle stance.
Frames 512x512 each, left to right, no gaps (total 3072x512). Standing character about 400 px tall; the ground line is the same in every frame. No slash effect or motion trail. Flat solid magenta (#FF00FF) background. No shadow, no text, no frame borders.
```
Salvar: `assets/source/ecovagante_machado_pesado_tira.jpg`.

### AX4 — Golpe para cima (arco alto e lento)
Anexe também `assets/source/ecovagante_attack_up_tira.jpg`.
```
STYLE GUIDE — "Ecos do Abismo", a 2D side-scrolling dark fantasy metroidvania.
Mood: ruin, melancholy, mystery, corrupted spirituality. NOT clean medieval fantasy, NOT cartoonish, NOT anime.
Rendering: stylized hand-painted 2D game art, crisp readable silhouette, soft cel-like shading, subtle texture, clean edges suitable for a game sprite. No photorealism, no 3D render look.
Palette (base): cold greys, faded black, aged off-white, worn gold, dark mineral brown.
Accent: spectral teal (#3FE0D0-ish) for the eyes, chest rune and the weapon.
Lighting: neutral, even, from upper left.

Using the attached character reference and the attached upward sword strip (same scale), create a horizontal sprite strip of 4 frames of a SLOW HIGH UPWARD AXE ARC, pure side view facing RIGHT. Same spectral teal bearded axe.
Frame 1: axe low in front, both hands on the haft, knees bent.
Frame 2: the axe rises in front of the body, the character straightening up.
Frame 3: the axe high above the head, arms fully extended up, on the toes.
Frame 4: the weight of the axe tips it slightly backward over the head; the character steadies it.
Frames 512x512 each, left to right, no gaps (total 2048x512). Standing character about 400 px tall; the ground line is the same in every frame. No slash effect or motion trail. Flat solid magenta (#FF00FF) background. No shadow, no text, no frame borders.
```
Salvar: `assets/source/ecovagante_machado_cima_tira.jpg`.

### AX5 — Golpe para baixo no ar e o pogo
Anexe também `assets/source/ecovagante_attack_down_tira.jpg` e `assets/source/ecovagante_pogo_tira.jpg`.
```
STYLE GUIDE — "Ecos do Abismo", a 2D side-scrolling dark fantasy metroidvania.
Mood: ruin, melancholy, mystery, corrupted spirituality. NOT clean medieval fantasy, NOT cartoonish, NOT anime.
Rendering: stylized hand-painted 2D game art, crisp readable silhouette, soft cel-like shading, subtle texture, clean edges suitable for a game sprite. No photorealism, no 3D render look.
Palette (base): cold greys, faded black, aged off-white, worn gold, dark mineral brown.
Accent: spectral teal (#3FE0D0-ish) for the eyes, chest rune and the weapon.
Lighting: neutral, even, from upper left.

Using the attached character reference and the attached downward strike and pogo strips (same scale), create a horizontal sprite strip of 6 frames, pure side view facing RIGHT, in mid-air. Same spectral teal bearded axe.
Frames 1-3 (DOWNWARD STRIKE): 1) in the air, the axe lifted over the head with both hands, legs tucked; 2) the axe swinging straight down below the feet; 3) the axe pointing straight down under the body, arms locked, blade first.
Frames 4-6 (POGO BOUNCE, high and slow): 4) the blade has hit something below: the body compresses, knees to the chest; 5) bouncing up, the axe pulled back up to the chest, cloak flaring downward; 6) at the top of the bounce, body opening up, axe held across the body.
Frames 512x512 each, left to right, no gaps (total 3072x512). Character about 400 px tall when standing. No slash effect or motion trail. Flat solid magenta (#FF00FF) background. No shadow, no text, no frame borders.
```
Salvar: `assets/source/ecovagante_machado_baixo_pogo_tira.jpg`.

### AX6 — Parry (guarda com o cabo)
Anexe também `assets/source/ecovagante_parry_tira.jpg`.
```
STYLE GUIDE — "Ecos do Abismo", a 2D side-scrolling dark fantasy metroidvania.
Mood: ruin, melancholy, mystery, corrupted spirituality. NOT clean medieval fantasy, NOT cartoonish, NOT anime.
Rendering: stylized hand-painted 2D game art, crisp readable silhouette, soft cel-like shading, subtle texture, clean edges suitable for a game sprite. No photorealism, no 3D render look.
Palette (base): cold greys, faded black, aged off-white, worn gold, dark mineral brown.
Accent: spectral teal (#3FE0D0-ish) for the eyes, chest rune and the weapon.
Lighting: neutral, even, from upper left.

Using the attached character reference and the attached sword parry strip (same scale), create a horizontal sprite strip of 5 frames of a HEAVY AXE PARRY, pure side view facing RIGHT. Same spectral teal bearded axe. The character blocks with the long haft held horizontally in both hands, the head of the axe up.
Frame 1: guard: haft raised horizontally in front of the face, feet wide, braced.
Frame 2: parried: the haft takes the hit, the character pushes forward, the axe head hooking the attacker's weapon down.
Frame 3: parried follow-up: the character shoves the haft forward and down, a strong stance, front knee bent.
Frame 4: missed: the guard drops, the heavy axe pulling the arms down, off balance.
Frame 5: missed: the axe head touching the ground in front, the character catching the weight, exposed.
Frames 400x400 each, left to right, no gaps (total 2000x400). Standing character about 385 px tall; the ground line is the same in every frame. No spark or effect. Flat solid magenta (#FF00FF) background. No shadow, no text, no frame borders.
```
Salvar: `assets/source/ecovagante_machado_parry_tira.jpg`.

### AX7 — Golpe de misericórdia (chão e voadores)
Duas tiras, uma por vez. Anexe também a tira da espada equivalente
(`assets/source/ecovagante_misericordia_oco_tira.jpg` e `..._mariposa_tira.jpg`).
```
STYLE GUIDE — "Ecos do Abismo", a 2D side-scrolling dark fantasy metroidvania.
Mood: ruin, melancholy, mystery, corrupted spirituality. NOT clean medieval fantasy, NOT cartoonish, NOT anime.
Rendering: stylized hand-painted 2D game art, crisp readable silhouette, soft cel-like shading, subtle texture, clean edges suitable for a game sprite. No photorealism, no 3D render look.
Palette (base): cold greys, faded black, aged off-white, worn gold, dark mineral brown.
Accent: spectral teal (#3FE0D0-ish) for the eyes, chest rune and the weapon.
Lighting: neutral, even, from upper left.

Using the attached character reference and the attached sword finishing-blow strip (same scale, same timing and the same position of the fallen enemy), create a horizontal sprite strip of 6 frames of the same FINISHING BLOW done with the spectral teal bearded axe, pure side view facing RIGHT. Show ONLY the player character (the enemy is drawn by the game).
[GROUND ENEMY] 1) stepping toward the kneeling enemy, axe on the shoulder; 2) raising the axe high with both hands; 3) the axe at the top, a short pause; 4) the axe coming down in front, at the height of a kneeling enemy's neck; 5) the blade buried low in front, body bent; 6) pulling the axe back up onto the shoulder, standing.
[FLYING ENEMY] 1) stepping forward, axe low; 2) a rising swing; 3) the axe high in front, catching an enemy at head height; 4) pulling the axe down, bringing the enemy to the ground; 5) a short downward chop at the ground in front; 6) standing, axe back on the shoulder.
Frames 705x705 each, left to right, no gaps (total 4230x705). Standing character about 430 px tall; the ground line is the same in every frame. No slash effect. Flat solid magenta (#FF00FF) background. No shadow, no text, no frame borders.
```
Use a linha [GROUND ENEMY] ou [FLYING ENEMY] (apague a outra). Salvar:
`assets/source/ecovagante_machado_misericordia_chao_tira.jpg` e `..._voadores_tira.jpg`.
A misericórdia do machado contra **cada chefe** é feita junto com o chefe (regra de 16/12).

### AX8 — Misericórdia contra inimigo grande (Guardião, Carrasco e os próximos chefes)
A mesma cena serve para todo inimigo grande (`mercy_kind = "guardiao"`). Segue o mesmo ritmo da tira da espada
(corre, salta, no alto, crava, mortal para trás, pousa), porque o jogo soma um salto extra a esses quadros.
Anexe `assets/source/ecovagante_referencia_01.jpg`, `assets/source/ecovagante_misericordia_guardiao_tira.jpg` (a da
espada: o ritmo e a altura do salto) e `assets/source/ecovagante_machado_pesado_tira.jpg` (o machado e a escala).
```
STYLE GUIDE — "Ecos do Abismo", a 2D side-scrolling dark fantasy metroidvania.
Mood: ruin, melancholy, mystery, corrupted spirituality. NOT clean medieval fantasy, NOT cartoonish, NOT anime.
Rendering: stylized hand-painted 2D game art, crisp readable silhouette, soft cel-like shading, subtle texture, clean edges suitable for a game sprite. No photorealism, no 3D render look.
Palette (base): cold greys, faded black, aged off-white, worn gold, dark mineral brown.
Accent: spectral teal (#3FE0D0-ish) for the eyes, chest rune and the weapon.
Lighting: neutral, even, from upper left.

Using the attached character reference, the attached sword finishing-blow strip (copy its timing, poses of the legs and the height of the leap) and the attached axe slam strip (same scale, same spectral teal bearded axe), create a horizontal sprite strip of 6 frames: a FINISHING BLOW with the axe against a giant staggered knight (about 1.5 times his height) bent over in front of him (the knight is NOT drawn), pure side view facing RIGHT.
Frame 1: running start, low, the axe held back and low with both hands.
Frame 2: leaping up high and forward (feet well above the ground line), the axe swung up overhead with both hands.
Frame 3: at the top of the leap, body arched back, the axe raised behind the head, ready to chop.
Frame 4: IMPACT: still in the air, the axe chopped down and forward, the blade buried at the height of the giant's helm in front of him, arms straight, legs tucked.
Frame 5: kicking off backward from the invisible giant, pulling the axe free, body turning in a back flip.
Frame 6: landing in a low ready stance, the axe held low in front with both hands.
Frames 512x512 each, left to right, no gaps (total 3072x512). Standing character about 400 px tall; the ground line is the same in every frame (frames 2-5 he is in the air, up to about 150 px above it). No slash effect, no blood, no motion trail. Flat solid magenta (#FF00FF) background. No ground shadow, no text, no frame borders.
```
Salvar: `assets/source/ecovagante_machado_misericordia_grande_tira.jpg`.

---

## Movimento (editar as tiras da espada)

Um prompt só, repetido para cada tira. Anexe **a tira da espada** e o A2 (para a forma do machado espectral).

| # | Tira da espada (anexar) | Quadros | Salvar como |
|---|---|---|---|
| AM1 | `ecovagante_idle_tira.jpg` | 4 | `ecovagante_machado_idle_tira.jpg` |
| AM2 | `ecovagante_run_tira.jpg` | 6 | `ecovagante_machado_run_tira.jpg` |
| AM3 | `ecovagante_jump_tira.jpg` | 4 | `ecovagante_machado_jump_tira.jpg` |
| AM4 | `ecovagante_dash_tira.jpg` | 3 | `ecovagante_machado_dash_tira.jpg` |
| AM5 | `ecovagante_cast_tira.jpg` | 4 | `ecovagante_machado_cast_tira.jpg` |
| AM6 | `ecovagante_hurt_death_tira.jpg` | 6 | `ecovagante_machado_hurt_death_tira.jpg` |
| AM7 | `ecovagante_cura_tira.jpg` | 4 | `ecovagante_machado_cura_tira.jpg` |
| AM8 | `ecovagante_descanso_tira.jpg` | 6 | `ecovagante_machado_descanso_tira.jpg` |

```
Edit the attached sprite strip. Keep EVERYTHING exactly the same: the same number of frames, the same frame size and spacing, the same character, poses, proportions, cloak, colors, lighting and ground line, the same flat magenta (#FF00FF) background. Change ONLY the weapon: replace the sword with a long-hafted single-bladed bearded axe made of translucent spectral teal light (#3FE0D0-ish), exactly the shape of the attached emblem: one heavy crescent-bearded blade, a short square poll, a long haft wrapped in thin teal ribbons, a ring of tiny engraved figures on the head. Hold it where the sword was held: one hand near the bottom of the haft, the axe resting on the right shoulder when the sword was held up, or hanging low beside the leg when the sword pointed down. The axe is bigger and heavier than the sword: the head sits above the shoulder and the haft reaches the knees. No other change.
```

---

## Depois de gerar
O agente de código:
- recorta cada tira e monta `assets/sprites/player/ecovagante_machado_sheet.png`, nas **mesmas linhas** da folha da espada.
  O `WeaponData.sheet` do machado aponta para ela, e o `PlayerVisuals` troca a folha ao equipar;
- troca `anim_attack` do `data/weapons/machado_de_asper.tres` para a animação nova, com 2 golpes;
- troca o ícone (`icon`) da arma e do item pelo A1, e a arte da tela "NOVA ARMA" pelo A2;
- adiciona os sons (golpe grave e seco, pesado com o baque na pedra), se o dev aprovar assets gratuitos.
