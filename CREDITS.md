# Créditos

## Música
- **"Ruinous Laments"** — el-corleo (OpenGameArt), licença **CC-BY 3.0** (crédito obrigatório). https://opengameart.org/content/ruinous-laments — versão sem percussão, cortada em laço (`assets/audio/music/ruinas_lamentos.ogg`): foi a música das Ruínas até 21/12; hoje fora do jogo e da exportação (o arquivo continua no repositório).
- **"Cathedral in the forest (ambient loop)"** — congusbongus (OpenGameArt), CC0. https://opengameart.org/content/cathedral-in-the-forest-ambient-loop — cortada em laço (`assets/audio/music/santuario_catedral.ogg`): foi a música do Santuário até 21/12; hoje fora do jogo e da exportação (o arquivo continua no repositório).
- **"Laments of the War"** — Cethiel (OpenGameArt), CC0. https://opengameart.org/content/laments-of-the-war — foi a música da luta do Guardião até 21/12 (trocada pela M14); hoje fora do jogo (o original continua em `assets/source/terceiros/musica/`).

### Guardadas para o futuro (ainda fora do jogo)
Escolhidas pelo dev (16/12) para um chefe melancólico ou uma área que incomode o jogador. Ficam em `assets/source/musica_futura/` (pasta que o Godot ignora).
- **"Wendale Abbey"** — yubatake (OpenGameArt), **CC-BY 4.0** (crédito obrigatório quando entrar no jogo). https://opengameart.org/content/wendale-abbey
- **"Dark Shrine Loop"** — qubodup (OpenGameArt), CC0. https://opengameart.org/content/dark-shrine-loop

> No jogo: tela de créditos (`scripts/ui/credits_data.gd`, botão "Créditos" do título e fim do level 1). Ao mudar esta lista, mude lá também.

## Gerado por IA
Músicas geradas pelo dev com IA (prompts em `docs/05_ai_handoffs/prompts_audio.md`). Originais em `assets/source/audio_ia/musica/`.
**Antes de lançar:** o dev confere nos termos da ferramenta se o uso comercial é permitido e anota aqui a ferramenta e a data.
- **"Longing in the Nave"** (M0, 21/12) — música e capa geradas pelo dev; ferramenta: _a anotar_. No jogo: Extras → Trilha sonora (`assets/audio/music/longing_in_the_nave.ogg`, capa `assets/ui/extras/capas/longing_in_the_nave.png`).
- **"A Well of Silent Glass"** (M1, 21/12) — música e capa geradas pelo dev; ferramenta: _a anotar_. No jogo: música das Cavernas de Cristal (`assets/audio/music/cavernas_poco_de_vidro.ogg`, laço feito por `tools/audio/build_music.py`) e Extras.
- **"Clash of Clockwork Steel"** (M2, 21/12) — música e capa geradas pelo dev; ferramenta: _a anotar_. No jogo: luta do Lapidário (`lapidario_fase1.ogg` e `lapidario_fase2.ogg`) e Extras.
- **"Liturgy of the Pierced Light"** (M3, 21/12) — música e capa geradas pelo dev; ferramenta: _a anotar_. No jogo: luta do Cristal Vivo (`cristal_vivo_fase1.ogg` e `cristal_vivo_fase2.ogg`) e Extras.
- **"The Chainbound King"** (M4, 21/12) — música e capa geradas pelo dev; ferramenta: _a anotar_. No jogo: luta do Carrasco (`carrasco_fase1.ogg` e `carrasco_fase2.ogg`) e Extras.
- **"Beneath the Dripping Bough"** (M5, 21/12) — música e capa geradas pelo dev; ferramenta: _a anotar_. No jogo: música do Pântano (`pantano_galho_que_goteja.ogg`, quando a área entrar) e Extras.
- **"Weeping Beneath the Vault"** (M7, 26/12) — Gemini; plano Pro. No jogo: luta do Rei dos Esporos (`rei_esporos_fase1.ogg` e `rei_esporos_fase2.ogg`) e Extras, com a capa do Pântano até haver capa própria.
- **"Beneath Withered Crowns"** (M6, 21/12) — música gerada pelo dev; ferramenta: _a anotar_. No jogo: música do Vale dos Colossos (`vale_coroas_murchas.ogg`, quando a área entrar) e Extras.
- **"Iron Toll in the Twilight"** (M9, 21/12) — música e capa geradas pelo dev; ferramenta: _a anotar_. No jogo: tela inicial (`titulo_sino_de_ferro.ogg`) e Extras.
- **"Letters to a Buried King"** (M10, 21/12) — música e capa geradas pelo dev; ferramenta: _a anotar_. No jogo: visão das Ruínas (`visao_ruinas.ogg`) e Extras.
- **"Beneath the Still Stone"** (M11, 21/12) — música e capa geradas pelo dev; ferramenta: _a anotar_. No jogo: visão das Cavernas (`visao_cavernas.ogg`) e Extras. Descartada: a 1ª tentativa ("Beneath The Glass Floor", em `musica/descartadas/`).
- **"Where Giants Slept"** (M12, 21/12) — música e capa geradas pelo dev; ferramenta: _a anotar_. No jogo: música das Ruínas (`ruinas_onde_gigantes_dormiam.ogg`) e Extras.
- **"Beneath the Stone Hearth"** (M13, 21/12) — música e capa geradas pelo dev; ferramenta: _a anotar_. No jogo: música do Santuário das Almas (`santuario_lareira_de_pedra.ogg`) e Extras.
- **"Oath of the Stone Guard"** (M14, 21/12) — música e capa geradas pelo dev; ferramenta: _a anotar_. No jogo: luta do Guardião, em duas fases (`guardiao_fase1.ogg`, `guardiao_fase2.ogg`) e Extras.
- **"Kingdom of Stilled Stone"** (M15, 21/12) — música e capa geradas pelo dev; ferramenta: _a anotar_. No jogo: a abertura (`abertura_reino_de_pedra.ogg`) e Extras.

