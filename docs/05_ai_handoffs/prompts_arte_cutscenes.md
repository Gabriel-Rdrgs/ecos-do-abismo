# Prompts de Arte — Intro do jogo e Despertar (sala 0)

Imagens da cutscene de abertura (roteiro em `docs/01_game_design/roteiro_cutscenes.md`) e a tira de
animação do Eco-Vagante acordando na sala 0. **Status: geradas e integradas (15/12/2026)**: as 9 da intro em
`assets/cutscenes/intro/` e a tira do despertar (linhas `wake`/`wake_end` da folha do player).

Os prompts estão em **inglês** porque os geradores seguem melhor instruções em inglês. Cada bloco vem
**completo**: copie a caixa cinza inteira e cole.

---

## 1. Como as imagens vão ser usadas

- Cada imagem é **um quadro** da intro. O Godot anima: aproxima, desliza, põe partículas, névoa,
  clarões e o texto embaixo. Então a imagem é **parada**, sem texto, sem moldura.
- **Tamanho:** 1920 × 1080 (16:9). PNG ou JPG, tanto faz.
- **Margens:** a câmera corta até ~12% das bordas quando aproxima. O importante fica no **miolo**
  (os 75% do centro).
- **O quinto de baixo** da imagem fica mais escuro e calmo: é onde o texto aparece.
- **Mesma conversa** para as 9 imagens (estilo igual), mas cole o bloco completo em cada pedido.
- Anexe como referência de estilo: `assets/source/ruinas_fundo_longe_01.jpg` e
  `assets/source/ruinas_estatua_01.jpg` (e, na 8 e na 9, `assets/source/ecovagante_referencia_01.jpg`).
- **Onde salvar:** `assets/cutscenes/intro/` com o nome indicado (ex.: `intro_01_ecos.png`).
  O jogo acha o arquivo sozinho, sem mexer em código. Ou me mande aqui que eu coloco.

Cada era tem uma cor de acento (já está nos prompts). Isso ajuda o jogador a sentir a passagem do tempo:
**teal + ouro gasto** (Colossos) · **azul-cristal frio** (Oráculos) · **branco-dourado** (Conclave) ·
**branco + laranja ígneo** (Estilhaçamento) · **cinza + teal** (presente).

---

## 2. Bloco de estilo (já vem dentro de cada prompt)

```
STYLE GUIDE — "Ecos do Abismo", a 2D dark fantasy metroidvania. This is one still frame of the OPENING STORY, told like a faded memory.
Rendering: stylized hand-painted 2D illustration, painterly brushwork, soft edges, strong readable silhouettes, big simple shapes, atmospheric depth (mist, dust in light). Slightly desaturated, like an old fresco remembered in a dream. No photorealism, no 3D render look, no anime, no clean medieval fantasy.
Base palette: cold greys, faded black, aged off-white, worn gold, mineral brown.
Composition: 1920x1080, 16:9. Keep the main subject inside the central 75% of the image (the edges will be cropped by a slow camera zoom). The bottom fifth of the image is darker and calm (subtitles go there). No text, no letters, no logo, no border, no frame.
```

---

## 3. Os prompts

### 1. Os ecos caindo
```
STYLE GUIDE — "Ecos do Abismo", a 2D dark fantasy metroidvania. This is one still frame of the OPENING STORY, told like a faded memory.
Rendering: stylized hand-painted 2D illustration, painterly brushwork, soft edges, strong readable silhouettes, big simple shapes, atmospheric depth (mist, dust in light). Slightly desaturated, like an old fresco remembered in a dream. No photorealism, no 3D render look, no anime, no clean medieval fantasy.
Base palette: cold greys, faded black, aged off-white, worn gold, mineral brown.
Composition: 1920x1080, 16:9. Keep the main subject inside the central 75% of the image (the edges will be cropped by a slow camera zoom). The bottom fifth of the image is darker and calm (subtitles go there). No text, no letters, no logo, no border, no frame.

Paint a vast, bottomless dark chasm seen from inside, looking down. Its rocky walls fall away into deep blue-black darkness. Thousands of tiny glowing spectral-teal (#3FE0D0) lights — souls, memories — drift slowly downward into the depth like leaves sinking in a dark river, denser toward the center. Very faint, gigantic carved steps can be guessed on the walls, almost lost in the dark. Quiet, sacred, melancholic. Mostly dark, the teal lights are the only bright thing.
```
Salvar: `intro_01_ecos.png`

