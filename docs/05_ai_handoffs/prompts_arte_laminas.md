# Prompts de arte — Lâminas Gêmeas (a arma do player)

**Mesmo fluxo do Machado de Ásper** (`prompts_arte_machado.md`, chat da Vila; caminho B, decisão do dev de 16/12,
`planejamento_futuro.md` 3.4):
- linhas de **movimento** (parado, correr, pular, dash, magia, dano, cura, descanso): **editar** as tiras da espada,
  trocando só a espada pelas duas lâminas. O corpo fica idêntico;
- linhas de **ataque** (leves, cima, baixo, pogo, pesado, parry, misericórdia): **geradas do zero**, porque o corpo se
  move diferente com duas armas curtas.

**Status (18/12):**
- ✅ R (folha de referência), A1 (ícone) e A3 (deitadas no túmulo) gerados e no jogo
  (`tools/levels/cavernas/processar_laminas.py`).
- ✅ A2, LX1, LX2, LX4–LX8 e LM1–LM8 no jogo (18/12): folha `assets/sprites/player/ecovagante_laminas_sheet.png`
  montada por `tools/levels/cavernas/processar_laminas_player.py`.
- ⬜ **LX3 (o pesado)**: falta. Até chegar, a linha do pesado usa os quadros do 1º corte. Quando chegar, salvar em
  `assets/source/ecovagante_laminas_pesado_tira.jpg` e rodar o script de novo (ele usa a tira sozinho).

**Lore que guia a arte:** as Lâminas eram de uma **aprendiz dos Oráculos** e são de cristal de verdade (teal-claro,
translúcido). O Eco-Vagante **aprende a forma** delas: na mão do player, elas são **espectrais**, no mesmo teal
brilhante da espada e com o **formato** das Lâminas. O cristal de verdade, com cabo de couro e guarda dourada, só
aparece no ícone e no túmulo.

**Como funciona no jogo (o que a arte precisa cobrir):** combo de **5 cortes curtos alternando as mãos**. O jogo toca
a tira LX1 nos golpes 1, 3 e 5 e a LX2 nos golpes 2 e 4 (como o machado alterna `attack` e `attack_2`): duas tiras
bastam. O pesado é uma **estocada dupla que avança ~2 tiles**; o pogo é **baixo e rápido**; o parry tem janela curta.

Os prompts estão em **inglês** (o gerador segue melhor); as explicações, em português. Copie o bloco inteiro.
Salve em `assets/source/` (junto das tiras da espada e do machado) com o nome indicado.

## Ordem recomendada
1. **A2** (o emblema da tela "NOVA ARMA"): aparece logo ao pegar as lâminas.
2. **LX1–LX3** (os dois cortes do combo e o pesado): o que o jogador mais vê.
3. **LX4–LX8** (cima, baixo/pogo, parry, misericórdias).
4. **LM1–LM8** (movimento editado).

## Lista

| # | Asset | Onde entra |
|---|---|---|
| R | Folha de referência (✅ `assets/source/cavernas/laminas_gemeas_referencia.jpg`) | só para anexar |
| A1 | Ícone: as lâminas de verdade, cruzadas (✅) | Inventário (Objetos), tela da Âncora > Arma |
| A2 | Emblema: as lâminas espectrais (teal) num medalhão (✅) | tela "NOVA ARMA" |
| A3 | As lâminas deitadas no túmulo (✅) | túmulo da aprendiz (K2) |
| LX1 | Corte com a lâmina da frente | `blades_attack` (golpes 1, 3 e 5) |
| LX2 | Corte com a lâmina de trás | `blades_attack_2` (golpes 2 e 4) |
| LX3 | Pesado: estocada dupla que avança (⬜ **falta**) | `attack_heavy` da folha das lâminas |
| LX4 | Para cima: dois cortes cruzados | `attack_up` |
| LX5 | Para baixo no ar + pogo (baixo e rápido) | `attack_down`, `pogo` |
| LX6 | Parry (guarda em X, aparou ×2, errou ×2) | `parry` |
| LX7 | Misericórdia: chão e voadores (2 tiras) | `mercy_*` das lâminas |
| LX8 | Misericórdia contra inimigo grande | `mercy_guardiao` das lâminas |
| LM1–LM8 | Movimento: as tiras da espada com as lâminas | linhas 0–8 da folha das lâminas |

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

