# Prompts de arte: cutscenes, 2ª leva (o que se mexe)

As pinturas de hoje ficam. O que falta é **alguma coisa acontecer dentro delas**. Cada imagem daqui é um pedaço que o jogo
move por cima (ou por baixo) da pintura. Sem elas as cutscenes funcionam; cada uma que chegar melhora um momento.
Contexto: `docs/01_game_design/proposta_cutscenes.md`.

> **Mudança de rumo (22/12):** a abertura agora segue `proposta_abertura_sem_texto.md`. **V1 a V4 chegaram e estão no teste (22/12); a parte A é o plano B.** As imagens F1–F10,
> abaixo, ficam suspensas até o dev decidir.

## Parte V: os mesmos gestos, com gerador de vídeo (tente esta primeiro)
O gerador anima **a partir da nossa pintura**. Se der certo, a parte A (imagens passo a passo) não é necessária.

**Como fazer, no Google Flow** (o site de vídeo do Google, com a mesma conta do Gemini):
1. Escolha criar vídeo a partir de imagem e envie a imagem de partida como **primeiro quadro**.
2. Formato 16:9, a melhor qualidade que o plano permitir, 8 segundos (6 também serve).
3. No menu da foto do perfil, veja se dá para desligar **"Visible watermarking"**. Marca visível não serve para o jogo.
4. Gere 2 a 4 versões e mande todas. Baixe o arquivo original (mp4), sem regravar a tela.

O Kling faz o mesmo, mas a versão grátis traz marca d'água e não permite uso comercial.
O que descartar: rosto que muda, traço que vira foto, câmera que anda, objeto novo na cena. O som do vídeo não é usado.
As imagens de partida são claras de propósito; o jogo escurece depois.

| # | Imagem de partida (`assets/source/cutscenes/video/`) | Entregue como |
|---|---|---|
| V2 ⭐ | `v2_rosto.jpg` | `v2_rosto.mp4` |
| V3 | `v3_estatua.jpg` | `v3_estatua.mp4` |
| V4 | `v4_vagante.jpg` | `v4_vagante.mp4` |
| V1 | `v1_palma.jpg` | `v1_palma.mp4` |
| V5 ⭐ (novo) | `v5_ritual.jpg` | `v5_ritual.mp4` |
| V6 ⭐ (novo) | `v6_queda.jpg` (primeiro) e `v6_queda_fim.jpg` (último) | `v6_queda.mp4` |

**V2, o Colosso fecha os olhos (8 segundos):**
```
Animate this 2D painting. Locked camera, no zoom, no cuts. The old stone giant slowly breathes in; his shoulders rise slightly. Then, very slowly, his eyelids close and his head bows a little, heavy with grief. A faint dust of stone falls from the crack in his shoulder. Nothing else moves. The mallet stays still. Keep the exact hand-painted 2D look, the dark outlines, the colors and his face unchanged. Slow, solemn, minimal movement. No new objects, no text, no speech. 8 seconds.
```

**V3, a estátua sob a cinza (8 segundos):**
```
Animate this 2D painting. Locked camera, no zoom, no cuts. The hooded figure is a stone statue and does NOT move at all: body, hands and sword perfectly still. Only the air is alive: grey ash drifts down slowly, thin mist passes behind him, the torn banner on the left sways gently, and a trickle of dust runs down from the broken shoulder. Keep the exact hand-painted 2D look, the dark outlines and the colors unchanged. No face appears inside the hood. No new objects, no text. 8 seconds.
```

**V4, o Vagante no vento (8 segundos):**
```
Animate this 2D painting. Locked camera, no zoom, no cuts. The standing hooded wanderer stays in place while his torn cloak and robe ripple slowly in the wind, trailing to the left. The teal rune on his chest glows and dims like a slow heartbeat. Near the end he raises his head slightly toward the horizon. The figures on the ground barely move. Mist drifts low over the rock. No face appears inside the hood. Keep the exact hand-painted 2D look, the dark outlines and the colors unchanged. No new objects, no text. 8 seconds.
```

