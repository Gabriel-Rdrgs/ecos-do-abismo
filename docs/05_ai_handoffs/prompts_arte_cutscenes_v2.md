# Prompts de arte: cutscenes, 2ª leva (o que se mexe)

As pinturas de hoje ficam. O que falta é **alguma coisa acontecer dentro delas**. Cada imagem daqui é um pedaço que o jogo
move por cima (ou por baixo) da pintura. Sem elas as cutscenes funcionam; cada uma que chegar melhora um momento.
Contexto: `docs/01_game_design/proposta_cutscenes.md`.

**Como usar:** um prompt = uma imagem. **Anexe a pintura indicada** e peça na mesma conversa se der. Salve em
`assets/source/cutscenes/` com o nome indicado e me mande. ⭐ = comece por estas três.

| Feito | Código | O que se mexe | Quadro |
|---|---|---|---|
| ☐ | F1 ⭐ | A catedral antes e depois da explosão (cenário sem fogo) | intro 6 |
| ☐ | F2 ⭐ | O Colosso caindo de joelhos (4 quadros) | visão das Ruínas 5 |
| ☐ | F3 ⭐ | O Eco Perfeito abre os olhos (4 quadros) | visão das Ruínas 3 |
| ☐ | F4 | O braço do Colosso batendo o cinzel (3 quadros) | intro 2 |
| ☐ | F5 | O Vagante andando (6 quadros) | intro 8 |
| ☐ | F6 | A mão do Lapidário trabalhando (3 quadros) | visão das Cavernas 4 |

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

### F5. O Vagante atravessa a cena: `cut_vagante_anda_tira.png`
Anexe `assets/cutscenes/intro/intro_08_vagantes.png`.
```
Using the attached painting, isolate ONLY the standing hooded wanderer on the left (torn cloak, teal rune on the chest), same painting style. Create a horizontal strip of 6 frames: a slow, tired walk cycle to the RIGHT, side view, leaning into the wind, head low, the torn cloak dragging behind and moving with the wind. Frames: contact right leg, weight down, passing, contact left leg, weight down, passing (loops with frame 1).
Exactly 6 frames, each 512x512 (strip total 3072x512), left to right with no gaps and no borders. The figure is about 400 px tall, feet on the SAME ground line 40 px above the bottom edge, centered, same scale. Flat solid magenta (#FF00FF) background. No ground shadow, no text.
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
