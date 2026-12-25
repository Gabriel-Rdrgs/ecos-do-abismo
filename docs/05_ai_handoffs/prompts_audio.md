# Prompts de áudio — músicas (Gemini) e efeitos (IA de efeitos)

Regras de som e etapas: `docs/03_art_animation/audio_bible.md`. Prompts em **inglês** (os geradores respondem melhor);
a explicação em volta fica em português.

> **Só o que falta gerar** (sons e imagens), num lugar só: `docs/05_ai_handoffs/prompts_faltando.md`.

## Como usar
1. **Músicas (M0–M15):** cole o prompt no Gemini (geração de música). Gere 2 ou 3 versões de cada e escolha a que mais
   combina com o jogo. Peça a versão **mais longa** que a ferramenta deixar (ideal: 1:30 a 2:30).
2. **Efeitos (S, C, G, U, V, Q, EV, EG):** ElevenLabs Sound Effects. Antes de gerar, leia "Efeitos no ElevenLabs" logo abaixo
   (duração, força do prompt, quantas variações, como nomear).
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

### Pedido de 21/12: tela inicial, visões e as três músicas antigas (M9–M14)
Tudo no **tom do jogo (Ré menor)**, com o tema do Eco (**Ré – Fá – Mi – Lá grave**) escondido, para as músicas
conversarem entre si. As visões **não** são em laço: têm começo, ápice e fim, como a cena (o agente encaixa os
tempos nos quadros). Peça sempre a versão mais longa.

**Filtro do Gemini (21/12):** ele recusa música com tema religioso, até por um detalhe ("church bell" travou o M9).
Nos prompts M9–M15 não entram *church, cathedral, sacred, sanctuary, holy, soul, prayer, hymn, liturgy*: use *iron
bell, ruined stone halls, ancient, shelter, eternal flame, wanderer*. Coro sem palavras ("wordless choir") passa.

### M9. Tela inicial — `M9_titulo`
Toca por cima do vento das Ruínas, que já sopra no título. Calma, chama o jogador para dentro.
```
Main menu theme for a dark fantasy metroidvania about a wandering echo of a forgotten person in a ruined world.
A lone solo cello plays a slow four-note phrase, D, F, E, low A, answered by a distant cracked iron bell and a soft
glass harmonica. Under it, a warm low string drone and faint wordless female voice far away. Melancholic, quiet, inviting,
like standing at the edge of an abyss at dusk. D minor, about 60 BPM. No drums, no lyrics. Seamless loop, no ending,
no big crescendo. Around 2 minutes.
```

### M10. Visão das Ruínas (a primeira visão, sala 9) — `M10_visao_ruinas`
Os Colossos contam como criaram o coração que lembrava de tudo, e como ele gritou. Uns 40 s: começa terno, cresce,
explode no grito (por volta de 20–25 s) e desaba em luto.
```
Cinematic music for a sorrowful vision in a dark fantasy game, about 45 seconds, not looping. Ancient stone giants
remember the day they made a heart that remembered everything. It begins tender and warm: soft low choir humming,
harp, slow strings, like many voices breathing as one. It slowly swells, then around 22 seconds erupts into a
painful choir cry with crashing timpani and dissonant brass, as if a newborn heart screamed with every voice it knew.
Then it collapses into a slow, grieving solo cello playing D, F, E, low A, the last note left unresolved. D minor.
No lyrics.
```

### M11. Visão das Cavernas — `M11_visao_cavernas_v3` (3ª tentativa, 22/12)
Toca depois do Cristal Vivo, ao pegar a Garra. Sombria e melancólica (dev). A cena tem 4 quadros (~23 s): "Aqui guardávamos
o que doía" · "Cada lembrança virava pedra" · "o cristal começou a lembrar por nós" · "Um de nós não soube mais parar.
Ainda está guardando." **Chegou e está no jogo** ("When Stone Meets Glass", Lá menor).

O que deu errado antes: a **1ª** ("Beneath The Glass Floor") era só grave e bumbo; a **2ª** ("Beneath the Still Stone") veio em
Mi bemol **maior**, aguda e alegre, porque pedia celesta, harpa e violinos altos. Agora o violoncelo grave manda, e o que
puxava para o doce está proibido. Ao receber, medir o tom: o gerador nem sempre obedece "minor".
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

### M12. Ruínas (área, troca "Ruinous Laments") — `M12_ruinas`
A primeira área: catedral quebrada, ossos de Colossos, vento. Toca **baixa** por baixo do vento e dos sussurros.
```
Ambient exploration music for vast ruined stone halls built on the bones of fallen stone giants, in a dark fantasy
metroidvania. Sparse and wide: a soft broken pipe organ drone, slow low cello phrases, a distant cracked bell now and
then, faint wind-like string harmonics. Hidden very softly inside, a four-note phrase: D, F, E, low A. Lonely,
ancient, majestic but decayed, never scary. D minor, about 66 BPM. No drums, no vocals, no lyrics. Seamless loop, no
ending, steady texture. Around 2 minutes 30 seconds.
```

### M13. Santuário das Almas (o hub, troca "Cathedral in the forest") — `M13_santuario`
O lugar seguro: a Âncora principal aos pés de um Colosso sentado, a Torre do Sino, os NPCs. Abrigo, mas triste.
```
Ambient music for a quiet shelter for lost wanderers in a dark fantasy metroidvania, the safe hub of the game. A giant
stone colossus sits asleep over a small eternal flame. Gentle harp and lute arpeggios, a soft wordless choir humming
low, warm sustained strings, a far bell tower ringing once in a while. The four-note phrase D, F, E, low A appears on
the harp, softened. Shelter, rest, warmth with old sadness. D dorian, about 60 BPM. No drums, no lyrics. Seamless
loop, no ending. Around 2 minutes 30 seconds.
```

### M14. Guardião (chefe das Ruínas, troca "Laments of the War") — `M14_guardiao`
O primeiro chefe: um gigante de pedra viva com uma glaive, que guarda a passagem por dever. Na metade da vida a casca
racha e sai a energia teal. Como os outros chefes: **uma faixa que cresce** (fase 1 contida, fase 2 cheia).
```
Boss battle music for a dark fantasy game. The boss is a giant guardian of living stone with a huge glaive, a loyal sentinel of ancient ruined halls, solemn rather than evil. First part: heavy and grave, slow war drums, low brass,
deep male choir without words, stone-like percussion. Second part: its stone shell cracks and spectral light pours
out: driving strings, pounding drums, the choir rising, a horn playing D, F, E, low A, tragic and grand. D minor,
100 BPM, same key and tempo in both parts so it can be cut into two loopable parts. No lyrics. About 2 minutes 30
seconds.
```

### M15. Abertura do jogo (cena "Houve um tempo em que nada se perdia…") — `M15_abertura`
Pedido do dev (21/12): **bem suave e melancólica**. A cena tem 11 quadros e dura **~2 min** lendo no ritmo normal.
Marcos (tempo aproximado): 0 s a era em que nada se perdia · 13 s os Colossos choram os ecos · 26 s o coração que
lembra · 38 s os Oráculos · 55 s a Grande Chama Branca · **71 s a Chama se parte** · 84 s nada morre por inteiro ·
96 s os Eco-Vagantes · 106 s "Você é um deles" · 116 s "O Abismo, não" · 121 s "Desperte". A música não explode:
só uma rachadura discreta quando a Chama se parte e, no fim, quase silêncio antes do "Desperte". Não é em laço.
```
Opening cinematic music for a dark fantasy game, very soft and melancholic, about 2 minutes, not looping. A quiet
lullaby for a lost world: felt piano and celesta, warm low strings, a distant wordless female voice. A gentle,
sad melody built on D, F, E, low A. It slowly darkens, colder strings, a far glass harmonica. Near 1:10 a soft
fracture: a low swell and one cracked bell, then sparser and emptier. The last 20 seconds thin out to a single
held cello note and near silence. D minor, about 58 BPM. No drums, no lyrics, no big crescendo.
```

### M7 e M8. Chefes do Pântano e do Vale
O **M7 (Rei dos Esporos)** está na seção **PA**, no fim deste arquivo (23/12). O M8 fica para quando o chat do Vale tiver o chefe definido: use o M2 como modelo (o que ele é, a
fase contida, a explosão, tom e andamento fixos).

---

## Efeitos no ElevenLabs (versão de 21/12)

O primeiro S1 veio do gerador de **música** do Gemini: uma faixa de 57 s com base tocando, de onde só deu para
recortar um ataque. O ElevenLabs Sound Effects faz o som curto e isolado, por isso os prompts abaixo foram reescritos
para ele.

### Como gerar
- **Duração:** não deixe no automático. Use a duração indicada em cada prompt. Ela já conta a cauda do som: o
  ElevenLabs costuma encher o tempo que sobra.
- **Duração também dentro do prompt (dev, 22/12):** todo prompt de som novo **termina com a duração em inglês**
  (`0.5 seconds.`), além de trazê-la no título. Conta no limite de ~210 caracteres.
- **Força do prompt (Prompt Influence):** ~**0,6** de padrão. Suba para 0,7–0,8 se ele inventar coisa (música, voz,
  outro objeto). Desça para 0,4–0,5 nos sons "mágicos" (Eco, Âncora, habilidade), se vierem sem graça.
- **Tamanho do prompt:** o campo cortou um prompt de ~240 caracteres (S6, 21/12). Todos os prompts daqui
  para baixo têm **no máximo ~210**.
- **Laço:** deixe desligado (nenhum destes sons é em laço).
- **Variações:** gere **4** de cada e guarde as **2 melhores**. Golpes, passos e vozes que se repetem muito podem ter
  3, porque o jogo sorteia entre elas.
- **Escolha** a que tiver **começo imediato** (sem silêncio antes), sem música e sem voz humana (fora as vozes V),
  com fim limpo, e que soe como **matéria** do jogo.
