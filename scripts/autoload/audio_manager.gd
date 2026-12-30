extends Node

## Sons do jogo, global como autoload `AudioManager`.
##
## Como usar (de qualquer script):
##   AudioManager.play(&"hit", global_position)   # som no mundo: fica mais baixo longe da câmera
##   AudioManager.play(&"ui_confirm")             # som "na cabeça" (menus, telas)
##   AudioManager.play_ambience(&"ruinas")        # fundo em laço + sussurros; trocar de sala não reinicia
##   AudioManager.play(&"land", pos, 0.0, &"SFXSeco")  # mesmo som, com menos reverberação
##   AudioManager.play_music(&"guardiao_1")      # troca a música (com fade cruzado)
##   AudioManager.resume_area_music()            # volta a música da área (a do ambiente atual)
##
## Cada id aponta para 1 ou mais arquivos (sorteia um a cada vez) e traz o volume, a variação de
## tom e um intervalo mínimo entre repetições (evita 5 acertos no mesmo frame virarem um estouro).
## Os arquivos são gerados por tools/audio/gen_sfx.py (placeholder, até termos sons definitivos),
## menos os `rec_*.wav`: gravações CC0 do OpenGameArt (origem em assets/source/terceiros/LEIAME.md).
## "with": outro id que toca junto, por cima (ex.: o estrondo sintetizado + o entulho gravado).
##
## Buses (default_bus_layout.tres):
##   Master
##   ├─ Jogo  (tudo do mundo; abafa e baixa com o jogo pausado: set_paused_mix)
##   │  ├─ Efeitos ─ "SFX" (reverberação de ruína), "SFXSeco" (quase sem)
##   │  ├─ Ambience (o laço de fundo) ─ "Ecos" (os sussurros: abafados, com eco longo)
##   │  └─ Music (a trilha)
##   └─ UI (sons de menu: não abafam na pausa)
## O volume de Master, Music, Efeitos e Ambience vem do jogador (AudioSettings).
## Roda mesmo com o jogo pausado: menus e a tela de habilidade também fazem som.

const SFX_DIR := "res://assets/audio/sfx/"
## Ambiente por área: o laço de fundo e a pasta dos sussurros (falas gravadas, ver AmbientWhispers).
const AMBIENCE: Dictionary = {
	## loop: o vento (sintetizado). bed: uma segunda camada em laço por baixo (masmorra: vento grave
	## e gotas, gravação CC0), com volume próprio em dB.
	&"ruinas": {
		"loop": "amb_ruinas", "whispers": "res://assets/audio/ambience/sussurros",
		"bed": "res://assets/audio/ambience/masmorra_loop.ogg", "bed_volume": 2.0,
		"music": &"ruinas",
	},
	## Tela inicial: o mesmo vento e camada das Ruínas (continuam sem emenda quando o jogo começa nelas),
	## com a música do título (M9).
	&"titulo": {
		"loop": "amb_ruinas", "whispers": "res://assets/audio/ambience/sussurros",
		"bed": "res://assets/audio/ambience/masmorra_loop.ogg", "bed_volume": 2.0,
		"music": &"titulo",
	},
	## Santuário: o mesmo vento sintetizado (continua sem emenda vindo das Ruínas) e, por baixo, o vento
	## aberto do alto (gravação CC0, "wind whoosh loop", SketchMan3; ver CREDITS.md). Sem gotas da masmorra
	## nem sussurros: lugar alto e seguro. Os pássaros da Praça e o fogo da Âncora são da sala.
	&"santuario": {
		"loop": "amb_ruinas",
		"bed": "res://assets/audio/ambience/santuario_vento.ogg", "bed_volume": -7.0,
		"music": &"santuario",
	},
	## Vila Cerrada: o vento e "The Bard's Tale" (RandomMind, CC0): camponesa e melancólica.
	&"vila": {
		"loop": "amb_ruinas",
		"music": &"vila",
	},
	## Cavernas de Cristal (feat/cavernas): o vento baixo, as gotas da masmorra e os sussurros (os cristais
	## repetem vozes). Música própria (M1, gerada pelo dev): "A Well of Silent Glass".
	&"cavernas": {
		"loop": "amb_ruinas", "whispers": "res://assets/audio/ambience/sussurros",
		"bed": "res://assets/audio/ambience/masmorra_loop.ogg", "bed_volume": 4.0,
		"music": &"cavernas",
	},
	## Pântano da Podridão (feat/pantano): vento baixo + leito do brejo (PA7, dev, 26/12).
	## Música própria (M5, dev): "Beneath the Dripping Bough".
	&"pantano": {
		"loop": "amb_ruinas",
		"bed": "res://assets/audio/ambience/pantano_leito.wav", "bed_volume": -4.0,
		"music": &"pantano",
	},
	## Vale dos Colossos: céu aberto. O vento de sempre e o do alto do Santuário por baixo; música própria (M6).
	&"vale": {
		"loop": "amb_ruinas",
		"bed": "res://assets/audio/ambience/santuario_vento.ogg", "bed_volume": -4.0,
		"music": &"vale",
	},
}
## Músicas em laço: id -> { file (.ogg), volume (dB), loop_offset (s: para onde o laço volta), loop (falso = uma vez) }.
## Origem e licença em CREDITS.md. A das Ruínas fica baixa: o vento e os sons vêm na frente.
## As de chefe são cortadas em compassos inteiros, em duas fases (ver docs/02_technical/tech_design.md, Áudio).
const MUSIC: Dictionary = {
	# M12 (IA, dev) "Where Giants Slept" (troca "Ruinous Laments" desde 21/12): introdução 0–56,85 s uma vez; laço
	# 59,85–129,6 s. Baixa: o vento e os sussurros vêm na frente.
	&"ruinas": { "file": "res://assets/audio/music/ruinas_onde_gigantes_dormiam.ogg", "volume": -23.0, "loop_offset": 59.85 },
	# M9 (IA, dev) "Iron Toll in the Twilight", 60 BPM: introdução 0–38 s uma vez; laço 41–102 s (tools/audio/build_music.py)
	&"titulo": { "file": "res://assets/audio/music/titulo_sino_de_ferro.ogg", "volume": -14.0, "loop_offset": 41.0 },
	# M10 (IA, dev) "Letters to a Buried King": música da visão das Ruínas, sem laço (acompanha os quadros e some)
	&"visao_ruinas": { "file": "res://assets/audio/music/visao_ruinas.ogg", "volume": -6.0, "loop": false },
	# M11 (IA, dev) "When Stone Meets Glass": visão das Cavernas, bem ao fundo; se cala com o fio cortado
	&"visao_cavernas": { "file": "res://assets/audio/music/visao_cavernas.ogg", "volume": -20.0, "loop": false },
	# M15 (IA, dev) "Kingdom of Stilled Stone": a abertura do jogo, sem laço (1,9 s de silêncio antes: a volta forte
	# da música cai no clarão da Chama se partindo; no "Desperte." ela já quase sumiu)
	&"abertura": { "file": "res://assets/audio/music/abertura_reino_de_pedra.ogg", "volume": -11.0, "loop": false },
	# M13 (IA, dev) "Beneath the Stone Hearth", 60 BPM: introdução 0–36 s uma vez; laço 39–100 s (tools/audio/build_music.py)
	&"santuario": { "file": "res://assets/audio/music/santuario_lareira_de_pedra.ogg", "volume": -18.0, "loop_offset": 39.0 },
	# M14 (IA, dev) "Oath of the Stone Guard", 105 BPM: fase 1 = introdução grave uma vez + a parte que cresce em
	# laço (48,62–85,19 s); fase 2 = da entrada da parte cheia, laço de 12 compassos (tools/audio/build_music.py)
	&"guardiao_1": { "file": "res://assets/audio/music/guardiao_fase1.ogg", "volume": -4.0, "loop_offset": 48.621 },
	&"guardiao_2": { "file": "res://assets/audio/music/guardiao_fase2.ogg", "volume": -4.0, "loop_offset": 0.02 },
	&"vila": { "file": "res://assets/audio/music/vila_bardo.ogg", "volume": -18.0 },
	# M1 (IA, dev): a introdução (0–27 s) toca uma vez; o laço é 32–110,5 s (tools/audio/build_music.py)
	&"cavernas": { "file": "res://assets/audio/music/cavernas_poco_de_vidro.ogg", "volume": -18.0, "loop_offset": 32.0 },
	# M2 (IA, dev) "Clash of Clockwork Steel", 144 BPM: fase 1 = introdução + a tensão em laço; fase 2 = da
	# explosão ao fim do clímax, em laço (cortes em compassos inteiros, tools/audio/build_music.py)
	&"lapidario_1": { "file": "res://assets/audio/music/lapidario_fase1.ogg", "volume": -4.0, "loop_offset": 13.41 },
	&"lapidario_2": { "file": "res://assets/audio/music/lapidario_fase2.ogg", "volume": -4.0, "loop_offset": 0.02 },
	# M3 (IA, dev) "Liturgy of the Pierced Light", 120 BPM: fase 1 = a parte sombria e a respiração em laço;
	# fase 2 = da explosão ao fim da parte intensa, em laço (sem o final calmo)
	&"cristal_vivo_1": { "file": "res://assets/audio/music/cristal_vivo_fase1.ogg", "volume": -5.0, "loop_offset": 2.07 },
	&"cristal_vivo_2": { "file": "res://assets/audio/music/cristal_vivo_fase2.ogg", "volume": -5.0, "loop_offset": 0.02 },
	# M4 (IA, dev) "The Chainbound King": fase 1 = a marcha lenta e a marcha em laço; fase 2 = da entrada
	# brutal em diante, em laço. As correntes do Carrasco continuam por cima, como som do jogo.
	&"carrasco_1": { "file": "res://assets/audio/music/carrasco_fase1.ogg", "volume": -5.0, "loop_offset": 27.38 },
	&"carrasco_2": { "file": "res://assets/audio/music/carrasco_fase2.ogg", "volume": -5.0, "loop_offset": 0.02 },
	# M5 (IA, dev) "Beneath the Dripping Bough": música do Pântano, pronta antes da área (feat/pantano).
	# Quem criar o AMBIENCE &"pantano" usa "music": &"pantano". Laço 3,3–87,57 s (96 batidas a 66 BPM).
	&"pantano": { "file": "res://assets/audio/music/pantano_galho_que_goteja.ogg", "volume": -21.0, "loop_offset": 3.3 },
	# M7 (Gemini, 26/12): fase 1 sentado, laço a partir de 13,64 s; fase 2 da parte cheia, laço quase no começo do corte.
	&"rei_esporos_1": { "file": "res://assets/audio/music/rei_esporos_fase1.ogg", "volume": -4.0, "loop_offset": 13.636 },
	&"rei_esporos_2": { "file": "res://assets/audio/music/rei_esporos_fase2.ogg", "volume": -4.0, "loop_offset": 0.025 },
	# M6 (IA, dev) "Beneath Withered Crowns": música do Vale dos Colossos, pronta antes da área.
	# Quem criar o AMBIENCE &"vale" usa "music": &"vale". Introdução 0–41 s uma vez; laço 44,1–121,1 s.
	&"vale": { "file": "res://assets/audio/music/vale_coroas_murchas.ogg", "volume": -21.0, "loop_offset": 44.1 },
	# M8 (IA, dev) Eco do Colosso Veloz, 128 BPM: fase 1 = introdução + laço monumental (18,75–71,25 s);
	# fase 2 = da entrada intensa em 78,75 s até 153,75 s em laço (tools/audio/build_music.py).
	&"veloz_1": { "file": "res://assets/audio/music/veloz_fase1.ogg", "volume": -5.0, "loop_offset": 18.75 },
	&"veloz_2": { "file": "res://assets/audio/music/veloz_fase2.ogg", "volume": -5.0, "loop_offset": 0.02 },
}
## Canais simultâneos. Se todos estiverem ocupados, o som mais antigo é cortado.
const WORLD_VOICES := 24
const UI_VOICES := 8
## Distância (px) a partir da qual um som do mundo some de vez.
const MAX_DISTANCE := 1100.0