**V1, a mão recolhe a luz (8 segundos):**
```
Animate this 2D painting. Locked camera, no zoom, no cuts. The giant stone hand very slowly curls its fingers inward, gently, as if cradling something fragile. Tiny flakes of stone fall from the cracks in the skin as it moves. The glowing sphere in the corner only pulses softly. The hand keeps exactly five fingers and its shape. Keep the exact hand-painted 2D look, the dark outlines and the colors unchanged. No new objects, no text. 8 seconds.
```

**V5, todos dão a sua luz ao coração (8 segundos):**
```
Animate this 2D painting. Locked camera, no zoom, no cuts. Four stone giants stand around a floating crystal heart in the night. Very slowly, each giant raises the open hand a little higher toward the heart, and a thin stream of soft teal light leaves each palm and flows into it. The heart pulses gently, like a slow heartbeat, a little brighter each time. Robes move faintly, low mist drifts through the valley. Their bodies stay in place and their stone faces stay calm and sad. Keep the exact hand-painted 2D look, the dark outlines, the colors, the faces and the number of giants unchanged. Slow, solemn, ceremonial. No new objects, no text, no speech. 8 seconds.
```

**V6, os Colossos se desfazem (8 segundos), com primeiro e último quadro:** `v6_queda.jpg` → `v6_queda_fim.jpg` (ideia do dev).
```
Animate this 2D painting from the first frame to the last frame as one continuous shot. Locked camera, no zoom, no cuts, no dissolve. The blinding light in the center holds for a moment, then slowly dies down and the glowing cracks in the sky fade away. As the light leaves, the four stone giants break: their hands crack and crumble into falling stone and dust, orange fissures spread across their bodies, their hoods slide forward and deep shadow swallows their faces. The two smaller giants sink down under their own weight. Dust rises around their feet, and at the end everything is still. Keep the exact hand-painted 2D look, the dark outlines and the same four giants in the same places. Heavy, tragic, slow. No explosion, no new objects, no blood, no text, no speech. 8 seconds.
```

---

## Parte R: a visão das Ruínas, "a corrida do Veloz" (aprovada pelo dev, 22/12)
História e planos em `docs/01_game_design/proposta_visao_ruinas.md`. Imagens montadas por `tools/cutscene/build_veloz.py`, em
`assets/source/cutscenes/video/`. **Passo 1:** gerar as duas imagens. **Passo 2:** gerar os quatro vídeos (16:9, 8 s).

### Passo 1: imagens (anexar `r_ref_colosso.jpg` e `v6_queda.jpg` nas duas)
**R1, de costas para a luz** → salvar como `r1_costas.png`
```
Using the attached images as the exact reference for the character, costume and art style: a 16:9 hand-painted 2D illustration with dark ink outlines. One single stone giant in the foreground, seen from behind, from the waist up, slightly left of center: long pale stone hair, cracked stone pauldrons, heavy layered robe with worn gold trim. Far ahead of him, deep in a dark valley of ruined temples, a blinding white-gold burst of light with thin teal and orange cracks spreading in the sky, much smaller than him. He is almost a silhouette, only the edges of his hair, shoulders and robe are lit by the burst. In his lowered right hand, a tiny soft teal light. Cold greys, faded black, aged off-white, worn gold, one teal accent. Melancholic, huge, silent. No other characters, no weapon, no text, no border. 16:9.
```

**R2, os pés** → salvar como `r2_pes.png`
```
Using the attached images as the exact reference for the costume, stone skin and art style: a 16:9 hand-painted 2D illustration with dark ink outlines. Very low camera at ground level, side view. Only the lower legs and bare stone feet of one running giant are visible, moving to the right, the torn hem of a heavy stone-grey robe with worn gold trim swinging back. One foot is planted on cracked flagstones, the other is lifted behind. Right behind him, on the left, the ground is breaking apart and falling into a black abyss with a faint orange glow far below. Dust, dark night, cold light from the left. Cold greys, faded black, aged off-white, worn gold. Heavy, desperate. No face, no other characters, no text, no border. 16:9.
```