- **Salve** em `assets/source/audio_ia/efeitos/` com o nome do código + `_v1`, `_v2`… (ex.: `S1_pickup_v1.mp3`,
  `C3_parry_v2.mp3`). Pode mandar no chat, um de cada vez ou em lote: o agente corta, normaliza, mede o volume contra
  o som antigo e liga no jogo.
- **Licença:** confira nos termos do seu plano do ElevenLabs se o uso **comercial** é permitido e me diga o plano e a
  data (entra no CREDITS).

### O que faz um prompt bom (o padrão usado aqui)
Cada prompt diz, nesta ordem:
1. **o que acontece e de que é feito** (o material do jogo: pedra e cinza, eco/vidro, âmbar/fogo, ferro);
2. **as camadas**, em ordem no tempo ("first… then… finally…");
3. **o espaço** (seco e perto, salão de pedra, caverna, catedral);
4. **o clima** (ruína, melancolia, espiritualidade corrompida);
5. **o que não queremos** (sem música, sem moeda, sem bipe, sem fanfarra, sem voz).

Palavras que o ElevenLabs entende bem: *one-shot, foley, close-mic, dry, short tail, long reverb tail, sub impact,
low thump, whoosh, riser, stinger, transient, crackle, shimmer, ringing, glass harmonic, ember*. Ele entende pior
nomes de notas e emoções abstratas: descreva o **som**, não o sentimento.

### A paleta do jogo (para conferir se a variação "é do Abismo")
| Material | Soa como | Use em |
|---|---|---|
| Pedra e cinza | grave, seco, poeira caindo depois, salão de pedra | Ruínas, Ocos, Guardião, pancadas, quedas |
| Eco (a alma) | tom de vidro suave que repete 2–3 vezes, cada vez mais baixo e abafado | o Vagante, magia, Âncora, Sombra, menus |
| Âmbar e fogo | estalo quente, brasa, vidro grosso, calor | cura, Lascas, Âncora, Lanterneiro |
| Ferro velho | lâmina gasta, corrente, armadura enferrujada | armas, Carrasco, Vagante Partido |

**Nunca:** moeda, "plim" de videogame, bipe eletrônico, sintetizador limpo, fanfarra, trompete heroico, risada,
voz falando palavras.

---

## S. Cerimônias (etapa S2) — pegar, ganhar, descansar, curar

### S1. Pegar item comum no mapa — `S1_pickup` · id `pickup` · **0,8 s** · força **0,75**
Toca muito (veios de âmbar, objetos quebrados): tem que ser **pequeno e agradável**, nunca cansar.
**1ª tentativa (21/12):** com "foley pickup" no começo, o ElevenLabs fez 3 s de "mexer em coisas pequenas": 0,5 s de
ruído antes, seis cliques de vidro bem agudos (9 kHz) espalhados em 1,5 s e nenhum sino tocando. Por isso o prompt
agora começa pelo **sino** e proíbe vários cliques. A duração precisa ser ajustada **à mão** em 0,8 s.
```
A single soft warm glass chime, like a small crystal bowl tapped once gently, mid-pitched and round, ringing for half
a second and echoing once, quieter and darker. Right before it, one tiny dry tick of a bone fragment on stone. Starts
instantly. Dark fantasy ruins, intimate, close. No rattling, no multiple clicks, no high tinkling, no coin, no music.
```
Se ainda vier fino ou "tilintando": troque `mid-pitched and round` por `low and mellow` e suba a força para 0,85.

### S2. Item importante (abre a tela do item) — `S2_item_get` · id `item_get` · **2,2 s** · força 0,6
```
Item acquisition stinger for a dark gothic fantasy game: a deep soft thump like a heavy leather book closing in an
empty stone cathedral, then a slow shimmering swell of crystal glass harmonics over a low bowed string drone, rising
gently and dissolving into a long cathedral reverb. Solemn, mysterious, reverent. No fanfare, no brass, no melody,
no choir words, no coin.
```

### S3. Nova habilidade (a visão, o momento mais importante) — `S3_ability_get` · id `ability_get` · **4 s** · força 0,5
O Vagante **lembra** de algo que já foi. Deve arrepiar, mas triste, não heroico.
```
Spiritual ability unlock: a sharp deep inhale of cold air, a heavy low sub boom that shakes dust from stone, then a
wordless distant choir swell blended with glass harmonica tones that bloom outward and fall back as soft repeating
echoes, each one quieter and more muffled. Vast ruined cathedral space. Awe mixed with grief, sacred and corrupted.
No heroic fanfare, no drums, no lyrics.
```

### S4. Nova arma — `S4_weapon_get` · id novo `weapon_get` · **2,8 s** · força 0,6
Hoje a pedra da arma toca o preparo do ataque forte + a parede quebrando: este som substitui os dois.
```
An old heavy blade slowly pulled free from cracked stone: gritty grinding scrape of rusted steel against rock, small
pebbles falling, then the freed blade rings with a long low metallic hum that wavers and carries a faint ghostly
glass shimmer. Stone hall reverb. Ancient, weighty, solemn. No sword clang fight, no fanfare, no music.
```

### S5. Queimar Âmbar na Âncora (subir de nível) — `S5_amber_burn` · id `amber_burn` · **2,2 s** · força 0,6
```
A chunk of glowing amber resin dropped into a small sacred fire: a soft whoosh as the flame flares up, thick glassy
crackles and popping embers, a warm low resonant hum that rises for a moment and settles back into gentle fire
breathing. Close, warm, reverent, intimate. No explosion, no magic sparkle, no music.
```

### S6. Descansar na Âncora — `S6_anchor_rest` · id `anchor_rest` · **3 s** · força 0,75 (2ª tentativa)
A 1ª tentativa (força 0,5) voltou com 25 s: fogo baixo, quase nada de pano, nenhuma expiração, e o coro só aos 12 s
(hoje no jogo vai só esse coro). Desta vez: **duração 3 s marcada à mão** (se o arquivo vier mais longo, a duração
ficou no automático), força 0,75, e o prompt diz a ordem, com o ajoelhar e a expiração primeiro.
```
Foley in order: worn cloth and leather rustle as a weary traveler kneels on stone, then one long tired human exhale of relief, a small fire crackling softly, a faint low wordless choir hum fading out. No music, no words.
```
O campo do ElevenLabs cortou o prompt longo (~240 caracteres): este tem 220.
Se o coro sumir, troque "a faint low" por "a warm low"; se vier alto demais, por "a barely audible".

### S7. Recuperar o Eco (a Sombra devolve) — `S7_eco_recover` · id `eco_recover` · **1,8 s** · força 0,5
```
A lost soul fragment rushing back to its owner: fast reversed ghostly whisper, a soft deep chest thump, then a pure glass tone echoing three times, fading. Cave reverb, relief. No words, no music, no beep.
```

### S8. Lasca de Âmbar recarregada lutando (aviso da HUD) — `S8_amber_recharge` · id `amber_recharge` · **0,5 s** · força 0,7
Toca no meio da luta: precisa se ouvir sem atrapalhar.
A 1ª tentativa ("_2", força 0,7) voltou só com um tique de 35 ms em 2,4 kHz (um bipe, quase um tom puro) e ruído;
sem estalo e sem o tom quente. Não entrou no jogo. 2ª tentativa: força **0,5**, duração **0,6 s**.
**Resolvido sem gerar (21/12):** a 2ª tentativa também falhou; o som foi montado do S5 (fogo pegando) e do S1 (sino), em `build_ia_sfx.py`. O prompt fica só de registro.
```
Glowing amber reigniting in a small iron holder: a crisp ember pop, a burst of soft fire crackle and a low warm glassy hum that fades fast. Close, dry, 0.5 s. No beep, no pure tone, no coin, no chime.
```

### S9. Curar (a lasca se esfarela no peito) — `S9_heal` · id `heal` · **1 s** · força 0,6
O jogador ouve isso o tempo todo: quente e curto.
```
A small amber crystal crushed in a gloved hand: brittle glassy crumble, a warm ember crackle, then a soft rising breathy warm tone, ending quickly. Close, dry, intimate. No sparkle, no choir, no music.
```

---

## C. O Vagante e o combate (etapa S3) — hoje quase tudo sintetizado

Estes tocam **centenas de vezes**: prefira as variações **secas, curtas e sem enfeite**. Guarde 2–3 de cada.

### C1. Pulo — `C1_jump` · id `jump` · **0,4 s** · força 0,7
```
Foley one-shot of a cloaked wanderer jumping: worn leather boot pushing off dusty stone, short cloth flutter, tiny grit scatter. Dry, close, very short. No voice, no grunt, no whoosh.
```

### C2. Aterrissar — `C2_land` · id `land` (e `land_heavy`, numa variação mais pesada) · **0,5 s** · força 0,7
```
Foley one-shot: a light armored wanderer landing on old stone, soft boot thud, cloth settling, a little dust and grit.
Dry, close, short tail. No voice, no metal clang.
```
Pesada: troque o começo por `a heavy fall landing hard on old stone, deep thud, gravel scattering,`.

### C3. Esquiva (dash) — `C3_dash` · id `dash` · **0,45 s** · força 0,6
```
Fast dash whoosh of a ghostly wanderer: sharp swish of heavy cloth and air, a faint glassy shimmer in the tail like an afterimage. Short, dry, punchy. No laser, no wind howl, no voice.
```

### C4. Aparar (parry) — `C4_parry` · id `parry` · **0,7 s** · força 0,7
O som mais importante do combate: tem que **estalar** e dar prazer.
```
Perfect parry: a sharp bright clash of two old steel blades, a crisp transient with a short glassy ring decaying fast, a tiny spark crackle. Stone hall, short reverb. No whoosh, no voice.
```

