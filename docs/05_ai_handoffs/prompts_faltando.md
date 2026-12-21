# O que falta gerar (21/12/2026)

Só os prompts dos assets que **ainda não chegaram**, todos num lugar só. O texto de cada prompt é o mesmo do documento
de origem (indicado em cada seção), copiado aqui para você não precisar procurar. Quando um item chegar e entrar no
jogo, o agente apaga ele daqui.

**Já está tudo no jogo:** as músicas M0–M6 e M9–M15, os efeitos S1–S9, C1–C13 e G3, G5–G8, e todas as imagens dos
outros documentos de prompts (Ruínas, Santuário, Vila, Cavernas, Guardião, NPCs, lojas, armas, cutscenes, visões).

| # | O quê | Ferramenta | Quantos arquivos |
|---|---|---|---|
| 1 | G1, G2, G4: sons do Guardião (2ª tentativa) | ElevenLabs | 3 |
| 2 | U1–U4: sons da interface | ElevenLabs | 4 |
| 3 | V1–V6: vozes dos chefes e inimigos | ElevenLabs | 6 grupos (9 prompts) |
| 4 | Guardião: 2ª metade do andar (G3b) | gerador de imagem | 1 tira |
| 5 | Sombra do Eco: desfazendo-se (SB8) | gerador de imagem | 1 tira |
| 6 | Misericórdia do Vagante contra o Carrasco (M1) | gerador de imagem | 1 tira |

**Fica de fora daqui** (não é geração por IA ou ainda não tem prompt): M7 e M8 (chefes do Pântano e do Vale, quando
eles existirem), os sussurros em latim gravados por você (`sussurros_latim.md`) e a capa da M2, que veio com o título
errado escrito pela IA ("In-ash of…"), para trocar quando você refizer as capas.

---

## Sons no ElevenLabs (Sound Effects)

**Como gerar** (resumo de `prompts_audio.md`):
- **Duração:** cada prompt diz a dele duas vezes: na linha **Duração** acima do bloco (ponha esse número no campo
  *Duration* do ElevenLabs; não deixe no automático) e no fim do próprio texto (ex.: "0.7 seconds.").
- **Força do prompt (Prompt Influence):** a da linha **Força**; suba 0,1 se ele inventar música, voz ou outro objeto.
- **Laço** desligado. Gere **4** de cada e guarde as **2 melhores** (vozes: guarde **3**).
- Escolha a que começa na hora (sem silêncio antes), sem música, com fim limpo.
- **Salve** em `assets/source/audio_ia/efeitos/` com o código + `_v1`, `_v2`… (ex.: `G1_guardiao_v2.mp3`) e mande no
  chat: o agente corta, iguala o volume e liga no jogo.
- **Licença:** diga o seu plano do ElevenLabs e a data (entra no `CREDITS.md`).

### 1. Guardião, 2ª tentativa (G1, G2, G4)
A 1ª veio só com ronco grave abaixo de 200 Hz. Estes pedem o detalhe médio e agudo e proíbem o grave contínuo.
Força **0,7**. Ele é **armadura de pedra viva com energia teal**: nada de ferro (isso é do Carrasco).

**G1. Preparo do golpe** · id `guardiao_windup` · salvar `G1_guardiao_v2…`
Duração **0,7 s** · Força **0,7** · gere 4, guarde 2
```
A huge stone arm lifting a heavy weapon: loud grinding and cracking of stone joints, pebbles falling, a creak building tension. Close, crunchy, mid-range. No sub-bass drone, no hum, no voice. 0.7 seconds.
```

**G2. Golpe no ar** · id `guardiao_strike` · salvar `G2_guardiao_v2…`
Duração **0,6 s** · Força **0,7** · gere 4, guarde 2
```
A giant stone blade swung fast: a heavy whoosh of air with a gritty stone rasp, quick swell then cut. No tone, no hum, no drone, no impact, no voice. 0.6 seconds.
```

**G4. Carregar energia** · id `guardiao_energy` · salvar `G4_guardiao_v2…`
Duração **1,0 s** · Força **0,7** · gere 4, guarde 2
```
Spectral energy charging inside a stone statue: a bright glassy hum rising in pitch, crackling sparks and trembling stone shards, then a sudden cut. No laser, no zap, no sub-bass. 1 second.
```

### 2. Interface (U1–U4)
Discretos, secos, **do mundo** (pedra, papel velho, vidro do eco). Força **0,7**. Guarde 2 de cada.

