# O que falta gerar (22/12/2026)

**Pendentes:** as figuras das Três Batidas (B1 e B2) e o som da batida (C20); hoje são provisórios e a quest funciona.
Os prompts estão logo abaixo. **Opcional, o E5:** o ícone dos Últimos Ecos. Hoje o ícone é a figura ajoelhada (E1) reduzida, e funciona.
Salve em `assets/source/ultimos_ecos/` com o nome indicado e me avise.

## B1. Vagante perdido, de joelhos batendo — `assets/source/vagantes/vagante_perdido_tira.png`
Um só desenho com 4 quadros lado a lado. Ele é **vivo**: pano e pele, sem brilho teal (o teal é dos Últimos Ecos).
```
2D game character sprite strip, 4 frames side by side in one row, equal spacing, same character, same scale, feet on the same ground line, strict side view facing right. A frightened living wanderer, adult, slim, wearing a worn hooded cloak of undyed wool in faded brown and aged off-white, patched at the elbows, bare feet wrapped in cloth strips, a small square cloth patch sewn on the chest (blank, no number, no letters). Face mostly in shadow under the hood. Frame 1: kneeling close to a wall on the right, one fist raised to knock. Frame 2: same pose, fist touching the wall position, head leaning to listen. Frame 3: still kneeling, turning the head and looking up, surprised, fist lowered. Frame 4: standing, a little hunched, one hand holding the cloak closed. Do not draw the wall. Hand-painted dark fantasy style, clean dark outline, clear silhouette, muted cold greys, mineral brown, aged off-white. No teal, no glow, no magic, no weapon, no text. Solid flat magenta background (#FF00FF).
```

## B2. Os que já chegaram ao Santuário — `assets/source/vagantes/vagantes_descansando_tira.png`
```
2D game character sprite strip, 4 different characters side by side in one row, equal spacing, same scale, all sitting on the same ground line, side view. Four living wanderers resting in a quiet ruined sanctuary, worn hooded cloaks of undyed wool in faded brown, cold grey and aged off-white, faces mostly in shadow. 1: sitting with knees pulled to the chest, looking up. 2: sitting cross-legged, holding a small clay cup with both hands. 3: an older one leaning back on one arm, legs stretched. 4: a young one hugging a rolled blanket, asleep. Calm, tired, safe. Hand-painted dark fantasy style, clean dark outline, clear silhouette. No teal, no glow, no weapon, no furniture, no text. Solid flat magenta background (#FF00FF).
```

## C20. A batida na parede (ElevenLabs) — `C20_batida` · id `batida` · **0,5 s** · força 0,7
Uma batida só (o jogo toca três). Marque a duração **0,5 s** à mão. Gere 4 e me mande as melhores.
```
A single knock of a bare fist on a thick stone wall, heard from the other side: dull, close, human, a little hollow, very short stone tail. Starts instantly. One knock only. No voice, no music, no wood. 0.5 seconds.
```

## E5. Ícone (loja da Liriel e inventário) — `ultimo_eco_icone.png`
```
Single game item icon for a dark fantasy 2D game: a small hooded human figure made of translucent spectral teal light (#3FE0D0), kneeling with the head bowed, seen from the side, curled inside a soft flame shape, as if the person were the flame of a candle. No candle, no wax. Very simple shapes and strong light-dark contrast: it must read clearly at 64x64 pixels. Hand-painted 2D game art, thin dark teal outline, melancholic and tender. The figure fills about 80% of the image, centered. No text, no frame, no hands, no other color. Plain flat solid magenta background (#FF00FF), square 1024x1024.
```

---

**O resto chegou.** Por último, os Últimos Ecos: figuras E1–E4 (`tools/art/build_last_echoes.py`) e sons C19a–c
(`tools/audio/build_ia_sfx.py`). Para um Vagante de área nova, use o prompt da E1–E4 no histórico do Git deste arquivo (commit c5db7db).
Antes deles, os perigos das Cavernas: P1 (cristais cortantes), P2 (cristal que cai) e
os sons C18a–c, já no jogo (`tools/levels/cavernas/processar_perigos.py` e `tools/audio/build_ia_sfx.py`). Os prompts
usados ficam no histórico do Git deste arquivo.

**Fica de fora daqui** (não é geração por IA ou ainda não tem prompt): M7 e M8 (chefes do Pântano e do Vale, quando
eles existirem), os sussurros em latim gravados por você (`sussurros_latim.md`) e a capa da M2, que veio com o título
errado escrito pela IA ("In-ash of…"), para trocar quando você refizer as capas.