### C5. Golpe que não se apara (aviso laranja) — `C5_unparryable` · id `unparryable` · **0,7 s** · força 0,7 (2ª tentativa)
No jogo, o Guardião **pisca em laranja duas vezes em ~0,5 s** antes do golpe: o som acompanha as duas piscadas.
A 1ª tentativa ("_1") veio como um **sino**: começa no máximo (e estourando), não sobe, e toca uma nota em ~430 Hz que
some em 4 s. "Sting", "warning" e "ominous" puxam para música; por isso saíram. Desta vez: matéria (ferro em brasa),
duas batidas rápidas, e proibido sino e nota longa.
```
Two quick sharp hisses of red-hot iron flaring, like a glowing blade drawn from a forge, each with a fiery whoosh and ember crackle. Fast, bright, urgent. No bell, no ringing, no drone, no music.
```
Se vier só uma batida, troque "Two quick sharp hisses" por "A double hiss, two fast bursts,".

### C6. Ataque forte: preparo, golpe e acerto — `C6_heavy_*` · ids `heavy_windup`, `heavy_swing`, `heavy_hit`
- **Preparo** (0,7 s, força 0,6):
```
A heavy weapon slowly raised for a charged strike: leather grip creaking, low strained metallic hum building up,
faint grit falling. Close, tense, short. No voice, no music.
```
- **Golpe** (0,6 s, força 0,7):
```
A heavy old blade swung with full force: deep thick whoosh of air and cloth, low and powerful. Dry, short. No impact,
no voice.
```
- **Acerto** (0,8 s, força 0,7):
```
A heavy blade striking a body of stone and ash: deep crunchy impact, cracking stone, ash and dust bursting, short low
thump underneath. Stone hall reverb, short tail. No metal clang, no voice.
```

### C7. Postura quebrada — `C7_posture_break` · id `posture_break` · **1 s** · força 0,6
```
An enemy's guard breaking: sharp crack of stone and old armor splitting, a heavy stagger thud, then a short hollow ring like a cracked bell fading. Stone hall reverb. No voice, no explosion, no music.
```

### C8. Golpe de misericórdia — `C8_mercy_strike` · id `mercy_strike` · **1,3 s** · força 0,6
**2ª tentativa** (a 1ª veio só com grave abaixo de 200 Hz, um zumbido de 4 s que some em caixa pequena; "sub boom" e "deep" saíram). Força 0,7.
```
A blade driven hard through stone armor: a sharp metallic stab, a crunch of cracking stone, then a short hollow ghostly whoosh fading upward. Punchy, mid and high. No sub-bass drone, no music.
```

### C9. Magia: conjurar e acertar — `C9_cast`, `C9_spell_impact` · ids `cast`, `spell_impact`
- **Conjurar** (0,6 s, força 0,5):
```
A wandering soul casts a spectral echo: a quick rush of cold air, a bright glassy tone that blooms and launches forward with a soft whoosh. Ghostly, clean, short. No laser, no zap, no voice.
```
- **Acertar** (0,6 s, força 0,6):
**2ª tentativa do acertar** (a 1ª veio só com chiado acima de 6 kHz). Força 0,7.
```
A small spectral orb hitting a stone wall: a soft glassy thump, a quick burst of tiny chiming glass shards, a short fading shimmer. Punchy, close. No hiss, no static, no laser, no explosion.
```

### C10. O Vagante morre — `C10_player_death` · id `player_death` · **2,5 s** · força 0,5
**2ª tentativa** (a 1ª veio só com um tom de vidro contínuo de 4 s; o tom saiu do prompt; se fizer falta, somo uma camada de vidro no jogo). Força 0,7.
```
A tired wanderer falls dead: a short pained gasp, knees and body hitting stone with cloth and light armor, then dry ash crumbling and scattering. Empty stone hall. No tone, no choir, no music, no scream.
```

### C11. Volta ao chão seguro depois do espinho — `C11_hazard_return` · id `hazard_return` · **0,8 s** · força 0,6
**2ª tentativa** (a 1ª veio com dois tons puros subindo devagar por 3 s; no jogo a volta leva 0,35 s). Duração **0,5 s**, força 0,7.
```
A spirit snapped back to safe ground: a fast reversed whoosh, a quick cloth flutter and a light boot landing on stone. Very short, dry. No tone, no hum, no music, no beep.
```

### C12. Parede falsa quebrando — `C12_wall_break` · id `wall_break` · **1,8 s** · força 0,7
```
A cracked old stone wall collapsing to reveal a hidden passage: sharp crack, heavy blocks breaking and tumbling, rubble rolling, dust settling. Stone hall reverb. No music, no voice.
```

### C13. Porta de pedra abrindo — `C13_door_open` · id `door_open` · **2,5 s** · força 0,7
```
A massive ancient stone door grinding open: deep heavy stone-on-stone scraping, a low rumble, iron mechanism clunk,
dust falling. Echoing ruined hall. No music, no voice, no creaky wooden door.
```

### C14. Ataque leve — `C14_swing` · id `swing` · **0,35 s** · força 0,7
O som mais repetido do jogo: curto, leve e que não cansa. Gere 6 e guarde **3** (o jogo sorteia entre elas).
```
A light old sword swung fast by a ghostly wanderer: short crisp swish of air, a faint glassy shimmer at the tip. Dry, close, quick. No impact, no metal ring, no voice. 0.35 seconds.
```

### C15. Pogo (golpe para baixo que quica) — `C15_pogo`, `C15_pogo_soft` · ids `pogo`, `pogo_soft` · força 0,7
- **Preciso** (acertou em cheio: inimigo, espinho; **0,5 s**; guarde 2):
```
A sword tip striking down on a hard shell, then bouncing up: a crisp sharp tick of steel on stone, a short springy upward whoosh, tiny glass shimmer. Dry, close. No voice, no ring. 0.5 seconds.
```
- **Fraco** (quicou de raspão; **0,45 s**; guarde 2):
```
A sword tip glancing down off soft ground and bouncing up: a dull muffled tap, a soft short upward swish of cloth and air. Dry, close, quiet. No ring, no voice. 0.45 seconds.
```

### C16. Mariposa de Cinza — `C16_mariposa_*` · ids `moth_windup`, `moth_dive`, `moth_death` · força 0,7
Asas de pó e cinza, chiado seco: nada de pássaro, morcego ou inseto de verão. Gere 4 de cada e guarde 2.
- **Aviso do mergulho** (**0,5 s**, o tempo exato do aviso no jogo):
```
A large ash moth rearing up before a dive: dry dusty wings flaring with a papery rustle, a thin raspy hissing screech rising, ash puffing. Close, eerie. No bird, no bat squeak, no voice. 0.5 seconds.
```
- **Mergulho** (**0,5 s**):
```
A large ash moth diving fast: a sharp papery wing whoosh passing by, dry dust trailing behind, quick swell then cut. Dry, close. No wind howl, no laser, no voice, no impact. 0.5 seconds.
```
- **Morte** (**1,2 s**):
```
A large ash moth struck down: a brittle papery crunch, a weak fading raspy hiss, wings crumbling into dry ash and dust drifting down. Quiet, melancholic. No squeal, no splat, no voice. 1.2 seconds.
```

### C17. Laje que vira — `C17_laje_*` · ids `slab_creak`, `slab_tip`, `slab_return` (novo) · força 0,7
Laje de pedra pendurada por **uma** corrente: ao pousar, treme por 0,55 s (aviso), vira em 0,22 s e derruba quem está em cima; 2,2 s depois volta ao lugar em 0,6 s. Pedra e ferro velho, nada de madeira. Gere 4 de cada e guarde 2.
- **Aviso** (**0,6 s**, cobre o tremor):
```
A heavy stone slab hanging by one rusty chain starts to give way: the chain creaks and rattles under strain, stone grinding, grit trickling down. Tense, close. No music, no voice. 0.6 seconds.
```
- **Virar** (**0,9 s**):
```
A hanging stone slab suddenly tipping over: a loud chain clank snapping taut, heavy stone swinging and scraping, dust and pebbles falling. Stone hall reverb. No crash, no explosion, no voice. 0.9 seconds.
```
- **Voltar ao lugar** (**1,0 s**; hoje a volta não tem som):
```
A heavy stone slab swinging back level on its chain: slow rusty chain rattle, a low stone groan, a soft dull thud as it settles, a little dust. Stone hall reverb. No music, no voice. 1.0 seconds.
```

---

## G. O Guardião (chefe das Ruínas, etapa S3) — trocar o conjunto sintetizado

Ele é **armadura de pedra viva com energia teal**. Os sons dele não devem lembrar os do Carrasco (ferro).

| Código | id | Duração | Prompt |
|---|---|---|---|
| G1 | `guardiao_windup` | 0,7 s (2ª) | `A huge stone arm lifting a heavy weapon: loud grinding and cracking of stone joints, pebbles falling, a creak building tension. Close, crunchy, mid-range. No sub-bass drone, no hum, no voice.` |
| G2 | `guardiao_strike` | 0,6 s (2ª) | `A giant stone blade swung fast: a heavy whoosh of air with a gritty stone rasp, quick swell then cut. No tone, no hum, no drone, no impact, no voice.` |
| G3 | `guardiao_impact` | 1,2 s | `A colossal stone weapon slamming into a stone floor: massive low boom, cracking floor tiles, rubble bursting, dust raining down. Huge stone hall reverb. No metal clang, no voice.` |
| G4 | `guardiao_energy` | 1,0 s (2ª) | `Spectral energy charging inside a stone statue: a bright glassy hum rising in pitch, crackling sparks and trembling stone shards, then a sudden cut. No laser, no zap, no sub-bass.` |
| G5 | `guardiao_wave` | 1,2 s | `A shockwave of spectral energy rolling along a stone floor: deep rumble sweeping past, glassy teal shimmer, stones rattling. No explosion, no voice.` |
| G6 | `guardiao_phase` | 2,5 s | `A wounded giant of living stone breaking into its second form: stone shell cracking apart, a deep groaning rumble, then a cold energy surge with an echoing glass roar. No music, no voice.` |
| G7 | `guardiao_sink` | 2,0 s | `A huge stone guardian sinking down into the floor: heavy grinding, stone settling, a long low rumble fading, dust pouring. No voice.` |
| G8 | `guardiao_death` | 3,5 s | `A giant of living stone collapsing in death: a long cracking groan, massive pieces falling and shattering, then a soft echoing glass tone fading into silence. No music, no voice.` |