**A forma das lâminas (repetida nos prompts):** *a PAIR of short, slim, slightly curved single-edged crystal blades,
one in each hand, each about as long as a forearm, with a short grip and a small simple guard.*

---

## A2 — Emblema da tela "NOVA ARMA" (as lâminas espectrais)
Anexe `assets/sprites/world/vila/machado_asper_emblema.png` (o estilo do medalhão, o mesmo da tela do machado) e
`assets/source/cavernas/laminas_gemeas_icone.jpg` (a forma).
```
STYLE GUIDE — "Ecos do Abismo", a 2D side-scrolling dark fantasy metroidvania.
Mood: ruin, melancholy, mystery, corrupted spirituality. NOT clean medieval fantasy, NOT cartoonish, NOT anime.
Rendering: stylized hand-painted 2D game art, soft cel-like shading, subtle texture, clean edges. No photorealism.
Palette: faded black, cold greys, worn gold; accent spectral teal (#3FE0D0-ish).

Using the attached medallion (copy its frame exactly: the worn dark stone disc, the thin worn-gold rim with the segmented outer ring) and the attached icon (for the shape of the blades), paint a round medallion emblem. In the center, the same PAIR of short, slightly curved single-edged blades crossed in an X, points up, but made of translucent spectral teal light, as if remembered rather than real: glowing edges, faint inner wisps, the grips and small guards drawn as thin teal lines. A few faint teal wisps around them, like the attached medallion.
Canvas 1024x1024, the medallion filling about 90%. Flat solid magenta (#FF00FF) background. No text.
```
Salvar: `assets/source/cavernas/laminas_gemeas_emblema.jpg`.

---

## Ataques (gerados do zero)

Anexe a referência do personagem (`assets/source/ecovagante_referencia_01.jpg`) e a tira equivalente da espada (dita em
cada prompt), para a escala e o traço baterem. Todas as tiras: personagem em pé com **cerca de 400 px**, linha do chão
igual em todos os quadros, **sem rastro nem efeito de corte** (o jogo desenha), fundo magenta liso.
As lâminas são rápidas: poses **curtas e enxutas**, nada de arcos largos.

### LX1 — Corte com a lâmina da frente
Anexe também `assets/source/ecovagante_attack_tira.jpg`.
```
STYLE GUIDE — "Ecos do Abismo", a 2D side-scrolling dark fantasy metroidvania.
Mood: ruin, melancholy, mystery, corrupted spirituality. NOT clean medieval fantasy, NOT cartoonish, NOT anime.
Rendering: stylized hand-painted 2D game art, crisp readable silhouette, soft cel-like shading, subtle texture, clean edges suitable for a game sprite. No photorealism, no 3D render look.
Palette (base): cold greys, faded black, aged off-white, worn gold, dark mineral brown.
Accent: spectral teal (#3FE0D0-ish) for the eyes, chest rune and the weapon.
Lighting: neutral, even, from upper left.

Using the attached character reference and the attached sword attack strip (same scale and style), create a horizontal sprite strip of 4 frames of the character making ONE QUICK SHORT SLASH with the FRONT blade, pure side view facing RIGHT. He holds a PAIR of short, slim, slightly curved single-edged blades made of translucent spectral teal light, one in each hand, each about as long as a forearm.
Frame 1: light guard, knees bent, front blade pulled back near the chest, back blade held low.
Frame 2: impact: the front arm snaps forward, the front blade cutting at chest height in front, a short step forward.
Frame 3: follow-through: the front blade finishes low in front, the body slightly turned.
Frame 4: back to the light guard, ready for the next cut.
Frames 512x512 each, left to right, no gaps (total 2048x512). Standing character about 400 px tall; the ground line is the same in every frame. No slash effect or motion trail. Flat solid magenta (#FF00FF) background. No shadow, no text, no frame borders.
```
Salvar: `assets/source/ecovagante_laminas_golpe1_tira.jpg`.