**U1. Andar no menu** · id `ui_move` · salvar `U1_ui_move_v1…`
Duração **0,2 s** · Força **0,7** · gere 4, guarde 2
```
Very short subtle UI tick: a tiny pebble tapped on old stone, soft and dry, almost inaudible tail. No beep, no click of plastic. 0.2 seconds.
```

**U2. Confirmar** · id `ui_confirm` · salvar `U2_ui_confirm_v1…`
Duração **0,4 s** · Força **0,7** · gere 4, guarde 2
```
Short UI confirm: a soft stone tap followed by a small clear glass tone with a quick faint echo. Gentle, dry. No beep, no chime melody. 0.4 seconds.
```

**U3. Voltar** · id `ui_back` · salvar `U3_ui_back_v1…`
Duração **0,3 s** · Força **0,7** · gere 4, guarde 2
```
Short UI back sound: a soft muffled stone tap with a low dull tone, slightly downward. Dry, subtle. No beep, no whoosh. 0.3 seconds.
```

**U4. Abrir o diário (inventário/pausa)** · id `ui_open` · salvar `U4_ui_open_v1…`
Duração **0,5 s** · Força **0,7** · gere 4, guarde 2
```
Opening an old journal menu: worn heavy parchment page turned, soft leather cover shifting. Close, dry, short. No music. 0.5 seconds.
```

### 3. Vozes dos chefes e inimigos (V1–V6)
Sem palavras: só respiração, gemido, rosnado e o material do bicho. Força **0,6–0,7** (suba se vier fala humana).
Gere **4–6** de cada e guarde **3**: o jogo sorteia entre elas. Cada bloco é um prompt (alguns têm dois: o golpe e a morte, por exemplo).

#### V1. Carrasco — `V1_carrasco_esforco_*`
Duração **0,9 s** · Força **0,6** · gere 4–6, guarde 3
```
A huge masked executioner's short effort grunt before an axe swing: deep strained breath, a heavy bull-like growl muffled through an iron mask, chains rattling. Single grunt. No words, no music. 0.9 seconds.
```
**Morte**
Duração **3,5 s** · Força **0,6** · gere 4–6, guarde 3
```
A huge executioner dying: a long exhausted groan through an iron mask that weakens, then heavy armor, a giant axe and chains collapsing onto a wet stone floor. Cellar reverb. No words, no music. 3.5 seconds.
```

#### V2. Lapidário — `V2_lapidario_*`
Duração **0,8 s** · Força **0,6** · gere 4–6, guarde 3
```
A gaunt inhuman crystal-cutter preparing to strike: a dry rasping hiss with tiny clicks, like glass ground inside a throat, thin blades scraping. Quiet, precise, unsettling. No words, no scream. 0.8 seconds.
```

#### V3. Cristal Vivo — `V3_cristal_vivo_*`
**Despertar**
Duração **3,0 s** · Força **0,6** · gere 4–6, guarde 3
```
A colossal living crystal awakening underground: a huge resonant groan of glass under pressure, a faint wordless choir inside, crackling shards. Vast cave reverb. No words, no music. 3 seconds.
```
**Troca de fase**
Duração **3,0 s** · Força **0,6** · gere 4–6, guarde 3
```
A colossal living crystal splitting open: a sharp piercing glass shriek that breaks into a deep mournful choir drone, shards raining down. Vast cave reverb. No words, no music. 3 seconds.
```

#### V4. Eco Retido — `V4_eco_retido_*`
Duração **0,8 s** · Força **0,6** · gere 4–6, guarde 3
```
The trapped echo of a long-dead swordsman: a short breathy whispered battle exhale, heavily reverberated, with a reversed ghostly tail that repeats once, softer. Spectral, sad. No words, no scream. 0.8 seconds.
```

#### V5. Golem de Cristal — `V5_golem_*`
Duração **1,1 s** · Força **0,6** · gere 4–6, guarde 3
```
A heavy golem of rock and crystal preparing a slam: grinding stone joints, a deep strained rumble and crystal shards chiming as it moves. Massive, slow. No voice, no metal. 1.1 seconds.
```

#### V6. Sombra do Eco (Fase 3) — `V6_sombra_*`
A Sombra é o **som do Vagante invertido e abafado**.
Duração **0,8 s** · Força **0,6** · gere 4–6, guarde 3
```
A dark shadow copy of a wandering soul preparing to strike: a muffled reversed breath, a low distorted whisper as if underwater, faint ash crackle. Ghostly, wrong. No words, no scream, no music. 0.8 seconds.
```
**Desfazer**
Duração **2,5 s** · Força **0,6** · gere 4–6, guarde 3
```
A shadow made of ash dissolving: soft crumbling ash, a reversed whisper fading, then a pure glass tone rising from it and echoing away. No words, no music. 2.5 seconds.
```