**2ª tentativa de G1, G2 e G4** (21/12): a 1ª veio só com ronco ou tom grave abaixo de 200 Hz ("deep rumble",
"deep heavy whoosh" e "teal energy hum" puxaram para o grave). Os prompts novos pedem o detalhe médio e agudo
(pedra rangendo, ar, vidro subindo) e proíbem o grave contínuo. Força **0,7**.

Duração e força: a da tabela; força **0,6**.

---

## U. Interface (etapa S5)

Discretos, secos, **do mundo** (pedra, papel velho, vidro do eco). Duração 0,2–0,5 s, força **0,7**, guarde 2.

| Código | id | Prompt |
|---|---|---|
| U1 | `ui_move` | `Very short subtle UI tick: a tiny pebble tapped on old stone, soft and dry, almost inaudible tail. No beep, no click of plastic.` (0,2 s) |
| U2 | `ui_confirm` | `Short UI confirm: a soft stone tap followed by a small clear glass tone with a quick faint echo. Gentle, dry. No beep, no chime melody.` (0,4 s) |
| U3 | `ui_back` | `Short UI back sound: a soft muffled stone tap with a low dull tone, slightly downward. Dry, subtle. No beep, no whoosh.` (0,3 s) |
| U4 | `ui_open` | `Opening an old journal menu: worn heavy parchment page turned, soft leather cover shifting. Close, dry, short. No music.` (0,5 s) |

---

## V. Vozes dos chefes e inimigos — gerar 4–6 de cada, guardar 3

Sem palavras: só respiração, gemido, rosnado e o material do bicho. Força **0,6–0,7** (sobe se vier fala humana).

### V1. Carrasco — `V1_carrasco_esforco_*` · 0,9 s
```
A huge masked executioner's short effort grunt before an axe swing: deep strained breath, a heavy bull-like growl muffled through an iron mask, chains rattling. Single grunt. No words, no music.
```
Morte (3,5 s): `A huge executioner dying: a long exhausted groan through an iron mask that weakens, then heavy armor, a giant axe and chains collapsing onto a wet stone floor. Cellar reverb. No words, no music.`

### V2. Lapidário — `V2_lapidario_*` · 0,8 s
```
A gaunt inhuman crystal-cutter preparing to strike: a dry rasping hiss with tiny clicks, like glass ground inside a throat, thin blades scraping. Quiet, precise, unsettling. No words, no scream.
```

### V3. Cristal Vivo — `V3_cristal_vivo_*`
Despertar (3 s): `A colossal living crystal awakening underground: a huge resonant groan of glass under pressure, a faint wordless choir trapped inside, crackling shards, dripping water. Vast cave reverb. No words, no music.`
Troca de fase (3 s): `A colossal living crystal splitting open: a sharp piercing glass shriek that breaks into a deep mournful choir drone, shards raining down. Vast cave reverb. No words, no music.`

### V4. Eco Retido — `V4_eco_retido_*` · 0,8 s
```
The trapped echo of a long-dead swordsman: a short breathy whispered battle exhale, heavily reverberated, with a
reversed ghostly tail that repeats once, softer. Spectral, sad. No words, no scream.
```

### V5. Golem de Cristal — `V5_golem_*` · 1,1 s
```
A heavy golem of rock and crystal preparing a slam: grinding stone joints, a deep strained rumble and crystal shards
chiming as it moves. Massive, slow. No voice, no metal.
```

### V6. Sombra do Eco (Fase 3) — `V6_sombra_*` · 0,8 s
A Sombra é o **som do Vagante invertido e abafado**.
```
A dark shadow copy of a wandering soul preparing to strike: a muffled reversed breath, a low distorted whisper as if underwater, faint ash crackle. Ghostly, wrong. No words, no scream, no music.
```
Desfazer (2,5 s): `A shadow made of ash dissolving: soft crumbling ash, a reversed whisper fading, then a pure glass tone rising from it and echoing away. No words, no music.`

---

## Q. Cutscenes (22/12): intro e visões
Hoje estes momentos tocam sons sintetizados, só para marcar o tempo certo. O gravado entra no mesmo lugar, sem mudar a cena.
Gere 2 a 4 de cada e guarde o melhor. **Comece por Q7, Q10, Q11 e Q2:** são os que mais pesam. Q12 e Q13 são laços (marque *loop*
se a ferramenta oferecer).

### Q1. `Q1_cine_eco` · **4 s** · força 0,5
```
A single distant glass droplet tone falling into a bottomless stone abyss: one soft clear note, then its echo answering twice, fainter each time, long dark cavern reverb. Lonely, beautiful. No music, no voice, no wind. 4 seconds.
```

### Q2. `Q2_cine_cinzel` · **3 s** · força 0,7
```
A colossal stone giant striking a huge chisel with a hammer, once: a hard bright crack of stone, an immense low weight behind it, chips scattering down a cliff, the blow echoing across a canyon. One strike only. No music, no voice. 3 seconds.
```

### Q3. `Q3_cine_coro` · **8 s** · força 0,4
```
A crowd of monks murmuring a prayer in a vast stone cathedral, heard from far away: low overlapping whispers and hummed breath, no understandable words, slow swell and fade. Solemn, slightly wrong. No melody, no instruments. 8 seconds.
```

### Q4. `Q4_cine_vozes` · **5 s** · força 0,5
```
Hundreds of forgotten memories speaking at once: overlapping breathy whispers of men, women and children, unintelligible, circling and rising in number until they almost become a scream, then cut. No understandable words, no music. 5 seconds.
```

### Q5. `Q5_cine_arranca` · **3 s** · força 0,6
```
A memory being pulled out of a sleeping person's head: a thin glassy thread stretching and trembling higher, a delicate snap, then a soft empty human exhale. Cold, intimate, disturbing. No music, no words. 3 seconds.
```

### Q6. `Q6_cine_suga` · **1,8 s** · força 0,6
```
All the air in a cathedral sucked inward before an explosion: a fast rising reversed rush of wind, trembling glass and low rumble that grows and then cuts abruptly to total silence. No impact at the end, no music. 1.8 seconds.
```

### Q7. `Q7_cine_estilhaco` · **6 s** · força 0,5
```
A sacred flame shattering above a cathedral: a gigantic crack like glass and thunder together, stained glass windows bursting, a deep shockwave rolling across the land, burning fragments screaming away into the sky in different directions. No music, no voices. 6 seconds.
```

### Q8. `Q8_cine_impacto` · **4 s** · força 0,6
```
A burning meteor fragment hitting the earth several kilometers away: a deep delayed boom, ground trembling, distant rocks and fire settling, a long low echo across empty hills. One impact only. No music. 4 seconds.
```

### Q9. `Q9_cine_portas` · **2 s** · força 0,7
```
A heavy wooden village door slammed shut in fear, then an iron bolt pushed across it, heard from outside in a cold empty street. Short natural reverb. No footsteps, no voices, no music. 2 seconds.
```

### Q10. `Q10_cine_grito` · **6 s** · força 0,4
```
A being made of thousands of memories screams with every mouth it remembers: a huge dissonant wail of many human voices together, men, women and children, breaking into shattering crystal and collapsing stone, then a long empty reverb. Terrifying and heartbreaking. No words, no music. 6 seconds.
```

### Q11. `Q11_cine_queda` · **5 s** · força 0,6
```
A giant made of stone falling to its knees and dying: cracking joints, one enormous ground-shaking impact, a slow slide of rubble and dust, and a last hollow breath leaving the stone. No music, no words. 5 seconds.
```

### Q12. `Q12_cine_vento_abismo` · **12 s** · força 0,5
```
Seamless loop of the inside of a bottomless abyss: very low hollow wind breathing slowly in and out, faint water drops far below, a barely audible distant hum like a sleeping giant. Dark, wide, still. No melody, no voices, no sudden sounds. 12 seconds.
```

### Q13. `Q13_cine_vento_ruinas` · **12 s** · força 0,5
```
Seamless loop of cold wind crossing a ruined battlefield of giant statues: long soft gusts, fine ash and sand sliding over stone, a torn cloth banner flapping far away. Desolate. No melody, no birds, no voices. 12 seconds.
```

---

## AB. A abertura sem texto (22/12)
Feitos sob medida para cada plano de `proposta_abertura_sem_texto.md`. **O coração fica como está** (o dev aprovou). Estes substituem
Q1, Q3, Q4, Q6 e Q10 a Q13 **na abertura**; os outros Q esperam a decisão sobre a intro antiga. Gere 2 a 4 de cada; comece pelos ⭐.
AB10 e AB11 são laços (marque *loop*).

### AB1 ⭐. `AB1_abertura_luz_pousa` · **5 s** · força 0,5
Onde: plano 2: a luz cai e pousa na palma (toca aos 3,6 s).
```
A tiny living light falling slowly through a vast dark abyss and landing softly on a palm of stone: a faint glassy shimmer drifting down, almost nothing, then after three and a half seconds one small warm crystalline touch with a long deep cavern echo. Intimate, sacred, lonely. No music, no melody, no voice. 5 seconds.
```

### AB2. `AB2_abertura_mao_fecha` · **4 s** · força 0,6
Onde: plano 2: os dedos de pedra se fecham.
```
A colossal stone hand closing its fingers very slowly and gently: deep low granite grinding, tiny dry cracks, a little dust and grit trickling down. Enormous but tender, close and quiet. No impact, no music, no voice. 4 seconds.
```

### AB3 ⭐. `AB3_abertura_colosso_suspiro` · **6 s** · força 0,5
Onde: plano 3: o Colosso ergue o olhar e fecha os olhos.
```
An ancient giant made of stone taking one slow deep breath and letting it go in grief: air moving through a cavernous chest, faint rock creaking, the exhale trembling and fading into silence. One breath only, very low, not a monster, not a growl. No words, no music. 6 seconds.
```