### LX2 — Corte com a lâmina de trás
Anexe também o LX1.
```
STYLE GUIDE — "Ecos do Abismo", a 2D side-scrolling dark fantasy metroidvania.
Mood: ruin, melancholy, mystery, corrupted spirituality. NOT clean medieval fantasy, NOT cartoonish, NOT anime.
Rendering: stylized hand-painted 2D game art, crisp readable silhouette, soft cel-like shading, subtle texture, clean edges suitable for a game sprite. No photorealism, no 3D render look.
Palette (base): cold greys, faded black, aged off-white, worn gold, dark mineral brown.
Accent: spectral teal (#3FE0D0-ish) for the eyes, chest rune and the weapon.
Lighting: neutral, even, from upper left.

Using the attached character reference and the attached first blade slash (same scale, same spectral teal twin blades), create a horizontal sprite strip of 4 frames of the SECOND cut of the combo: a quick slash with the BACK blade, the hips turning, pure side view facing RIGHT.
Frame 1: start from the end of the first cut (front blade low in front); the back shoulder winds back.
Frame 2: impact: the back arm crosses in front of the body, the back blade cutting diagonally from high to low in front, the front blade pulled back to the hip.
Frame 3: follow-through: the back blade finishes low across the body, the torso turned toward the viewer.
Frame 4: back to the light guard.
Frames 512x512 each, left to right, no gaps (total 2048x512). Standing character about 400 px tall; the ground line is the same in every frame. No slash effect or motion trail. Flat solid magenta (#FF00FF) background. No shadow, no text, no frame borders.
```
Salvar: `assets/source/ecovagante_laminas_golpe2_tira.jpg`.

### LX3 — Golpe pesado (estocada dupla que avança)
Anexe também `assets/source/ecovagante_golpe_pesado_tira.jpg`.
```
STYLE GUIDE — "Ecos do Abismo", a 2D side-scrolling dark fantasy metroidvania.
Mood: ruin, melancholy, mystery, corrupted spirituality. NOT clean medieval fantasy, NOT cartoonish, NOT anime.
Rendering: stylized hand-painted 2D game art, crisp readable silhouette, soft cel-like shading, subtle texture, clean edges suitable for a game sprite. No photorealism, no 3D render look.
Palette (base): cold greys, faded black, aged off-white, worn gold, dark mineral brown.
Accent: spectral teal (#3FE0D0-ish) for the eyes, chest rune and the weapon.
Lighting: neutral, even, from upper left.

Using the attached character reference and the attached heavy sword strip (same scale), create a horizontal sprite strip of 6 frames of a FAST DOUBLE THRUST that dashes forward, pure side view facing RIGHT. Same spectral teal twin blades.
Frame 1: wind-up: crouched low, both blades pulled back beside the hips, points forward, weight on the back foot.
Frame 2: pushing off: the body launches forward, low, the blades still back.
Frame 3: impact: a long lunge, both arms fully extended forward together at chest height, the two blades side by side, the front leg deeply bent, the back leg straight, the cloak streaming behind.
Frame 4: still in the lunge, the blades pulled slightly back as if out of a target.
Frame 5: the back foot comes forward, the body rising, the blades returning to the sides.
Frame 6: recovery: back to the light guard.
Frames 512x512 each, left to right, no gaps (total 3072x512). Standing character about 400 px tall; the ground line is the same in every frame. Keep the character inside each frame (the game moves him forward). No slash effect or motion trail. Flat solid magenta (#FF00FF) background. No shadow, no text, no frame borders.
```
Salvar: `assets/source/ecovagante_laminas_pesado_tira.jpg`.