### Passo 2: vídeos
| Vídeo | Primeiro quadro | Último quadro | Salvar como |
|---|---|---|---|
| R1 | `r1_costas.png` (a que você gerou) | não | `r1_costas.mp4` |
| R2 | `r2_pes.png` (a que você gerou) | não | `r2_pes.mp4` |
| R3 | `r3_punho.jpg` | não | `r3_punho.mp4` |
| R4 | `r4_palma.jpg` | `r4_palma_fim.jpg` | `r4_palma.mp4` |

**R1, ele vira as costas para a luz (8 segundos):**
```
Animate this 2D painting. Locked camera, no zoom, no cuts. The stone giant stands still for a moment, watching the distant burst of light. He looks down at the tiny teal light in his hand, slowly closes his stone fingers around it, then turns his shoulders away from the burst and starts to leave toward the right side of the frame. His hair and robe move in a strong hot wind coming from the light. Keep the exact hand-painted 2D look, the dark outlines and the costume unchanged. Heavy, sad, decided. No new characters, no text, no speech. 8 seconds.
```

**R2, a corrida (8 segundos):**
```
Animate this 2D painting. The camera travels sideways with the feet at the same speed, always at ground level, no cuts. The giant runs to the right with very heavy, slow, powerful strides. Each stone foot slams down on the flagstones, the ground cracks under it, and right after he leaves, that piece of ground breaks and falls into the black abyss behind him. Dust jumps at every step, the torn robe whips back. The collapse gets closer and closer to his heels but never reaches him. Keep the exact hand-painted 2D look and the dark outlines. No face visible, no new characters, no text, no speech. 8 seconds.
```

**R3, o punho contra o peito (8 segundos):**
```
Animate this 2D painting. Locked camera with a slight heavy running shake, no zoom, no cuts. The stone giant slowly closes the fingers of the hand on his chest around the small teal light and presses the fist against his heart, protecting it. Thin beams of teal light leak between the stone fingers. Dark cracks climb slowly from the wrist up the forearm and across the robe, small chips of stone fall. His chest rises and falls with deep, tired breaths. The other arm drops out of frame. Keep the exact hand-painted 2D look, the dark outlines and the costume unchanged. No face shown, no text, no speech. 8 seconds.
```

**R4, a mão pequena pega a luz (8 segundos), com primeiro e último quadro:**
```
Animate this 2D painting from the first frame to the last frame as one continuous shot. Locked camera, no zoom, no cuts, no dissolve. The giant stone hand is completely still, it is a statue. The small teal light rests on its palm, breathing softly. After two seconds, a tiny human-sized arm in a dark worn leather glove and a torn grey sleeve enters slowly from the right side, much smaller than the stone fingers. It hesitates, gently picks up the light, and withdraws the same way, taking the light with it. The teal glow leaves the stone hand, which stays empty and dark. Keep the exact hand-painted 2D look and the dark outlines. The stone hand never moves. No face, no other characters, no text, no speech. 8 seconds.
```

---

## Parte C: a visão das Cavernas, "a última lição" (aprovada pelo dev, 22/12)
História e planos em `docs/01_game_design/proposta_visao_cavernas.md`. Imagens montadas por `tools/cutscene/build_licao.py`, em
`assets/source/cutscenes/video/`. **Passo 1:** gerar as duas imagens. **Passo 2:** gerar os seis vídeos (16:9, 8 s).
Uma ação só em cada vídeo. Se aparecerem raios ou brilhos exagerados, não precisa refazer: isso sai no tratamento. Refaça se **a mão
mudar de forma, ganhar dedos ou atravessar um objeto**.

