# O que falta gerar (22/12/2026)

**Pendentes:** I1 e I2, os ícones da Sede da Lâmina e da Prece Breve (hoje há provisórios desenhados em código, e funcionam).

### I1. Ícone da Sede da Lâmina — `sede_da_lamina.jpg`
```
Game inventory icon, hand-painted dark fantasy style. A worn steel longsword blade pointing straight down, its tip touching a small round pool of glowing spectral teal liquid light; the light climbs up inside the blade through thin cracks, as if the steel were drinking it. Tarnished brass crossguard, old leather grip. Quiet, thirsty, melancholic. Single centered object, clean readable silhouette at 64x64 pixels, no frame, no text, no hands. Palette: cold grey steel, spectral teal glow (#3FE0D0), worn gold, faded black. Plain flat solid dark grey background (#2a2a2e) for easy cutout. Square 1:1.
```

### I2. Ícone da Prece Breve — `prece_breve.jpg`
```
Game inventory icon, hand-painted dark fantasy style. A very short loop of old wooden and tarnished brass prayer beads, only eight beads, with a tiny candle flame burning where the pendant should be, soft white-gold light touching the nearest beads. Worn, humble, sacred, melancholic. Single centered object, clean readable silhouette at 64x64 pixels, no cross, no frame, no text, no hands. Palette: faded gold, mineral brown, off-white warm glow, cold grey shadows. Plain flat solid dark grey background (#2a2a2e) for easy cutout. Square 1:1.
```

---

**Tudo daqui chegou.** Por último (22/12), as vozes dos NPCs VN1–VN8 (`tools/audio/build_npc_voices.py`; o passo a passo do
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
