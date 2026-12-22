# O que falta gerar (22/12/2026)

**Pendentes:** as **vozes dos NPCs** (VN1–VN8, abaixo). **Opcional, o E5:** o ícone dos Últimos Ecos; hoje é a figura
ajoelhada (E1) reduzida, e funciona (salve em `assets/source/ultimos_ecos/`).

## VN. Vozes dos NPCs (ElevenLabs Sound Effects) — pendente
Não é dublagem: a cada fala, o NPC solta **um murmúrio curto numa língua inventada**. O jogo já está pronto para elas
(`NpcVoice`); sem o arquivo, o NPC fica mudo, como hoje. Pode mandar um por vez.

**Um arquivo por NPC, com seis frases separadas por silêncio.** Assim as seis têm a **mesma voz** (gerando uma por uma,
cada uma viria de uma pessoa diferente), e eu corto em seis sons.

- Duração **12 s**, marcada à mão. Força **0,6**. Laço desligado. Gere 3 e guarde a melhor.
- **Boa:** silêncio de verdade entre as frases, a mesma pessoa do começo ao fim, nenhuma palavra reconhecível.
- **Ruim:** música no fundo, eco de salão (o jogo põe o dele), choro ou grito, inglês no meio.
- **Se vier uma fala contínua:** troque `one second of silence between each` por `long pauses`, força 0,75.
- **Ordem sugerida:** Liriel, Elowen e Cálamo primeiro (são os que mais falam).
- Nome: `VN1_liriel_v1.wav`, em `assets/source/audio_ia/efeitos/`, ou mande no chat.

### VN1. Irmã Liriel — `VN1_liriel` · **12 s** · força 0,6
Como soa: voz baixa e doce, de quem reza; quase um sussurro, sempre calma demais.
```
A gentle middle-aged nun murmuring in an invented language, soft, low, prayer-like, almost whispering. Six short phrases, one second of silence between each. Dry. No music, no real words. 12 seconds.
```

### VN2. Sábia Elowen — `VN2_elowen` · **12 s** · força 0,6
Como soa: voz clara e curiosa, um pouco irônica; termina as frases para cima.
```
An ageless woman scholar speaking an invented language, curious, dry irony, phrases ending on a rising hum. Six short phrases, one second of silence between each. Dry. No music, no real words. 12 seconds.
```

### VN3. Cálamo — `VN3_calamo` · **12 s** · força 0,6
Como soa: homem de uns 40 anos, nervoso e gentil; tropeça, solta um 'ah' baixinho.
```
A nervous kind man in his forties mumbling in an invented language, quick, stuttering, small startled gasps. Six short phrases, one second of silence between each. Dry. No music, no real words. 12 seconds.
```

### VN4. Nara — `VN4_nara` · **12 s** · força 0,6
Como soa: jovem, cansada, fala baixo para não acordar os cristais.
```
A tired young woman whispering in an invented language, breathy, sad, hesitant, trailing off. Six short phrases, one second of silence between each. Dry. No music, no real words. 12 seconds.
```

### VN5. Dália — `VN5_dalia` · **12 s** · força 0,6
Como soa: mãe de meia-idade, voz presa na garganta; eu abafo no corte, porque ela fala atrás da porta.
```
A weary middle-aged mother muttering in an invented language, voice tight, holding back tears, never crying. Six short phrases, one second of silence between each. Dry. No music, no real words. 12 seconds.
```

### VN6. Vigia do portão — `VN6_vigia` · **12 s** · força 0,6
Como soa: homem velho e rouco, desconfiado, frases secas.
```
A gruff old gatekeeper grumbling in an invented language, hoarse, suspicious, clipped. Six short phrases, one second of silence between each. Dry. No music, no real words. 12 seconds.
```

### VN7. Moradores da Vila (atrás das portas) — `VN7_morador` · **12 s** · força 0,6
Como soa: sussurro com medo, sem idade certa.
```
A frightened villager whispering urgently in an invented language, trembling, hushed. Six short phrases, one second of silence between each. Dry. No music, no real words. 12 seconds.
```

### VN8. Os Vagantes das Três Batidas — `VN8_vagante_perdido` · **12 s** · força 0,6
Como soa: voz enferrujada, de quem não fala há muito tempo; alívio no fim.
```
A lost wanderer who has not spoken in years, invented language, cracked fragile voice, relieved sighs. Six short phrases, one second of silence between each. Dry. No music, no real words. 12 seconds.
```

## E5. Ícone (loja da Liriel e inventário) — `ultimo_eco_icone.png`
```
Single game item icon for a dark fantasy 2D game: a small hooded human figure made of translucent spectral teal light (#3FE0D0), kneeling with the head bowed, seen from the side, curled inside a soft flame shape, as if the person were the flame of a candle. No candle, no wax. Very simple shapes and strong light-dark contrast: it must read clearly at 64x64 pixels. Hand-painted 2D game art, thin dark teal outline, melancholic and tender. The figure fills about 80% of the image, centered. No text, no frame, no hands, no other color. Plain flat solid magenta background (#FF00FF), square 1024x1024.
```

---

**O resto chegou.** Por último, as Três Batidas: figuras B1 e B2 (`tools/art/build_lost_vagante.py`) e a batida C20
(`tools/audio/build_ia_sfx.py`); prompts no commit abcd086. Antes, os Últimos Ecos: figuras E1–E4 (`tools/art/build_last_echoes.py`) e sons C19a–c
(`tools/audio/build_ia_sfx.py`). Para um Vagante de área nova, use o prompt da E1–E4 no histórico do Git deste arquivo (commit c5db7db).
Antes deles, os perigos das Cavernas: P1 (cristais cortantes), P2 (cristal que cai) e
os sons C18a–c, já no jogo (`tools/levels/cavernas/processar_perigos.py` e `tools/audio/build_ia_sfx.py`). Os prompts
usados ficam no histórico do Git deste arquivo.

**Fica de fora daqui** (não é geração por IA ou ainda não tem prompt): M7 e M8 (chefes do Pântano e do Vale, quando
eles existirem), os sussurros em latim gravados por você (`sussurros_latim.md`) e a capa da M2, que veio com o título
errado escrito pela IA ("In-ash of…"), para trocar quando você refizer as capas.
