# Prompts de Arte — Primeira Visão (Ruínas Cinzentas)

Visão que o Eco-Vagante tem depois de vencer o **Guardião das Sombras** (sala 9, "Câmara da Visão").
GDD 2.2 / 3.2: **a falha do Eco Perfeito e o colapso dos Colossos.** **Status: aguardando geração.**

## Como vai ficar no jogo (~20 s, sem texto longo)
A animação é montada no Godot com **camadas separadas** (parallax lento, zoom, brilho, rachaduras
se espalhando, partículas e tremor). Por isso cada imagem é **uma camada**, não uma cena pronta.

| Tempo | O que acontece | Camadas |
|---|---|---|
| 0–4 s | Tela branca-teal some devagar: o vale dos Colossos em harmonia, ecos flutuando | V1 + V2 |
| 4–9 s | Os Colossos erguem as mãos; no centro, o **Eco Perfeito** nasce e cresce, puxando os ecos | V3 (cresce, brilha) |
| 9–13 s | O núcleo racha: linhas de luz se espalham pela tela, tremor, o teal vira laranja-abismo | V4 (revelada aos poucos) |
| 13–18 s | Explosão de luz; os Colossos tombam e viram pedra | V5 sobre V2 (troca com fade) |
| 18–20 s | Escuro; só sobra um eco teal pequeno caindo, que vira o Eco-Vagante acordando | partículas |

Uma frase curta pode aparecer no fim (ex.: *"Eles quiseram uma só memória. Ela não coube no mundo."*) — você decide o texto.

## Passo a passo
1. Gere na ordem V1 → V5, **na mesma conversa** do Gemini (para manter estilo e enquadramento), mas
   colando cada bloco completo.
2. Anexe como referência: `assets/source/ruinas_fundo_longe_01.jpg` e `assets/source/ruinas_estatua_01.jpg`.
3. Fundos: **V1 sem fundo** (é o fundo); **V2, V3 e V5: magenta liso `#FF00FF`**; **V4: preto puro `#000000`** (é luz).
4. Todas em **1920 × 1080** (16:9), com o **mesmo enquadramento**: horizonte na mesma altura,
   o centro da composição no meio da imagem.

---

### V1. O vale antigo (fundo)
```
STYLE GUIDE — "Ecos do Abismo", a 2D dark fantasy metroidvania. This is a CINEMATIC VISION of the distant past.
Rendering: stylized hand-painted 2D illustration, soft painterly shading, clean shapes, slightly dreamlike. No photorealism, no 3D render look.
Palette: pale aged off-white, soft cold greys, worn gold, with spectral teal (#3FE0D0-ish) light. Brighter and calmer than the present-day game, like a faded memory.

Using the attached images as style reference, paint a wide BACKGROUND of a vast ancient valley in the Era of the Colossi, seen from the side, before the ruin: intact colossal stone temples and terraces carved into cliffs, giant stairs, tall arches, soft mist, a pale sky, hundreds of tiny teal echo motes floating peacefully.
The center of the image is a wide open circular stone plaza on the horizon (something important will appear there later) — keep it EMPTY.
No characters, no giants. Horizon at about 60% of the height.
1920x1080. No text, no border.
```
Salvar: `visao_v1_vale.png`

### V2. Os Colossos (camada da frente)
```
STYLE GUIDE — "Ecos do Abismo", a 2D dark fantasy metroidvania. This is a CINEMATIC VISION of the distant past.
Rendering: stylized hand-painted 2D illustration, soft painterly shading, clean readable silhouettes. No photorealism, no 3D render look.
Palette: cold greys, worn gold, aged off-white, spectral teal accents.

Using the attached images as reference (the hooded colossus statue is what they become later), paint a LAYER with FOUR COLOSSAL GIANTS standing in a wide arc around an empty center, seen from the side and slightly from below, two on the left and two on the right, all facing the empty center of the image.
They are alive: tall robed giants with stone-like skin and worn gold ornaments, hoods down, calm solemn faces, arms raised toward the center as if offering something; faint teal light on their hands.
The middle third of the image is EMPTY (the Perfect Echo will appear there).
Their feet are cut by the bottom edge of the image.
1920x1080. Flat solid magenta (#FF00FF) background everywhere else. No text, no border, no ground.
```
Salvar: `visao_v2_colossos.png`

### V3. O Eco Perfeito (núcleo de luz)
```
STYLE GUIDE — "Ecos do Abismo", a 2D dark fantasy metroidvania.
Rendering: stylized hand-painted 2D illustration, soft glow, clean shapes. No photorealism.

Paint ONE object, centered: the PERFECT ECHO — a huge floating heart of crystal and light, made of thousands of tiny swirling teal and white echo fragments spiraling into a bright white core, with thin rings of light orbiting it. It looks beautiful but unstable, slightly too big for itself.
It fills about 40% of the image height, perfectly centered. Nothing else in the image.
1920x1080. Flat solid magenta (#FF00FF) background. No text, no border.
```
Salvar: `visao_v3_eco_perfeito.png`

### V4. A ruptura (rachaduras de luz)
```
STYLE GUIDE — "Ecos do Abismo", a 2D dark fantasy metroidvania.
Rendering: stylized hand-painted 2D glowing lines. No photorealism.

On a PURE BLACK background, paint a web of jagged CRACKS OF LIGHT that start from the exact center of the image and spread outward to all four edges, like glass shattering in the air.
The cracks are bright white in the middle, turning spectral teal and then fiery orange (#E8642A-ish) toward the edges, with small sparks and broken shards along them. The very center is a small blinding white burst.
Only light lines on black: no objects, no figures, no background details.
1920x1080. Pure black (#000000) background. No text, no border.
```
Salvar: `visao_v4_ruptura.png`

### V5. Os Colossos caídos
```
STYLE GUIDE — "Ecos do Abismo", a 2D dark fantasy metroidvania. This is a CINEMATIC VISION.
Rendering: stylized hand-painted 2D illustration, soft painterly shading, clean readable silhouettes. No photorealism.
Palette: cold dark greys, faded black, a little fiery orange light from behind, dust.

Using the giants layer (V2) and the attached hooded statue as reference, paint the SAME FOUR GIANTS in the same positions, but turning to STONE as they collapse: kneeling or falling backward, arms broken off, cracks glowing faint orange, hoods pulled over their faces like the attached statue, pieces crumbling into dust.
The middle third of the image is EMPTY.
Their feet/bodies are cut by the bottom edge of the image, exactly like in V2.
1920x1080. Flat solid magenta (#FF00FF) background everywhere else. No text, no border, no ground.
```
Salvar: `visao_v5_colossos_caidos.png`

---

## Frases de correção
- "Keep exactly the same framing and positions as the previous image."
- "Leave the center of the image empty."
- "Make the background a single flat #FF00FF magenta, with no gradient, glow or shadow."
- "Less detail, clearer silhouettes: it must read in a few seconds."