### LX4 — Golpe para cima (dois cortes cruzados)
Anexe também `assets/source/ecovagante_attack_up_tira.jpg`.
```
STYLE GUIDE — "Ecos do Abismo", a 2D side-scrolling dark fantasy metroidvania.
Mood: ruin, melancholy, mystery, corrupted spirituality. NOT clean medieval fantasy, NOT cartoonish, NOT anime.
Rendering: stylized hand-painted 2D game art, crisp readable silhouette, soft cel-like shading, subtle texture, clean edges suitable for a game sprite. No photorealism, no 3D render look.
Palette (base): cold greys, faded black, aged off-white, worn gold, dark mineral brown.
Accent: spectral teal (#3FE0D0-ish) for the eyes, chest rune and the weapon.
Lighting: neutral, even, from upper left.

Using the attached character reference and the attached upward sword strip (same scale), create a horizontal sprite strip of 4 frames of TWO CROSSED CUTS UPWARD, pure side view facing RIGHT. Same spectral teal twin blades.
Frame 1: both blades low and crossed in front of the hips, knees bent.
Frame 2: both arms sweeping up, the blades rising apart.
Frame 3: impact: both blades above the head, crossing in an X, arms fully extended up, on the toes.
Frame 4: the blades open apart above the head, the character coming down from the toes.
Frames 512x512 each, left to right, no gaps (total 2048x512). Standing character about 400 px tall; the ground line is the same in every frame. No slash effect or motion trail. Flat solid magenta (#FF00FF) background. No shadow, no text, no frame borders.
```
Salvar: `assets/source/ecovagante_laminas_cima_tira.jpg`.

### LX5 — Golpe para baixo no ar e o pogo (baixo e rápido)
Anexe também `assets/source/ecovagante_attack_down_tira.jpg` e `assets/source/ecovagante_pogo_tira.jpg`.
```
STYLE GUIDE — "Ecos do Abismo", a 2D side-scrolling dark fantasy metroidvania.
Mood: ruin, melancholy, mystery, corrupted spirituality. NOT clean medieval fantasy, NOT cartoonish, NOT anime.
Rendering: stylized hand-painted 2D game art, crisp readable silhouette, soft cel-like shading, subtle texture, clean edges suitable for a game sprite. No photorealism, no 3D render look.
Palette (base): cold greys, faded black, aged off-white, worn gold, dark mineral brown.
Accent: spectral teal (#3FE0D0-ish) for the eyes, chest rune and the weapon.
Lighting: neutral, even, from upper left.

Using the attached character reference and the attached downward strike and pogo strips (same scale), create a horizontal sprite strip of 6 frames, pure side view facing RIGHT, in mid-air. Same spectral teal twin blades.
Frames 1-3 (DOWNWARD STRIKE): 1) in the air, both blades raised beside the head, legs tucked; 2) both blades stabbing down below the feet together; 3) both blades pointing straight down under the body, side by side, arms locked.
Frames 4-6 (POGO BOUNCE, low and quick): 4) the blades have hit something below: a small, tight crouch in the air; 5) a short quick hop up, the blades already back beside the hips; 6) at the top of the short hop, compact, the blades ready to stab down again.
Frames 512x512 each, left to right, no gaps (total 3072x512). Character about 400 px tall when standing. No slash effect or motion trail. Flat solid magenta (#FF00FF) background. No shadow, no text, no frame borders.
```
Salvar: `assets/source/ecovagante_laminas_baixo_pogo_tira.jpg`.

### LX6 — Parry (guarda em X)
Anexe também `assets/source/ecovagante_parry_tira.jpg`.
```
STYLE GUIDE — "Ecos do Abismo", a 2D side-scrolling dark fantasy metroidvania.
Mood: ruin, melancholy, mystery, corrupted spirituality. NOT clean medieval fantasy, NOT cartoonish, NOT anime.
Rendering: stylized hand-painted 2D game art, crisp readable silhouette, soft cel-like shading, subtle texture, clean edges suitable for a game sprite. No photorealism, no 3D render look.
Palette (base): cold greys, faded black, aged off-white, worn gold, dark mineral brown.
Accent: spectral teal (#3FE0D0-ish) for the eyes, chest rune and the weapon.
Lighting: neutral, even, from upper left.

Using the attached character reference and the attached sword parry strip (same scale), create a horizontal sprite strip of 5 frames of a QUICK PARRY WITH CROSSED BLADES, pure side view facing RIGHT. Same spectral teal twin blades.
Frame 1: guard: both blades crossed in an X in front of the face, elbows in, feet planted.
Frame 2: parried: the X catches the hit and flicks it aside to the side, a light step forward.
Frame 3: parried follow-up: both blades open outward in a quick counter pose, ready to strike.
Frame 4: missed: the X opens too early, the arms spread, the chest open.
Frame 5: missed: a small stagger backward, the blades low at the sides.
Frames 400x400 each, left to right, no gaps (total 2000x400). Standing character about 385 px tall; the ground line is the same in every frame. No spark or effect. Flat solid magenta (#FF00FF) background. No shadow, no text, no frame borders.
```
Salvar: `assets/source/ecovagante_laminas_parry_tira.jpg`.