### AB4. `AB4_abertura_vozes_coracao` · **7 s** · força 0,5
Onde: plano 4: todos dão a sua luz ao coração.
```
Hundreds of soft human whispers flowing inward toward one point in the dark: men, women and children breathing half-forgotten words, unintelligible, slowly gathering closer and denser, warm at first and uneasy at the end. No understandable words, no melody, no music. 7 seconds.
```

### AB5 ⭐. `AB5_abertura_rachadura` · **1 s** · força 0,7
Onde: plano 5: a rachadura cresce (gere 4 diferentes).
```
A single deep crack splitting through a huge block of crystal under pressure: sharp dry snap, a low stone thud beneath it, small glass splinters settling. Dangerous, heavy, close. One crack only. No music, no voice. 1 second.
```

### AB6. `AB6_abertura_suga` · **2 s** · força 0,6
Onde: plano 5: tudo é sugado antes do silêncio.
```
All the air and sound of an immense cavern being sucked into one point: reversed low wind rising fast, glass trembling, a growing sub rumble, then cut abruptly to total silence. No impact at the end, no music, no voice. 2 seconds.
```

### AB7 ⭐. `AB7_abertura_olho_abre` · **1,5 s** · força 0,6
Onde: plano 6: o olho se abre no silêncio.
```
A gigantic eye opening suddenly in total silence: a wet heavy eyelid peeling apart mixed with thin crystal scraping, then one very low sub pulse that dies at once. Close, wrong, frightening. No scream, no music, no voice. 1.5 seconds.
```

### AB8 ⭐. `AB8_abertura_grito` · **6 s** · força 0,4
Onde: plano 7: o grito.
```
A being made of thousands of memories screaming with every mouth it remembers: a huge dissonant wail of men, women and children together, breaking into shattering crystal and collapsing stone, then a long empty reverb. Terrifying and heartbreaking, not a monster roar. No words, no music. 6 seconds.
```

### AB9. `AB9_abertura_colossos_caem` · **5 s** · força 0,6
Onde: plano 7: os Colossos caem.
```
Several stone giants falling to their knees far away in the dark, one after another: three enormous muffled ground-shaking impacts at uneven intervals, rubble sliding, dust settling into silence. No voices, no music. 5 seconds.
```

### AB10. `AB10_abertura_vento_estatua` · **15 s** · força 0,5
Onde: plano 8: só a cinza e o estandarte (laço).
```
Seamless loop of a cold low wind crossing an empty ruined battlefield: long soft gusts, fine ash brushing over stone, a torn heavy cloth banner moving now and then. Desolate, still, very quiet. No birds, no voices, no melody, no sudden sounds. 15 seconds.
```

### AB11. `AB11_abertura_fundo_abismo` · **15 s** · força 0,5
Onde: planos 2 a 5 e 9: o ar do Abismo (laço).
```
Seamless loop of the air inside a bottomless stone abyss: a very low hollow drone breathing slowly in and out, distant water drops far below, faint trembling rock. Dark, wide, calm. No melody, no voices, no sudden sounds. 15 seconds.
```

### AB12a. `AB12a_abertura_brasa_apaga` · **2 s** · força 0,8
Onde: plano 9: a brasa quase apaga. (O AB12 único saía sem nexo: três acontecimentos num prompt só.)
```
Dying campfire ember, very quiet soft crackles fading out, close-up recording, dry. 2 seconds.
```

### AB12b. `AB12b_abertura_brasa_acende` · **1,5 s** · força 0,8
Onde: plano 9: a brasa volta a acender.
```
Small flame igniting softly, gentle low fire whoosh, close-up recording, dry. 1.5 seconds.
```

### AB13. `AB13_abertura_capa_vento` · **8 s** · força 0,5
Onde: plano 10: a capa do Vagante ao vento.
```
A heavy torn cloak moving in a cold night wind on an open plain, heard from close by: slow cloth folds flapping softly, loose threads, long low gusts in the distance. Lonely and steady. No footsteps, no birds, no music, no voice. 8 seconds.
```

---

## AR. A visão das Ruínas: a corrida do Veloz (22/12)
Gere 2 a 4 de cada; comece pelos ⭐. O coração, o grito, os ventos e o fundo do Abismo vêm da abertura.

### AR1 ⭐. `AR1_visao_passo` · **1 s** · força 0,7
Onde: planos 1 e 2 (gere 3 diferentes).
```
One single footstep of a colossal stone giant slamming onto old flagstones: huge deep thud, stone cracking under the weight, grit scattering. One step only. No music, no voice. 1 second.
```

### AR2 ⭐. `AR2_visao_desaba` · **8 s** · força 0,6
Onde: planos 2 e 4: o chão caindo atrás dele.
```
Continuous collapse of a huge stone floor falling into a bottomless abyss, getting closer and louder: cracking slabs, heavy blocks tumbling, deep rumble below. No explosion, no music, no voice. 8 seconds.
```

### AR3. `AR3_visao_folego` · **6 s** · força 0,5
Onde: plano 3: ele corre e respira.
```
Heavy tired breathing of an ancient stone giant while running: three deep slow breaths, hollow cavernous chest, faint rock creaking. Sad and determined, not a monster, not a growl. No words, no music. 6 seconds.
```

### AR4 ⭐. `AR4_visao_vira_pedra` · **4 s** · força 0,6
Onde: plano 5: a mão se abre e vira pedra.
```
Living flesh slowly hardening into stone: dry creaking, fine cracks spreading, a last long grind, then stillness. Close and quiet. No impact, no music, no voice. 4 seconds.
```

### AR5 ⭐. `AR5_visao_pega_luz` · **3 s** · força 0,7
Onde: plano 6: a luva pega a luz.
```
Soft leather glove gently lifting a small glowing glass object from dusty stone: faint cloth rustle, dust slipping, one delicate warm crystalline shimmer. Intimate, quiet. No music, no melody, no voice. 3 seconds.
```

---

## AC. A visão das Cavernas: a última lição (22/12)
Planos em `docs/01_game_design/proposta_visao_cavernas.md`. O resto (coração, pega a luz, rachadura, vento) já existe.

### AC1 ⭐. `AC1_licao_corte` · **1 s** · força 0,7
Onde: planos 1 e 5: um corte da lapidação (gere 3 diferentes).
```
One single slow clean cut of a sharp crystal blade carving a hard crystal: a thin precise glassy scrape, a tiny chip falling on wood. One cut only. Close and quiet. No ringing bell, no music, no voice. 1 second.
```

### AC2 ⭐. `AC2_licao_fio` · **2 s** · força 0,6
Onde: plano 2: o fio da lembrança é cortado, e tudo se cala.
```
One tight thin string stretched to its limit, then snapped by a blade: a faint strained creak, one dry clean snap, then nothing. Close, in total silence. No echo, no music, no voice. 2 seconds.
```

### AC3 ⭐. `AC3_licao_lamina_cai` · **2 s** · força 0,7
Onde: plano 3: a lâmina escapa da mão.
```
One short knife slipping from a hand and falling flat on an old wooden table: one clear hit, two small rattles, then still. Lonely, in a quiet cave. No scream, no music, no voice. 2 seconds.
```

### AC4 ⭐. `AC4_licao_cristal_cresce` · **8 s** · força 0,6
Onde: plano 6: o cristal engole a sala.
```
Crystals growing fast over stone and wood: constant glassy cracking and creaking, wooden shelves splintering under pressure, a deep low rumble underneath, dense and unbroken from start to end. No explosion, no bells, no music, no voice. 8 seconds.
```

### AC5 ⭐. `AC5_licao_garra_rasga` · **3 s** · força 0,7
Onde: plano 6: a mão arranca três riscos da rocha.
```
Giant hard claws tearing slowly down a rock wall: one long heavy grinding scrape, stone breaking away, rubble falling at the end. One scrape only. No creature, no growl, no music, no voice. 3 seconds.
```

---

## EV. Última Vigília (elite da Vila, 22/12)
Ferro velho, cinza e fogo. Os demais (passo, apanhar) usam os do Vagante Partido.

### EV1. `EV1_vigilia_windup` · **0,9 s** · força 0,7
```
A weary armored watchman raising a long chipped sword: heavy coat cloth moving, old leather straining, a tired breath held in. Tension at the end. No impact, no words, no music. 0.9 seconds.
```

### EV2. `EV2_vigilia_attack` · **0,6 s** · força 0,7
```
A long heavy blade cutting down fast through cold air and scraping stone at the end, with a small rattle of an iron lantern chain. Short and dry. No voice, no music. 0.6 seconds.
```

### EV3. `EV3_vigilia_lanterna_warn` · **0,9 s** · força 0,7
```
An iron lantern lifted by its chain while its flame roars up: chain links clinking, hinge creaking, fire swelling with a rising whoosh that stays unresolved. No impact, no music. 0.9 seconds.
```

### EV4. `EV4_vigilia_lanterna_slam` · **1,4 s** · força 0,7
```
An iron lantern smashed against a stone bridge: a heavy metal clang, glass cracking, burning oil spreading fast along the ground with a low roar. No explosion, no voice, no music. 1.4 seconds.
```

### EV5. `EV5_vigilia_acende` · **1,6 s** · força 0,6
```
A steel blade dragged slowly across an open lantern flame and catching fire: long metallic scrape, oil hissing, fire running up the edge with a deep soft whoosh. No voice, no music. 1.6 seconds.
```

### EV6. `EV6_vigilia_fogo_corte` · **0,7 s** · força 0,7
```
A burning sword swung down fast: a rush of fire tearing the air, a sharp steel edge inside it, embers crackling out. Short. No voice, no music. 0.7 seconds.
```

### EV7. `EV7_vigilia_voz` · **0,8 s** · força 0,6
```
A tired, hollow old guard exhaling with effort inside a deep hood, half breath half groan, dry as ash. Single short grunt. No words, no scream, no music. 0.8 seconds.
```