Efeitos gerados pelo dev com IA (originais em `assets/source/audio_ia/efeitos/`):
- **S1 pegar item** — ElevenLabs Sound Effects (21/12, 2ª tentativa); plano: _a anotar_. No jogo: `assets/audio/sfx/ia_pickup.wav`.
- **S2 item importante** — ElevenLabs Sound Effects (21/12); plano: _a anotar_. No jogo: `assets/audio/sfx/ia_item_get.wav`.
- **S5 queimar âmbar** — ElevenLabs Sound Effects (21/12); plano: _a anotar_. No jogo: `assets/audio/sfx/ia_amber_burn.wav`.
- **S4 nova arma** — ElevenLabs Sound Effects (21/12); plano: _a anotar_. No jogo: `assets/audio/sfx/ia_weapon_get.wav`.
- **S3 nova habilidade** — ElevenLabs Sound Effects (21/12); plano: _a anotar_. No jogo: `assets/audio/sfx/ia_ability_get.wav`. Guardado sem uso: `reserva/S3_ability_get_v2_reserva.wav`.
- **S6 descansar na Âncora** — ElevenLabs Sound Effects (21/12, 2ª tentativa); plano: _a anotar_. No jogo: `assets/audio/sfx/ia_anchor_rest.wav`.
- **S7 recuperar o Eco** — ElevenLabs Sound Effects (21/12); plano: _a anotar_. No jogo: `assets/audio/sfx/ia_eco_recover.wav`.
- **S9 curar** — ElevenLabs Sound Effects (21/12); plano: _a anotar_. No jogo: `assets/audio/sfx/ia_heal.wav` (por cima do `heal.wav` sintetizado).
- **S8 âmbar recarregado** — montado de S5 e S1 (ElevenLabs, acima). No jogo: `assets/audio/sfx/ia_amber_recharge.wav`. Arquivo de tentativa sem uso: `S8_amber_recharge_v1.wav`.
- **C1–C7, C9 (conjurar), C12, C13 combate** — ElevenLabs Sound Effects (21/12); plano: _a anotar_. No jogo: `ia_jump`, `ia_land`, `ia_land_heavy`, `ia_dash`, `ia_parry`, `ia_unparryable`, `ia_heavy_windup`, `ia_heavy_swing`, `ia_heavy_hit`, `ia_posture_break`, `ia_cast`, `ia_wall_break`, `ia_door_open` (`assets/audio/sfx/`). Também (2ª tentativa): `ia_mercy_strike`, `ia_spell_impact`, `ia_player_death`, `ia_hazard_return`. Tentativas sem uso: C5 v1, C8 v1, C9 acertar v1, C10 v1, C11 v1.
- **G3, G5–G8 Guardião** — ElevenLabs Sound Effects (21/12); plano: _a anotar_. No jogo: `ia_guardiao_impact`, `ia_guardiao_wave`, `ia_guardiao_phase`, `ia_guardiao_sink`, `ia_guardiao_death`; 2ª tentativa: `ia_guardiao_windup` (G1), `ia_guardiao_energy` (G4) e `ia_guardiao_strike` (o grave do G2 por baixo do C6).
- **C18 cristal que cai** — ElevenLabs Sound Effects (22/12); plano: _a anotar_. No jogo: `ia_cristal_warn`, `ia_cristal_fall`, `ia_cristal_shatter`.
- **U1–U4 interface** — ElevenLabs Sound Effects (21/12); plano: _a anotar_. No jogo: `ia_ui_move`, `ia_ui_confirm`, `ia_ui_back` (U1 + U2 + U3 montados), `ia_ui_open`.
- **C14–C17** — ElevenLabs Sound Effects (21/12); plano: _a anotar_. No jogo: `ia_swing_1..3` (golpe leve), `ia_pogo`, `ia_pogo_soft`, `ia_moth_windup`, `ia_moth_dive`, `ia_moth_death` (Mariposa), `ia_slab_creak`, `ia_slab_tip`, `ia_slab_return` (laje que vira).
- **V1–V6 vozes** — ElevenLabs Sound Effects (21/12); plano: _a anotar_. No jogo: `ia_carrasco_voice`, `ia_carrasco_death`, `ia_lapidario_voice`, `ia_cristal_vivo_wake_voice`, `ia_cristal_vivo_phase_voice`, `ia_eco_retido_voice`, `ia_golem_voice`; guardados para a Sombra: `ia_sombra_voice`, `ia_sombra_dissolve`.
- **C20 batida na parede** — ElevenLabs Sound Effects (22/12); plano: _a anotar_. No jogo: `assets/audio/sfx/ia_batida_1.wav` a `_5.wav`.
- **VN1–VN8 vozes dos NPCs** — ElevenLabs Voice Design + Text to Speech (22/12); plano: _a anotar_. No jogo: `assets/audio/voz/<voz>_1.wav` a `_6.wav` (liriel, elowen, calamo, nara, dalia, vigia, morador, vagante_perdido).
- **Pântano, inimigos e Rei** (PA-F, PA-S, PA-U, PA-L, PA-P, PA-R, PA-B, 26/12) — ElevenLabs Sound Effects, modelo SFX v2. No jogo: `assets/audio/sfx/ia_pantano_*.wav`. Originais em `assets/source/audio_ia/efeitos/pantano/`.