### Passo 1: imagens
**C1, a lição** (anexar `c_ref_bancada.jpg` e `c_ref_laminas.jpg`) → salvar como `c1_licao.png`
```
Using the first attached image as the exact reference for the art style, the old man's wrapped hands and the workbench, and the second attached image as the exact reference for the two short crystal blades: a 16:9 hand-painted 2D illustration with dark ink outlines. Close-up of a dark wooden workbench, seen from the front and slightly above, only hands and forearms visible. In the center, one raw teal crystal held in a small iron stand, the only light in the scene. A young woman's two slender bare hands with rolled-up plain grey sleeves come from the bottom of the frame, each hand holding one of the short crystal blades by its brown leather handle, the blades touching the crystal. One old, thin, wrinkled hand with cloth wraps around the wrist comes from the left and rests lightly on her right wrist, guiding it. Everything else is almost black. Cold greys, faded black, aged off-white, mineral brown, one teal accent. Intimate, quiet, tender. No faces, no other objects, no text, no border. 16:9.
```

**C2, as mãos que esqueceram** (anexar só a `c1_licao.png` que você gerou) → salvar como `c2_esqueceu.png`
```
Edit the attached image. Keep the same framing, the same camera, the same workbench, the same young woman's hands and sleeves, the same art style and darkness. Changes: the old hand is gone. The crystal is gone and the iron stand is empty. The two short crystal blades now lie flat on the wooden bench, side by side, not glowing. The young woman's two hands are empty, open, palms half turned up, hovering just above the blades, hesitant. The light is now a weak cold grey light from above. No faces, no new objects, no text. 16:9.
```

### Passo 2: vídeos
| Vídeo | Primeiro quadro | Último quadro | Salvar como |
|---|---|---|---|
| C1 | `c1_licao.png` (a que você gerou) | não | `c1_licao.mp4` |
| C2 | `c2_esqueceu.png` (a que você gerou) | não | `c2_esqueceu.mp4` |
| C3 | `c3_prateleira.jpg` | não | `c3_prateleira.mp4` |
| C4 | `c4_lapidario.jpg` | não | `c4_lapidario.mp4` |
| C5 | `c5_mao.jpg` | não | `c5_mao.mp4` |
| C6 | `c6_riscos.jpg` | não | `c6_riscos.mp4` |

**C1, a mão velha se recolhe (8 segundos):**
```
Animate this 2D painting. Locked camera, no zoom, no cuts. The old hand gently tilts the young woman's right wrist, correcting its angle, then slowly lets go and withdraws out of the frame to the left. The young hands stay and keep carving the crystal alone with small, slow, precise strokes. The crystal does not move and keeps its shape. Keep the exact hand-painted 2D look, the dark outlines and the darkness. Calm and tender. No faces, no sparks, no light rays, no text, no speech. 8 seconds.
```

**C2, a lâmina cai (8 segundos):**
```
Animate this 2D painting. Locked camera, no zoom, no cuts. The young woman's right hand slowly lowers and tries to pick up one of the blades by its handle. Her fingers close around it awkwardly, as if she had never held one. She lifts it a little, her hand trembles, and the blade slips from her fingers and falls back onto the wooden bench. Her empty hand stays open in the air, still. Keep the exact hand-painted 2D look, the dark outlines and the darkness. Slow, silent, sad. No faces, no magic, no light effects, no blood, no text, no speech. 8 seconds.
```

**C3, mais um cristal na prateleira (8 segundos):**
```
Animate this 2D painting. Locked camera, no zoom, no cuts. The gloved hand slowly places the glowing crystal upright on the wooden shelf, in the empty space beside the other crystals, lets go of it carefully, and withdraws out of the frame to the right. The glowing crystal stays on the shelf, standing still, softly lit. All the other crystals stay dark and do not move. Keep the exact hand-painted 2D look, the dark outlines and the darkness. Slow and solemn. No light rays, no new objects, no text, no speech. 8 seconds.
```