### EV8. `EV8_vigilia_death` · **4 s** · força 0,5
```
The last guard of a bridge dying: a long relieved exhale, a sword falling on stone, a body crumbling softly into dry ash, a small iron lantern set down, and at the very end its flame going out with a tiny sigh. No words, no music. 4 seconds.
```

---

## EG. Golem Espelhado (elite das Cavernas, 22/12)
Pedra e vidro polido, mais agudo que o Golem comum, que empresta a voz, a morte e o sacudir.

### EG1. `EG1_golem_espelhado_reflete` · **0,7 s** · força 0,7
```
A bolt of magic bouncing off a polished crystal mirror: a bright hard glass ping, the energy bending and flying back with a short shimmer. Clean, clear. No explosion, no music. 0.7 seconds.
```

### EG2. `EG2_golem_espelhado_fileira_warn` · **0,8 s** · força 0,7
```
Crystal growing under a stone floor about to erupt: tight cracking and squeaking of glass under pressure, rising in pitch, unresolved. No impact, no music. 0.8 seconds.
```

### EG3. `EG3_golem_espelhado_fileira` · **0,7 s** · força 0,7
```
A cluster of sharp crystals bursting up through a stone floor: one violent crack, glass blades ringing, small shards falling. Short. No voice, no music. 0.7 seconds.
```

### EG4. `EG4_golem_espelhado_quebra` · **2,2 s** · força 0,6
```
Large mirror crystal plates bursting off a stone golem's body: cracks racing through glass, a big bright shatter, heavy shards crashing on a stone floor, bronze clamps ringing last. No voice, no music. 2.2 seconds.
```

### EG5. `EG5_golem_espelhado_slam` · **1,2 s** · força 0,7
```
A huge crystal mace slamming into a stone cave floor and getting stuck: massive low impact, stone cracking, the crystal club humming like a struck glass bell. No voice, no music. 1.2 seconds.
```

---

## PA. Pântano da Podridão (feat/pantano, 23/12)
Paleta de som da área (`audio_bible.md`, 2.2): **borbulhas, lama, insetos, água parada**, mais o que é só do Pântano:
**papel molhado** (a academia afogada) e **a respiração** (o Rei respira pela área inteira). Material novo: **fungo e
lama**, mole, úmido e abafado; nunca pedra seca nem vidro brilhante. Ids com o prefixo `pantano_`. Layout e golpes:
`docs/01_game_design/layout_pantano.md` e `inimigos_pantano.md`. Salve em `assets/source/audio_ia/efeitos/pantano/`.

**Sons guardados que sugiro usar (2.4), antes de gerar outros:**
- **Golpe final no Rei:** o `S3_ability_get_v2_reserva.wav` (baque enorme no golpe, coro na queda). O Rei é o chefe da
  área e a respiração do Pântano para para sempre ali: é o momento para o qual esse som foi guardado. Se você aprovar,
  não precisa do PA-R12 (morte do Rei): eu uso o guardado e ponho só o PA-R11 (o fungo caindo como neve) por cima.
- **Ganhar o Pulo Duplo:** o `ability_get` (S3) que já existe, como em toda habilidade. Nada novo.

### PA-A. A área: respiração, lodo, chapéus, névoa

#### PA1. `PA1_pantano_inspira` · id `pantano_inspira` · **2 s** · força 0,6
O aviso que toca em **todas as salas** antes da névoa: tem que ser reconhecível de olhos fechados.
```
A giant slow inhale heard from far away through a swamp: a deep wet airy suction rising in pitch, reeds rustling toward it, bubbles drawn in. Huge, organic, unresolved. No voice, no music. 2 seconds.
```

#### PA2. `PA2_pantano_expira` · id `pantano_expira` · **4 s** · força 0,6
```
A giant heavy exhale rolling across a swamp: a low warm damp breath, mist hissing out of holes in mud, spores pattering softly, fading slowly. Organic, tired. No voice, no music. 4 seconds.
```

#### PA3. `PA3_pantano_lodo` · id `pantano_mud` · **0,8 s** · força 0,7
Toca quando o Vagante cai no lodo (77 de dano): tem de doer, não só molhar.
```
A body plunging into thick toxic bog sludge: a heavy wet slap, a sucking gulp, angry bubbles bursting with a faint acid sizzle. Close, dry. No voice, no music. 0.8 seconds.
```

#### PA4. `PA4_pantano_chapeu` · id `pantano_cap` · **0,5 s** · força 0,7
O pogo no chapéu de cogumelo: um quique **macio e alegre** no meio de tanta coisa ruim.
```
A boot bouncing off a big springy mushroom cap: a soft rubbery thump, a short elastic wobble, a puff of spores. Close, dry, light. No cartoon boing, no music. 0.5 seconds.
```

#### PA5. `PA5_pantano_aneis` · id `pantano_aneis` · **1,2 s** · força 0,5
Quando o Vagante passa perto dos **dois anéis** de cogumelo (o sinal do Pulo Duplo). Baixinho, uma pista, não um alarme.
```
Two soft glowing mushroom rings humming one after the other, the second a little higher: a faint airy glass tone echoing twice, damp and gentle. Very quiet. No music, no voice. 1.2 seconds.
```

#### PA6. `PA6_pantano_monta_cargas` · id `pantano_lift` · **2,5 s** · força 0,7
A trava do monta-cargas da Torre solta (o atalho) e a plataforma desce.
```
A rusty iron lever forced down, a jammed chain snapping free, then a heavy wooden lift rattling down a tower shaft on old chains, creaking. No voice, no music. 2.5 seconds.
```

#### PA7. `PA7_pantano_leito` · loop da área · **20 s**, **laço ligado** · força 0,5
A camada de fundo do Pântano (o `bed` do `AMBIENCE`), por baixo da música. **Este é em laço:** ligue a opção.
```
Still swamp at dusk, seamless loop: slow bubbles rising in thick water, distant frogs, insects buzzing low, a drip from leaves, a far creak of wet wood. Calm, heavy, humid. No music, no voice. 20 seconds.
```

### PA-F. Fungo Cuspidor (aviso 0,6 s: o chapéu incha)

#### PA-F1. `PAF1_fungo_aviso` · id `pantano_fungo_aviso` · **0,6 s** · força 0,7
```
A fungus cap swelling up full of spores: a wet stretching creak, a bubble inflating under thin skin, rising slightly. Unresolved. No voice, no music. 0.6 seconds.
```

#### PA-F2. `PAF2_fungo_cuspe` · id `pantano_fungo_cuspe` · **0,5 s** · força 0,7
```
A fungus spitting a lump of spores: a short wet pop, a gooey spit whoosh, a few spores fizzing. Close, dry. No voice, no music. 0.5 seconds.
```

#### PA-F3. `PAF3_fungo_poca` · id `pantano_fungo_poca` · **0,6 s** · força 0,7
```
A lump of spore goo splattering on muddy ground and spreading into a small toxic puddle, soft acid fizz. Close. No voice, no music. 0.6 seconds.
```

#### PA-F4. `PAF4_fungo_fecha` · id `pantano_fungo_fecha` · **0,4 s** · força 0,7
O chapéu fecha como uma concha (o golpe de cima quica nele).
```
A thick rubbery mushroom cap snapping shut like a shell: a dull soft clap, a damp thud. Close, dry. No metal, no music. 0.4 seconds.
```

#### PA-F5. `PAF5_fungo_morte` · id `pantano_fungo_death` · **1,5 s** · força 0,6
```
A rooted fungus creature wilting: a long wet sigh of air leaving soft flesh, the cap folding down, a dry rustle as it crumbles into mud. No voice, no music. 1.5 seconds.
```

### PA-S. Sapo Saltador (agacha 0,35 s; papo 0,35 s)

#### PA-S1. `PAS1_sapo_agacha` · id `pantano_sapo_agacha` · **0,4 s** · força 0,7
```
A huge heavy toad crouching to leap: a low wet croak cut short, thick legs squelching into mud as they load. No music. 0.4 seconds.
```

#### PA-S2. `PAS2_sapo_salto` · id `pantano_sapo_salto` · **0,5 s** · força 0,7
```
A heavy toad launching into the air from mud: a big wet suction pop, a short body whoosh. No voice, no music. 0.5 seconds.
```

#### PA-S3. `PAS3_sapo_pouso` · id `pantano_sapo_pouso` · **0,7 s** · força 0,7
```
A huge fat toad landing hard on a muddy floor: a heavy wet body slam, mud splashing out, spore bubbles bursting. No voice, no music. 0.7 seconds.
```

#### PA-S4. `PAS4_sapo_papo` · id `pantano_sapo_papo` · **0,4 s** · força 0,7
```
A giant toad's throat sac inflating fast: a deep rising wet balloon croak, tight and swelling, unresolved. No music. 0.4 seconds.
```

#### PA-S5. `PAS5_sapo_lingua` · id `pantano_sapo_lingua` · **0,6 s** · força 0,7
```
A long sticky toad tongue shooting out and slapping into mud: a fast wet whip, a sticky smack, a stretching squelch. No voice, no music. 0.6 seconds.
```

#### PA-S6. `PAS6_sapo_morte` · id `pantano_sapo_death` · **1,8 s** · força 0,6
```
A big swamp toad dying: a long deflating croak, spore bubbles popping one after another on its back, the body sinking into mud with a slow gulp. No music. 1.8 seconds.
```

### PA-U. Aluno Enlouquecido (duas batidas no livro, depois a estocada)

#### PA-U1. `PAU1_aluno_batida` · id `pantano_aluno_batida` · **0,3 s** · força 0,7
**O aviso dele.** O jogo toca duas vezes: tem de soar igual nas duas (é a lição decorada).
```
An iron writing stylus tapping once on the open page of a thick damp book: a dull soft paper knock with a faint metal click. Single tap. No music. 0.3 seconds.
```

#### PA-U2. `PAU2_aluno_estocada` · id `pantano_aluno_estocada` · **0,4 s** · força 0,7
```
A thin iron stylus thrust forward fast like a rapier: a sharp short air hiss, cloth snapping, a light metal ring. No voice, no music. 0.4 seconds.
```

