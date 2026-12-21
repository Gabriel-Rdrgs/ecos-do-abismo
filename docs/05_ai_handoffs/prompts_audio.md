# Prompts de áudio — músicas (Gemini) e efeitos (IA de efeitos)

Regras de som e etapas: `docs/03_art_animation/audio_bible.md`. Prompts em **inglês** (os geradores respondem melhor);
a explicação em volta fica em português.

## Como usar
1. **Músicas (M0–M8):** cole o prompt no Gemini (geração de música). Gere 2 ou 3 versões de cada e escolha a que mais
   combina com o jogo. Peça a versão **mais longa** que a ferramenta deixar (ideal: 1:30 a 2:30).
2. **Efeitos (S1–S9, V1–V6):** cole numa IA de efeitos sonoros (a que você preferir). Gere 3–4 variações de cada.
3. **Antes de usar:** confira nos termos da ferramenta se o uso **comercial** é permitido (anote ferramenta e data).
4. **Salve** em `assets/source/audio_ia/musica/` ou `assets/source/audio_ia/efeitos/` com o nome indicado
   (ex.: `M2_lapidario_v1.mp3`) e avise o agente: ele corta, faz o laço, normaliza o volume e liga no jogo.

Para chefes: **uma faixa só que cresce** (começa contida e depois explode). O agente corta a parte contida como fase 1
e a parte cheia como fase 2, no mesmo tom e andamento: a troca no meio da luta fica sem emenda (como a do Guardião).

---

## Músicas

### M0. Tema do Eco (leitmotiv) — `M0_tema_eco`
O tema do Vagante. Volta escondido nas outras músicas (Âncora, visões, fim dos chefes, Pântano, Vale).
Motivo sugerido: **Ré – Fá – Mi – Lá (grave)**, lento, a última nota fica no ar (uma pergunta sem resposta).

```
A short, haunting musical motif for a dark fantasy game about a wandering fragment of a soul. Solo cello, then the
same four-note phrase answered softly by a glass harmonica, like an echo in a ruined cathedral. Notes: D, F, E, low A,
slow and rubato, the last note left unresolved and ringing. D minor, around 60 BPM. Long natural reverb, very sparse,
melancholic and tender, no drums, no vocals, no lyrics. Duration about 40 seconds.
```

### M1. Cavernas de Cristal (área) — `M1_cavernas`
```
Ambient underground music for a cave made of living crystal in a dark fantasy metroidvania. Glass harmonica and soft
crystal chimes over a deep, slow drone; distant water drops; occasional low cello notes. Mysterious, cold, beautiful
but lonely, as if the crystals remember voices. Very sparse, no percussion, no vocals, no lyrics. E minor, about 70 BPM.
Must loop seamlessly: steady texture, no ending, no big crescendo. Around 2 minutes.
```

### M2. Lapidário (chefe das Cavernas) — `M2_lapidario`
Um artesão-assassino de cristal: preciso, cortante, cerimonioso.
```
Boss battle music for a dark fantasy game. The boss is a gaunt crystal-cutter with many blades, precise and ritualistic.
Starts tense and restrained: plucked low strings, metallic ticking like tools on glass, a pulsing low drone. Then it
erupts: aggressive staccato strings, hammered dulcimer, struck glass and anvil percussion, low brass stabs. Dark,
sharp, elegant, menacing. C minor, 140 BPM, steady tempo throughout so it can be cut into two loopable parts.
No vocals, no lyrics. About 2 minutes.
```

### M3. Cristal Vivo (chefe das Cavernas) — `M3_cristal_vivo`
O coração das Cavernas: enorme, quase sagrado, corrompido.
```
Epic boss music for a dark fantasy game. The boss is a colossal living crystal, ancient and half-holy, corrupted.
First part: vast and ominous, wordless low choir humming inside glass, deep organ drone, slow heavy taiko hits,
resonant crystal bowls. Second part: full intensity, driving orchestral strings, pounding drums, choir rising,
shimmering glass arpeggios, tragic rather than heroic. A minor, 120 BPM, same key and tempo in both parts.
Wordless choir only, no lyrics. About 2 minutes 30 seconds.
```

### M4. Carrasco (mini-chefe da Vila) — `M4_carrasco`
Muda a decisão de 18/12: o Carrasco ganha trilha. As correntes continuam por cima, como som do jogo.
```
Boss battle music for a dark fantasy game. The boss is a huge masked executioner in a flooded village cellar,
dragging an axe on a chain. A grim, heavy executioner's march: slow war drums, low brass, detuned hurdy-gurdy,
iron and chain percussion, deep male humming without words. Starts as a slow dread march, then becomes brutal and
relentless. D minor, 100 BPM, steady tempo throughout. No lyrics. About 2 minutes.
```

### M5. Pântano (área) — `M5_pantano`
```
Ambient music for a cursed swamp in a dark fantasy metroidvania. Low bass clarinet and bassoon breathing slow phrases,
soft wooden percussion like dripping branches, a humid drone, faint distant bells. Hidden inside, very softly, a
four-note phrase: D, F, E, low A. Murky, sad, a little unsettling, never scary. No vocals, no lyrics. F minor,
about 65 BPM. Seamless loop, no ending. Around 2 minutes.
```