**C4, a mão procura quem não está (8 segundos):**
```
Animate this 2D painting. Locked camera, no zoom, no cuts. The old man stops carving. Without looking up, he slowly stretches his left hand to the right, over the table, into the empty dark space beside him, as if to gently guide the wrist of someone sitting there. His fingers close on nothing. He holds still for a moment, then slowly brings the hand back to the crystal. Keep the exact hand-painted 2D look, the dark outlines and the darkness. Keep his face, hood and the crystals on his shoulders unchanged. Lonely, restrained, slow. No other person appears, no light rays, no text, no speech. 8 seconds.
```

**C5, a mão rasga a rocha (8 segundos):**
```
Animate this 2D painting. Locked camera, no zoom, no cuts. The giant crystal hand slowly curls its fingers and digs the fingertips into the rock wall. Then, with great strength, it drags down toward the lower left, tearing deep parallel gouges in the rock. Stone chips and dust fall. The hand never lets go of the wall. The hand keeps exactly four fingers and one thumb, made of hard faceted crystal. Keep the exact hand-painted 2D look, the dark outlines and the darkness. Heavy, slow, desperate. No light rays, no explosion, no text, no speech. 8 seconds.
```

**C6, a luva encosta nos riscos (8 segundos):**
```
Animate this 2D painting. Locked camera, no zoom, no cuts. Three glowing teal claw marks in a dark rock wall, completely still. After two seconds, one human arm in a dark worn leather glove and a torn grey sleeve enters slowly from the right side. The open gloved hand gently rests on the middle claw mark and stays there. Slowly, the teal light of the three marks fades until they are dark. Keep the exact hand-painted 2D look, the dark outlines and the darkness. Quiet, reverent. The marks keep their shape. No face, no other characters, no light rays, no text, no speech. 8 seconds.
```

---

## Parte A: os três gestos da abertura
São **edições** da mesma pintura, para o jogo dissolver uma na outra. Se a pose ou o enquadramento mudar entre elas, o truque aparece:
peça sempre a partir da imagem anterior. Entregue em `assets/source/cutscenes/`.

### A1. O Colosso fecha os olhos: `abertura_rosto_1.png`, `_2.png`, `_3.png`
Anexe `assets/cutscenes/intro/intro_02_colossos.png`.
```
Using the kneeling bearded stone giant in the foreground of the attached painting, paint an extreme close-up of his face in three-quarter view, same face, same beard, same gold-trimmed collar, same painting style. The face fills most of the frame. Almost complete darkness, muted cold greys; the only light is a soft teal glow coming from below, as if he held a tiny light in his palm out of frame. His eyes are open, looking down at the light, with deep tenderness and sorrow. Fine cracks run through the stone skin. 16:9, 2688x1512. No text, no border.
```
Depois, anexando a imagem que saiu:
```
Edit the attached image. Keep EVERYTHING pixel-aligned and identical: same framing, same face, same light, same cracks. Change ONLY the eyelids: they are now half closed.
```
E mais uma vez, anexando a segunda:
```
Edit the attached image. Keep EVERYTHING pixel-aligned and identical: same framing, same face, same light, same cracks. Change ONLY the eyelids: they are now fully closed, and a single thin line of teal light runs down from the closed eye along a crack in the stone.
```

### A2. A mão que se fecha na cinza: `abertura_mao_1.png`, `_2.png`, `_3.png`
Anexe `assets/sprites/player/ecovagante_sheet.png` (só para a manopla e as cores).
```
Extreme close-up, side view at ground level: an open armored hand lying lifeless, palm down, half buried in a bed of fine grey ash. Dark worn grey plate gauntlet with torn dark cloth at the wrist, faint teal cracks of light between the plates, matching the attached character. Almost complete darkness, muted cold greys, a few specks of ash in the air. Painterly 2D style, dark outlines, melancholic. Empty dark space on the upper half. 16:9, 2688x1512. No text, no border.
```
Depois, anexando a imagem que saiu:
```
Edit the attached image. Keep EVERYTHING pixel-aligned and identical: same framing, same hand position, same ash, same darkness. Change ONLY the fingers and the glow: the fingertips now dig slightly into the ash, and the teal light between the plates is a little brighter.
```
E mais uma vez, anexando a segunda:
```
Edit the attached image. Keep EVERYTHING pixel-aligned and identical: same framing, same wrist position, same darkness. Change ONLY the fingers and the glow: the hand is now closed into a tight fist gripping the ash, ash spilling between the fingers, the teal light between the plates bright.
```