### 2. Os Colossos
```
STYLE GUIDE — "Ecos do Abismo", a 2D dark fantasy metroidvania. This is one still frame of the OPENING STORY, told like a faded memory.
Rendering: stylized hand-painted 2D illustration, painterly brushwork, soft edges, strong readable silhouettes, big simple shapes, atmospheric depth (mist, dust in light). Slightly desaturated, like an old fresco remembered in a dream. No photorealism, no 3D render look, no anime, no clean medieval fantasy.
Base palette: cold greys, faded black, aged off-white, worn gold, mineral brown. Accent for this era: spectral teal and worn gold, warm and calm.
Composition: 1920x1080, 16:9. Keep the main subject inside the central 75% of the image (the edges will be cropped by a slow camera zoom). The bottom fifth of the image is darker and calm (subtitles go there). No text, no letters, no logo, no border, no frame.

Using the attached hooded statue as reference (this is what they look like alive, long ago), paint two or three COLOSSAL GIANTS in long robes with stone-like skin and worn gold ornaments, hoods down, calm solemn faces, carving enormous stairs and terraces into a cliff that descends into a deep chasm. They are so big that tiny clouds of mist pass at their knees. Spectral teal echo lights float gently around their hands, like birds around a friend. Soft pale light from above. A feeling of harmony and patience, not war.
```
Salvar: `intro_02_colossos.png`

### 3. O Eco Perfeito (só insinuado)
```
STYLE GUIDE — "Ecos do Abismo", a 2D dark fantasy metroidvania. This is one still frame of the OPENING STORY, told like a faded memory.
Rendering: stylized hand-painted 2D illustration, painterly brushwork, soft edges, strong readable silhouettes, big simple shapes, atmospheric depth (mist, dust in light). Slightly desaturated, like an old fresco remembered in a dream. No photorealism, no 3D render look, no anime, no clean medieval fantasy.
Base palette: cold greys, faded black, aged off-white, worn gold, mineral brown. Accent: blinding white and spectral teal light.
Composition: 1920x1080, 16:9. Keep the main subject inside the central 75% of the image (the edges will be cropped by a slow camera zoom). The bottom fifth of the image is darker and calm (subtitles go there). No text, no letters, no logo, no border, no frame.

Close-up: four enormous stone hands of giants, coming from the edges of the image, cupped around a floating HEART OF LIGHT in the exact center — a sphere of thousands of swirling teal and white echo fragments with a blinding white core. It is beautiful but already wrong: thin dark CRACKS run across it and some light leaks out of the cracks. The giants' faces are NOT visible (only hands and sleeves). Dark background, dust in the light.
```
Salvar: `intro_03_eco_perfeito.png`

### 4. Os Oráculos
```
STYLE GUIDE — "Ecos do Abismo", a 2D dark fantasy metroidvania. This is one still frame of the OPENING STORY, told like a faded memory.
Rendering: stylized hand-painted 2D illustration, painterly brushwork, soft edges, strong readable silhouettes, big simple shapes, atmospheric depth (mist, dust in light). Slightly desaturated, like an old fresco remembered in a dream. No photorealism, no 3D render look, no anime, no clean medieval fantasy.
Base palette: cold greys, faded black, aged off-white, worn gold, mineral brown. Accent for this era: cold crystal blue and pale violet.
Composition: 1920x1080, 16:9. Keep the main subject inside the central 75% of the image (the edges will be cropped by a slow camera zoom). The bottom fifth of the image is darker and calm (subtitles go there). No text, no letters, no logo, no border, no frame.

An underground crypt-laboratory carved in blue crystal, built inside the broken ruins of colossal stone stairs. In the center, a person lies asleep on a stone slab. Three tall, thin scholars in hooded robes with masks of smooth crystal (no faces visible) stand around them; one gently pulls a single thread of glowing light out of the sleeper's forehead with long fingers, like pulling out a thorn. Shelves of glass vials with tiny trapped lights line the walls. Cold, clinical, quiet and unsettling — not violent.
```
Salvar: `intro_04_oraculos.png`

