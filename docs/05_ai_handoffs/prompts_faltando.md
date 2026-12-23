# O que falta gerar (22/12/2026)

**Pendente, em arquivos próprios:**
- Elites: só os sons **EG1–EG5** do Golem Espelhado (`prompts_audio.md`, seção EG). As imagens EG chegaram (23/12; faltou só uma das tiras EG6/EG7, e a que veio serve para as duas). A Vigília (EV) chegou inteira.
- Cutscenes: `prompts_arte_cutscenes_v2.md` (**parte C**, visão das Cavernas, e sons **AC** em `prompts_audio.md`; V1–V6 e R1–R4 chegaram, com os sons AB e AR; F1–F10 suspensas) e `prompts_audio.md`, seção Q (Q1–Q13, só se a intro antiga ficar; os AB chegaram).

**Pendente, aqui:** I4 a I8, os ícones das relíquias novas (hoje há provisórios desenhados em código, e funcionam).

### I4. Ícone de Fôlego Arcano — `folego_arcano.jpg`
```
Game inventory icon, hand-painted dark fantasy style. A single small ancient reliquary of tarnished silver shaped like two folded lungs or closed wings, slightly open in the middle, exhaling one thin spiraling breath of spectral teal light that curls upward. Ancient, quiet, melancholic. Palette: aged silver-grey, faded black, spectral teal glow (#3FE0D0). Single centered object filling most of the frame, bold clean silhouette readable at 64x64 pixels, no frame, no text, no hands. Plain flat solid dark grey background (#2a2a2e) for easy cutout. Square 1:1.
```

### I5. Ícone de Coração de Eco — `coracao_de_eco.jpg`
```
Game inventory icon, hand-painted dark fantasy style. A single heart carved from dark cracked crystal, not anatomical, not a cute symbol, bound by two worn bands of dull gold; strong spectral teal light burns inside and escapes through the cracks. Ancient, sorrowful, powerful. Palette: near-black crystal, worn gold, spectral teal glow (#3FE0D0). Single centered object filling most of the frame, bold clean silhouette readable at 64x64 pixels, no frame, no text, no hands. Plain flat solid dark grey background (#2a2a2e) for easy cutout. Square 1:1.
```

### I6. Ícone de Promessa do Parry — `promessa_do_parry.jpg`
```
Game inventory icon, hand-painted dark fantasy style. Two broken old sword blades crossed and frozen at the exact moment of contact, tied together at the crossing point by a frayed ribbon of aged off-white cloth, with one small white-gold spark where the metals touch. Solemn, quiet. Palette: cold grey steel, aged off-white, worn gold spark. Single centered object filling most of the frame, bold clean silhouette readable at 64x64 pixels, no frame, no text, no hands. Plain flat solid dark grey background (#2a2a2e) for easy cutout. Square 1:1.
```

### I7. Ícone de Sede Voraz — `sede_voraz.jpg`
```
Game inventory icon, hand-painted dark fantasy style. A single jagged black dagger blade pointing down, with a hungry crack along its length like an open mouth, drinking thick spectral teal liquid light that climbs up the blade from a small pool below. Menacing, greedy, ancient. Palette: black iron, cold grey, intense spectral teal glow (#3FE0D0). Single centered object filling most of the frame, bold clean silhouette readable at 64x64 pixels, no frame, no text, no hands. Plain flat solid dark grey background (#2a2a2e) for easy cutout. Square 1:1.
```

### I8. Ícone de Eco Transbordante — `eco_transbordante.jpg`
```
Game inventory icon, hand-painted dark fantasy style. A single old chalice of worn dull gold, chipped rim, overflowing with thick spectral teal liquid light that spills in long drips down the sides. Abandoned altar mood, melancholic. Palette: worn gold, mineral brown shadows, spectral teal glow (#3FE0D0). Single centered object filling most of the frame, bold clean silhouette readable at 64x64 pixels, no frame, no text, no hands. Plain flat solid dark grey background (#2a2a2e) for easy cutout. Square 1:1.
```

---

**Tudo daqui chegou.** Por último (22/12), o ícone I3 (Âmbar Arcano). Antes, a música M11 (`tools/audio/build_music.py`) e os ícones I1 e I2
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