## id -> { files, volume (dB), pitch (variação ±), gap (s entre repetições) }
const SOUNDS: Dictionary = {
	&"swing": { "files": ["ia_swing_1", "ia_swing_2", "ia_swing_3"], "volume": 4.0, "pitch": 0.05 }, # C14 (IA)
	&"hit": { "files": ["rec_hit_1", "rec_hit_2", "rec_hit_3"], "volume": -2.0, "pitch": 0.07, "gap": 0.04 },
	&"heavy_windup": { "files": ["ia_heavy_windup"], "volume": -11.0, "pitch": 0.04 },
	&"heavy_swing": { "files": ["ia_heavy_swing"], "volume": -5.0, "pitch": 0.05 },
	&"heavy_hit": { "files": ["ia_heavy_hit"], "volume": -1.5, "pitch": 0.05 },
	&"posture_break": { "files": ["ia_posture_break"], "volume": -7.5, "pitch": 0.04 },
	&"mercy_strike": { "files": ["ia_mercy_strike"], "volume": 2.0, "pitch": 0.03 },
	&"parry": { "files": ["ia_parry"], "volume": 3.0, "pitch": 0.05 },
	&"unparryable": { "files": ["ia_unparryable"], "volume": -5.0, "pitch": 0.03 },
	# sinos de decoração do Santuário (BellRing): tocam quando acertados
	&"sineta": { "files": ["sineta_1", "sineta_2", "sineta_3"], "volume": -6.0, "pitch": 0.03, "gap": 0.08 },
	&"sino_caido": { "files": ["sino_caido"], "volume": -5.0, "pitch": 0.05, "gap": 0.08 },
	&"sino_grande": { "files": ["sino_grande"], "volume": -3.0, "pitch": 0.0, "gap": 0.5 },
	# ritos em si mesmo (PlayerMagic._cast_on_self)
	&"rito_cura": { "files": ["rito_cura"], "volume": -6.0, "pitch": 0.02 },
	&"rito_lamina": { "files": ["rito_lamina"], "volume": -6.0, "pitch": 0.02 },
	&"loja_compra": { "files": ["loja_compra"], "volume": -5.0, "pitch": 0.03, "bus": &"UI" },
	&"marta_afina": { "files": ["ia_marta_afina"], "volume": -6.0, "pitch": 0.02, "bus": &"UI" }, # MS1
	&"marta_martelo": { "files": ["ia_marta_martelo_1", "ia_marta_martelo_2", "ia_marta_martelo_3"], "volume": -5.0, "pitch": 0.03 }, # MS3: ouve-se de longe
	&"lasca_pega": { "files": ["ia_lasca_pega"], "volume": 4.0, "pitch": 0.03 }, # MS2
	# consumíveis do cinto (PlayerBelt)
	&"agulha_arremesso": { "files": ["agulha_arremesso"], "volume": -6.0, "pitch": 0.06, "gap": 0.05 },
	&"sebo_lamina": { "files": ["sebo_lamina"], "volume": -6.0, "pitch": 0.03 },
	# acerto num inimigo fraco / resistente / imune ao tipo de dano (EnemyBase._affinity_feedback)
	&"afinidade_fraco": { "files": ["afinidade_fraco"], "volume": -4.0, "pitch": 0.05, "gap": 0.05 },
	&"afinidade_resistido": { "files": ["afinidade_resistido"], "volume": -4.0, "pitch": 0.06, "gap": 0.05 },
	&"afinidade_imune": { "files": ["afinidade_imune"], "volume": -5.0, "pitch": 0.06, "gap": 0.05 },
	&"hit_stone": { "files": ["hit_stone"], "volume": -5.0, "pitch": 0.08, "gap": 0.05, "with": &"rock_tick" },
	&"batida": { "files": ["ia_batida_1", "ia_batida_2", "ia_batida_3", "ia_batida_4", "ia_batida_5"], "volume": -1.0, "pitch": 0.03 }, # C20 (ElevenLabs), Três Batidas (KnockingWall)
	&"rock_tick": { "files": ["rec_rock_hit_1", "rec_rock_hit_2"], "volume": -8.0, "pitch": 0.08 },
	&"enemy_death": { "files": ["rec_oco_death_1", "rec_oco_death_2"], "volume": -3.0, "pitch": 0.05 },
	&"moth_death": { "files": ["ia_moth_death"], "volume": 3.0, "pitch": 0.06 }, # C16 (IA)
	&"player_hurt": { "files": ["rec_player_hurt_1", "rec_player_hurt_2"], "volume": 0.0, "pitch": 0.03 },
	&"player_death": { "files": ["ia_player_death"], "volume": 3.0 },
	&"step": { "files": ["rec_step_1", "rec_step_2", "rec_step_3", "rec_step_4", "rec_step_5", "rec_step_6"], "volume": -16.0, "pitch": 0.08 },
	&"jump": { "files": ["ia_jump"], "volume": -17.0, "pitch": 0.06 },
	&"land": { "files": ["ia_land"], "volume": -11.0, "pitch": 0.06, "gap": 0.08 },
	&"land_heavy": { "files": ["ia_land_heavy"], "volume": -1.0, "pitch": 0.04 },
	&"dash": { "files": ["ia_dash"], "volume": -5.0, "pitch": 0.05 },
	&"cast": { "files": ["ia_cast"], "volume": -5.5, "pitch": 0.04 },
	&"spell_impact": { "files": ["ia_spell_impact"], "volume": -3.0, "pitch": 0.06, "gap": 0.05 },
	&"pogo": { "files": ["ia_pogo"], "volume": 3.0, "pitch": 0.04 }, # C15 (IA)
	&"pogo_soft": { "files": ["ia_pogo_soft"], "volume": -6.5, "pitch": 0.04 },
	&"heal": { "files": ["heal"], "volume": -6.0, "with": &"heal_crunch" }, # tom quente antigo + o S9 por cima
	&"heal_crunch": { "files": ["ia_heal"], "volume": 0.0 }, # S9 (IA): a lasca estala e esfarela
	&"anchor_light": { "files": ["anchor_light"], "volume": -2.0 },
	&"anchor_rest": { "files": ["ia_anchor_rest"], "volume": -2.0 },
	# S1 (ElevenLabs, dev): sino de vidro quente (tools/audio/build_ia_sfx.py); antigo: "pickup" (fica no âmbar)
	&"pickup": { "files": ["ia_pickup"], "volume": 1.0, "pitch": 0.03 },
	# S2 (ElevenLabs, dev): livro fechando na catedral + cristal e cordas subindo (tools/audio/build_ia_sfx.py)
	&"item_get": { "files": ["ia_item_get"], "volume": -1.0 },
	# S4 (ElevenLabs, dev): arma presa na pedra puxada (WeaponStone): estalo, raspagem, a lâmina solta em 0,8 s e o anel
	&"weapon_get": { "files": ["ia_weapon_get"], "volume": 4.0 },
	# S3 (ElevenLabs, dev): inspiração, coro e vidro (12,4 s); a tela de habilidade baixa o som ao fechar
	&"ability_get": { "files": ["ia_ability_get"], "volume": 0.0 },
	# S5 (ElevenLabs, dev): o sopro no arco, o fogo pega em 0,6 s (a ignição do AmberOffering) e assenta
	&"amber_burn": { "files": ["ia_amber_burn"], "volume": -3.0 },
	&"amber_recharge": { "files": ["ia_amber_recharge"], "volume": -6.0, "pitch": 0.03 }, # lasca de âmbar voltou lutando (HUD)
	&"wall_break": { "files": ["ia_wall_break"], "volume": 5.0, "pitch": 0.04 }, # C12 (IA): o entulho já vem no arquivo
	&"crystal_break": { "files": ["wall_break"], "volume": -2.0, "pitch": 0.04, "with": &"rubble" }, # cristal pequeno (BreakableProp)
	&"rubble": { "files": ["rec_rubble_1", "rec_rubble_2", "rec_rubble_3", "rec_rubble_4", "rec_rubble_5"], "volume": 0.0, "pitch": 0.05 },
	&"chain": { "files": ["rec_chain_1", "rec_chain_2", "rec_chain_3"], "volume": -12.0, "pitch": 0.08, "gap": 0.1 },
	&"slab_creak": { "files": ["ia_slab_creak"], "volume": 1.0, "pitch": 0.06 }, # C17 (IA)
	&"slab_tip": { "files": ["ia_slab_tip"], "volume": -7.0, "pitch": 0.06 },
	&"slab_return": { "files": ["ia_slab_return"], "volume": -8.0, "pitch": 0.06 }, # a laje volta ao lugar
	&"door_open": { "files": ["ia_door_open"], "volume": -3.0 },
	&"moth_windup": { "files": ["ia_moth_windup"], "volume": -1.5, "pitch": 0.08 }, # C16 (IA)
	&"moth_dive": { "files": ["ia_moth_dive"], "volume": -7.5, "pitch": 0.08 },
	&"oco_windup": { "files": ["rec_oco_windup_1", "rec_oco_windup_2"], "volume": -9.5, "pitch": 0.08 },
	&"oco_attack": { "files": ["rec_oco_attack_1", "rec_oco_attack_2"], "volume": -8.0, "pitch": 0.08 },
	&"guardiao_windup": { "files": ["ia_guardiao_windup"], "volume": 4.5, "pitch": 0.04 },
	&"guardiao_strike": { "files": ["ia_guardiao_strike"], "volume": -2.0, "pitch": 0.05 },
	&"guardiao_impact": { "files": ["ia_guardiao_impact"], "volume": 5.0, "pitch": 0.04 },
	&"guardiao_phase": { "files": ["ia_guardiao_phase"], "volume": -1.0 },
	&"guardiao_sink": { "files": ["ia_guardiao_sink"], "volume": 4.0, "pitch": 0.04 },
	&"guardiao_death": { "files": ["ia_guardiao_death"], "volume": 1.0 },
	&"guardiao_energy": { "files": ["ia_guardiao_energy"], "volume": 1.5 },
	&"guardiao_wave": { "files": ["ia_guardiao_wave"], "volume": -2.0, "pitch": 0.04 },
	# Últimos Ecos (C19, ElevenLabs): ele se levanta (suspiro e pano) e entra em você (batida do coração e vidro).
	# A presença (ia_eco_presenca) é um laço no próprio LastEchoPickup.
	&"ultimo_eco_levanta": { "files": ["ia_eco_levanta"], "volume": 0.0 },
	&"ultimo_eco_absorve": { "files": ["ia_eco_absorve"], "volume": 0.0 },
	&"eco_recover": { "files": ["ia_eco_recover"], "volume": 2.5 },
	# Sombra do Eco (Fase 3 das diretrizes HK, ainda sem a luta): voz do preparo e o desfazer (V6, ElevenLabs)
	&"sombra_voice": { "files": ["ia_sombra_voice"], "volume": -4.0, "pitch": 0.05 },
	&"sombra_dissolve": { "files": ["ia_sombra_dissolve"], "volume": -1.5 },
	# Sombra do Eco: o aviso de cada golpe é a voz dela (V6); os golpes são o eco dos do próprio Vagante
	# (o corte pesado e o dash dele, mais baixos), de propósito: ela é o que ele perdeu.
	&"sombra_windup": { "files": ["ia_sombra_voice"], "volume": -7.0, "pitch": 0.08 },
	&"sombra_swing": { "files": ["ia_heavy_swing"], "volume": -8.0, "pitch": 0.05 },
	&"sombra_lunge": { "files": ["ia_dash"], "volume": -6.0, "pitch": 0.05 },
	&"hazard_return": { "files": ["ia_hazard_return"], "volume": 2.5 },
	# cutscenes (intro, visão) e despertar: bus UI, para não abafar quando o jogo está pausado
	&"cine_whoosh": { "files": ["cine_whoosh"], "volume": -8.0, "bus": &"UI" },
	&"cine_heartbeat": { "files": ["cine_heartbeat"], "volume": -3.0, "bus": &"UI" },
	&"cine_flash": { "files": ["cine_flash"], "volume": -3.0, "bus": &"UI" },
	&"cine_rumble": { "files": ["cine_rumble"], "volume": -4.0, "bus": &"UI" },
	# momentos dos quadros (CutsceneCue): sintetizados, provisórios até os da seção Q de prompts_audio.md
	&"cine_eco": { "files": ["cine_eco"], "volume": -6.0, "pitch": 0.12, "bus": &"UI" },
	&"cine_cinzel": { "files": ["cine_cinzel"], "volume": -7.0, "pitch": 0.04, "bus": &"UI" },
	&"cine_coro": { "files": ["cine_coro"], "volume": -6.0, "bus": &"UI" },
	&"cine_vozes": { "files": ["cine_vozes"], "volume": -7.0, "pitch": 0.04, "bus": &"UI" },
	&"cine_arranca": { "files": ["cine_arranca"], "volume": -6.0, "pitch": 0.08, "bus": &"UI" },
	&"cine_suga": { "files": ["cine_suga"], "volume": -4.0, "bus": &"UI" },
	&"cine_impacto": { "files": ["cine_impacto"], "volume": -5.0, "pitch": 0.1, "bus": &"UI" },
	&"cine_portas": { "files": ["cine_portas"], "volume": -5.0, "pitch": 0.08, "bus": &"UI" },
	&"cine_grito": { "files": ["cine_grito"], "volume": -2.0, "bus": &"UI" },
	&"cine_queda": { "files": ["cine_queda"], "volume": -2.0, "pitch": 0.06, "bus": &"UI" },
	# Abertura sem texto (AB1–AB13, gravados pelo dev): já nivelados em tools/audio/build_abertura.py
	&"abertura_luz": { "files": ["ia_abertura_luz"], "volume": 0.0, "bus": &"UI" },
	&"abertura_mao": { "files": ["ia_abertura_mao"], "volume": 0.0, "bus": &"UI" },
	&"abertura_suspiro": { "files": ["ia_abertura_suspiro"], "volume": 0.0, "bus": &"UI" },
	&"abertura_vozes": { "files": ["ia_abertura_vozes"], "volume": 0.0, "bus": &"UI" },
	&"abertura_rachadura": { "files": ["ia_abertura_rachadura"], "volume": 0.0, "pitch": 0.14, "bus": &"UI" },
	&"abertura_suga": { "files": ["ia_abertura_suga"], "volume": 0.0, "bus": &"UI" },
	&"abertura_olho": { "files": ["ia_abertura_olho"], "volume": 0.0, "bus": &"UI" },
	&"abertura_grito": { "files": ["ia_abertura_grito"], "volume": 0.0, "bus": &"UI" },
	&"abertura_queda": { "files": ["ia_abertura_queda"], "volume": 0.0, "bus": &"UI" },
	&"abertura_brasa_apaga": { "files": ["ia_abertura_brasa_apaga"], "volume": 0.0, "bus": &"UI" },
	&"abertura_brasa_acende": { "files": ["ia_abertura_brasa_acende"], "volume": 0.0, "bus": &"UI" },
	&"abertura_capa": { "files": ["ia_abertura_capa"], "volume": 0.0, "bus": &"UI" },
	# Visão das Ruínas, a corrida do Veloz (AR1–AR5)
	&"visao_passo": { "files": ["ia_visao_passo"], "volume": 0.0, "pitch": 0.12, "bus": &"UI" },
	&"visao_desaba": { "files": ["ia_visao_desaba"], "volume": 0.0, "bus": &"UI" },
	&"visao_desaba_cresce": { "files": ["ia_visao_desaba_cresce"], "volume": 0.0, "bus": &"UI" },
	&"visao_folego": { "files": ["ia_visao_folego"], "volume": 0.0, "bus": &"UI" },
	&"visao_vira_pedra": { "files": ["ia_visao_vira_pedra"], "volume": 0.0, "bus": &"UI" },
	&"visao_pega_luz": { "files": ["ia_visao_pega_luz"], "volume": 0.0, "bus": &"UI" },
	&"visao_grito_longe": { "files": ["ia_visao_grito_longe"], "volume": 0.0, "bus": &"UI" },
	# Visão das Cavernas, a última lição (AC1–AC5)
	&"licao_corte": { "files": ["ia_licao_corte_a", "ia_licao_corte_b", "ia_licao_corte_c"], "volume": 0.0, "pitch": 0.05, "bus": &"UI" },
	&"licao_fio": { "files": ["ia_licao_fio"], "volume": 0.0, "bus": &"UI" },
	&"licao_lamina_cai": { "files": ["ia_licao_lamina_cai"], "volume": 0.0, "bus": &"UI" },
	&"licao_cristal_cresce": { "files": ["ia_licao_cristal_cresce"], "volume": 0.0, "bus": &"UI" },
	&"licao_garra_rasga": { "files": ["ia_licao_garra_rasga"], "volume": 0.0, "bus": &"UI" },
	&"wake_gather": { "files": ["wake_gather"], "volume": -6.0 },
	&"wake_form": { "files": ["wake_form"], "volume": -3.0 },
	&"ui_move": { "files": ["ia_ui_move"], "volume": -8.5, "pitch": 0.03, "gap": 0.03, "bus": &"UI" },
	&"ui_confirm": { "files": ["ia_ui_confirm"], "volume": -13.5, "bus": &"UI" },
	&"ui_back": { "files": ["ia_ui_back"], "volume": -3.0, "bus": &"UI" },
	&"ui_open": { "files": ["ia_ui_open"], "volume": -6.5, "bus": &"UI" },
	# Vila Cerrada (tools/audio/build_rec_enemies.py: cada inimigo com a sua matéria, bíblia de som 2.3)
	&"partido_windup": { "files": ["rec_partido_windup_1", "rec_partido_windup_2"], "volume": -8.0, "pitch": 0.05 },
	&"partido_attack": { "files": ["rec_partido_attack_1", "rec_partido_attack_2"], "volume": -6.0, "pitch": 0.06 },
	&"partido_death": { "files": ["rec_partido_death_1", "rec_partido_death_2"], "volume": -4.0, "pitch": 0.05 },
	# Última Vigília (elite, EV1–EV8)
	&"vigilia_windup": { "files": ["ia_vigilia_windup"], "volume": -6.0, "pitch": 0.05 },
	&"vigilia_attack": { "files": ["ia_vigilia_attack"], "volume": -4.0, "pitch": 0.05 },
	&"vigilia_lanterna_warn": { "files": ["ia_vigilia_lanterna_warn"], "volume": -5.0, "pitch": 0.03 },
	&"vigilia_lanterna_slam": { "files": ["ia_vigilia_lanterna_slam"], "volume": -3.0, "pitch": 0.04 },
	&"vigilia_acende": { "files": ["ia_vigilia_acende"], "volume": -4.0, "pitch": 0.0 },
	&"vigilia_fogo_corte": { "files": ["ia_vigilia_fogo_corte"], "volume": -4.0, "pitch": 0.05 },
	&"vigilia_voz": { "files": ["ia_vigilia_voz"], "volume": -8.0, "pitch": 0.05 },
	&"vigilia_death": { "files": ["ia_vigilia_death"], "volume": -3.0, "pitch": 0.0 },
	&"vila_lanterna_aviso": { "files": ["rec_lanterneiro_windup_1", "rec_lanterneiro_windup_2"], "volume": -5.0, "pitch": 0.05 },
	&"vila_arremesso": { "files": ["rec_lanterneiro_throw_1", "rec_lanterneiro_throw_2"], "volume": -6.0, "pitch": 0.08 },
	&"vila_frasco": { "files": ["rec_lanterneiro_flask_1", "rec_lanterneiro_flask_2"], "volume": -4.0, "pitch": 0.06, "gap": 0.05 },
	&"lanterneiro_swing": { "files": ["rec_lanterneiro_swing_1", "rec_lanterneiro_swing_2"], "volume": -5.0, "pitch": 0.06 },
	&"lanterneiro_death": { "files": ["rec_lanterneiro_death_1", "rec_lanterneiro_death_2"], "volume": -4.0, "pitch": 0.04 },
	&"carrasco_windup": { "files": ["rec_carrasco_windup_1", "rec_carrasco_windup_2"], "volume": -3.0, "pitch": 0.04, "with": &"carrasco_voice" },
	&"carrasco_voice": { "files": ["ia_carrasco_voice"], "volume": 0.0, "pitch": 0.05 },
	&"carrasco_impact": { "files": ["rec_carrasco_impact_1", "rec_carrasco_impact_2"], "volume": -2.0, "pitch": 0.04 },
	&"carrasco_chain": { "files": ["rec_chain_1", "rec_chain_2", "rec_chain_3"], "volume": -3.0, "pitch": 0.06, "gap": 0.08 },
	&"carrasco_wake": { "files": ["rec_carrasco_wake_1"], "volume": -2.0 },
	&"carrasco_death": { "files": ["ia_carrasco_death"], "volume": 0.5 },
	&"vila_rajada": { "files": ["cine_whoosh"], "volume": -16.0, "pitch": 0.12 }, # ventania da Vila (provisório)
	# Vale dos Colossos, a Passada (PROVISÓRIO: sons emprestados até chegarem VP1–VP6, prompts_audio.md)
	&"vale_pegada": { "files": ["hit_stone"], "volume": -8.0, "pitch": 0.03 },
	&"vale_tremor": { "files": ["cine_rumble"], "volume": -8.0, "pitch": 0.05 },
	&"vale_passo": { "files": ["ia_visao_passo"], "volume": 1.0, "pitch": 0.06 },
	&"vale_esteira": { "files": ["cine_whoosh"], "volume": -6.0, "pitch": 0.05 },
	&"vale_pedra_cai": { "files": ["rec_rubble_1", "rec_rubble_2", "rec_rubble_3"], "volume": 0.0, "pitch": 0.06 },
	&"vale_pedra_quebra": { "files": ["ia_wall_break"], "volume": 2.0, "pitch": 0.06 },
	&"vale_coracao": { "files": ["cine_heartbeat"], "volume": -9.0, "pitch": 0.0 }, # C3: o Colosso ainda vive
	&"vale_costela": { "files": ["rec_rubble_1", "rec_rubble_2", "rec_rubble_3"], "volume": 1.0, "pitch": 0.04 },
	&"seguidor_warn": { "files": ["rec_rubble_2"], "volume": -6.0, "pitch": 0.08 },
	&"seguidor_corrida": { "files": ["cine_whoosh"], "volume": -5.0, "pitch": 0.08 },
	&"seguidor_bate": { "files": ["hit_stone"], "volume": 0.0, "pitch": 0.05 },
	&"seguidor_morte": { "files": ["ia_visao_folego"], "volume": -5.0, "pitch": 0.1 },
	# Gralha, Carniceiro e Eco de Colosso (PROVISÓRIO: emprestados até chegarem os VG, VC e VE)
	&"gralha_voz": { "files": ["rec_rock_hit_1"], "volume": -12.0, "pitch": 0.15, "gap": 0.08 },
	&"gralha_mergulho_warn": { "files": ["rec_slab_tip_1"], "volume": -5.0, "pitch": 0.1 },
	&"gralha_mergulho": { "files": ["cine_whoosh"], "volume": -8.0, "pitch": 0.08 },
	&"gralha_morte": { "files": ["rec_rubble_4"], "volume": -2.0, "pitch": 0.1 },
	&"carniceiro_warn": { "files": ["rec_slab_tip_2"], "volume": -2.0, "pitch": 0.06 },
	&"carniceiro_mordida": { "files": ["rec_rock_hit_2"], "volume": -3.0, "pitch": 0.06 },
	&"carniceiro_rosna": { "files": ["ia_slab_creak"], "volume": -4.0, "pitch": 0.04 },
	&"carniceiro_terceira": { "files": ["rec_rubble_5"], "volume": 0.0, "pitch": 0.06 },
	&"carniceiro_morte": { "files": ["ia_visao_desaba"], "volume": -8.0, "pitch": 0.05 },
	&"eco_colosso_warn": { "files": ["cine_rumble"], "volume": -5.0, "pitch": 0.04 },
	&"eco_colosso_braco": { "files": ["ia_wall_break"], "volume": -1.0, "pitch": 0.04 },
	# Eco do Colosso Veloz e a Investida: emprestados até chegarem os VV (prompts_audio.md)
	&"veloz_mao_warn": { "files": ["cine_whoosh"], "volume": -4.0, "pitch": 0.05 },
	&"veloz_palma": { "files": ["ia_wall_break"], "volume": -3.0, "pitch": 0.05 },
	&"veloz_agacha": { "files": ["cine_rumble"], "volume": -7.0, "pitch": 0.05 },
	&"veloz_corre": { "files": ["cine_whoosh"], "volume": 0.0, "pitch": 0.05 },
	&"veloz_bate": { "files": ["ia_wall_break"], "volume": 1.0, "pitch": 0.04 },
	&"veloz_punho_warn": { "files": ["ia_visao_folego"], "volume": -2.0, "pitch": 0.04 },
	&"veloz_freada": { "files": ["rec_rubble_5"], "volume": 1.0, "pitch": 0.05 },
	&"veloz_ajoelha": { "files": ["ia_visao_passo"], "volume": 2.0, "pitch": 0.0 },
	&"veloz_mao_dada": { "files": ["ia_eco_absorve"], "volume": -2.0, "pitch": 0.0 },
	&"veloz_some": { "files": ["ia_visao_folego"], "volume": 0.0, "pitch": 0.0 },
	&"investida_carga": { "files": ["cine_rumble"], "volume": -10.0, "pitch": 0.04 },
	&"investida_pronta": { "files": ["ia_visao_passo"], "volume": -4.0, "pitch": 0.04 },
	&"investida_corre": { "files": ["cine_whoosh"], "volume": -1.0, "pitch": 0.04 },
	&"eco_colosso_morte": { "files": ["ia_eco_absorve"], "volume": -3.0, "pitch": 0.0 },
	# O Sedento (elite da C6; Z1–Z8 do ElevenLabs, normalizados em assets/audio/sfx/ia_sedento_*.wav)
	&"sedento_warn": { "files": ["ia_sedento_warn"], "volume": -2.0, "pitch": 0.04 },
	&"sedento_mordida": { "files": ["ia_sedento_mordida"], "volume": -1.0, "pitch": 0.05 },
	&"sedento_bote_warn": { "files": ["ia_sedento_bote_warn"], "volume": -2.0, "pitch": 0.04 },
	&"sedento_bote": { "files": ["ia_sedento_bote"], "volume": -1.0, "pitch": 0.05 },
	&"sedento_farejar_warn": { "files": ["ia_sedento_farejar_warn"], "volume": -2.0, "pitch": 0.04 },
	&"sedento_lamber": { "files": ["ia_sedento_lamber"], "volume": -3.0, "pitch": 0.04 },
	&"sedento_cura": { "files": ["ia_sedento_cura"], "volume": -2.0, "pitch": 0.04 },
	&"sedento_morte": { "files": ["ia_sedento_morte"], "volume": -1.0, "pitch": 0.02 },
	# Cavernas de Cristal (tools/audio/build_rec_enemies.py: cristal, vidro e eco)
	&"eco_retido_windup": { "files": ["rec_eco_retido_windup_1", "rec_eco_retido_windup_2"], "volume": -6.0, "pitch": 0.05, "with": &"eco_retido_voice" },
	&"eco_retido_voice": { "files": ["ia_eco_retido_voice"], "volume": -5.5, "pitch": 0.05 },
	&"eco_retido_cut": { "files": ["rec_eco_retido_cut_1", "rec_eco_retido_cut_2"], "volume": -5.0, "pitch": 0.05 },
	&"eco_retido_echo": { "files": ["rec_eco_retido_echo_1", "rec_eco_retido_echo_2"], "volume": -7.0, "pitch": 0.03 },
	&"eco_retido_death": { "files": ["rec_eco_retido_death_1"], "volume": -4.0 },
	&"prisma_charge": { "files": ["rec_prisma_charge_1", "rec_prisma_charge_2"], "volume": -8.0, "pitch": 0.03 },
	&"prisma_beam": { "files": ["rec_prisma_beam_1", "rec_prisma_beam_2"], "volume": -6.0, "pitch": 0.04 },
	&"prisma_pulse": { "files": ["rec_prisma_pulse_1"], "volume": -6.0, "pitch": 0.04 },
	&"prisma_death": { "files": ["rec_prisma_death_1"], "volume": -4.0, "pitch": 0.05 },
	&"golem_windup": { "files": ["rec_golem_windup_1", "rec_golem_windup_2"], "volume": -4.0, "pitch": 0.04, "with": &"golem_voice" },
	&"golem_voice": { "files": ["ia_golem_voice"], "volume": -6.0, "pitch": 0.05 },
	&"golem_slam": { "files": ["rec_golem_slam_1", "rec_golem_slam_2"], "volume": -2.0, "pitch": 0.04 },
	&"golem_shake": { "files": ["rec_golem_shake_1"], "volume": -3.0, "pitch": 0.04 },
	&"golem_death": { "files": ["rec_golem_death_1"], "volume": -2.0 },
	# Golem Espelhado (elite): EG1–EG5 do dev (23/12); preparo e morte são os do Golem
	&"golem_espelhado_windup": { "files": ["rec_golem_windup_2"], "volume": -3.0, "pitch": 0.04, "with": &"golem_voice" },
	&"golem_espelhado_slam": { "files": ["ia_golem_espelhado_slam"], "volume": 0.0, "pitch": 0.04 },
	&"golem_espelhado_fileira_warn": { "files": ["ia_golem_espelhado_fileira_warn"], "volume": -4.0, "pitch": 0.04 },
	&"golem_espelhado_fileira": { "files": ["ia_golem_espelhado_fileira"], "volume": 0.0, "pitch": 0.06, "gap": 0.04 },
	&"golem_espelhado_reflete": { "files": ["ia_golem_espelhado_reflete"], "volume": -7.0, "pitch": 0.05 },
	&"golem_espelhado_quebra": { "files": ["ia_golem_espelhado_quebra"], "volume": -4.0 },
	&"golem_espelhado_death": { "files": ["rec_golem_death_1"], "volume": -1.0 },
	&"reflexo_appear": { "files": ["rec_reflexo_appear_1"], "volume": -8.0, "pitch": 0.05 },
	&"reflexo_cut": { "files": ["rec_reflexo_cut_1", "rec_reflexo_cut_2"], "volume": -5.0, "pitch": 0.06 },
	&"reflexo_shatter": { "files": ["rec_reflexo_shatter_1", "rec_reflexo_shatter_2"], "volume": -3.0, "pitch": 0.05, "gap": 0.05 },
	&"lapidario_windup": { "files": ["rec_lapidario_windup_1", "rec_lapidario_windup_2"], "volume": -5.0, "pitch": 0.05, "with": &"lapidario_voice" },
	&"lapidario_voice": { "files": ["ia_lapidario_voice"], "volume": -8.5, "pitch": 0.05 },
	&"lapidario_cut": { "files": ["rec_lapidario_cut_1", "rec_lapidario_cut_2"], "volume": -4.0, "pitch": 0.06, "gap": 0.04 },
	&"lapidario_thrust": { "files": ["rec_lapidario_thrust_1"], "volume": -3.0, "pitch": 0.04 },
	&"lapidario_death": { "files": ["rec_lapidario_death_1"], "volume": -1.0 },
	&"cristal_vivo_wake": { "files": ["rec_cristal_vivo_wake_1"], "volume": -1.0, "with": &"cristal_vivo_wake_voice" },
	&"cristal_vivo_wake_voice": { "files": ["ia_cristal_vivo_wake_voice"], "volume": -2.5 },
	&"cristal_vivo_phase": { "files": ["rec_cristal_vivo_phase_1"], "volume": -1.0, "with": &"cristal_vivo_phase_voice" },
	&"cristal_vivo_phase_voice": { "files": ["ia_cristal_vivo_phase_voice"], "volume": 3.0 },
	&"cristal_vivo_beam": { "files": ["rec_cristal_vivo_energy_1"], "volume": -4.0 },
	&"cristal_vivo_core": { "files": ["rec_cristal_vivo_core_1"], "volume": -3.0 },
	&"cristal_vivo_death": { "files": ["rec_cristal_vivo_death_1"], "volume": 0.0 },
	&"mao_warn": { "files": ["rec_mao_warn_1"], "volume": -4.0, "pitch": 0.05 },
	&"mao_slam": { "files": ["rec_mao_slam_1", "rec_mao_slam_2"], "volume": -2.0, "pitch": 0.04 },
	# Perigos das Cavernas (diretrizes HK, Fase 4): cristal que cai (C18, ElevenLabs)
	&"queda_cristal_warn": { "files": ["ia_cristal_warn"], "volume": -10.0, "pitch": 0.05 },
	&"queda_cristal_fall": { "files": ["ia_cristal_fall"], "volume": -16.0, "pitch": 0.05 },
	&"queda_cristal_shatter": { "files": ["ia_cristal_shatter"], "volume": -2.0, "pitch": 0.06 },
	&"cristal_spike": { "files": ["rec_cristal_spike_1", "rec_cristal_spike_2"], "volume": -5.0, "pitch": 0.06, "gap": 0.04 },
	# Machado de Ásper (tools/levels/vila/build_axe_sfx.py, das mesmas gravações CC0 da espada)
	&"axe_swing": { "files": ["axe_swing_1", "axe_swing_2"], "volume": -4.0, "pitch": 0.05 },
	&"axe_heavy_swing": { "files": ["axe_heavy_swing"], "volume": -3.0, "pitch": 0.04 },
	&"axe_hit": { "files": ["axe_hit_1", "axe_hit_2"], "volume": -2.0, "pitch": 0.06, "gap": 0.04 },
	&"axe_heavy_hit": { "files": ["axe_heavy_hit"], "volume": -2.0, "pitch": 0.04 },
	# Pântano (feat/pantano): sons da área integrados (PA1–PA6, dev, 26/12)
	&"pantano_inspira": { "files": ["ia_pantano_inspira"], "volume": -8.0, "pitch": 0.03 }, # PA1: a respiração do Rei
	&"pantano_expira": { "files": ["ia_pantano_expira"], "volume": -10.0, "pitch": 0.03 }, # PA2
	&"pantano_mud": { "files": ["ia_pantano_mud"], "volume": -6.0, "pitch": 0.08 }, # PA3: caiu no lodo
	&"pantano_cap": { "files": ["ia_pantano_cap"], "volume": -4.0, "pitch": 0.08 }, # PA4: pogo no chapéu de cogumelo
	&"pantano_aneis": { "files": ["ia_pantano_aneis"], "volume": -10.0, "pitch": 0.04 }, # PA5: dois anéis do Pulo Duplo
	&"pantano_lift": { "files": ["ia_pantano_lift"], "volume": -5.0, "pitch": 0.04 }, # PA6: monta-cargas da Torre
	&"pantano_agua_passo": { "files": ["ia_pantano_agua_passo"], "volume": -10.0, "pitch": 0.10, "gap": 0.16 }, # PA-AGUA: passos/respingos na água rasa
	&"pantano_prop_quebra": { "files": ["ia_pantano_prop_quebra"], "volume": -5.0, "pitch": 0.08 }, # PA-PROP: pilha de livros/folhagem quebrando
	# Inimigos do Pântano (ElevenLabs, 26/12). Cada id tem o arquivo dele.
	&"pantano_fungo_aviso": { "files": ["ia_pantano_fungo_aviso"], "volume": -6.0, "pitch": 0.04 },
	&"pantano_fungo_cuspe": { "files": ["ia_pantano_fungo_cuspe"], "volume": -5.0, "pitch": 0.04 },
	&"pantano_fungo_poca": { "files": ["ia_pantano_fungo_poca"], "volume": -2.0, "pitch": 0.04, "gap": 0.05 },
	&"pantano_fungo_fecha": { "files": ["ia_pantano_fungo_fecha"], "volume": -1.0, "pitch": 0.04 },
	&"pantano_fungo_death": { "files": ["ia_pantano_fungo_death"], "volume": -4.0, "pitch": 0.03 },
	&"pantano_sapo_agacha": { "files": ["ia_pantano_sapo_agacha"], "volume": -6.0, "pitch": 0.04 },
	&"pantano_sapo_salto": { "files": ["ia_pantano_sapo_salto"], "volume": -5.0, "pitch": 0.04 },
	&"pantano_sapo_pouso": { "files": ["ia_pantano_sapo_pouso"], "volume": -3.0, "pitch": 0.04 },
	&"pantano_sapo_papo": { "files": ["ia_pantano_sapo_papo"], "volume": -5.0, "pitch": 0.04 },
	&"pantano_sapo_lingua": { "files": ["ia_pantano_sapo_lingua"], "volume": -4.0, "pitch": 0.04 },
	&"pantano_sapo_death": { "files": ["ia_pantano_sapo_death"], "volume": -3.0, "pitch": 0.03 },
	&"pantano_aluno_batida": { "files": ["ia_pantano_aluno_batida"], "volume": -2.0, "pitch": 0.02, "gap": 0.05 },
	&"pantano_aluno_estocada": { "files": ["ia_pantano_aluno_estocada"], "volume": -4.0, "pitch": 0.03 },
	&"pantano_aluno_pagina": { "files": ["ia_pantano_primeira_pagina"], "volume": -8.0, "pitch": 0.06 },
	&"pantano_aluno_voz": { "files": ["ia_pantano_aluno_voz"], "volume": -10.0, "pitch": 0.03 },
	&"pantano_aluno_death": { "files": ["ia_pantano_aluno_death"], "volume": -3.0, "pitch": 0.02 },
	# Provisório: o aviso usa o murmúrio, o disparo e o sumiço usam a página. Os sons próprios estão no prompt PA-U5/U6.
	&"pantano_aluno_magia_aviso": { "files": ["ia_pantano_aluno_voz"], "volume": -6.0, "pitch": 0.04 },
	&"pantano_aluno_magia": { "files": ["ia_pantano_primeira_pagina"], "volume": -5.0, "pitch": 0.08 },
	&"pantano_aluno_magia_some": { "files": ["ia_pantano_primeira_pagina"], "volume": -14.0, "pitch": 0.1 },
	&"pantano_folhas_farfalhar": { "files": ["ia_pantano_folhas_farfalhar"], "volume": -8.0, "pitch": 0.05, "gap": 0.1 },
	&"pantano_folhas_tremor": { "files": ["ia_pantano_folhas_tremor"], "volume": -6.0, "pitch": 0.04, "gap": 0.04 },
	&"pantano_folhas_mergulho": { "files": ["ia_pantano_folhas_farfalhar"], "volume": -7.0, "pitch": 0.1, "gap": 0.05 },
	&"pantano_folhas_rasga": { "files": ["ia_pantano_folhas_rasga"], "volume": -5.0, "pitch": 0.04, "gap": 0.04 },
	&"pantano_primeira_regua_aviso": { "files": ["ia_pantano_primeira_regua_aviso"], "volume": -5.0, "pitch": 0.03 },
	&"pantano_primeira_regua": { "files": ["ia_pantano_primeira_regua"], "volume": -3.0, "pitch": 0.03, "with": &"pantano_primeira_voz" },
	&"pantano_primeira_rasga": { "files": ["ia_pantano_folhas_rasga"], "volume": -5.0, "pitch": 0.02 },
	&"pantano_primeira_pagina": { "files": ["ia_pantano_primeira_pagina"], "volume": -6.0, "pitch": 0.04 },
	&"pantano_primeira_pagina_some": { "files": ["ia_pantano_primeira_pagina"], "volume": -14.0, "pitch": 0.08, "gap": 0.05 },
	&"pantano_primeira_livro_aviso": { "files": ["ia_pantano_primeira_livro_aviso"], "volume": -5.0, "pitch": 0.03 },
	&"pantano_primeira_avanco": { "files": ["ia_pantano_primeira_livro_aviso"], "volume": -4.0, "pitch": 0.02 },
	&"pantano_primeira_devolve": { "files": ["ia_pantano_primeira_devolve"], "volume": -2.0, "pitch": 0.02 },
	&"pantano_primeira_livro_cai": { "files": ["ia_pantano_primeira_livro_cai"], "volume": 0.0, "pitch": 0.03 },
	&"pantano_primeira_tropeca": { "files": ["ia_pantano_primeira_livro_cai"], "volume": -7.0, "pitch": 0.06 },
	&"pantano_primeira_voz": { "files": ["ia_pantano_primeira_voz"], "volume": -8.0, "pitch": 0.02 },
	&"pantano_primeira_death": { "files": ["ia_pantano_primeira_death"], "volume": -3.0, "pitch": 0.0 },
	# Morte do Rei (PA-R12): expiração final que colapsa + coroa + neve de esporos.
	&"pantano_rei_death": { "files": ["ia_pantano_rei_morte"], "volume": -2.0, "pitch": 0.0 },
	&"pantano_rei_despertar": { "files": ["ia_pantano_rei_despertar"], "volume": -4.0, "pitch": 0.02 },
	&"pantano_rei_incha": { "files": ["ia_pantano_rei_incha"], "volume": -5.0, "pitch": 0.03 },
	&"pantano_rei_chuva": { "files": ["ia_pantano_rei_chuva"], "volume": -4.0, "pitch": 0.03 },
	&"pantano_rei_esporo": { "files": ["ia_pantano_rei_esporo"], "volume": -5.0, "pitch": 0.02 },
	&"pantano_rei_raiz_lampejo": { "files": ["ia_pantano_rei_raiz_lampejo"], "volume": -12.0, "pitch": 0.01 },
	&"pantano_rei_raiz": { "files": ["ia_pantano_rei_raiz"], "volume": -1.0, "pitch": 0.03 },
	&"pantano_rei_cetro": { "files": ["ia_pantano_rei_cetro"], "volume": -3.0, "pitch": 0.02, "with": &"pantano_rei_voz" },
	&"pantano_rei_pisao_aviso": { "files": ["ia_pantano_rei_pisao_aviso"], "volume": -4.0, "pitch": 0.03 },
	&"pantano_rei_pisao": { "files": ["ia_pantano_rei_pisao"], "volume": 2.0, "pitch": 0.02, "with": &"pantano_rei_voz" },
	&"pantano_rei_fase": { "files": ["ia_pantano_rei_fase"], "volume": -4.0, "pitch": 0.02, "with": &"pantano_rei_voz" },
	&"pantano_rei_neve": { "files": ["ia_pantano_rei_neve"], "volume": -4.0, "pitch": 0.0 },
	&"pantano_rei_voz": { "files": ["ia_pantano_rei_voz"], "volume": -7.0, "pitch": 0.02 },
	&"pantano_libelula_aviso": { "files": ["ia_pantano_libelula_aviso"], "volume": -6.0, "pitch": 0.04 },
	&"pantano_libelula_mergulho": { "files": ["ia_pantano_libelula_mergulho"], "volume": -5.0, "pitch": 0.04 },
	&"pantano_libelula_death": { "files": ["ia_pantano_libelula_death"], "volume": -4.0, "pitch": 0.03 },
}