### LX7 — Golpe de misericórdia (chão e voadores)
Duas tiras, uma por vez. Anexe também a tira da espada equivalente
(`assets/source/ecovagante_misericordia_oco_tira.jpg` e `..._mariposa_tira.jpg`).
```
STYLE GUIDE — "Ecos do Abismo", a 2D side-scrolling dark fantasy metroidvania.
Mood: ruin, melancholy, mystery, corrupted spirituality. NOT clean medieval fantasy, NOT cartoonish, NOT anime.
Rendering: stylized hand-painted 2D game art, crisp readable silhouette, soft cel-like shading, subtle texture, clean edges suitable for a game sprite. No photorealism, no 3D render look.
Palette (base): cold greys, faded black, aged off-white, worn gold, dark mineral brown.
Accent: spectral teal (#3FE0D0-ish) for the eyes, chest rune and the weapon.
Lighting: neutral, even, from upper left.

Using the attached character reference and the attached sword finishing-blow strip (same scale, same timing and the same position of the fallen enemy), create a horizontal sprite strip of 6 frames of the same FINISHING BLOW done as a quick SEQUENCE OF CUTS with the spectral teal twin blades, pure side view facing RIGHT. Show ONLY the player character (the enemy is drawn by the game).
[GROUND ENEMY] 1) stepping toward the kneeling enemy, blades low; 2) a cut with the front blade at the height of a kneeling enemy's neck; 3) a cut with the back blade, crossing the first; 4) both blades raised together; 5) both blades driven down together in front, body bent; 6) pulling the blades free, standing in the light guard.
[FLYING ENEMY] 1) stepping forward, blades low; 2) a rising cut with the front blade at head height; 3) a rising cut with the back blade, crossing the first; 4) both blades hooking the enemy and pulling it down; 5) both blades driven down at the ground in front; 6) standing in the light guard.
Frames 705x705 each, left to right, no gaps (total 4230x705). Standing character about 430 px tall; the ground line is the same in every frame. No slash effect. Flat solid magenta (#FF00FF) background. No shadow, no text, no frame borders.
```
Use a linha [GROUND ENEMY] ou [FLYING ENEMY] (apague a outra). Salvar:
`assets/source/ecovagante_laminas_misericordia_chao_tira.jpg` e `..._voadores_tira.jpg`.
A misericórdia das lâminas contra **cada chefe** é feita junto com o chefe (regra de 16/12).