### A3. A tampa de lótus (só se o Conclave entrar na abertura): `abertura_tampa.png`
Anexe `assets/cutscenes/intro/intro_05_chama_branca.png` (só pelo símbolo do chão).
```
Top-down view of a colossal round white-and-gold stone lid carved with a lotus flower, matching the lotus seal on the floor of the attached painting, isolated, perfectly centered, seen exactly from above. A few hairline cracks. Muted, worn, melancholic painterly 2D style with dark outlines. Flat solid magenta (#FF00FF) background. 2048x2048. No text, no shadow, no border.
```

---

## Parte F (suspensa): cenas animadas da intro antiga

**Como funciona uma cena animada (22/12):** igual aos inimigos. O **cenário** vem vazio, sem ninguém, e cada **personagem**
vem numa tira de quadros em fundo magenta. O jogo junta: anda a câmera, toca os quadros, troca peças no tempo do som.
A primeira já está pronta só com arte que o jogo tinha: intro, quadro 8, o Vagante atravessando a Vila enquanto as casas se
fecham. As outras precisam dos pares abaixo.

| Cena | Cenário vazio | Quem se mexe | O que acontece |
|---|---|---|---|
| Intro 2, os Colossos cavam | F7 | F4 | o martelo desce junto com cada batida que já soa |
| Intro 4, os Oráculos | F9 | F10 | a mão puxa o fio de lembrança até ele se soltar |
| Intro 6, a Chama se parte | F1 | (a pintura de hoje) | a catedral inteira, o silêncio, o clarão |
| Visão das Ruínas, os Colossos caem | (já temos) | F2, F3 | o Coração abre os olhos; o gigante cai de joelhos |
| Visão das Cavernas, o Lapidário | F8 | F6 | ele não para de cortar |

**Como usar:** um prompt = uma imagem. **Anexe a pintura indicada** e peça na mesma conversa se der. Salve em
`assets/source/cutscenes/` com o nome indicado e me mande. ⭐ = comece por estas quatro.

| Feito | Código | O que se mexe | Quadro |
|---|---|---|---|
| ☐ | F1 ⭐ | A catedral antes e depois da explosão (cenário sem fogo) | intro 6 |
| ☐ | F2 ⭐ | O Colosso caindo de joelhos (4 quadros) | visão das Ruínas 5 |
| ☐ | F3 ⭐ | O Eco Perfeito abre os olhos (4 quadros) | visão das Ruínas 3 |
| ☐ | F4 | O braço do Colosso batendo o cinzel (3 quadros) | intro 2 |
| ✔ | F5 | O Vagante andando: **não precisa mais**, a cena usa o Vagante Partido e a Vila do jogo | intro 8 |
| ☐ | F6 | A mão do Lapidário trabalhando (3 quadros) | visão das Cavernas 4 |
| ☐ | F7 ⭐ | Cenário vazio dos Colossos (par do F4) | intro 2 |
| ☐ | F8 | Cenário vazio do Lapidário (par do F6) | visão das Cavernas 4 |
| ☐ | F9 | Cenário vazio dos Oráculos (par do F10) | intro 4 |
| ☐ | F10 | O Oráculo puxa a lembrança (4 quadros) | intro 4 |

---