var _streams: Dictionary = {} # id -> Array[AudioStream]
var _last_played: Dictionary = {} # id -> tempo (s) do último play
var _world_players: Array[AudioStreamPlayer2D] = []
var _ui_players: Array[AudioStreamPlayer] = []
var _next_world := 0
var _next_ui := 0
var _ambience: AudioStreamPlayer
var _bed: AudioStreamPlayer
var _ambience_id: StringName = &""
var _layer_path: Dictionary = {} # camada de ambiente -> caminho do arquivo que ela toca
## Fades de música e ambiente (_fade): tocador -> ganho atual (0..1), volume cheio (dB), Tween.
var _gain: Dictionary = {}
var _base_db: Dictionary = {}
var _fades: Dictionary = {}
var _whispers: AmbientWhispers
## Dois tocadores de música: um sai enquanto o outro entra (fade cruzado).
var _music: Array[AudioStreamPlayer] = []
var _music_active := 0
var _music_id: StringName = &""
var _area_music: StringName = &""
var _resume_timer: Timer
var _pause_tween: Tween
## Quanto o jogo (bus "Jogo") baixa com a pausa. O filtro que abafa é o efeito 0 do bus.
const PAUSE_DUCK_DB := -10.0
## Silêncio dos segredos: 1 = música normal, 0 = calada (hush_music).
var _hush: float = 1.0
var _hush_goal: float = 1.0
var _hush_tween: Tween

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	AudioSettings.load_and_apply()
	for id: StringName in SOUNDS:
		var list: Array[AudioStream] = []
		for file: String in SOUNDS[id]["files"]:
			var stream := load(SFX_DIR + file + ".wav") as AudioStream
			if stream == null:
				push_warning("[AudioManager] som não encontrado: %s" % file)
				continue
			list.append(stream)
		_streams[id] = list
	for i in WORLD_VOICES:
		var p := AudioStreamPlayer2D.new()
		p.bus = &"SFX"
		p.max_distance = MAX_DISTANCE
		p.attenuation = 1.6
		add_child(p)
		_world_players.append(p)
	for i in UI_VOICES:
		var p := AudioStreamPlayer.new()
		p.bus = &"SFX"
		add_child(p)
		_ui_players.append(p)
	_ambience = AudioStreamPlayer.new()
	_ambience.name = "AmbienceLoop"
	_ambience.bus = &"Ambience"
	add_child(_ambience)
	_bed = AudioStreamPlayer.new()
	_bed.name = "AmbienceBed"
	_bed.bus = &"Ambience"
	add_child(_bed)
	_whispers = AmbientWhispers.new()
	add_child(_whispers)
	for i in 2:
		var m := AudioStreamPlayer.new()
		m.name = "Music%d" % (i + 1)
		m.bus = &"Music"
		add_child(m)
		_music.append(m)
	_resume_timer = Timer.new()
	_resume_timer.one_shot = true
	_resume_timer.timeout.connect(resume_area_music)
	add_child(_resume_timer)

