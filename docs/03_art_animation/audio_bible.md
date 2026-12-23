# Bíblia de Som — Ecos do Abismo

Criada em 21/12 a pedido do dev ("repaginada total nos efeitos e músicas"). Vale para **todo** som e música novo, em
qualquer chat. Os prompts de geração por IA ficam em `docs/05_ai_handoffs/prompts_audio.md`.

Decisões do dev (21/12):
- **Fonte dos efeitos: mista.** Gravações CC0/CC-BY do OpenGameArt, editadas e combinadas pelo agente; o que não
  existir pronto (cerimônias, vozes de chefe) o dev gera numa IA de efeitos a partir dos prompts e manda os arquivos.
- **Músicas novas pelo Gemini:** Cavernas (área), Lapidário, Cristal Vivo, **Carrasco** (muda a decisão de 18/12: ele
  passa a ter trilha), o **tema do Eco** (leitmotiv) e as áreas novas Pântano e Vale.
- **Aprovação direto no jogo:** o agente troca, o dev joga e reprova o que não gostar.

---

## 1. Por que mexer (o levantamento de 21/12)

- **62 dos 84 sons são sintetizados por código** (`tools/audio/gen_sfx*.py`): eram placeholders e soam "eletrônicos",
  fora do clima de ruína. Entre eles os que o dev mais estranha: pegar item (`pickup`, `item_get`), nova habilidade
  (`ability_get`) e nova arma (usa o `ability_get`).
- **Inimigos e chefes usam sons de outros:** o Carrasco usa o preparo, o impacto e a morte do Guardião; o Lapidário e a
  Mão do Cristal Vivo usam o preparo e o impacto do Guardião; o Cristal Vivo usa a energia e a troca de fase do
  Guardião; o Vagante Partido usa o golpe do Oco; o Lanterneiro usa o aviso da Mariposa; o Prisma e o Reflexo usam os
  sons de afinidade; o Eco Retido não tem som nenhum; todo inimigo (menos a Mariposa) morre com o som do Oco.
- **Música:** Cavernas tocam a música das Ruínas; Lapidário e Cristal Vivo tocam a do Guardião; o Carrasco não tem.
  **Resolvido em 21/12 (S4):** Cavernas (M1), Lapidário (M2), Cristal Vivo (M3) e Carrasco (M4) com músicas próprias,
  chefes em duas fases; tema do Eco (M0) por enquanto só nos Extras. Cortes e laços: `tools/audio/build_music.py`.

