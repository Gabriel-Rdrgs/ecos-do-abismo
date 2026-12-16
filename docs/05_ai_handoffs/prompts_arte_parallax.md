# Prompts de Arte — Fundo em camadas (parallax) das Ruínas Cinzentas

**Status: as 6 camadas geradas e integradas (C0–C4 em 15/12/2026; C1b em 16/12, `ruinas_muito_longe.png`, nó `VeryFar` do `ruin_backdrop.tscn`)** (`build_parallax()` no `process_art.py`). Ajustes no jogo:
a camada de perto (C3) ficou escurecida (50%) e menor, para não competir com as plataformas; a do meio, um pouco escurecida;
da C4 entraram a coluna e a cabeça (a corrente ficou guardada). Névoa e partículas são feitas por código
(não precisam de imagem).

## Como funciona no jogo
O fundo é uma pilha de camadas. Cada uma anda numa velocidade diferente quando a câmera anda:
as de longe quase param, as de perto passam mais rápido. É isso que dá profundidade (o "parallax").

| Camada | Nó em `ruin_backdrop.tscn` | Anda com a câmera | O que tem |
|---|---|---|---|
| C0 Céu | `Sky/Gradient` | não anda (preso na tela) | céu nublado, luz fria |
| C1 Longe | `Far` | 12% | silhuetas de ruínas e colossos no horizonte, apagadas pela névoa |
| (névoa de trás) | `FogBack` | 45% | código (shader de ruído) |
| C2 Meio | `Mid` | 30% | ruínas maiores, mais nítidas, ainda claras |
| C3 Perto | `Near` | 60% | pilares e arcos escuros, só na parte de baixo |
| C4 Frente (opcional) | `ruin_foreground.tscn` | 125% | 2–3 silhuetas quase pretas que passam na frente do jogador |
| **C1b Muito longe** | `VeryFar` (atrás do `Far`) | 5% | penhascos enormes, o brilho laranja do Abismo no horizonte e, num penhasco alto, a torre do Santuário |

### 6 camadas (dev, 16/12)
Regra nova: todo cenário tem **6 camadas**, um prompt por camada (`art_bible.md`). As Ruínas tinham 5; a 6ª é a
**C1b Muito longe**, a mais distante, atrás da C1. No padrão de 6 camadas as Ruínas ficam assim (os arquivos antigos
não mudam de nome): C0 céu = `fundo_c0_ceu` · **C1 muito longe = `fundo_c1b_muito_longe` (nova)** · C2 longe =
`fundo_c1_longe` · C3 meio = `fundo_c2_meio` · C4 perto = `fundo_c3_perto` · C5 frente = `fundo_c4_frente`.

As camadas **se repetem na horizontal** (a sala mais larga tem 3 telas). Por isso a borda da
esquerda precisa emendar com a da direita. A IA nunca acerta isso 100%: o script de arte
(`process_art.py`) mistura as bordas para esconder a costura, mas **peça mesmo assim**.

### Regra de ouro: o fundo não pode competir com o chão
O jogador precisa saber, num relance, o que é plataforma e o que é fundo. Por isso:
- quanto mais longe, **mais clara, mais azulada e menos contrastada** a camada;
- **nada de chão plano e horizontal** nas camadas C2 e C3 que pareça plataforma: entulho torto, inclinado, quebrado;
- C3 e C4 são **escuras e sem detalhe** (quase silhueta), para não parecer que dá para pisar.

## Passo a passo
1. Gere na ordem **C1 → C2 → C3 → C0 → C4**, na **mesma conversa** (para manter estilo e horizonte),
   colando cada bloco inteiro.
2. Anexe como referência de estilo: `assets/source/ruinas_fundo_longe_01.jpg`,
   `assets/source/ruinas_estatua_01.jpg` e `assets/source/ruinas_terreno_01.jpg`.
3. Fundo: **C0 sem fundo** (ela é o céu). **C1 a C4: magenta liso `#FF00FF`** (o script troca por transparente).
4. Tamanho: **1920 × 1080** em todas (se a IA só der quadrado, peça 16:9 de novo).
5. Salve em `assets/source/` com os nomes de cada bloco e me avise: eu recorto, emendo as bordas e ligo no Godot.

---