### F1. A catedral sem a explosão ⭐: `cut_catedral_noite.png`
Anexe `assets/cutscenes/intro/intro_06_estilhacamento.png`. O jogo mostra esta primeiro, em silêncio; no clarão entra a pintura
de hoje, e os seis fragmentos caem.
```
Edit the attached painting. Keep EXACTLY the same composition, camera, cathedral, cliff, hills, sky and painting style, pixel-aligned with the original, but REMOVE the explosion and all the flying fire trails and all the small fires on the ground: the cathedral is intact and dark, at night, before the disaster. Only its tall windows glow with an intense, unstable white-gold light from inside, too bright, leaking through the cracks of the roof; the clouds right above it are faintly lit from below. Ominous calm. Same size and aspect ratio as the original (16:9). No text, no border.
```

### F2. O Colosso cai de joelhos ⭐: `cut_colosso_queda_tira.png`
Anexe `assets/cutscenes/visao/visao_v2_colossos.png` e `assets/cutscenes/visao/visao_v5_colossos_caidos.png`.
```
Rendering: stylized hand-painted 2D illustration, painterly brushwork, strong readable silhouettes, desaturated like an old fresco. No photorealism, no 3D render look, no anime.
THE CHARACTER: the LARGEST Colossus on the LEFT of the attached images: a giant made of grey stone in a heavy layered mantle with worn gold trim. In the first image he is alive, in the second he is broken and hooded.
Create a horizontal strip of 4 frames showing this ONE giant dying, full body, three-quarter view facing right:
Frame 1: standing as in the first image, but his head thrown back and thin glowing teal cracks opening across the chest.
Frame 2: knees bending, one hand on the chest, the cracks turned orange, pieces of stone breaking from the shoulder.
Frame 3: on his knees, head falling forward, hood sliding over the face, stone dust rising.
Frame 4: on his knees, completely still and dark, no light left in the cracks, the face lost in the shadow of the hood.
Exactly 4 frames, each 768x1024 (strip total 3072x1024), left to right with no gaps and no borders. Same scale in every frame, the base on the SAME ground line 20 px above the bottom edge, horizontally centered, nothing crossing the edge of a frame. Flat solid magenta (#FF00FF) background. No text.
```

### F3. O Eco Perfeito abre os olhos ⭐: `cut_eco_perfeito_olhos_tira.png`
Anexe `assets/cutscenes/visao/visao_v3_eco_perfeito.png`.
```
Rendering: stylized hand-painted 2D illustration, painterly brushwork, strong readable shapes. No photorealism, no 3D render look, no anime.
Using the attached crystal heart of teal light (same object, same size, same angle), create a horizontal strip of 4 frames in which it wakes up and becomes something terrible:
Frame 1: the heart as in the attached image, calm.
Frame 2: a vertical slit of white light opens in its center, like an eyelid about to lift; faint sleeping faces barely visible inside the crystal.
Frame 3: ONE great eye of white light wide open in the center, many smaller half-open eyes across the facets, the faces inside with their mouths starting to open.
Frame 4: every eye open and every mouth screaming, cracks splitting the crystal, orange light bursting from inside.
Unsettling and sad, no blood, no gore. Exactly 4 frames, each 768x768 (strip total 3072x768), left to right with no gaps and no borders. Same scale, centered, nothing crossing the edge of a frame. Flat solid magenta (#FF00FF) background. No text.
```

### F4. O braço que bate o cinzel: `cut_colosso_cinzel_tira.png`
Anexe `assets/cutscenes/intro/intro_02_colossos.png`.
```
Using the attached painting, isolate ONLY the kneeling bearded Colossus in the foreground on the left (the whole figure with mantle, hammer and chisel), same angle, same size relation, same painting style. Create a horizontal strip of 3 frames of him carving the stone step:
Frame 1: the hammer raised beside his head, the chisel set on the stone.
Frame 2: the hammer halfway down, shoulders moving with it.
Frame 3: the hammer striking the head of the chisel, body leaning into the blow, head bowed.
The body, the knees and the chisel hand stay in EXACTLY the same place in the three frames; only the hammer arm, the shoulder and the head move. Do not paint the rock or the stairs. Exactly 3 frames, each 1024x1024 (strip total 3072x1024), left to right with no gaps and no borders, nothing crossing the edge of a frame. Flat solid magenta (#FF00FF) background. No text.
```