---

## Imagens

**Como gerar:** um prompt = uma imagem. Copie o bloco inteiro (em inglês) e cole. Anexe o que cada item pede. Se o
gerador errar o tamanho, o número de quadros ou a forma, gere de novo numa conversa nova. Fundo magenta liso
**#FF00FF**. Mande no chat: o agente recorta o magenta e liga no jogo.

Se a IA errar, cole na mesma conversa:
- Personagem mudou: `Keep the character exactly as in the attached reference: same proportions, same colors, same weapon.`
- Pés subindo e descendo: `Keep the feet on exactly the same horizontal ground line in every frame.`
- Quadros de tamanhos diferentes: `All frames must be the same size, placed edge to edge, with the character at the same scale.`
- Fundo errado: `The background must be perfectly flat solid magenta #FF00FF, with no shadow, gradient or texture.`
- A tira não sai: peça **um quadro por vez** (`Create only frame 2 of ...`) e salve como `<nome>_02.png`.

### 4. Guardião: andar, 2ª metade (G3b) — de `prompts_arte_guardiao.md`
Hoje o jogo toca a 1ª metade do andar em laço. Anexe a folha de referência do Guardião
(`assets/source/guardiao_referencia_01.jpg`) **e** a 1ª metade do andar (`assets/source/guardiao_andar_a_tira.jpg`).
Salvar: `assets/source/guardiao_andar_b_tira.png`
```
STYLE GUIDE — "Ecos do Abismo", a 2D side-scrolling dark fantasy metroidvania.
Mood: ruin, melancholy, mystery, corrupted spirituality. NOT clean medieval fantasy, NOT cartoonish, NOT anime.
Rendering: stylized hand-painted 2D game art, crisp readable silhouette, soft cel-like shading, subtle texture, clean edges suitable for a game sprite. No photorealism, no 3D render look.
Palette (base): ash greys, faded black, aged off-white, worn tarnished gold, dark mineral brown.
Accent: spectral teal (#4FB8B0-ish) used ONLY for the thin glow inside the helmet's eye slit. No other glow, no orange.
Lighting: neutral, even, from upper left. No dramatic background lighting.
Readability over detail. The silhouette must read clearly at small size in pure side view.

THE CHARACTER (keep identical in every image): "the Shadow Warden", the echo of an ancient guardian of the Colossi. A tall, broad knight about 1.5 times the height of a man, in heavy weathered plate armor of ash-grey steel with worn gold trim, a tall closed helm with a single narrow horizontal eye slit (faint teal glow inside), a torn dark hooded mantle over the shoulders whose ragged ends dissolve into wisps of black smoke, and long tattered cloth hanging from the belt. Weapon: a long two-handed GLAIVE (a heavy curved single-edged blade on a pole as tall as he is), the blade old and chipped. The silhouette must be unmistakable: tall helm, wide shoulders with the mantle, long glaive.

FRAME RULES: pure side view facing RIGHT. Every frame is 512x512 (strip total 2048x512), placed left to right with no gaps. Same character scale in EVERY frame (the knight is about 280 px tall standing, leaving room above him for the raised glaive). The feet stand on the SAME ground line in every frame: 40 px above the bottom edge of the frame. The hips stay horizontally centered in each frame, except where the motion says otherwise. The glaive must stay fully inside the frame. Flat solid magenta (#FF00FF) background. No shadow on the ground, no text, no frame borders, no motion lines outside the character unless asked.

Using the attached reference sheet and the attached first half of the walk, create a horizontal sprite strip of 4 frames: the SECOND HALF of the same walk cycle, mirroring the legs.
Frame 1: left foot forward touching the ground (contact). Frame 2: weight lands on the left foot, body lowest. Frame 3: right leg passing under the body. Frame 4: body highest, right foot reaching forward (this must flow back into frame 1 of the first half).
Same scale, colors, glaive position and ground line as the first half.
```