## Direção, criação e design
- Gabriel Rodrigues (dev, 23/12: em geral, os desenhos de referência e as melodias são dele; o Gemini gera os sprites, as animações e a trilha a partir deles)

## Fonte
- Alegreya SC — The Alegreya Project Authors, SIL Open Font License 1.1 (`assets/fonts/AlegreyaSC_OFL.txt`).

## Ferramentas
- Godot Engine (licença MIT; o texto da licença aparece no fim dos créditos).
- Código com auxílio de Claude (Anthropic).
- Imagens e trilha: Google Gemini; vídeos das cenas: Google Flow; efeitos e vozes: ElevenLabs. Nos créditos do jogo desde a demo (23/12).

## Assets de terceiros (CC0)
Licença CC0: crédito não obrigatório; registrado por gratidão e para rastrear a origem.
Originais e links em `assets/source/terceiros/LEIAME.md`.

- Névoa "Thick Fog" — LFA (OpenGameArt). No jogo: `assets/vfx/ambiente/nevoa_densa.png`.
- "Smoke Vapor Particles" — Fupi (OpenGameArt). No jogo: `assets/vfx/ambiente/nevoa_rolo.png`.
- "Particle Pack" — Kenney (kenney.nl).
- Sons no jogo (`assets/audio/sfx/rec_*.wav`, `assets/audio/ambience/masmorra_loop.ogg`): "Loopable Dungeon Ambience" — JaggedStone; "Fantozzi's Footsteps" — Fantozzi / qubodup; "75 CC0 breaking/falling/hit sfx", "80 CC0 RPG SFX" e "80 CC0 creature SFX" (1 e 2) — rubberduck; "Swishes Sound Pack" — artisticdude; "37 hits/punches" — qubodup (de Independent.nu); "20 Sword Sound Effects" e "10 Impact/Shield Blocks" — StarNinjas (OpenGameArt). Todos CC0.
- Sons dos inimigos e chefes da Vila e das Cavernas (21/12, `assets/audio/sfx/rec_<inimigo>_*.wav`): os pacotes acima e mais "7 Ghast Sounds" — StarNinjas; "CC0 Deep Monster Roar", "Big scary troll sounds", "Magic Spell SFX" e "Fantasy Sound Effects (Tinysized SFX)" (OpenGameArt); "150 Combat Sound Effects" (coletânea CC0 com sons de Kenney, lentikula, CoMiGo e outros; fontes em `assets/source/terceiros/sons/oga_150_combat/LICENSES.txt`). Todos CC0.
- Sons candidatos ainda não usados: Ogrebane, qubodup (gotas).