### 1.1 Tabela dos sons (o que cada id toca hoje)
| id | arquivos | origem | o mesmo arquivo serve também a |
|---|---|---|---|
| `swing` | ia_swing_1, ia_swing_2, ia_swing_3 (C14 em 3 alturas) | IA (ElevenLabs, C14) | — |
| `hit` | rec_hit_1, rec_hit_2, rec_hit_3 | gravação CC0 | — |
| `heavy_windup` | ia_heavy_windup | IA (ElevenLabs, C6) | — |
| `heavy_swing` | ia_heavy_swing | IA (ElevenLabs, C6) | — |
| `heavy_hit` | ia_heavy_hit | IA (ElevenLabs, C6) | — |
| `posture_break` | ia_posture_break | IA (ElevenLabs, C7) | — |
| `mercy_strike` | ia_mercy_strike | IA (ElevenLabs, C8) | — |
| `parry` | ia_parry | IA (ElevenLabs, C4) | — |
| `unparryable` | ia_unparryable | IA (ElevenLabs, C5) | — |
| `sineta` | sineta_1, sineta_2, sineta_3 | sintetizado | — |
| `sino_caido` | sino_caido | sintetizado | — |
| `sino_grande` | sino_grande | sintetizado | — |
| `rito_cura` | rito_cura | sintetizado | — |
| `rito_lamina` | rito_lamina | sintetizado | — |
| `loja_compra` | loja_compra | sintetizado | — |
| `agulha_arremesso` | agulha_arremesso | sintetizado | — |
| `sebo_lamina` | sebo_lamina | sintetizado | — |
| `afinidade_fraco` | afinidade_fraco | sintetizado | — |
| `afinidade_resistido` | afinidade_resistido | sintetizado | — |
| `afinidade_imune` | afinidade_imune | sintetizado | — |
| `hit_stone` | hit_stone | sintetizado | — |
| `rock_tick` | rec_rock_hit_1, rec_rock_hit_2 | gravação CC0 | vila_frasco |
| `enemy_death` | rec_oco_death_1, rec_oco_death_2 | gravação CC0 | — |
| `moth_death` | ia_moth_death | IA (ElevenLabs, C16) | — |
| `player_hurt` | rec_player_hurt_1, rec_player_hurt_2 | gravação CC0 | — |
| `player_death` | ia_player_death | IA (ElevenLabs, C10) | — |
| `step` | rec_step_1, rec_step_2, rec_step_3, rec_step_4, rec_step_5, rec_step_6 | gravação CC0 | — |
| `jump` | ia_jump | IA (ElevenLabs, C1) | — |
| `land` | ia_land | IA (ElevenLabs, C2) | — |
| `land_heavy` | ia_land_heavy | IA (ElevenLabs, C2) | — |
| `dash` | ia_dash | IA (ElevenLabs, C3) | — |
| `cast` | ia_cast | IA (ElevenLabs, C9) | — |
| `spell_impact` | ia_spell_impact | IA (ElevenLabs, C9) | — |
| `pogo` | ia_pogo | IA (ElevenLabs, C15) | — |
| `pogo_soft` | ia_pogo_soft | IA (ElevenLabs, C15) | — |
| `heal` | heal + ia_heal (`heal_crunch`) | sintetizado + IA (ElevenLabs, S9) | — |
| `anchor_light` | anchor_light | sintetizado | — |
| `anchor_rest` | ia_anchor_rest | IA (ElevenLabs, S6) | — |
| `pickup` | ia_pickup | IA (ElevenLabs, S1) | — |
| `item_get` | ia_item_get | IA (ElevenLabs, S2) | — |
| `ability_get` | ia_ability_get | IA (ElevenLabs, S3) | — |
| `amber_burn` | ia_amber_burn | IA (ElevenLabs, S5) | — |
| `amber_recharge` | ia_amber_recharge | IA (ElevenLabs: S5 + S1 montados) | — |
| `wall_break` | ia_wall_break | IA (ElevenLabs, C12) | — |
| `crystal_break` | wall_break + rec_rubble | sintetizado + gravação CC0 | (o antigo `wall_break`, para cristal pequeno) |
| `rubble` | rec_rubble_1, rec_rubble_2, rec_rubble_3, rec_rubble_4, rec_rubble_5 | gravação CC0 | — |
| `chain` | rec_chain_1, rec_chain_2, rec_chain_3 | gravação CC0 | carrasco_chain |
| `slab_creak` | ia_slab_creak | IA (ElevenLabs, C17) | — |
| `slab_tip` | ia_slab_tip | IA (ElevenLabs, C17) | — |
| `slab_return` | ia_slab_return (a laje volta ao lugar) | IA (ElevenLabs, C17) | — |
| `door_open` | ia_door_open | IA (ElevenLabs, C13) | — |
| `moth_windup` | ia_moth_windup | IA (ElevenLabs, C16) | — |
| `moth_dive` | ia_moth_dive | IA (ElevenLabs, C16) | — |
| `oco_windup` | rec_oco_windup_1, rec_oco_windup_2 | gravação CC0 | — |
| `oco_attack` | rec_oco_attack_1, rec_oco_attack_2 | gravação CC0 | — |
| `guardiao_windup` | ia_guardiao_windup | IA (ElevenLabs, G1) | — |
| `guardiao_strike` | ia_guardiao_strike | IA (ElevenLabs: C6 uma quarta abaixo + G2) | — |
| `guardiao_impact` | ia_guardiao_impact | IA (ElevenLabs, G3) | — |
| `guardiao_phase` | ia_guardiao_phase | IA (ElevenLabs, G6) | — |
| `guardiao_sink` | ia_guardiao_sink | IA (ElevenLabs, G7) | — |
| `guardiao_death` | ia_guardiao_death | IA (ElevenLabs, G8) | — |
| `guardiao_energy` | ia_guardiao_energy | IA (ElevenLabs, G4) | — |
| `guardiao_wave` | ia_guardiao_wave | IA (ElevenLabs, G5) | — |
| `eco_recover` | ia_eco_recover | IA (ElevenLabs, S7) | — |
| `hazard_return` | ia_hazard_return | IA (ElevenLabs, C11) | — |
| `cine_whoosh` | cine_whoosh | sintetizado | vila_rajada |
| `cine_heartbeat` | cine_heartbeat | sintetizado | — |
| `cine_flash` | cine_flash | sintetizado | — |
| `cine_rumble` | cine_rumble | sintetizado | — |
| `wake_gather` | wake_gather | sintetizado | — |
| `wake_form` | wake_form | sintetizado | — |
| `ui_move` | ia_ui_move | IA (ElevenLabs, U1) | — |
| `ui_confirm` | ia_ui_confirm | IA (ElevenLabs, U2) | — |
| `ui_back` | ia_ui_back | IA (ElevenLabs: U1 + U2 uma quinta abaixo + U3) | — |
| `ui_open` | ia_ui_open | IA (ElevenLabs, U4) | — |
| `vila_frasco` | rec_rock_hit_1, rec_rock_hit_2 | gravação CC0 | rock_tick |
| `vila_lanterna_aviso` | moth_windup | sintetizado | — |
| `vila_arremesso` | rec_swing_1, rec_swing_2 | gravação CC0 | swing |
| `carrasco_windup` | rec_carrasco_windup_1, _2 + ia_carrasco_voice (`carrasco_voice`) | gravação CC0 + IA (ElevenLabs, V1) | — |
| `carrasco_impact` | rec_carrasco_impact_1, _2 | gravação CC0 | — |
| `carrasco_chain` | rec_chain_1, rec_chain_2, rec_chain_3 | gravação CC0 | chain |
| `carrasco_death` | ia_carrasco_death | IA (ElevenLabs, V1) | — |
| `lapidario_windup`, `eco_retido_windup`, `golem_windup`, `cristal_vivo_wake`, `cristal_vivo_phase` | as gravações + a voz por cima (`*_voice`) | gravação CC0 + IA (ElevenLabs, V2–V5) | — |
| `sombra_voice`, `sombra_dissolve` | ia_sombra_voice, ia_sombra_dissolve | IA (ElevenLabs, V6) | despertar e morte da Sombra do Eco |
| `sombra_windup` | ia_sombra_voice (mais baixo) | IA (ElevenLabs, V6) | aviso dos dois golpes da Sombra |
| `sombra_swing`, `sombra_lunge` | ia_heavy_swing, ia_dash | IA (ElevenLabs, C6/C3) | de propósito: os golpes dela são o eco dos do próprio Vagante |
| `queda_cristal_warn`, `queda_cristal_fall`, `queda_cristal_shatter` | ia_cristal_warn, ia_cristal_fall, ia_cristal_shatter | IA (ElevenLabs, C18) | cristal que cai (Cavernas) |
| `ultimo_eco_levanta`, `ultimo_eco_absorve`; a presença é um laço no `LastEchoPickup` | ia_eco_levanta, ia_eco_absorve, ia_eco_presenca | IA (ElevenLabs, C19) | Últimos Ecos |
| no `ListeningSpot` (canal Ecos, não passa pelo `SOUNDS`) | ia_escuta_silencio, ia_escuta_conversa, ia_escuta_medo | IA (ElevenLabs, ES1 a ES3) | Escuta: o ar que para e as conversas |
| `vila_rajada` | cine_whoosh | sintetizado | cine_whoosh |
| `axe_swing` | axe_swing_1, axe_swing_2 | gravação CC0 | — |
| `axe_heavy_swing` | axe_heavy_swing | gravação CC0 | — |
| `axe_hit` | axe_hit_1, axe_hit_2 | gravação CC0 | — |
| `axe_heavy_hit` | axe_heavy_hit | gravação CC0 | — |


