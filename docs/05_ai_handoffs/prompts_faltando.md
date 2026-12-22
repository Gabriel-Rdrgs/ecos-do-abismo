# O que falta gerar (22/12/2026)

**Pendente só o E5** (opcional): o ícone dos Últimos Ecos. Hoje o ícone é a figura ajoelhada (E1) reduzida, e funciona.
Salve em `assets/source/ultimos_ecos/` com o nome indicado e me avise.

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
