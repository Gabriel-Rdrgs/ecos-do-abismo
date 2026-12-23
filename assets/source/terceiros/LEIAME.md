# Assets de terceiros (originais)

Quase tudo aqui é **CC0** (domínio público): pode usar, modificar e vender sem pedir permissão; crédito não é
obrigatório, mas está registrado em `CREDITS.md`. As músicas marcadas **CC-BY** exigem crédito. Esta pasta tem `.gdignore`: o Godot não importa
nada daqui. O que vai para o jogo é copiado (e adaptado) para `assets/` (ex.: `assets/vfx/ambiente/`).

| Pasta | Origem | Autor |
|---|---|---|
| `oga_thick_fog/` | https://opengameart.org/content/thick-fog | LFA |
| `oga_smoke_vapor/` | https://opengameart.org/content/smoke-vapor-particles | Fupi |
| `oga_fire_mikodrak/` (os 40 quadros "fire_1f") | https://opengameart.org/content/fire-fx-burning-fire-animation | Mikodrak |
| `kenney_particle_pack/` (seleção) | https://opengameart.org/content/particle-pack-80-sprites | Kenney |
| `sons/oga_footsteps_stone/` | https://opengameart.org/content/fantozzis-footsteps-grasssand-stone | qubodup (de Fantozzi, freesound) |
| `sons/oga_dungeon_ambience/` | https://opengameart.org/content/loopable-dungeon-ambience | JaggedStone |
| `sons/oga_dripping_water/` (convertido para .ogg) | https://opengameart.org/content/dripping-water-loop | qubodup |
| `sons/oga_dark_ambiences/` (convertido para .ogg) | https://opengameart.org/content/dark-ambiences | Ogrebane |
| `sons/oga_swords/` | https://opengameart.org/content/20-sword-sound-effects-attacks-and-clashes | StarNinjas |
| `sons/oga_breaking_falling/` (o pacote inteiro desde 21/12: pedra, metal, vidro, madeira) | https://opengameart.org/content/75-cc0-breaking-falling-hit-sfx | rubberduck |
| `sons/oga_80_rpg_sfx/` | https://opengameart.org/content/80-cc0-rpg-sfx | rubberduck |
| `sons/oga_swishes/` (seleção) | https://opengameart.org/content/swishes-sound-pack | artisticdude |
| `sons/oga_hits_punches/` (seleção) | https://opengameart.org/content/37-hitspunches | qubodup (Independent.nu) |
| `sons/oga_creature_sfx/` (os 2 pacotes inteiros desde 21/12) | https://opengameart.org/content/80-cc0-creature-sfx e https://opengameart.org/content/80-cc0-creture-sfx-2 | rubberduck |
| `sons/oga_impacts_cardboard/` (seleção) | https://opengameart.org/content/10-impactshield-blocks | StarNinjas |
| `sons/oga_wind_whoosh_loop/` | https://opengameart.org/content/wind-whoosh-loop | SketchMan3 |
| `sons/oga_fireplace_loop/` (convertido para .ogg) | https://opengameart.org/content/fireplace-sound-loop | PagDev |
| `sons/oga_ambient_birds/` | https://opengameart.org/content/ambient-bird-sounds | isaiah658 |
| `sons/oga_ghast/` | https://opengameart.org/content/7-ghast-sounds | StarNinjas |
| `sons/oga_deep_roar/` | https://opengameart.org/content/cc0-deep-monster-roar | (página do OpenGameArt, CC0) |
| `sons/oga_troll/` | https://opengameart.org/content/big-scary-troll-sounds | (página do OpenGameArt, CC0) |
| `sons/oga_magic_spell/` | https://opengameart.org/content/magic-spell-sfx | (página do OpenGameArt, CC0) |
| `sons/oga_tinysized/` (seleção) | https://opengameart.org/content/fantasy-sound-effects-tinysized-sfx | Tinysized (OpenGameArt, CC0; `readme.txt` junto) |
| `sons/oga_150_combat/` (seleção) | https://opengameart.org/content/150-combat-sound-effects | coletânea CC0 (Kenney, lentikula, CoMiGo...; fontes em `LICENSES.txt`) |

Os sons de combate (`assets/audio/sfx/rec_swing_*`, `rec_hit_*`, `rec_pogo_*`, `rec_player_hurt_*`, `rec_oco_*`, `rec_moth_*`) são montados destes originais por `tools/audio/build_rec_combat.py`. Os sons próprios de cada inimigo e chefe da Vila e das Cavernas (`rec_partido_*`, `rec_lanterneiro_*`, `rec_carrasco_*`, `rec_eco_retido_*`, `rec_prisma_*`, `rec_golem_*`, `rec_reflexo_*`, `rec_lapidario_*`, `rec_cristal_*`, `rec_mao_*`) saem de `tools/audio/build_rec_enemies.py` (21/12; funções comuns em `tools/audio/sfxlib.py`).

## Músicas guardadas (`musica/`)
| Arquivo | Origem | Autor | Licença |
|---|---|---|---|
| `ruinous_laments_el-corleo.ogg`, `ruinous_laments_sem_percussao_el-corleo.ogg` | https://opengameart.org/content/ruinous-laments | el-corleo | CC-BY 3.0 — foi a música das Ruínas até 21/12 (trocada pela M12) |
| `laments_of_the_war_cethiel.ogg` | https://opengameart.org/content/laments-of-the-war | Cethiel | CC0 — foi a música do Guardião até 21/12 (trocada pela M14) |
| `elegy_dm_yubatake.ogg` | https://opengameart.org/content/elegy-dm | Yubatake | CC-BY 4.0 |
| `lament_for_a_warriors_soul_randommind.ogg` | https://opengameart.org/content/fantasy-lament-for-a-warriors-soul | RandomMind | CC0 |
| `echoes_of_the_past_isaiah658.ogg` | https://opengameart.org/content/echoes-of-the-past | isaiah658 | CC0 |
| `caves_of_sorrow_zhelanov.ogg` | https://opengameart.org/content/caves-of-sorrow | Alexandr Zhelanov | CC-BY 3.0 |
| `forgotten_place_zhelanov.ogg` | https://opengameart.org/content/forgotten-place | Alexandr Zhelanov | CC-BY 3.0 |
| `ghosts_in_the_dark_tausdei.ogg` | https://opengameart.org/content/ghosts-in-the-dark | Tausdei | CC-BY 3.0 |
| `the_bards_tale_randommind.mp3` | https://opengameart.org/content/medieval-the-bards-tale | RandomMind | CC0 — **em uso** (Vila; o laço oficial do autor, convertido para .ogg) |

Algumas foram reconvertidas para `.ogg` (originais em mp3/wav/flac) para ocupar menos espaço.