#### PA-U3. `PAU3_aluno_murmurio` · id `pantano_aluno_voz` · **1,5 s** · força 0,6
Toca de vez em quando enquanto ele anda lendo. Língua inventada (regra 2.5: nunca palavra reconhecível).
```
A young man murmuring to himself while reading, very low and fast, unintelligible invented syllables, a tired whisper with a page turning. No real words, no music. 1.5 seconds.
```

#### PA-U4. `PAU4_aluno_morte` · id `pantano_aluno_death` · **2 s** · força 0,6
```
A young scholar collapsing: a short surprised breath, a heavy book falling flat on wet stone, an iron stylus clinking, a soft rustle of fungus spreading. No words, no music. 2 seconds.
```

### PA-L. Folhas Soltas (farfalhar ao acordar; tremor 0,4 s antes do mergulho)

#### PA-L1. `PAL1_folhas_farfalhar` · id `pantano_folhas_farfalhar` · **0,8 s** · força 0,7
```
Several old damp paper pages lifting off a floor and fluttering into the air: a dry-wet rustle rising, flapping like small wings. No voice, no music. 0.8 seconds.
```

#### PA-L2. `PAL2_folhas_tremor` · id `pantano_folhas_tremor` · **0,4 s** · força 0,7
```
A single sheet of paper trembling fast in the air before striking: a tight rapid paper flutter, rising, unresolved. No music. 0.4 seconds.
```

#### PA-L3. `PAL3_folhas_rasga` · id `pantano_folhas_rasga` · **0,4 s** · força 0,7
É a morte delas: o golpe rasga a folha.
```
An old damp page torn in half in one quick motion: a crisp tearing rip, small scraps fluttering down. Close, dry. No music. 0.4 seconds.
```

### PA-P. A Primeira da Turma (elite, M3)

#### PA-P1. `PAP1_primeira_regua_aviso` · id `pantano_primeira_regua_aviso` · **0,45 s** · força 0,7
```
A long iron ruler raised high and held still: a thin metal shiver, a tense airy ring, a sleeve rustling. Unresolved. No voice, no music. 0.45 seconds.
```

#### PA-P2. `PAP2_primeira_regua` · id `pantano_primeira_regua` · **0,5 s** · força 0,7
```
A long iron ruler slashing down hard like a sword: a sharp whoosh ending in a flat metallic crack. No voice, no music. 0.5 seconds.
```

#### PA-P3. `PAP3_primeira_pagina` · id `pantano_primeira_pagina` · **0,6 s** · força 0,7
```
A page ripped out of a thick book and flung hard: a quick angry tear, then a stiff paper whoosh flying away. No voice, no music. 0.6 seconds.
```

#### PA-P4. `PAP4_primeira_livro_aviso` · id `pantano_primeira_livro_aviso` · **0,5 s** · força 0,7
```
A heavy book slammed shut and braced like a shield: a deep leather thud, straps creaking, a breath held. No voice, no music. 0.5 seconds.
```

#### PA-P5. `PAP5_primeira_devolve` · id `pantano_primeira_devolve` · **0,6 s** · força 0,7
Quando ela apara o golpe repetido (a terceira vez): tem de soar **certo**, quase satisfeito.
```
A blade blocked by a thick hardcover book and thrown back: a firm leather smack, a bright clean ring, a quick chalk scratch. No voice, no music. 0.6 seconds.
```

#### PA-P6. `PAP6_primeira_larga` · id `pantano_primeira_larga` · **1 s** · força 0,6
Abaixo de 50%: a alça arrebenta e o livro cai.
```
A leather strap snapping, a heavy book falling and slapping flat on wet stone, pages fanning open. No voice, no music. 1 second.
```

#### PA-P7. `PAP7_primeira_voz` · id `pantano_primeira_voz` · **0,7 s** · força 0,6
```
A young woman's short controlled exhale of effort, precise and cold, almost a whisper. Single breath. No words, no scream, no music. 0.7 seconds.
```

#### PA-P8. `PAP8_primeira_morte` · id `pantano_primeira_morte` · **3 s** · força 0,5
```
A proud young scholar falling at last: a small stunned breath, an iron ruler dropping on stone, a body sinking into mud, one loose page settling softly. No words, no music. 3 seconds.
```

### PA-R. Rei dos Esporos (chefe, M8)
Os ids `pantano_rei_incha`, `pantano_rei_raiz_lampejo` e `pantano_rei_pisao_aviso` são os avisos. O lampejo branco
(0,2 s antes do cetro e da raiz) tem o **mesmo** som nos dois: é a resposta do golpe de tempo sorteado.

#### PA-R1. `PAR1_rei_despertar` · id `pantano_rei_despertar` · **3 s** · força 0,6
```
A huge figure fused to a throne waking up: roots creaking and stretching, a long deep wet inhale, a mushroom crown unfolding with a heavy rustle. No words, no music. 3 seconds.
```

#### PA-R2. `PAR2_rei_incha` · id `pantano_rei_incha` · **0,6 s** · força 0,7
```
A giant mushroom crown swelling with spores before a volley: a deep wet stretching groan, pressure building under thick skin. Unresolved. No music. 0.6 seconds.
```

#### PA-R3. `PAR3_rei_chuva` · id `pantano_rei_chuva` · **1 s** · força 0,7
```
A giant fungus bursting a volley of heavy spore balls into the air: a deep wet boom, several gooey pops spreading upward. No voice, no music. 1 second.
```

#### PA-R4. `PAR4_rei_esporo_teal` · id `pantano_rei_esporo` · **0,6 s** · força 0,6
O esporo que se apara: soa **mais limpo** que a chuva, com um fio de eco (é teal).
```
A single glowing spore launched softly: a round airy pop and a faint glass tone echoing twice, quieter each time. No voice, no music. 0.6 seconds.
```

#### PA-R5. `PAR5_rei_raiz_lampejo` · id `pantano_rei_raiz_lampejo` · **0,2 s** · força 0,7
Toca 0,2 s antes da raiz **e** do cetro. Curto e sempre igual: é a deixa do parry.
```
A sharp bright short flash tone, like a struck thin glass rod, instant and clean. Single hit. No music. 0.2 seconds.
```

#### PA-R6. `PAR6_rei_raiz` · id `pantano_rei_raiz` · **0,8 s** · força 0,7
```
A thick root bursting up through a muddy stone floor: a violent crack, wet earth exploding, wood groaning. No voice, no music. 0.8 seconds.
```

#### PA-R7. `PAR7_rei_cetro` · id `pantano_rei_cetro` · **0,9 s** · força 0,7
```
A massive wooden staff overgrown with fungus swung down and crashing on stone: a deep heavy whoosh, a thick wooden impact, spores puffing out. No voice, no music. 0.9 seconds.
```

#### PA-R8. `PAR8_rei_pisao_aviso` · id `pantano_rei_pisao_aviso` · **0,45 s** · força 0,7
```
A colossal foot lifted slowly out of thick mud: a long sucking squelch, wet roots tearing, a deep breath held. Unresolved. No music. 0.45 seconds.
```

#### PA-R9. `PAR9_rei_pisao` · id `pantano_rei_pisao` · **1,2 s** · força 0,7
```
A colossal foot stomping into a muddy stone floor: a massive low thump, a wave of mud splashing outward along the ground, stones rattling. No voice, no music. 1.2 seconds.
```

#### PA-R10. `PAR10_rei_fase` · id `pantano_rei_fase` · **2 s** · força 0,6
Troca de fase: ele arranca as raízes e o trono racha.
```
A giant tearing himself free from a throne: thick roots ripping one after another, stone cracking down the middle, a deep furious exhale. No words, no music. 2 seconds.
```

#### PA-R11. `PAR11_rei_neve` · id `pantano_rei_neve` · **5 s** · força 0,5
O fim: o fungo cai como neve e **a respiração do Pântano para para sempre**. O silêncio depois é parte do som.
```
A last long breath slowing down and stopping forever, then soft dry flakes falling like snow, a faint rustle fading into total stillness. No music, no voice. 5 seconds.
```

#### PA-R12. `PAR12_rei_morte` · id `pantano_rei_death` · **3,5 s** · força 0,5
Só se você **não** aprovar o som guardado (acima).
```
A giant fungus king collapsing: the mushroom crown cracking and drying, a heavy body falling to its knees in mud, a gold chain clinking, a final deep sigh. No words, no music. 3.5 seconds.
```

#### PA-R13. `PAR13_rei_voz` · id `pantano_rei_voz` · **1 s** · força 0,6
A voz por cima dos golpes grandes (como os outros chefes, seção V).
```
An old giant groaning with effort through wet lungs full of spores, a deep tired rasp with a bubbling edge. Single grunt. No words, no scream, no music. 1 second.
```