### LX8 — Misericórdia contra inimigo grande (Guardião, Carrasco e os próximos chefes)
Segue o mesmo ritmo da tira da espada (corre, salta, no alto, crava, mortal para trás, pousa), porque o jogo soma um
salto extra a esses quadros. Anexe `assets/source/ecovagante_referencia_01.jpg`,
`assets/source/ecovagante_misericordia_guardiao_tira.jpg` (a da espada: o ritmo e a altura do salto) e
`assets/source/ecovagante_laminas_pesado_tira.jpg` (as lâminas e a escala).
```
STYLE GUIDE — "Ecos do Abismo", a 2D side-scrolling dark fantasy metroidvania.
Mood: ruin, melancholy, mystery, corrupted spirituality. NOT clean medieval fantasy, NOT cartoonish, NOT anime.
Rendering: stylized hand-painted 2D game art, crisp readable silhouette, soft cel-like shading, subtle texture, clean edges suitable for a game sprite. No photorealism, no 3D render look.
Palette (base): cold greys, faded black, aged off-white, worn gold, dark mineral brown.
Accent: spectral teal (#3FE0D0-ish) for the eyes, chest rune and the weapon.
Lighting: neutral, even, from upper left.

Using the attached character reference, the attached sword finishing-blow strip (copy its timing, poses of the legs and the height of the leap) and the attached twin blades thrust strip (same scale, same spectral teal twin blades), create a horizontal sprite strip of 6 frames: a FINISHING BLOW with the twin blades against a giant staggered knight (about 1.5 times his height) bent over in front of him (the knight is NOT drawn), pure side view facing RIGHT.
Frame 1: running start, low, both blades held back beside the hips.
Frame 2: leaping up high and forward (feet well above the ground line), both blades raised over the head.
Frame 3: at the top of the leap, body arched back, both blades high behind the head, points down.
Frame 4: IMPACT: still in the air, both blades driven down and forward together at the height of the giant's helm in front of him, arms straight, legs tucked.
Frame 5: kicking off backward from the invisible giant, pulling the blades free, body turning in a back flip.
Frame 6: landing in a low ready stance, the blades crossed low in front.
Frames 512x512 each, left to right, no gaps (total 3072x512). Standing character about 400 px tall; the ground line is the same in every frame (frames 2-5 he is in the air, up to about 150 px above it). No slash effect, no blood, no motion trail. Flat solid magenta (#FF00FF) background. No ground shadow, no text, no frame borders.
```
Salvar: `assets/source/ecovagante_laminas_misericordia_grande_tira.jpg`.

---

## Movimento (editar as tiras da espada)

Um prompt só, repetido para cada tira. Anexe **a tira da espada** e o A2 (para a forma das lâminas espectrais).

| # | Tira da espada (anexar) | Quadros | Salvar como |
|---|---|---|---|
| LM1 | `ecovagante_idle_tira.jpg` | 4 | `ecovagante_laminas_idle_tira.jpg` |
| LM2 | `ecovagante_run_tira.jpg` | 6 | `ecovagante_laminas_run_tira.jpg` |
| LM3 | `ecovagante_jump_tira.jpg` | 4 | `ecovagante_laminas_jump_tira.jpg` |
| LM4 | `ecovagante_dash_tira.jpg` | 3 | `ecovagante_laminas_dash_tira.jpg` |
| LM5 | `ecovagante_cast_tira.jpg` | 4 | `ecovagante_laminas_cast_tira.jpg` |
| LM6 | `ecovagante_hurt_death_tira.jpg` | 6 | `ecovagante_laminas_hurt_death_tira.jpg` |
| LM7 | `ecovagante_cura_tira.jpg` | 4 | `ecovagante_laminas_cura_tira.jpg` |
| LM8 | `ecovagante_descanso_tira.jpg` | 6 | `ecovagante_laminas_descanso_tira.jpg` |

```
Edit the attached sprite strip. Keep EVERYTHING exactly the same: the same number of frames, the same frame size and spacing, the same character, poses, proportions, cloak, colors, lighting and ground line, the same flat magenta (#FF00FF) background. Change ONLY the weapon: replace the sword with a PAIR of short, slim, slightly curved single-edged blades made of translucent spectral teal light (#3FE0D0-ish), exactly the shape of the attached emblem, one in each hand. The hand that held the sword holds one blade the same way, pointing where the sword pointed; the other hand, which was empty, now holds the second blade, held low beside the leg, point down. The blades are shorter than the sword: each is about as long as a forearm. No other change.
```

---

## Depois de gerar
O agente de código (chat C, depois do merge da Vila):
- recorta cada tira e monta `assets/sprites/player/ecovagante_laminas_sheet.png`, nas **mesmas linhas** da folha da
  espada (mais a linha `attack_2`, como a do machado);
- cria `data/weapons/laminas_gemeas.tres` (combo 5, dano 0,55×, postura 0,35×, preparo/recuperação 0,03/0,15 s,
  stamina 7, alcance curto, DES B; pesado que avança ~2 tiles; parry 0,14 s que quebra menos; pogo baixo e rápido;
  cancelar o fim do combo com dash), com `sheet`, ícone (A1) e emblema (A2);
- liga a tela "NOVA ARMA" ao tomar as lâminas no túmulo e a troca na Âncora;
- sons (cortes curtos e agudos de cristal), se o dev aprovar assets gratuitos.