### C1. Ruínas ao longe (horizonte)
```
STYLE GUIDE — "Ecos do Abismo", a 2D dark fantasy metroidvania (Soulsvania). Theme: ruin, melancholy, mystery, corrupted spirituality. Not clean medieval fantasy.
Rendering: stylized hand-painted 2D illustration, soft painterly shading, clean readable silhouettes. No photorealism, no 3D render look, no pixel art.
Palette: cold greys, faded black, aged off-white, worn gold, mineral brown. Spectral teal (#3FE0D0-ish) only as tiny accents.

Using the attached images as style reference, paint a PARALLAX BACKGROUND LAYER (the farthest one) for a side-scrolling game: a long horizon of ancient ruins seen from the side, very far away — broken temple towers, half-fallen arches, a few colossal hooded statues holding swords, all small and low on the image.
Atmospheric perspective: the whole layer is pale, bluish-grey, low contrast, softly blurred, like seen through mist. No black, no strong shadows.
Composition: the ruins occupy only the lower 55% of the image, with a varied but gentle skyline (some tall towers, mostly low rubble). The bottom 15% is a continuous band of pale rubble that touches both side edges.
SEAMLESS HORIZONTAL TILE: the left edge and the right edge must continue each other exactly (same height of rubble, no object cut at the edges).
Clean hard edges on the silhouettes. No mist or glow touching the background. No ground plane, no characters, no sky.
1920x1080. Flat solid magenta (#FF00FF) background everywhere else (all the sky area is magenta). No text, no border.
```
Salvar: `fundo_c1_longe.png`

### C2. Ruínas do meio
```
STYLE GUIDE — "Ecos do Abismo", a 2D dark fantasy metroidvania (Soulsvania). Theme: ruin, melancholy, mystery, corrupted spirituality.
Rendering: stylized hand-painted 2D illustration, soft painterly shading, clean readable silhouettes. No photorealism, no 3D render look, no pixel art.
Palette: cold greys, faded black, aged off-white, worn gold, mineral brown. Spectral teal only as tiny accents.

Same style and same horizon as the previous image. Paint the MIDDLE PARALLAX LAYER: closer and larger ruins than the far layer — a broken aqueduct with 3-4 arches, a leaning tower, two large fallen colossal statues (one lying on its side, one cut at the waist), broken columns, hanging rusted chains between ruins.
Medium grey with a slight blue tint, a bit more contrast and detail than the far layer but still lighter than the foreground of a game. Soft light from the upper left.
Composition: the ruins rise from the bottom edge and reach at most 70% of the image height, with large gaps between groups of ruins (we need to see the far layer through them). The top 30% is empty.
No flat horizontal surfaces that look like walkable platforms: every top is broken, slanted or jagged.
SEAMLESS HORIZONTAL TILE: left and right edges must continue each other exactly; nothing cut at the edges.
Clean hard edges on the silhouettes, no mist or glow around them. No characters, no sky.
1920x1080. Flat solid magenta (#FF00FF) background everywhere else. No text, no border.
```
Salvar: `fundo_c2_meio.png`

### C3. Ruínas de perto (escuras)
```
STYLE GUIDE — "Ecos do Abismo", a 2D dark fantasy metroidvania (Soulsvania). Theme: ruin, melancholy, corrupted spirituality.
Rendering: stylized hand-painted 2D illustration, clean readable silhouettes. No photorealism, no 3D render look, no pixel art.
Palette: very dark cold greys and faded black, a hint of mineral brown. A few tiny spectral teal cracks glowing faintly.

Same style and horizon. Paint the NEAR PARALLAX LAYER, just behind the playable area: a few large, DARK, almost-silhouette shapes — thick broken pillars, the base of a huge ruined arch, a giant stone hand rising from rubble, a pile of collapsed masonry with rusted chains.
Dark and low detail (only a faint rim of cold light on the upper-left edges), so it never competes with the game's platforms.
Composition: everything sits on the bottom edge and stays in the lower 50% of the image; only 2-3 thin pillars may reach 80% height. Large empty gaps between the shapes (at least half of the width is empty).
No flat horizontal tops that look like platforms: tops are broken and slanted.
SEAMLESS HORIZONTAL TILE: left and right edges must continue each other exactly.
Clean hard edges, no mist, no glow around the shapes. No characters, no sky.
1920x1080. Flat solid magenta (#FF00FF) background everywhere else. No text, no border.
```
Salvar: `fundo_c3_perto.png`