### M6. Vale dos Colossos (área) — `M6_vale`
```
Ambient music for a vast valley of giant fallen stone colossi in a dark fantasy game. Distant French horns, slow
deep drums like footsteps of giants far away, wide wind-like string pads, a solo cello carrying a four-note phrase:
D, F, E, low A. Awe, loneliness, enormous scale, ancient sorrow. No vocals, no lyrics. D minor, about 72 BPM.
Seamless loop, no ending. Around 2 minutes 30 seconds.
```

### M7 e M8. Chefes do Pântano e do Vale
Ficam para quando os chats do Pântano e do Vale tiverem o chefe definido: use o M2 como modelo (o que ele é, a
fase contida, a explosão, tom e andamento fixos).

---

## Efeitos (etapa S2: as cerimônias)

Todos: **mono, sem música, sem voz, fundo silencioso, começo imediato** (sem silêncio antes).

### S1. Pegar item comum no mapa — `S1_pickup` (0,6–0,8 s)
```
Short pickup sound for a dark fantasy game: a small piece of old stone or bone picked up, followed by a soft,
warm, glassy chime that echoes twice and fades. Subtle, intimate, not a coin sound, not arcade. 0.7 seconds.
```

### S2. Item importante (tela de item) — `S2_item_get` (1,5–2 s)
```
Item acquisition sting for a dark fantasy game: a deep soft impact like a heavy book closing in a cathedral,
then a slow shimmering resonance of crystal and low strings rising and fading with long reverb. Solemn and mysterious,
not triumphant, no fanfare. 2 seconds.
```

### S3. Nova habilidade — `S3_ability_get` (3–4 s)
O momento mais importante: o Vagante lembra de algo que já foi.
```
Ability unlock sound for a dark fantasy game about a fragment of a soul remembering its past: a deep inhale of air,
a low resonant boom, then a sacred wordless choir swell mixed with glass harmonics that blooms and slowly decays into
an echo. Awe and melancholy, spiritual, not heroic fanfare. 3.5 seconds.
```

### S4. Nova arma — `S4_weapon_get` (2–3 s)
```
New weapon acquired sound for a dark fantasy game: heavy metal blade slowly drawn from stone, a grinding scrape, then
a low resonant ring of the blade that echoes with a soft spectral shimmer. Weighty, ancient, solemn. 2.5 seconds.
```

### S5. Queimar Âmbar na Âncora — `S5_amber_burn` (2 s)
```
Sound of a chunk of glowing amber thrown into a sacred fire: whoosh of flame flaring up, crackling embers, a warm
low hum rising and settling. Dark fantasy, warm and reverent. 2 seconds.
```

### S6. Descansar na Âncora — `S6_anchor_rest` (2–3 s)
```
Resting at a sacred bonfire in a dark fantasy game: soft cloth and armor settling as someone kneels, the fire
breathing gently, a very soft low choir-like hum of relief fading out. Calm, safe. 2.5 seconds.
```

### S7. Recuperar o Eco (a Sombra devolve) — `S7_eco_recover` (1,5 s)
```
A lost soul fragment returning to its owner: a reversed whisper rushing in, then a clear glassy tone that echoes
three times, each echo softer. Ghostly, teal, relieving. 1.5 seconds.
```

### S8. Lasca de Âmbar voltou lutando — `S8_amber_recharge` (0,4 s)
```
Very short subtle sound for a game UI: a small piece of warm amber glass clicking into place with a tiny ember
crackle and a soft glow tone. Satisfying, quiet, not a coin, not a beep. 0.4 seconds.
```

### S9. Lascar a cura (a lasca se esfarela no peito) — `S9_heal` (0,8 s)
```
Healing sound for a dark fantasy game: amber crystal crumbling against a stone chest, a warm crackle, then a soft
rising glow tone with gentle breath. Intimate and warm. 0.8 seconds.
```

## Vozes dos chefes (gerar 4–6 variações de cada)

### V1. Carrasco — `V1_carrasco_*`
```
Huge masked executioner, heavy breathing grunts and short effort roars through a metal mask, muffled and metallic,
for attack wind-ups. Dark fantasy game. Each grunt 0.6 to 1.2 seconds, separate takes.
```
E a morte: `Huge executioner collapsing: a long exhausted groan through a metal mask, armor and chains falling to a
stone floor. 3 seconds.`

### V2. Lapidário — `V2_lapidario_*`
```
Gaunt inhuman crystal-cutter creature: dry rasping hisses and clicks, like glass grinding inside a throat, for attack
wind-ups. Unsettling, quiet, precise. Each 0.5 to 1 second, separate takes.
```

### V3. Cristal Vivo — `V3_cristal_vivo_*`
```
Colossal living crystal awakening: deep resonant groan of enormous glass under pressure, with a faint wordless choir
inside it and crackling shards. 3 seconds.
```
Troca de fase: `The same colossal crystal cracking open, a high piercing glass scream fading into a deep choir. 3 seconds.`

### V4. Eco Retido — `V4_eco_retido_*`
```
A trapped ghostly echo of a swordsman: a short breathy whisper-shout of effort, heavily reverberated, slightly
reversed tail. 0.8 seconds, separate takes.
```

### V5. Golem de Cristal — `V5_golem_*`
```
Heavy golem of rock and crystal: grinding stone movement and a deep strained rumble for an attack wind-up. 1 second,
separate takes.
```

### V6. Sombra do Eco (Fase 3) — `V6_sombra_*`
```
A dark shadow version of a soul fragment: a muffled reversed breath and a low distorted whisper, as if heard
underwater, for attack wind-ups. 0.8 seconds, separate takes.
```
