# Marta, a Afinadora: falta só a fornalha (23/12/2026)

**Chegaram e estão no jogo (23/12):** a personagem (MT1 a MT4), os ícones (MT5), a forja (MF2 a MF4), a voz (VN9) e os sons (MS1 a MS4).
Quem corta: `python3 tools/art/process_art.py marta`, `tools/audio/build_npc_voices.py marta` e `tools/audio/build_ia_sfx.py`. Os prompts usados
estão no histórico do Git deste arquivo (commit "visual novo nos prompts").

**Falta a MF1.** Enquanto ela não vem, a Praça usa a roda de fogo da Mina: funciona, como se ela a tivesse trazido. Anexe
`assets/source/ecovagante_referencia_01.jpg`, `assets/source/marta/marta_abrigo.jpg` e `assets/source/marta/marta_bigorna.jpg` (a fornalha fica
embaixo desse telhado, atrás dessa bigorna). Salve em `assets/source/marta/marta_fornalha.jpg`.

## MF1. `marta_fornalha` (a peça principal, apagada e acesa)
Fica atrás dela, na Praça. Apagada enquanto a Marta não chega; acesa quando ela se muda. A luz que treme é do jogo.
```
STYLE GUIDE — "Ecos do Abismo", a 2D side-scrolling dark fantasy metroidvania (soulslike).
Match the attached reference of the main character EXACTLY in rendering: dark ink outlines, muted desaturated painterly
colors, textured hand-painted shading with deep shadows, tattered and frayed cloth, worn materials.
Mood: ruin, melancholy, mystery, corrupted spirituality. NOT clean medieval fantasy, NOT cartoonish, NOT anime,
NOT cute, NOT warm saturated colors.
Palette (base): cold ash greys, faded black, desaturated grey-green, aged off-white, worn tarnished gold, dark mineral brown.
Lighting: neutral, even, from upper left. No dramatic background lighting.
Readability over detail. The silhouette must read clearly at small size in pure side view.

THE PLACE — Marta's forge. She mends weapons made of soul-light, so it is a smith's forge seen through a dream: old dark stone,
blackened iron, worn wood. The furnace burns lumps of AMBER instead of coal: a small, deep orange glow, the only warm light in
the picture. The anvil is a block of dull teal crystal, chipped by years of work, set on a heavy tree stump with iron bands.
Weathered, heavy, silent, lived-in. Original design, not copied from any existing game.

Create ONE image (2048x1024) with two versions of the same furnace, side by side, same size and same position in each half:
a squat, wide smith's furnace of dark cracked stone blocks with iron bands, an arched mouth facing the viewer, a short crooked
chimney, and a leather bellows attached to its right side. About one and a half times as tall as a person.
Left half: cold and unlit, grey ash in the mouth. Right half: lit, lumps of glowing amber piled in the mouth, deep orange light
only on the inner edge of the arch and the nearest stones.

Pure side view, no perspective, flat bottom edge so it can stand on a floor. Solid flat magenta background (#FF00FF). No ground, no
shadow on the ground, no people, no text.
```