---

## 2. A identidade sonora

**Regra de ouro:** o som conta o mundo. Ruína, melancolia, espiritualidade corrompida (art bible). Nada de "videogame
genérico": sem bipes, sem moedas, sem fanfarra de vitória. Cada som deve parecer **matéria** (pedra, ferro, cristal,
cinza, pano, fogo) ou **eco** (a alma: ressonância, reverberação longa, um tom teal que se repete).

### 2.1 Os três materiais do jogo
| Material | Onde | Como soa | Fontes |
|---|---|---|---|
| **Pedra e cinza** | Ruínas, corpo dos Ocos, Guardião | grave, seco, com poeira caindo depois; reverberação de salão | gravações de pedra (75 CC0 breaking), passos em pedra |
| **Eco (a alma)** | o Vagante, a magia, a Âncora, a Sombra | um tom limpo que repete 2–3 vezes, cada vez mais baixo e abafado; teal = agudo de vidro suave | sinos e taças editados, com eco longo (bus "Ecos") |
| **Âmbar e fogo** | cura, Lascas, Lanterneiro, Vila | estalo quente, chiado de brasa, vidro grosso | fogo, vidro, estalos de madeira |

### 2.2 Identidade por área
| Área | Paleta de som | Música (o clima) |
|---|---|---|
| Ruínas | vento, pó, pedra, gotas | lamento lento, cordas graves ("Where Giants Slept", M12; antes "Ruinous Laments") |
| Santuário | sinos, vento alto, pássaros longe, fogo da Âncora | abrigo calmo, harpa e coro baixo ("Beneath the Stone Hearth", M13; antes "Cathedral in the forest") |
| Vila Cerrada | madeira rangendo, janelas batendo, fogo, ventania | folk melancólico (já existe: "The Bard's Tale") |
| Cavernas de Cristal | gotas, vidro ressoando, cristal estalando, eco longo | **nova:** harmônica de vidro, sinos de cristal, drone grave |
| Pântano | borbulhas, lama, insetos, água parada | **nova:** palhetas graves, drone úmido, percussão de madeira molhada |
| Vale dos Colossos | vento enorme, pedra gigante, corrente de ar | **nova:** trompas distantes, tambores lentos, vastidão |