## Toca o som `id`. Com `at` (posição no mundo) ele soa de lá; sem, soa "na cabeça".
## volume_offset soma ao volume da tabela (ex.: -6 para um pouso leve).
## bus: troca o bus só desta vez (ex.: &"SFXSeco" para o pouso numa laje).
func play(id: StringName, at: Vector2 = Vector2.INF, volume_offset: float = 0.0, bus: StringName = &"SFX") -> void:
	var list: Array = _streams.get(id, [])
	if list.is_empty():
		return
	var info: Dictionary = SOUNDS[id]
	var now := Time.get_ticks_msec() / 1000.0
	var gap: float = info.get("gap", 0.0)
	if gap > 0.0 and now - float(_last_played.get(id, -10.0)) < gap:
		return
	_last_played[id] = now

	bus = info.get("bus", bus) # sons de menu vão sempre para o bus "UI"
	var stream: AudioStream = list[randi() % list.size()]
	var jitter: float = info.get("pitch", 0.0)
	var pitch := 1.0 + randf_range(-jitter, jitter)
	var volume: float = float(info.get("volume", 0.0)) + volume_offset
	if at == Vector2.INF:
		var p := _ui_players[_next_ui]
		_next_ui = (_next_ui + 1) % _ui_players.size()
		p.bus = bus
		_start(p, stream, volume, pitch)
	else:
		var p2 := _world_players[_next_world]
		_next_world = (_next_world + 1) % _world_players.size()
		p2.global_position = at
		p2.bus = bus
		_start(p2, stream, volume, pitch)
	var extra: StringName = info.get("with", &"")
	if extra != &"":
		play(extra, at, volume_offset, bus)