### M7. Rei dos Esporos (chefe do Pântano) — `M7_rei_esporos`
Para o **Gemini** (música), não o ElevenLabs. Mesmo tom da música da área (M5, Fá menor) e o **dobro** do andamento dela
(66 → 132 BPM), para que a área e a luta conversem. A **respiração** do Rei vira o ritmo: crescendo e descendo a
cada 15 s. Uma faixa só que cresce: eu corto a fase 1 (contida, ele sentado no trono) e a fase 2 (ele de pé). No fim
da fase 2, escondido, o tema do Eco (Ré – Fá – Mi – Lá grave), como em todo chefe.
```
Boss battle music for a dark fantasy game. The boss is a huge, ancient scholar-king rotting into a mushroom, fused to
his throne in a flooded lecture hall; the whole swamp breathes with him. First part: heavy and suffocating, low bass
clarinet and contrabassoon, wet wooden percussion, a deep drone that swells and fades like slow breathing every few
bars, plucked low strings. Second part: he stands up; full intensity, pounding low drums, driving staccato strings,
growling low brass, a wordless low male choir, the breathing swells now huge. Near the end, softly, a four-note phrase
on cello: D, F, E, low A. Grim, tragic, damp, never heroic. F minor, 132 BPM, the same key and tempo in both parts so
it can be cut into two loopable sections. No vocals with words, no lyrics. About 2 minutes 30 seconds.

## Vale dos Colossos, salas C1 e C2 (23/12)
A área é de **vento, pedra e distância**. A Passada é o som mais importante: primeiro o chão, depois os três passos, depois o vento que fica.

### VP1. `VP1_vale_pegada` · **1,0 s** · força 0,6
```
A dormant stone footprint waking up under someone's foot: a low hollow stone thump, then a soft airy shimmer rising. No impact boom, no voice, no music. 1.0 seconds.
```

### VP2. `VP2_vale_tremor` · **1,2 s** · força 0,6
```
The ground starting to shake before something enormous arrives: deep earth rumble growing steadily, small pebbles rattling and jumping, dry grass hissing, unresolved. No impact, no voice, no music. 1.2 seconds.
```

### VP3. `VP3_vale_passo` · **1,3 s** · força 0,7
```
One single footstep of a running giant made of light, far away across a valley: an immense soft deep thud with a long low tail, more air than stone. Majestic, not aggressive. Only one step. No voice, no music. 1.3 seconds.
```

### VP4. `VP4_vale_esteira` · **3 s** · força 0,6
```
The rush of wind left behind by a giant running past: a strong wide gust arriving fast, long grass flattening, then slowly dying away to silence. No whistle, no thunder, no voice, no music. 3 seconds.
```

### VP5. `VP5_vale_pedra_rola` · **3 s, em laço** · força 0,6
```
A heavy round boulder rolling steadily over rough stone ground: constant low grinding and knocking, small gravel crunching, even speed from start to end. Seamless loop. No crash, no music. 3 seconds.
```

### VP6. `VP6_vale_pedra_quebra` · **1,0 s** · força 0,7
```
A big limestone boulder shattering: one dry heavy crack, chunks tumbling on stone, a little dust settling. No explosion, no voice, no music. 1.0 seconds.
```

### VG1. `VG1_gralha_voz` · **0,7 s** · força 0,6
```
A strange stone bird calling: one short dry croak like two pieces of chalk scraped together. Not a real crow, no echo, no music. 0.7 seconds.
```

### VG2. `VG2_gralha_mergulho_warn` · **0,5 s** · força 0,7
```
A stone bird opening its slate wings wide before a dive: thin stone slabs clacking apart and one rising scrape, unresolved. No impact, no music. 0.5 seconds.
```

### VG3. `VG3_gralha_mergulho` · **0,6 s** · força 0,7
```
A heavy stone bird diving through the air: a fast dense whoosh with a dry stony edge. Short. No impact, no voice, no music. 0.6 seconds.
```

### VG4. `VG4_gralha_death` · **1,0 s** · força 0,6
```
A small stone bird falling and breaking on rock: a brittle crack like a clay pot, light limestone pieces scattering. No voice, no music. 1.0 seconds.
```

### VC1. `VC1_carniceiro_warn` · **0,45 s** · força 0,7
```
A heavy stone jaw opening fast: a short grinding creak of rock on rock with a wet breath behind it, rising, unresolved. No bite, no music. 0.45 seconds.
```

### VC2. `VC2_carniceiro_mordida` · **0,4 s** · força 0,7
```
Broad millstone teeth snapping shut on nothing: one hard dull stone clack, very short, heavy. No voice, no music. 0.4 seconds.
```

### VC3. `VC3_carniceiro_rosna` · **0,7 s** · força 0,6
```
A large stone beast holding still and growling very low, like a millstone turning slowly, tense and patient. Steady, no attack, no music. 0.7 seconds.
```

### VC4. `VC4_carniceiro_terceira` · **0,8 s** · força 0,7
```
A heavy stone beast slamming its whole weight down with its jaw closing on the ground: a deep stone crunch, cracks, gravel jumping. No roar, no music. 0.8 seconds.
```

### VC5. `VC5_carniceiro_hurt` · **0,4 s** · força 0,6
```
A stone-hided beast struck by a blade: a short deep grunt with a chip of rock breaking off. No scream, no music. 0.4 seconds.
```

### VC6. `VC6_carniceiro_death` · **2 s** · força 0,6
```
A heavy stone beast collapsing: a long tired breath leaving it, stone plates cracking apart and falling, a few small glassy amber crumbs rolling out at the end. No scream, no music. 2 seconds.
```

### VS1. `VS1_seguidor_warn` · **0,6 s** · força 0,7
```
A bare bony foot scraping back along dry stone three times, quick and impatient, like a runner about to start, one ragged breath in, unresolved. No impact, no voice, no music. 0.6 seconds.
```

### VS2. `VS2_seguidor_corrida` · **1,0 s** · força 0,6
```
Someone very light sprinting on stone with bare bone feet: fast even clicking footsteps, torn cloth flapping in the wind. No voice, no impact, no music. 1.0 seconds.
```

### VS3. `VS3_seguidor_bate` · **0,6 s** · força 0,7
```
A thin body running straight into a stone wall: one dull bony thud, a stone mask cracking, a short breath knocked out. No scream, no music. 0.6 seconds.
```

### VS4. `VS4_seguidor_death` · **1,6 s** · força 0,6
```
An exhausted runner finally stopping: two last uneven bone footsteps, a long relieved breath, dry cloth falling, a stone mask breaking on the ground. No scream, no music. 1.6 seconds.
```

### VE1. `VE1_eco_colosso_warn` · **0,9 s** · força 0,6
```
An enormous arm made of old light being raised: a deep slow stone groan with an airy glassy shimmer, rising and unresolved. No impact, no voice, no music. 0.9 seconds.
```

### VE2. `VE2_eco_colosso_braco` · **1,2 s** · força 0,7
```
A giant ghostly fist falling flat on stone ground: one massive soft low impact, then a low wave rolling away along the floor. More air than debris. No voice, no music. 1.2 seconds.
```

### VE3. `VE3_eco_colosso_death` · **2,6 s** · força 0,6
```
The memory of a giant letting go at last: a very low tired exhale, a great weight set down gently, light breaking into tiny soft glassy motes that fade to silence. Peaceful. No scream, no melody. 2.6 seconds.
```

### VK1. `VK1_vale_coracao` · **1,2 s** · força 0,6
```
One single heartbeat of a buried stone giant heard from inside its chest: two very low muffled thumps, close together, with a hollow stone resonance. Only one beat. No music. 1.2 seconds.
```

### VK2. `VK2_vale_costelas` · **1,2 s** · força 0,7
```
Giant stone ribs slamming down from a ceiling like a closing cage: a short heavy grinding slide, three hard impacts almost together, dust and pebbles. No voice, no music. 1.2 seconds.
```

## Vale dos Colossos, sala C4: o Veloz e a Investida (24/12)
Hoje todos usam sons emprestados. A música da luta também é emprestada (a do Guardião do Limiar).

### VV1. `VV1_veloz_mao_warn` · **0,7 s** · força 0,6
```
A colossal hand made of old light sliding back over dry stone before a sweep: a long airy scrape that rises and stops, unresolved. No impact, no voice, no music. 0.7 seconds.
```

### VV2. `VV2_veloz_palma` · **1,2 s** · força 0,7
```
A giant ghostly open palm slamming flat on stone ground: one huge dull slap with deep weight, small cracks, a short tail of dust. No voice, no music. 1.2 seconds.
```

### VV3. `VV3_veloz_agacha` · **0,5 s** · força 0,7
```
A runner made of light crouching to start: a tight low hum winding up very fast, fingertips touching stone, one short breath in, unresolved. No impact, no music. 0.5 seconds.
```

### VV4. `VV4_veloz_corre` · **0,9 s** · força 0,7
```
Something human-sized launching into an impossibly fast run on stone: one hard push of a bare foot, then wind tearing past and away. No voice, no music. 0.9 seconds.
```

### VV5. `VV5_veloz_bate` · **1,0 s** · força 0,7
```
A fast body running straight into a wall of rock: one heavy blunt impact, glassy light shaking, pebbles falling. No scream, no music. 1.0 seconds.
```

### VV6. `VV6_veloz_punho_warn` · **0,4 s** · força 0,7
```
A fist closing and pulling back: a very short rising glassy shimmer with a tight dry creak, unresolved. No impact, no music. 0.4 seconds.
```

### VV7. `VV7_veloz_freada` · **0,8 s** · força 0,7
```
Bare feet skidding hard to a stop on dusty stone, a long gritty slide and a sweep of air at the end. No voice, no music. 0.8 seconds.
```

### VV8. `VV8_veloz_ajoelha` · **1,4 s** · força 0,6
```
An exhausted runner tripping: two uneven bare footsteps, then two knees and two hands landing on stone, one long broken breath out. No scream, no music. 1.4 seconds.
```

### VV9. `VV9_veloz_mao_dada` · **3,0 s** · força 0,5
```
Two hands closing around each other: a soft touch, then warm deep light slowly opening like a held breath released, one low stone resonance under it. Tender, not triumphant. No melody, no voice. 3.0 seconds.
```

### VV10. `VV10_veloz_some` · **3,0 s** · força 0,5
```
A being of light finally at rest, dissolving: tiny glassy motes carried away by a gentle wind that slows down until there is silence. No melody, no voice. 3.0 seconds.
```

### VI1. `VI1_investida_carga` · **0,6 s** · força 0,7
```
Light gathering under a crouched runner's feet: a low soft hum rising steadily in pitch, a little grit trembling on stone, unresolved. No impact, no music. 0.6 seconds.
```

### VI2. `VI2_investida_pronta` · **0,3 s** · força 0,8
```
A tiny clear signal that a charge is ready: one short bright glassy tick over one low footstep. No tail, no music. 0.3 seconds.
```

### VI3. `VI3_investida_corre` · **0,9 s** · força 0,7
```
A cloaked figure bursting forward in a straight line: a deep sudden push, then cloth and wind roaring past, fading. No voice, no music. 0.9 seconds.
```