### F6. A mão que não para: `cut_lapidario_mao_tira.png`
Anexe `assets/cutscenes/visao/visao_cavernas_4_o_que_nao_para.jpg`.
```
Using the attached painting, isolate ONLY the hooded crystal-cutter from the waist up, with both arms, the thin tool and the glowing teal crystal between his hands (no table, no background), same angle and painting style. Create a horizontal strip of 3 frames:
Frame 1: exactly as in the painting, the tool touching the crystal.
Frame 2: the tool pulled back a few centimeters, the head slightly tilted.
Frame 3: the tool pressing the crystal again, the head lower, the crystals on his back a little larger and brighter.
Only the hand with the tool, the head and the crystals on the back change; the rest stays in EXACTLY the same place. Exactly 3 frames, each 1024x1024 (strip total 3072x1024), left to right with no gaps and no borders, nothing crossing the edge of a frame except the waist, cut flat at the bottom. Flat solid magenta (#FF00FF) background. No text.
```

### F7. Cenário dos Colossos, vazio ⭐: `cut_colossos_cenario.png`
Anexe `assets/cutscenes/intro/intro_02_colossos.png`.
```
Edit the attached painting. Keep EXACTLY the same composition, camera, cliffs, stairs, light, mist, the two distant giants and the painting style, pixel-aligned with the original, but REMOVE the large kneeling bearded giant in the foreground on the left, together with his mantle, hammer and chisel. Paint the rock wall, the ledge and the carved stone steps that were hidden behind him, continuing naturally. Nobody in the foreground. Same size and aspect ratio as the original (16:9). No text, no border.
```

### F8. Oficina do Lapidário, vazia: `cut_lapidario_cenario.png`
Anexe `assets/cutscenes/visao/visao_cavernas_4_o_que_nao_para.jpg`.
```
Edit the attached painting. Keep EXACTLY the same composition, camera, cave, wooden beams, crystals, table, tools and painting style, pixel-aligned with the original, but REMOVE the hooded crystal-cutter and the glowing crystal in his hands. Paint what was hidden behind him: the back of the cave workshop and the full empty edge of the table. The room is empty, the tools still on the table, a faint teal glow left where he worked. Same size and aspect ratio as the original (16:9). No text, no border.
```

### F9. Sala dos Oráculos, vazia: `cut_oraculos_cenario.png`
Anexe `assets/cutscenes/intro/intro_04_oraculos.png`.
```
Edit the attached painting. Keep EXACTLY the same composition, camera, stairs, shelves, crystals, blue light and painting style, pixel-aligned with the original. Keep the stone table with the sleeping person and the two standing robed figures on the right, but REMOVE the masked oracle who leans over the sleeper on the left, and the thread of light. Paint the background that was hidden behind that figure. Same size and aspect ratio as the original (16:9). No text, no border.
```

### F10. O Oráculo puxa a lembrança: `cut_oraculo_fio_tira.png`
Anexe `assets/cutscenes/intro/intro_04_oraculos.png`.
```
Using the attached painting, isolate ONLY the masked robed oracle who leans over the sleeper on the left (no table, no sleeper, no background), same angle, same proportions and same painting style. Create a horizontal strip of 4 frames of the oracle drawing a memory out of the sleeper's head:
Frame 1: leaning forward, both hands low, two fingers pinching the start of a thin pale-blue thread of light.
Frame 2: the hands rising, the thread stretching upward from below the frame.
Frame 3: arms high, the thread long and taut, the mask tilted as if listening.
Frame 4: the thread snapped, its loose end curling around the raised hand, the other hand calmly lowered.
The feet and the hem of the robe stay in EXACTLY the same place in the four frames. Exactly 4 frames, each 768x1024 (strip total 3072x1024), left to right with no gaps and no borders, same scale, nothing crossing the edge of a frame. Flat solid magenta (#FF00FF) background. No text.
```