## Baixa até o silêncio, em `time` s, os sons de interface (sem posição) de `id` que ainda tocam, e para.
## Para sons longos que acompanham uma tela (ex.: a nova habilidade) e não devem seguir alto depois dela.
func fade_sound(id: StringName, time: float) -> void:
	var list: Array = _streams.get(id, [])
	for p: AudioStreamPlayer in _ui_players:
		if p.playing and list.has(p.stream):
			var t := create_tween()
			t.tween_property(p, "volume_db", -60.0, time).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN)
			t.tween_callback(p.stop)

func _start(p: Node, stream: AudioStream, volume: float, pitch: float) -> void:
	p.set(&"stream", stream)
	p.set(&"volume_db", volume)
	p.set(&"pitch_scale", pitch)
	p.call(&"play")

## Fundo da área: o laço (vento), a camada de baixo (bed), os sussurros e a música da área.
## Pedir o mesmo que já toca não faz nada (a sala seguinte continua o vento). id vazio = silêncio.
## Trocar de área MISTURA (dev, 17/12): a música nova entra enquanto a velha sai, em `fade * 2` s, com
## volume constante na soma (curvas de potência igual, `_fade`); uma camada que é o mesmo arquivo nas
## duas áreas (o vento) continua sem recomeçar; a que muda sai devagar e a nova entra devagar.
## Baixa ou sobe o leito que já está tocando, sem trocar o ambiente. Usado quando o Pântano para de respirar.
func set_bed_volume(volume_db: float, fade: float = 1.5) -> void:
	if _bed == null or not _bed.playing:
		return
	_fade(_bed, volume_db, 1.0, fade, false)

