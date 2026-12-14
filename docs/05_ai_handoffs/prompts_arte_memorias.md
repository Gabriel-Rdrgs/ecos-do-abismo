# Prompts de Arte — Memórias (magias e relíquias)

A tela de Memórias (GDD 7.5) já funciona com **texto e arte provisória**: a lista não tem ícones,
o coletável no mundo é o redemoinho do despertar da Âncora tingido e a Lança Cristalina é o
Dardo de Eco esticado. Estas artes substituem isso.

Os prompts estão em **inglês**; copie a caixa inteira. Use uma **conversa nova** para cada bloco.
Fundos: **ícones e objetos em magenta liso `#FF00FF`**; **efeitos de luz em preto puro `#000000`**.

## M1. Ícones das memórias (6 ícones numa folha) — FAÇA PRIMEIRO
```
STYLE GUIDE — "Ecos do Abismo", a 2D side-scrolling dark fantasy metroidvania.
Mood: ruin, melancholy, mystery, corrupted spirituality. NOT clean medieval fantasy, NOT cartoonish.
Rendering: stylized hand-painted 2D game art, crisp silhouette, soft cel-like shading, clean edges.
Palette (base): cold greys, faded black, aged off-white, worn gold, dark mineral brown.
Accents: spectral teal (#3FE0D0-ish) for echo/arcane magic, warm amber (#E8963A) only where noted.

Create a sheet of 6 square inventory ICONS in a single row, each on its own 256x256 cell (total 1536x256), each object centered, readable at 48 px:
1. "Echo Dart": a small sharp shard of teal spectral light, like a glowing arrowhead made of soul fragments.
2. "Crystal Lance": a long pale-teal crystal spear tip, faceted, with a cold inner glow.
3. "Hungry Gaze": a cracked stone eye amulet on a worn gold frame, the pupil a tiny teal void.
4. "Colossus Breath": a weathered stone medallion carved with a sleeping giant's face, faint teal mist from its lips.
5. "Amber Heart": a fist-sized heart of warm AMBER resin with old stone fragments trapped inside, glowing softly.
6. "Memory Fragment": a small broken teal crystal shard with thin silver cracks, floating motes around it.
Flat solid magenta (#FF00FF) background in every cell. No text, no borders, no shadows on the background.
```
Salvar: `memorias_icones.png`

## M2. Lança Cristalina — projétil (4 quadros, efeito de luz)
```
STYLE GUIDE — "Ecos do Abismo", a 2D side-scrolling dark fantasy metroidvania.
Rendering: stylized hand-painted 2D game art, soft glow, clean shapes. No photorealism.
Accent: pale spectral TEAL with a white-teal core.

Create a horizontal sprite strip of 4 frames of a flying CRYSTAL LANCE projectile seen from the side, pointing RIGHT, looping.
A long, narrow, faceted crystal spear of cold teal light (about 5 times longer than tall), with a short trail of crystal dust behind it.
Frames vary only the inner shimmer and the trail particles; the lance shape stays the same size and position.
Frames 256x128 each, left to right, no gaps (total 1024x128). Pure black (#000000) background. No text.
```
Salvar: `vfx_lanca_cristalina_tira.png`

## M3. Memória perdida (coletável no mundo, 6 quadros em loop, efeito de luz)
```
STYLE GUIDE — "Ecos do Abismo", a 2D side-scrolling dark fantasy metroidvania.
Rendering: stylized hand-painted 2D game art, soft glow, clean shapes. No photorealism.
Accent: spectral TEAL with a pale white core.

Create a horizontal sprite strip of 6 frames of a LOST MEMORY floating in the air, looping:
a small bright pale core surrounded by thin swirling teal light ribbons and a few motes, slowly rotating and gently pulsing.
Same size and center in every frame. Compact (it is a pickup a bit smaller than a character's head).
Frames 256x256 each, left to right, no gaps (total 1536x256). Pure black (#000000) background. No text.
```
Salvar: `vfx_memoria_perdida_tira.png`