### 5. Sombra do Eco: desfazendo-se (SB8) — de `prompts_arte_sombra.md`
Quando o jogador vence a Sombra (Fase 3 das diretrizes HK), ela devolve o Eco. Deve soar como **alívio**, não como uma
morte violenta. Anexe a folha de referência da Sombra (`assets/source/sombra/sombra_referencia.jpg`).
Salvar: `assets/source/sombra/sombra_desfaz_tira.png`
```
STYLE GUIDE — "Ecos do Abismo", a 2D side-scrolling dark fantasy metroidvania.
Mood: ruin, melancholy, mystery, corrupted spirituality. NOT clean medieval fantasy, NOT cartoonish, NOT anime.
Rendering: stylized hand-painted 2D game art, crisp readable silhouette, soft cel-like shading, subtle texture, clean edges suitable for a game sprite. No photorealism, no 3D render look.
Palette (base): faded black, ash greys, dark smoky blue-grey, a few aged off-white ash flecks.
Accent: spectral teal (#3FE0D0-ish) ONLY for the two eye points inside the hood, the thin cracks in the body and the broken blade of light. No other glow, no orange, no gold.
Lighting: neutral, even, from upper left. No dramatic background lighting.
Readability over detail. The silhouette must read clearly at small size in pure side view.

THE CHARACTER (keep identical in every image): "the Echo Shade", the lost echo of the attached hero (the Eco-Vagante). It has EXACTLY the hero's upper silhouette: the same deep hood, the same shoulder cape and the same posture, but its body is made of dark ash and cracked smoky black glass, with thin glowing teal fissures running through the chest and arms. The hood is EMPTY inside: pure darkness with two small teal eye points. It has NO legs: below the waist the cape becomes long, tattered ribbons of smoke-cloth that fade into drifting ash. It floats about 40 px above the ground, slightly hunched, as if carrying a weight. In its right hand it holds a BROKEN sword made of teal light: only the hilt and the lower half of the blade exist, the edge of the break is jagged. Small flakes of ash drift off its shoulders and the cape ends. It must read as "the hero, broken and hollow", NOT as a round black blob, NOT as a mask, NOT as a new creature.

FRAME RULES: pure side view facing RIGHT. Every frame is 512x512, placed left to right with no gaps. Same character scale in EVERY frame (the same height as the hero in the attached reference: about 400 px from the bottom of the smoke-cloth to the top of the hood). The bottom of the smoke-cloth floats on the SAME line in every frame: 40 px above the bottom edge of the frame. The character stays horizontally centered. Everything stays fully inside the frame. Paint everything fully OPAQUE (the game adds the transparency). Flat solid magenta (#FF00FF) background. No ground shadow, no text, no frame borders, no motion lines, no slash effects.

Using the attached reference sheet, create a horizontal sprite strip of 8 frames (total 4096x512) of the shade DISSOLVING after being defeated, facing RIGHT. It must feel like relief, not a violent death: the lost echo returning home.
Frame 1: the shade freezes, arms open, head tilted up, all the cracks glowing bright teal.
Frame 2: the cracks widen, light leaking out.
Frame 3: the broken sword shatters into small teal fragments.
Frame 4: the lower smoke-cloth dissolves into ash drifting upward.
Frame 5: the arms and the cape crumble into ash and glass flakes floating up.
Frame 6: only the hood and the chest remain, glowing.
Frame 7: the hood collapses into a small swirl of teal light and ash.
Frame 8: a few last ash flakes and a small teal spark rising (almost empty frame).
Same scale in every frame; everything stays inside the frame.
```

### 6. Misericórdia do Vagante contra o Carrasco (M1) — de `prompts_arte_vila.md`
O golpe de misericórdia no Carrasco ajoelhado (postura quebrada). Anexe `assets/source/ecovagante_referencia_01.jpg` e
`assets/source/ecovagante_golpe_pesado_tira.jpg`.
Salvar: `assets/source/vila/ecovagante_misericordia_carrasco_tira.png`
```
Using the attached character reference and heavy attack strip (same character, scale and sword; teal glow on the eyes, chest rune and blade), create a horizontal sprite strip of 6 frames: a FINISHING BLOW against a huge hooded executioner kneeling on one knee in front of him (the executioner is NOT drawn), pure side view facing RIGHT.
Frame 1: he walks in close, sword low.
Frame 2: steps up onto the invisible kneeling giant's raised knee, one foot high, body rising.
Frame 3: at the top, grabbing forward with the left hand (as if seizing the hood), sword raised high with the right hand.
Frame 4: IMPACT: driving the sword straight down to the hilt in front of him at shoulder height (as if between the giant's neck and shoulder), whole body pushing down.
Frame 5: jumping backward off the giant, pulling the sword free, cloak flaring.
Frame 6: landing in a low ready stance, sword out to the side.
Frames 512x512 each, left to right, no gaps (total 3072x512). Standing character about 400 px tall; the same ground line in every frame (frames 2-5 he is up to about 120 px above it). No slash effect, no blood, no motion trail. Flat solid magenta (#FF00FF) background. No ground shadow, no text, no frame borders.
```