func play_ambience(id: StringName, fade: float = 3.0) -> void:
	if id == _ambience_id:
		return
	_ambience_id = id
	var info: Dictionary = AMBIENCE.get(id, {})
	_whispers.set_folder(str(info.get("whispers", "")))
	_area_music = info.get("music", &"")
	_resume_timer.stop()
	play_music(_area_music, fade * 2.0)
	var loop := str(info.get("loop", ""))
	_swap_layer(_ambience, SFX_DIR + loop + ".wav" if loop != "" else "", 0.0, fade)
	_swap_layer(_bed, str(info.get("bed", "")), float(info.get("bed_volume", 0.0)), fade)

## Troca o que uma camada de ambiente toca. Mesmo arquivo: continua (só ajusta o volume). Outro: a velha
## some em `fade` s e a nova entra em `fade` s. Caminho vazio: só some.
func _swap_layer(player: AudioStreamPlayer, path: String, volume_db: float, fade: float) -> void:
	if path == str(_layer_path.get(player, "")) and player.playing:
		_fade(player, volume_db, 1.0, fade, false)
		return
	_layer_path[player] = path
	var stream := _load_loop(path)
	if not player.playing:
		_start_layer(player, stream, volume_db, fade)
		return
	var tween := _fade(player, float(_base_db.get(player, 0.0)), 0.0, fade, true)
	tween.tween_callback(_start_layer.bind(player, stream, volume_db, fade))