### 5. A Grande Chama Branca
```
STYLE GUIDE — "Ecos do Abismo", a 2D dark fantasy metroidvania. This is one still frame of the OPENING STORY, told like a faded memory.
Rendering: stylized hand-painted 2D illustration, painterly brushwork, soft edges, strong readable silhouettes, big simple shapes, atmospheric depth (mist, dust in light). Slightly desaturated, like an old fresco remembered in a dream. No photorealism, no 3D render look, no anime, no clean medieval fantasy.
Base palette: cold greys, faded black, aged off-white, worn gold, mineral brown. Accent for this era: white-gold holy light.
Composition: 1920x1080, 16:9. Keep the main subject inside the central 75% of the image (the edges will be cropped by a slow camera zoom). The bottom fifth of the image is darker and calm (subtitles go there). No text, no letters, no logo, no border, no frame.

A vast white-and-gold cathedral nave with tall banners showing a white LOTUS symbol. On a high altar burns the GREAT WHITE FLAME: a tall, pure white fire with a golden edge, so bright it bleaches the colors around it. Rows of kneeling robed figures, seen from behind, feed it with books, scrolls and small glowing teal lights; the teal turns to white ash as it rises. In the floor before the altar, a huge round seal of white stone with a lotus carving covers a dark crack, with faint teal light trying to leak from under it. Solemn, beautiful and quietly terrible.
```
Salvar: `intro_05_chama_branca.png`

### 6. O Estilhaçamento
```
STYLE GUIDE — "Ecos do Abismo", a 2D dark fantasy metroidvania. This is one still frame of the OPENING STORY, told like a faded memory.
Rendering: stylized hand-painted 2D illustration, painterly brushwork, soft edges, strong readable silhouettes, big simple shapes, atmospheric depth (mist, dust in light). Slightly desaturated, like an old fresco remembered in a dream. No photorealism, no 3D render look, no anime, no clean medieval fantasy.
Base palette: cold greys, faded black, aged off-white, worn gold, mineral brown. Accent: blinding white and fiery orange (#E8642A).
Composition: 1920x1080, 16:9. Keep the main subject inside the central 75% of the image (the edges will be cropped by a slow camera zoom). The bottom fifth of the image is darker and calm (subtitles go there). No text, no letters, no logo, no border, no frame.

The same white-and-gold cathedral (lotus banners) seen from far outside, at night, on a hill. Its roof has exploded: the Great White Flame bursts out of it into the dark sky and SPLITS INTO SIX burning shards of white fire that streak away in six different directions like falling comets, each leaving a trail that turns from white to orange. Below, the land is cracking and small fires start. The sky is torn by the light. Moment of catastrophe frozen in time.
```
Salvar: `intro_06_estilhacamento.png`

### 7. O presente (as Ruínas)
```
STYLE GUIDE — "Ecos do Abismo", a 2D dark fantasy metroidvania. This is one still frame of the OPENING STORY, told like a faded memory.
Rendering: stylized hand-painted 2D illustration, painterly brushwork, soft edges, strong readable silhouettes, big simple shapes, atmospheric depth (mist, dust in light). Slightly desaturated, like an old fresco remembered in a dream. No photorealism, no 3D render look, no anime, no clean medieval fantasy.
Base palette: cold greys, faded black, aged off-white, worn gold, mineral brown. Accent: small touches of spectral teal and one distant orange glow.
Composition: 1920x1080, 16:9. Keep the main subject inside the central 75% of the image (the edges will be cropped by a slow camera zoom). The bottom fifth of the image is darker and calm (subtitles go there). No text, no letters, no logo, no border, no frame.

Using the attached images as reference, paint the present day: a grey, silent valley of colossal ruins. Huge hooded colossus statues half-buried and leaning, broken stairs, torn banners with a faded white lotus hanging from fallen arches. Ash falls like snow. Very far on the horizon, a single orange-white fire burns on a mountain (one of the six shards). Here and there, tiny teal lights wander between the stones. Empty of people. Cold, sad, beautiful.
```
Salvar: `intro_07_presente.png`

### 8. Os Eco-Vagantes
```
STYLE GUIDE — "Ecos do Abismo", a 2D dark fantasy metroidvania. This is one still frame of the OPENING STORY, told like a faded memory.
Rendering: stylized hand-painted 2D illustration, painterly brushwork, soft edges, strong readable silhouettes, big simple shapes, atmospheric depth (mist, dust in light). Slightly desaturated, like an old fresco remembered in a dream. No photorealism, no 3D render look, no anime, no clean medieval fantasy.
Base palette: cold greys, faded black, aged off-white, worn gold, mineral brown. Accent: spectral teal (#3FE0D0) and a little fiery orange from below.
Composition: 1920x1080, 16:9. Keep the main subject inside the central 75% of the image (the edges will be cropped by a slow camera zoom). The bottom fifth of the image is darker and calm (subtitles go there). No text, no letters, no logo, no border, no frame.

Using the attached character sheet as reference for the kind of figure (hooded, ragged cloak, a faint teal rune on the chest, no face visible), paint a deep crack in the ground glowing faint orange from far below. Out of it climb several of these hooded, half-formed figures, made partly of grey ash and teal light, some still dissolving at the edges. They are small in the image, lonely, slow. On a hill in the far distance, the warm lights of a walled village, with its gates shut. A feeling of exile.
```
Salvar: `intro_08_vagantes.png`