### 2.3 Identidade por inimigo e chefe (cada um com a sua voz)
| Quem | Material | Sons próprios (mínimo) |
|---|---|---|
| Oco | pedra e cinza, voz rouca | preparo, golpe, morte (já tem gravações) |
| Mariposa de Cinza | asas de pó, chiado | aviso, mergulho, morte (já tem) |
| Vagante Partido | ferro velho, respiração presa | preparo **segurado** (tremor de lâmina), golpe, recuo, morte |
| Lanterneiro | vidro, óleo, fogo | acender o frasco, arremesso, vidro quebrando, golpe de lanterna, morte (lanterna apagando) |
| Carrasco | ferro pesado, corrente, respiração de touro | preparo do machado, impacto, varredura, agarrão, corrente arrastando, despertar, morte |
| Guardião | armadura de pedra viva, energia teal | já tem conjunto próprio (sintetizado: trocar por gravações na etapa S3) |
| Eco Retido | eco da alma presa, voz que repete | aparecer, preparo, corte, **o eco do corte** (o mesmo som, atrasado e abafado), sumir |
| Prisma Vigia | cristal afinado | carga do feixe (tom subindo), disparo, pulso, "tinido" quando resiste |
| Golem de Cristal | rocha + cristal, peso | passos pesados, preparo, pancada, preso no chão, tremor, morte (desmoronando) |
| Golem Espelhado (elite) | pedra e vidro polido, mais agudo que o Golem | reflexo da magia, aviso da fileira, cristal que sobe, placas quebrando, maça; preparo, sacudir e morte emprestados do Golem |
| Reflexo | vidro com a voz do Vagante | aparecer, golpe, estilhaçar no parry |
| Lapidário | lâminas afiadas, precisão, metal em cristal | preparo de cada corte, cortes (agudos), estocada, X, estilhaço, exposto, morte |
| Cristal Vivo | ressonância enorme, coral dentro do vidro | despertar, mão (aviso, batida, presa), espinhos subindo, feixe, núcleo abrindo, troca de fase, morte |
| Sombra do Eco (Fase 3) | o som do Vagante invertido, abafado | despertar, corte de cinza, avanço, levar golpe, desfazer devolvendo o Eco |

**Regras para inimigo novo** (entram no checklist da seção 11 das diretrizes HK):
1. Todo inimigo tem **ids próprios** com o prefixo dele (`golem_slam`, nunca `guardiao_impact`).
2. Todo golpe tem **som de aviso** no começo do preparo (o "todo golpe tem aviso visual + som" das diretrizes).
3. Golpe que não se apara: o som `unparryable` por cima do aviso (já existe).
4. Morte própria (`death_sound` na cena). Nada de morrer com o som do Oco.
5. Chefe: música própria com duas partes no mesmo tom e andamento (fase 1 e fase 2), som de despertar e de troca de fase.

---

### 2.5 Vozes dos NPCs (dev, 22/12)
Não é dublagem: a cada fala, um **murmúrio curto numa língua inventada**, com o timbre do NPC. Regras:
1. Cada NPC tem **voz própria** (arquivos `assets/audio/voz/<voz>_<n>.wav`, uns 6), cortada por `tools/audio/build_npc_voices.py` de **uma só geração** para
   ser sempre a mesma pessoa. NPC novo: uma voz no Voice Design (modelo: `prompts_faltando.md` no commit 40ccab0) e uma linha em `NpcVoice.VOICES`.
2. Fala curta usa os murmúrios curtos; longa, os longos; nunca o mesmo duas vezes seguidas. "..." é silêncio.
3. Avisos do jogo (`> `) não têm voz. Os cristais das Cavernas mantêm o som deles.
4. Nunca palavra reconhecível, em nenhuma língua.
5. Quem fala atrás de uma porta (Vila) soa abafado: `lp` em `build_npc_voices.py`.