func _start_layer(player: AudioStreamPlayer, stream: AudioStream, volume_db: float, fade: float) -> void:
	if stream == null:
		return
	player.stream = stream
	_apply_gain(0.0, player)
	player.play()
	_fade(player, volume_db, 1.0, fade, false)

## Laço de ambiente: .wav (o vento, sintetizado) ou .ogg (a camada de baixo). Cópia com o laço ligado,
## para não mudar o arquivo importado.
func _load_loop(path: String) -> AudioStream:
	if path.is_empty():
		return null
	var res := load(path)
	if res is AudioStreamWAV:
		var wav := (res as AudioStreamWAV).duplicate() as AudioStreamWAV
		wav.loop_mode = AudioStreamWAV.LOOP_FORWARD
		wav.loop_begin = 0
		wav.loop_end = int(wav.get_length() * wav.mix_rate)
		return wav
	if res is AudioStreamOggVorbis:
		var ogg := (res as AudioStreamOggVorbis).duplicate() as AudioStreamOggVorbis
		ogg.loop = true
		return ogg
	push_warning("[AudioManager] laço de ambiente não encontrado: %s" % path)
	return null

func ambience_id() -> StringName:
	return _ambience_id

func whispers() -> AmbientWhispers:
	return _whispers

## Troca a música para `id` (vazio = silêncio), com fade cruzado de `fade` s.
## Pedir a que já toca não faz nada (não recomeça).
func play_music(id: StringName, fade: float = 2.0) -> void:
	if id == _music_id:
		return
	_music_id = id
	_resume_timer.stop()
	var old := _music[_music_active]
	if old.playing:
		_fade(old, float(_base_db.get(old, 0.0)), 0.0, fade, true)
	if id == &"" or not MUSIC.has(id):
		return
	var info: Dictionary = MUSIC[id]
	var ogg := load(str(info["file"])) as AudioStreamOggVorbis
	if ogg == null:
		push_warning("[AudioManager] música não encontrada: %s" % info["file"])
		return
	ogg = ogg.duplicate() as AudioStreamOggVorbis
	ogg.loop = bool(info.get("loop", true)) # música de cena (visão) toca uma vez e some
	ogg.loop_offset = float(info.get("loop_offset", 0.0))
	_music_active = 1 - _music_active
	var next := _music[_music_active]
	next.stream = ogg
	_apply_gain(0.0, next)
	next.play()
	_fade(next, float(info.get("volume", 0.0)), 1.0, fade, false)