## Assets novos por frente de trabalho (branches em paralelo, 17/12)
Cada chat escreve **só na sua seção** (evita conflito no merge). Formato de cada linha:
`- "Nome do asset" — Autor (site), LICENÇA. link — onde está no jogo (caminho) e para quê.`
Só licenças que permitem uso comercial (CC0, CC-BY 3.0/4.0, OFL...). CC-BY exige crédito também na tela de créditos
(`scripts/ui/credits_data.gd`): **não** edite esse arquivo na branch; o dev atualiza depois do merge, a partir desta lista.

### Santuário (`feat/santuario-polish`)
- "wind whoosh loop" — SketchMan3 (OpenGameArt), CC0. https://opengameart.org/content/wind-whoosh-loop — `assets/audio/ambience/santuario_vento.ogg`: o vento aberto do Santuário (4 voltas, volume que respira, abafado, laço com emenda cruzada).
- "Fireplace Sound loop" — PagDev (OpenGameArt), CC0. https://opengameart.org/content/fireplace-sound-loop — `assets/audio/ambience/ancora_fogo.ogg`: o crepitar da chama da Âncora principal (mono, laço com emenda cruzada).
- "Ambient Bird Sounds" — isaiah658 (OpenGameArt), CC0. https://opengameart.org/content/ambient-bird-sounds — `assets/audio/ambience/santuario_passaros.ogg`: pássaros bem longe no céu da Praça (abafados).

### Vila Cerrada (`feat/vila`)
- "Medieval: The Bard's Tale" — RandomMind (OpenGameArt), CC0. https://opengameart.org/content/medieval-the-bards-tale — `assets/audio/music/vila_bardo.ogg`: música da Vila Cerrada (o laço do próprio autor, 58 s; original em `assets/source/terceiros/musica/`).
- Sons do Machado de Ásper (`assets/audio/sfx/axe_*.wav`): montados das gravações CC0 já creditadas acima ("Swishes Sound Pack" — artisticdude; "37 hits/punches" — qubodup; "80 CC0 RPG SFX" e "75 CC0 breaking/falling/hit sfx" — rubberduck). Nada novo baixado.

### Cavernas de Cristal (`feat/cavernas`)

## Fontes
- **Cormorant SC** (Catharsis Fonts), licença SIL OFL 1.1: letreiro da tela inicial (`assets/source/titulo/CormorantSC_OFL.txt`).