### C0. Céu
```
STYLE GUIDE — "Ecos do Abismo", a 2D dark fantasy metroidvania. Theme: ruin, melancholy, mystery.
Rendering: stylized hand-painted 2D illustration, soft painterly brushwork. No photorealism.
Palette: cold grey-blue, faded slate, a sickly pale off-white glow, no warm colors.

Same style as the previous images. Paint ONLY THE SKY for the background of the game: a heavy overcast sky seen from below, layered soft clouds, a pale diffuse light behind the clouds in the upper left, slightly darker toward the top edge. The lower third is a hazy pale grey-blue (it will be covered by ruins and mist). Very low contrast: it must stay calm behind everything.
SEAMLESS HORIZONTAL TILE if possible.
No ruins, no ground, no birds, no sun disk, no moon, no characters.
1920x1080, filled edge to edge. No text, no border.
```
Salvar: `fundo_c0_ceu.png`

### C4. Frente (opcional)
```
STYLE GUIDE — "Ecos do Abismo", a 2D dark fantasy metroidvania. Theme: ruin, melancholy.
Rendering: stylized hand-painted 2D illustration, clean silhouettes. No photorealism, no pixel art.
Palette: near-black cold grey, a hint of mineral brown; a faint cold rim light only.

Same style. Paint THREE SEPARATE FOREGROUND SILHOUETTES, side by side with wide magenta gaps between them, each one standing on the bottom edge: (1) a thick broken column, (2) a hanging rusted chain coming down from the top edge with a broken stone slab, (3) a jagged pile of rubble with a fallen statue head.
They are VERY close to the camera: almost black, slightly out of focus, simple shapes, little detail.
1920x1080. Flat solid magenta (#FF00FF) background everywhere else. No text, no border.
```
Salvar: `fundo_c4_frente.png`

### C1b. Muito longe (nova, a 6ª camada)
Gere numa conversa nova, anexando `assets/source/fundo_c0_ceu.jpg` e `assets/source/fundo_c1_longe.jpg` (as camadas
que ficam logo atrás e logo na frente dela: mesmo horizonte, mesma luz).
Ela também **mostra antes de alcançar**: lá no alto, a torre do Santuário, para onde o jogador vai depois da sala 9.
```
STYLE GUIDE — "Ecos do Abismo", a 2D dark fantasy metroidvania (Soulsvania). Theme: ruin, melancholy, mystery, corrupted spirituality. Not clean medieval fantasy.
Rendering: stylized hand-painted 2D illustration, soft painterly shading, clean readable silhouettes. No photorealism, no 3D render look, no pixel art.
Palette: very pale cold grey-blue, almost the color of the sky. One accent only: a faint igneous orange glow (the Abyss), very soft.

The two attached images are the sky layer and the far ruins layer of the same background: use the same style, the same light and the same horizon. Paint a NEW PARALLAX LAYER that goes BETWEEN them, the farthest of all: a range of enormous, very distant cliffs and broken mountain walls, as if the ruins lay at the bottom of a gigantic chasm. In one place the horizon dips into a deep cleft, and from inside it rises a faint, soft igneous orange glow (the Abyss), like embers far away. On top of the tallest cliff, tiny, the silhouette of a slender bell tower and a few pale rooftops (a sanctuary high above).
Atmospheric perspective: extremely pale and low contrast, softer and lighter than the far ruins layer; no black, no strong shadows, no detail.
Composition: the cliffs rise from the bottom edge and reach 60-75% of the image height (taller than the far ruins, so they show above them); the sanctuary cliff is the tallest point, at about two thirds of the width; the orange cleft at about one quarter. The bottom 20% is a continuous pale band that touches both side edges.
SEAMLESS HORIZONTAL TILE: the left edge and the right edge must continue each other exactly (same height, nothing cut at the edges).
No ruins in the foreground, no characters, no birds, no sky.
1920x1080. Flat solid magenta (#FF00FF) everywhere else (all the sky area is magenta). No text, no border.
```
Salvar: `fundo_c1b_muito_longe.png`

---

## Assets gratuitos (opcional)
Dá para misturar arte de pacotes gratuitos, desde que a licença permita uso em jogo comercial:
- **CC0** (domínio público): pode usar e modificar sem dar crédito. Ex.: Kenney (kenney.nl), parte do OpenGameArt.
- **CC-BY**: pode usar, mas precisa de **crédito** (anote em `docs/creditos.md`).
- **Evite** "non-commercial" (CC-BY-NC), "não modificar" (ND) e pacotes sem licença escrita.

O ambiente de nuvem `ecos-do-abismo` libera opengameart.org, kenney.nl e itch.io (img.itch.zone) para o agente.
Pacotes baixados vão em `assets/source/terceiros/<nome_do_pacote>/`, junto com o arquivo de licença; as cores são
adaptadas para a paleta das Ruínas antes de entrar no jogo.
