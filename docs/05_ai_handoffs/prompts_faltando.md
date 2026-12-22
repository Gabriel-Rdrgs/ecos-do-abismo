# O que falta gerar (22/12/2026)

**Pendente:** I3, o ícone do Âmbar Arcano (hoje há um provisório desenhado em código, e funciona).

### I3. Ícone do Âmbar Arcano — `ambar_arcano.jpg`
```
Game inventory icon, hand-painted dark fantasy style. A single rough shard of dark golden amber, cracked down the middle, and trapped inside it a small swirling wisp of spectral teal light, like a memory that refuses to go out; the teal glow leaks through the crack and tints the amber edges. Ancient, quiet, melancholic. Single centered object filling most of the frame, bold clean silhouette readable at 64x64 pixels, no frame, no text, no hands. Palette: deep worn amber gold, burnt orange shadows, spectral teal glow (#3FE0D0). Plain flat solid dark grey background (#2a2a2e) for easy cutout. Square 1:1.
```

---

**Tudo daqui chegou.** Por último (22/12), a música M11 (`tools/audio/build_music.py`) e os ícones I1 e I2
(`tools/art/process_art.py`, SHOP_ICONS). Antes, as vozes dos NPCs VN1–VN8 (`tools/audio/build_npc_voices.py`; o passo a passo do
ElevenLabs, as descrições e os textos estão no histórico do Git deste arquivo, commit 40ccab0: use-os como modelo para um
NPC novo) e o ícone E5 (`tools/art/build_last_echoes.py`). Antes, as Três Batidas: figuras B1 e B2 (`tools/art/build_lost_vagante.py`) e a batida C20
(`tools/audio/build_ia_sfx.py`); prompts no commit abcd086. Antes, os Últimos Ecos: figuras E1–E4 (`tools/art/build_last_echoes.py`) e sons C19a–c
(`tools/audio/build_ia_sfx.py`). Para um Vagante de área nova, use o prompt da E1–E4 no histórico do Git deste arquivo (commit c5db7db).
Antes deles, os perigos das Cavernas: P1 (cristais cortantes), P2 (cristal que cai) e
os sons C18a–c, já no jogo (`tools/levels/cavernas/processar_perigos.py` e `tools/audio/build_ia_sfx.py`). Os prompts
usados ficam no histórico do Git deste arquivo.

**Fica de fora daqui** (não é geração por IA ou ainda não tem prompt): M7 e M8 (chefes do Pântano e do Vale, quando
eles existirem), os sussurros em latim gravados por você (`sussurros_latim.md`) e a capa da M2, que veio com o título
errado escrito pela IA ("In-ash of…"), para trocar quando você refizer as capas.
