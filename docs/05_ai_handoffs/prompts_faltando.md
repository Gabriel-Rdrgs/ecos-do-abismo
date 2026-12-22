# O que falta gerar (22/12/2026)

**Pendentes:** M11, a música da visão das Cavernas (hoje toca o Tema do Eco no lugar), e I1 e I2, os ícones da Sede da Lâmina e da Prece Breve (hoje há provisórios desenhados em código, e funcionam).

### I1. Ícone da Sede da Lâmina — `sede_da_lamina.jpg`
```
Game inventory icon, hand-painted dark fantasy style. A worn steel longsword blade pointing straight down, its tip touching a small round pool of glowing spectral teal liquid light; the light climbs up inside the blade through thin cracks, as if the steel were drinking it. Tarnished brass crossguard, old leather grip. Quiet, thirsty, melancholic. Single centered object, clean readable silhouette at 64x64 pixels, no frame, no text, no hands. Palette: cold grey steel, spectral teal glow (#3FE0D0), worn gold, faded black. Plain flat solid dark grey background (#2a2a2e) for easy cutout. Square 1:1.
```

### I2. Ícone da Prece Breve — `prece_breve.jpg`
```
Game inventory icon, hand-painted dark fantasy style. A very short loop of old wooden and tarnished brass prayer beads, only eight beads, with a tiny candle flame burning where the pendant should be, soft white-gold light touching the nearest beads. Worn, humble, sacred, melancholic. Single centered object, clean readable silhouette at 64x64 pixels, no cross, no frame, no text, no hands. Palette: faded gold, mineral brown, off-white warm glow, cold grey shadows. Plain flat solid dark grey background (#2a2a2e) for easy cutout. Square 1:1.
```

### M11. Música da visão das Cavernas (Gemini) — `M11_visao_cavernas_v3.mp3`
Gere 2 ou 3 versões. Salve em `assets/source/audio_ia/musica/`.
```
Dark, mournful cinematic music for a memory scene in a dark fantasy game: a slow funeral lament, not looping. Long ago,
people cut the pain out of their hearts and sealed it inside crystal, until the crystal began to remember for them.
A solo cello in its low register plays a broken, weeping melody, very slow, with long silences between the phrases.
Under it, a small group of low male voices hums without words, like monks mourning underground, and muted violas hold
cold, close, dissonant chords. Now and then a single cracked glass bowl rings, dull and distant, never pretty.
It begins almost empty and lonely. Halfway, the voices and violas slowly swell and press in, suffocating, like stone
growing over the singers. Then everything falls away and the cello is left alone, repeating the same two falling notes,
weaker each time, unable to stop, until it breaks off unresolved.
A natural minor, only minor and diminished chords, no major chords, no hopeful or uplifting turn, never sweet.
About 50 BPM, free and heavy. No celesta, no music box, no harp, no bright high strings, no drums, no lyrics.
40 seconds.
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