### 9. Você
```
STYLE GUIDE — "Ecos do Abismo", a 2D dark fantasy metroidvania. This is one still frame of the OPENING STORY, told like a faded memory.
Rendering: stylized hand-painted 2D illustration, painterly brushwork, soft edges, strong readable silhouettes, big simple shapes, atmospheric depth (mist, dust in light). Slightly desaturated, like an old fresco remembered in a dream. No photorealism, no 3D render look, no anime, no clean medieval fantasy.
Base palette: faded black, cold greys. Accent: one spectral teal (#3FE0D0) light.
Composition: 1920x1080, 16:9. Keep the main subject inside the central 75% of the image (the edges will be cropped by a slow camera zoom). The bottom fifth of the image is darker and calm (subtitles go there). No text, no letters, no logo, no border, no frame.

Almost total darkness inside a narrow vertical shaft of rock. In the center, a SINGLE small ember of spectral teal light rises alone, leaving a soft trail; around it, the faintest ghost of a hooded figure (like the attached character) is only suggested by the glow, not fully drawn. High above, at the top of the image, a thin crack of pale grey daylight. Intimate, lonely, hopeful.
```
Salvar: `intro_09_voce.png`

Quadros 10 e 11 da intro não usam imagem (preto + partículas + texto).

---

## 4. Despertar do Eco-Vagante (sala 0) — tira de 8 quadros

Hoje o jogo usa os quadros da morte **ao contrário** (cinza → brasa → corpo → de joelhos). Esta tira
substitui isso por uma animação própria. Anexe `assets/source/ecovagante_referencia_01.jpg` e
`assets/source/ecovagante_hurt_death_tira.jpg` (para a cinza e o brilho combinarem com a morte).

```
STYLE GUIDE — "Ecos do Abismo", a 2D side-scrolling dark fantasy metroidvania.
Mood: ruin, melancholy, mystery, corrupted spirituality. NOT clean medieval fantasy, NOT cartoonish, NOT anime.
Rendering: stylized hand-painted 2D game art, crisp readable silhouette, soft cel-like shading, subtle texture, clean edges suitable for a game sprite. No photorealism, no 3D render look.
Palette (base): cold greys, faded black, aged off-white, worn gold, dark mineral brown.
Accent: spectral teal (#3FE0D0-ish) for the eyes, chest rune, sword edge and the soul light.
Lighting: neutral, even, from upper left. No dramatic background lighting.
Readability over detail. The silhouette must read clearly at small size in pure side view.

Using the attached character reference sheet (and the death strip for the ash and glow style), create a horizontal sprite strip of 8 frames of the character BEING BORN FROM ASH AND WAKING UP for the first time, pure side view facing RIGHT, same character, scale and colors. This is the reverse journey of his death.
Frame 1: a low mound of grey ash on the ground with a few teal sparks, no body.
Frame 2: the ash rises in a swirl of teal light, a vague hooded shape forming inside the glow.
Frame 3: the body is formed, lying face down on the ground, cloak spread, sword lying beside the right hand, teal light fading off the edges.
Frame 4: pushing up on both hands, head hanging, chest rune flickering on.
Frame 5: on one knee, the right hand grabs the sword and plants its point in the ground.
Frame 6: kneeling, looking at his own left hand (open palm, lifted a little) as if seeing it for the first time.
Frame 7: rising, one hand on the sword hilt, head lifting.
Frame 8: standing upright, sword lowered in the right hand, looking forward (same pose as the idle).
Frames 512x512 each, left to right, no gaps (total 4096x512). Standing character about 400 px tall; the ground line is the same in every frame. Flat solid magenta (#FF00FF) background. No ground shadow, no text, no frame borders.
```
Salvar: `assets/source/ecovagante_despertar_tira.png` (eu recorto e ponho na folha do player).