### 2.4 Sons guardados (reserva) — sugerir quando o momento chegar
Sons gerados e aprovados pelo dev que **ainda não têm lugar**. Quem for criar um momento como os descritos abaixo
deve **sugerir este som ao dev antes** de gerar outro. Originais em `assets/source/audio_ia/efeitos/reserva/`.

| Arquivo | Como soa | Momentos sugeridos (em ordem) |
|---|---|---|
| `S3_ability_get_v2_reserva.wav` (ElevenLabs, 21/12; irmão do S3 escolhido) | 15 s: inspiração curta (0,1–0,9 s), um **baque sub-grave enorme** em 1,0 s (no talo, só abaixo de 150 Hz) com ronco até 3 s, depois coro e vidro que crescem e somem até ~13 s | 1) **o golpe final num chefe principal** (a alma se liberta: baque no golpe, coro na queda); 2) **o despertar de um Colosso** ou a primeira vista do Vale dos Colossos (escala enorme); 3) um selo ou porta antiga que muda uma área inteira (atalho grande, Abismo se abrindo); 4) cutscene final ou de abertura |
| Música M15 "Kingdom of Stilled Stone" (id `abertura` no `AudioManager.MUSIC`, 2 min, sem laço; era da intro antiga) | sombria e lenta, com uma volta forte e um fim quase em silêncio | 1. créditos ou final do jogo; 2. uma visão longa sobre os Colossos |
| Música M10 (id `visao_ruinas` no `AudioManager.MUSIC`, uns 48 s, sem laço; era da visão antiga das Ruínas) | começa terna, cresce, explode e desaba em luto | 1. uma visão sobre a criação do coração; 2. a morte de um Colosso |
| `ia_guardiao_death` (id `guardiao_death`, 3,5 s; era da morte do Guardião) | pedra que racha e desaba, e um tom de vidro que some | 1. a morte de um Golem grande; 2. uma ponte ou parede que cai |

Ao usar: cortar com `tools/audio/build_ia_sfx.py` (o baque é forte: medir o volume contra o momento) e tirar a linha
daqui.

## 3. Música

- Cada área tem um tema; cada chefe tem trilha própria em **duas fases** (mesmo tom e andamento, a fase 2 mais cheia),
  como a do Guardião (`BossMusic` / `CavernasBossMusic` trocam no fim do compasso).
- **Tema do Eco (leitmotiv):** uma frase curta de 4–5 notas que pertence ao Vagante. Ela volta, escondida, nas
  músicas: na Âncora, nas visões, no fim de cada chefe, na música do Pântano e do Vale. Como o HK faz com os temas
  que voltam (diretrizes, pilar 1.23). O motivo proposto está no `prompts_audio.md` (M0).
- Volume: a música fica **por baixo** do ambiente nas áreas (−15 a −19 dB, como hoje); nos chefes vem para a frente.
- Laço: o agente corta no compasso, faz a emenda e registra `loop_offset` no `AudioManager.MUSIC`.

---

## 4. Etapas da repaginada (uma por vez, com o dev aprovando no jogo)

| Etapa | O quê | Fonte |
|---|---|---|
| **S1** | Inimigos e chefes com **ids próprios**; os das Cavernas e da Vila ganham sons de verdade; mortes próprias | gravações CC0 |
| **S2** | Cerimônias: pegar item, nova habilidade, nova arma, queimar âmbar, Âncora, recuperar o Eco, lasca voltou | IA (prompts S-1 a S-9) + gravações |
| **S3** | O Vagante e o combate: espada, golpe pesado, parry, dash, pulo, pouso, magia, cura (trocar os sintetizados) | gravações CC0 |
| **S4** | Música: Cavernas, Lapidário, Cristal Vivo, Carrasco, tema do Eco, Pântano, Vale | Gemini (prompts M0–M8) |
| **S5** | Interface e cutscenes (menus, mapa, inventário, visões) | gravações + IA |

Cada etapa: o agente troca, roda `audio_check`, registra a origem em `CREDITS.md` e em
`assets/source/terceiros/LEIAME.md`, e diz ao dev **onde ir no jogo para ouvir** cada som novo.

## 5. Licenças
- Só **CC0, CC-BY 3.0/4.0 ou OGA-BY** (crédito em `CREDITS.md` e em `scripts/ui/credits_data.gd` quando for BY).
- Som ou música **gerado por IA**: antes de usar, o dev confere nos termos da ferramenta se o uso comercial é
  permitido e anota a ferramenta e a data em `CREDITS.md` (seção "Gerado por IA").
- Original de cada arquivo em `assets/source/terceiros/sons/<pacote>/` (pasta ignorada pelo Godot) e os gerados
  pelo dev em `assets/source/audio_ia/`.