## A música da área atual (a do ambiente), com fade.
func resume_area_music(fade: float = 3.0) -> void:
	play_music(_area_music, fade)

## Some com a música em `fade` s e, depois de `silence` s, volta a da área.
func fade_to_area_music(fade: float, silence: float) -> void:
	play_music(&"", fade)
	_resume_timer.start(fade + silence)

func music_id() -> StringName:
	return _music_id

## Posição (s) dentro do arquivo da música que está tocando.
func music_position() -> float:
	var p := _music[_music_active]
	return p.get_playback_position() if p.playing else 0.0

## Leva o "ganho" (0 = mudo, 1 = volume cheio `base_db`) do tocador até `to_gain` em `time` s.
## Curvas de potência igual (seno): quem entra sobe rápido no começo, quem sai desce devagar no começo;
## numa troca, a soma das duas fica com o mesmo volume, sem o "buraco" no meio de um fade em dB.
## Devolve o Tween (para emendar algo depois). stop_after: para o tocador no fim.
func _fade(player: AudioStreamPlayer, base_db: float, to_gain: float, time: float, stop_after: bool) -> Tween:
	_base_db[player] = base_db
	var old_tween: Tween = _fades.get(player)
	if old_tween != null:
		old_tween.kill()
	var from: float = _gain.get(player, 0.0) if player.playing else 0.0
	var tween := create_tween()
	tween.tween_method(_apply_gain.bind(player), from, to_gain, maxf(time, 0.01)) \
		.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT if to_gain > from else Tween.EASE_IN)
	if stop_after:
		tween.tween_callback(player.stop)
	_fades[player] = tween
	return tween

func _apply_gain(gain: float, player: AudioStreamPlayer) -> void:
	_gain[player] = gain
	var hush := _hush if _music.has(player) else 1.0
	player.volume_db = float(_base_db.get(player, 0.0)) + linear_to_db(maxf(gain * hush, 0.001))

## Segredo (SecretHush): a música some sem parar, por cima de qualquer troca ou fade, e volta de onde estava.
func hush_music(on: bool, time: float = 1.5) -> void:
	var goal := 0.0 if on else 1.0
	if is_equal_approx(goal, _hush_goal):
		return
	_hush_goal = goal
	if _hush_tween != null:
		_hush_tween.kill()
	_hush_tween = create_tween()
	_hush_tween.tween_method(_set_hush, _hush, goal, maxf(time, 0.01))

func _set_hush(value: float) -> void:
	_hush = value
	for player: AudioStreamPlayer in _music:
		_apply_gain(float(_gain.get(player, 0.0)), player)

func is_music_hushed() -> bool:
	return _hush_goal < 0.5

## Pausa: o som do jogo (efeitos, ambiente, música) baixa e fica abafado; os menus não.
func set_paused_mix(paused: bool, time: float = 0.25) -> void:
	var bus := AudioServer.get_bus_index(&"Jogo")
	if bus < 0:
		return
	if paused:
		AudioServer.set_bus_effect_enabled(bus, 0, true)
	if _pause_tween != null:
		_pause_tween.kill()
	_pause_tween = create_tween()
	_pause_tween.tween_method(_set_jogo_db,
		AudioServer.get_bus_volume_db(bus), PAUSE_DUCK_DB if paused else 0.0, time)
	if not paused:
		_pause_tween.tween_callback(AudioServer.set_bus_effect_enabled.bind(bus, 0, false))

func _set_jogo_db(db: float) -> void:
	AudioServer.set_bus_volume_db(AudioServer.get_bus_index(&"Jogo"), db)
