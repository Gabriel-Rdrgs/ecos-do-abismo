# Prompts — arte das telas de "Nova habilidade"

Cada habilidade essencial (Dash, e as próximas: Ground Pound etc.) abre a `AbilityGetScreen` com um
**medalhão** no meio da tela (300 × 300 px no jogo). Hoje o do Dash é montado pelo
`tools/art/process_art.py` (`build_ability_art()`) a partir da folha do player. Para trocar por uma
pintura feita à mão pela IA, gere com o prompt abaixo e mande a imagem na conversa: o agente de código
recorta o fundo e salva em `assets/ui/habilidades/habilidade_<id>.png` (512 × 512, fundo transparente).

## Prompt — Dash
```
STYLE GUIDE — "Ecos do Abismo", a 2D dark fantasy metroidvania (ruin, melancholy, corrupted spirituality).
Palette: cold greys, faded black, aged off-white, worn gold; accent: spectral teal (#5FE8DC) for the echo magic.
Painterly, hand-drawn look with clean dark outlines (like the game's colossus statues), readable silhouette.

Draw a circular ability medallion, centered, filling the image: a worn dark stone disc framed by a thick
ring of tarnished gold with small engraved runes. Inside the disc: the Eco-Vagante — a slim hooded
knight-wanderer in dark grey armor and a tattered cloak, glowing teal eyes inside the hood, a thin
spectral teal sword — caught mid-dash to the RIGHT, body leaning forward, cloak whipping back.
Behind him, three fading teal afterimages of the same pose and horizontal teal speed streaks.
Soft teal glow around the figure. No text, no letters.

Background: flat solid magenta (#FF00FF) outside the medallion, no gradient, no shadow on the background.
Square image, 1024 x 1024.
```

## Variação para as próximas habilidades
Troque a parte "caught mid-dash…" pela pose da habilidade (ex.: Ground Pound: "plunging straight down
with the sword pointed below, a shockwave of teal light cracking the stone under him") e mantenha o resto.
