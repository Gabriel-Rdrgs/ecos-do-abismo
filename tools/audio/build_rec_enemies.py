"""Sons próprios de cada inimigo e chefe (etapa S1 da bíblia de som, docs/03_art_animation/audio_bible.md).
Saída: assets/audio/sfx/rec_<inimigo>_<ação>_<n>.wav (mono, 44,1 kHz, pico −1 dB).

Uso (na raiz do repositório; precisa de ffmpeg, numpy e scipy):
    python3 tools/audio/build_rec_enemies.py

Fontes (todas CC0, origem em assets/source/terceiros/LEIAME.md): "80 CC0 creature SFX" 1 e 2 e "75 CC0 breaking /
falling / hit sfx" (rubberduck), "80 CC0 RPG SFX" (rubberduck), "7 Ghast Sounds" (StarNinjas), "CC0 Deep Monster
Roar", "Big scary troll sounds", "Magic Spell SFX", "Fantasy Sound Effects (Tinysized SFX)" e "150 Combat Sound
Effects" (coletânea CC0: Kenney, lentikula, CoMiGo...), além dos pacotes que o jogo já usava.

Cada inimigo tem a sua matéria (bíblia de som, 2.3): o Partido é ferro velho, o Lanterneiro vidro e fogo, o Carrasco
ferro pesado e corrente, as Cavernas cristal (o Eco Retido repete o próprio som, atrasado e abafado).
"""
from __future__ import annotations

import os
import sys

sys.path.insert(0, os.path.dirname(__file__))
from sfxlib import echo, fade_in, layer, mix, reverse, save  # noqa: E402

CR = "oga_creature_sfx/"
BF = "oga_breaking_falling/"
RPG = "oga_80_rpg_sfx/"
SW = "oga_swishes/"
PU = "oga_hits_punches/"
SWD = "oga_swords/"
GH = "oga_ghast/"
TS = "oga_tinysized/"
C150 = "oga_150_combat/"
MG = "oga_magic_spell/"
ROAR = "oga_deep_roar/monster_roar.wav"
TROLL = "oga_troll/troll_roars.ogg"
HEAVY = [C150 + "impact_punch_heavy_000_48kHz_16bit_0.65s_8fb58ba7_s02.wav",
         C150 + "impact_punch_heavy_002_48kHz_16bit_0.46s_565485a1_s02.wav"]
SLICE = [C150 + "knife_slice_48kHz_16bit_0.51s_9438a1db_s03.wav",
         C150 + "knife_slice2_48kHz_16bit_0.56s_d1b73212_s03.wav"]
DRAW = [C150 + "draw_knife1_48kHz_16bit_0.4s_12000eb6_s03.wav",
        C150 + "draw_knife3_48kHz_16bit_0.48s_4353b697_s03.wav"]
GLASS_BREAK = [C150 + "BreakGlass_01_s01.wav", C150 + "BreakGlass_02_s01.wav", C150 + "BreakGlass_03_s01.wav"]

# ---------------------------------------------------------------- Vila: Vagante Partido (ferro velho)
# Preparo SEGURADO: a lâmina treme (raspar de metal grave) + respiração presa.
for i, (scrape, breath) in enumerate([("metal-knife-scrape-03", "breath"), ("metal-knife-scrape-03", "breath_02")], 1):
    save(f"rec_partido_windup_{i}", mix(layer(TS + scrape + ".wav", 0, pitch=0.6 + 0.08 * i, lp=3500),
                                        layer(CR + breath + ".ogg", -7, pitch=0.8, lp=2000)))
# Golpe: corte pesado + grunhido humano curto.
for i, (s, h) in enumerate([("swish-1", "human_02"), ("swish-2", "human_06")], 1):
    save(f"rec_partido_attack_{i}", mix(layer(SW + s + ".wav", 0, pitch=0.8, lp=5000),
                                        layer(CR + h + ".ogg", -6, pitch=0.8, lp=2500, cut=0.45)))
# Morte: estertor + a lâmina velha caindo na pedra.
for i, (d, m) in enumerate([("die_02", "bfh1_metal_falling_02"), ("die_04", "bfh1_metal_falling_04")], 1):
    save(f"rec_partido_death_{i}", mix(layer(CR + d + ".ogg", 0, pitch=0.8, lp=2500),
                                       layer(BF + m + ".ogg", -5, delay=0.3, pitch=0.85, lp=4000)))

# ---------------------------------------------------------------- Vila: Lanterneiro Oco (vidro, óleo, fogo)
# Aviso do arremesso: o frasco destampa e acende na lanterna.
for i, v in enumerate(["vial-glass-uncork-01", "bottle-glass-cork-01"], 1):
    save(f"rec_lanterneiro_windup_{i}", mix(layer(TS + v + ".wav", -3, pitch=0.85, lp=5000),
                                            layer(TS + "lighter-light-01.wav", 0, delay=0.12, pitch=0.8, lp=5000)))
# Arremesso: braço passando + o vidro chacoalhando.
for i, (s, g) in enumerate([("swish-7", "bfh1_glass_hit_01"), ("swish-9", "bfh1_glass_hit_02")], 1):
    save(f"rec_lanterneiro_throw_{i}", mix(layer(SW + s + ".wav", 0, pitch=0.9, lp=5000),
                                           layer(BF + g + ".ogg", -12, pitch=0.9, lp=4000, cut=0.2)))
# Frasco quebrando no chão: vidro + o óleo pegando fogo.
for i, (g, f) in enumerate([("bfh1_glass_breaking_02", "spell_fire_02"), ("bfh1_glass_breaking_05", "spell_fire_05")], 1):
    save(f"rec_lanterneiro_flask_{i}", mix(layer(BF + g + ".ogg", 0, pitch=0.9, lp=6000),
                                           layer(RPG + f + ".ogg", -4, delay=0.05, pitch=0.85, lp=3500)))
# Golpe de lanterna: lata batendo + corte curto.
for i, (m, s) in enumerate([("bfh1_metal_hit_03", "swish-3"), ("bfh1_metal_hit_05", "swish-5")], 1):
    save(f"rec_lanterneiro_swing_{i}", mix(layer(SW + s + ".wav", -2, pitch=0.85, lp=5000),
                                           layer(BF + m + ".ogg", -4, delay=0.08, pitch=0.8, lp=4000, cut=0.35)))
# Morte: gemido + a lanterna caindo e o fogo apagando.
for i, (d, m) in enumerate([("die_01", "bfh1_metal_falling_01"), ("die_03", "bfh1_metal_falling_03")], 1):
    save(f"rec_lanterneiro_death_{i}", mix(layer(CR + d + ".ogg", 0, pitch=0.75, lp=2200),
                                           layer(BF + m + ".ogg", -6, delay=0.25, pitch=0.9, lp=4500),
                                           layer(RPG + "spell_fire_07.ogg", -12, delay=0.45, pitch=0.6, lp=1800)))

# ---------------------------------------------------------------- Vila: Carrasco (ferro pesado, corrente, touro)
# Preparo do machado: bufo grave através da máscara + correntes.
for i, (g, c) in enumerate([("grunt_06", "chain_01"), ("grunt_08", "chain_03")], 1):
    save(f"rec_carrasco_windup_{i}", mix(layer(CR + g + ".ogg", 0, pitch=0.6, lp=1600),
                                         layer(RPG + c + ".ogg", -8, delay=0.05, pitch=0.75, lp=3500)))
# Impacto do machado: pancada pesada + pedra rachando + corrente batendo.
for i, (h, r) in enumerate([(HEAVY[0], "bfh1_rock_breaking_01"), (HEAVY[1], "bfh1_rock_breaking_03")], 1):
    save(f"rec_carrasco_impact_{i}", mix(layer(h, 0, pitch=0.7, lp=2500),
                                         layer(BF + r + ".ogg", -4, delay=0.02, pitch=0.7, lp=3000),
                                         layer(BF + "bfh1_metal_hit_02.ogg", -10, delay=0.04, pitch=0.6, lp=3000, cut=0.4)))
# Despertar: o rugido grave abafado (máscara) + correntes arrastando.
save("rec_carrasco_wake_1", mix(layer(TROLL, 0, pitch=0.75, lp=1500, cut=2.2),
                                layer(RPG + "chain_02.ogg", -6, delay=0.4, pitch=0.7, lp=3000),
                                layer(RPG + "chain_01.ogg", -8, delay=0.9, pitch=0.65, lp=3000)))
# Morte: gemido longo, armadura e correntes no chão.
save("rec_carrasco_death_1", mix(layer(ROAR, 0, pitch=0.8, lp=1400, cut=2.6),
                                 layer(BF + "bfh1_metal_falling_05.ogg", -4, delay=1.6, pitch=0.7, lp=3500),
                                 layer(RPG + "chain_03.ogg", -6, delay=1.9, pitch=0.6, lp=3000),
                                 layer(HEAVY[0], -6, delay=2.1, pitch=0.5, lp=900)))

# ---------------------------------------------------------------- Cavernas: Eco Retido (alma presa que repete)
# Preparo: um suspiro fantasma, com o eco longo.
for i, g in enumerate(["ghast_cries.1", "ghast_hurt.3"], 1):
    x = mix(layer(GH + g + ".ogg", 0, pitch=0.9, lp=3000, cut=0.7))
    save(f"rec_eco_retido_windup_{i}", echo(x, [(0.18, -8), (0.36, -14)], lp=1800))
# Corte: lâmina + vidro fino. O eco do corte é o MESMO som, abafado e com cauda invertida.
for i, (s, g) in enumerate([("swish-8", "bfh1_glass_hit_01"), ("swish-3", "bfh1_glass_hit_02")], 1):
    cut = mix(layer(SW + s + ".wav", 0, pitch=0.95, lp=6000), layer(BF + g + ".ogg", -10, pitch=1.1, lp=6000, cut=0.25))
    save(f"rec_eco_retido_cut_{i}", cut)
    ghost = mix(layer(SW + s + ".wav", 0, pitch=0.8, lp=1600), layer(BF + g + ".ogg", -6, pitch=0.9, lp=1600, cut=0.25))
    save(f"rec_eco_retido_echo_{i}", mix((fade_in(reverse(ghost), 0.15) * 0.5, 0.0), (ghost, 0.12)))
# Morte: a voz se desfaz em eco.
x = mix(layer(GH + "ghast_hurt.1.ogg", 0, pitch=0.85, lp=2500, cut=1.2))
save("rec_eco_retido_death_1", echo(x, [(0.25, -6), (0.5, -11), (0.75, -16)], lp=1400))

# ---------------------------------------------------------------- Cavernas: Prisma Vigia (cristal afinado)
# Carga do feixe: tom de vidro subindo (magia invertida).
for i, m in enumerate(["magical_2", "magical_5"], 1):
    save(f"rec_prisma_charge_{i}", mix((fade_in(reverse(layer(MG + m + ".ogg", 0, pitch=0.8, lp=5000)[0]), 0.3), 0.0)))
# Disparo do feixe e pulso.
for i, s in enumerate(["Ice Spell Impact 1_s06", "Ice Spell Impact 3_s06"], 1):
    save(f"rec_prisma_beam_{i}", mix(layer(C150 + s + ".wav", 0, pitch=0.8, lp=5000, cut=1.2)))
save("rec_prisma_pulse_1", mix(layer(C150 + "Ice Spell Impact 5_s06.wav", 0, pitch=0.7, lp=3500, cut=1.2),
                               layer(C150 + "Water Spell Impact 2_s06.wav", -8, pitch=0.6, lp=2500, cut=1.2)))
# Morte: cristal rachando e caindo.
save("rec_prisma_death_1", mix(layer(BF + "bfh1_glass_breaking_03.ogg", 0, pitch=0.8, lp=6000),
                               layer(BF + "bfh1_glass_falling_02.ogg", -5, delay=0.25, pitch=0.85, lp=5000)))

# ---------------------------------------------------------------- Cavernas: Golem de Cristal (rocha + cristal)
for i, (g, r) in enumerate([("monster_17", "bfh1_rock_falling_02"), ("monster_19", "bfh1_rock_falling_07")], 1):
    save(f"rec_golem_windup_{i}", mix(layer(CR + g + ".ogg", 0, pitch=0.55, lp=1200, cut=0.9),
                                      layer(BF + r + ".ogg", -6, pitch=0.6, lp=2000, cut=0.7)))
for i, (h, g) in enumerate([(HEAVY[0], "bfh1_glass_breaking_06"), (HEAVY[1], "bfh1_glass_breaking_04")], 1):
    save(f"rec_golem_slam_{i}", mix(layer(h, 0, pitch=0.55, lp=1800),
                                    layer(BF + "bfh1_rock_breaking_02.ogg", -3, delay=0.02, pitch=0.6, lp=2500),
                                    layer(BF + g + ".ogg", -12, delay=0.05, pitch=0.8, lp=5000)))
save("rec_golem_shake_1", mix(layer(BF + "bfh1_rock_falling_09.ogg", 0, pitch=0.5, lp=1200),
                              layer(BF + "bfh1_rock_falling_05.ogg", -4, delay=0.2, pitch=0.55, lp=1500)))
save("rec_golem_death_1", mix(layer(CR + "monster_20.ogg", 0, pitch=0.5, lp=1000, cut=1.2),
                              layer(BF + "bfh1_rock_breaking_03.ogg", -2, delay=0.4, pitch=0.6, lp=2500),
                              layer(BF + "bfh1_glass_falling_04.ogg", -8, delay=0.6, pitch=0.8, lp=4500)))

# ---------------------------------------------------------------- Cavernas: Reflexo (vidro com a forma do Vagante)
save("rec_reflexo_appear_1", mix((fade_in(reverse(layer(BF + "bfh1_glass_falling_03.ogg", 0, pitch=0.9, lp=5000)[0]), 0.1), 0.0)))
for i, s in enumerate(["swish-5", "swish-2"], 1):
    save(f"rec_reflexo_cut_{i}", mix(layer(SW + s + ".wav", 0, pitch=1.05, lp=6000),
                                     layer(BF + "bfh1_glass_hit_01.ogg", -12, pitch=1.2, lp=7000, cut=0.2)))
for i, g in enumerate(GLASS_BREAK[:2], 1):
    save(f"rec_reflexo_shatter_{i}", mix(layer(g, 0, pitch=0.9, lp=7000),
                                         layer(BF + "bfh1_glass_breaking_01.ogg", -4, delay=0.03, pitch=0.85, lp=6000)))

# ---------------------------------------------------------------- Cavernas: Lapidário (lâminas, precisão)
for i, (d, w) in enumerate([(DRAW[0], "weird_07"), (DRAW[1], "weird_09")], 1):
    save(f"rec_lapidario_windup_{i}", mix(layer(d, 0, pitch=0.8, lp=6000),
                                          layer(CR + w + ".ogg", -9, pitch=0.6, lp=2500, cut=0.4)))
for i, s in enumerate(SLICE, 1):
    save(f"rec_lapidario_cut_{i}", mix(layer(s, 0, pitch=0.9, lp=7000),
                                       layer(BF + "bfh1_glass_hit_02.ogg", -10, delay=0.04, pitch=1.1, lp=7000, cut=0.2)))
save("rec_lapidario_thrust_1", mix(layer(SLICE[1], 0, pitch=0.7, lp=5000),
                                   layer(SW + "swish-1.wav", -4, pitch=0.7, lp=4000),
                                   layer(GLASS_BREAK[2], -8, delay=0.12, pitch=0.8, lp=6000)))
save("rec_lapidario_death_1", mix(layer(CR + "alien_10.ogg", 0, pitch=0.55, lp=2500),
                                  layer(BF + "bfh1_glass_breaking_06.ogg", -2, delay=0.3, pitch=0.75, lp=6000),
                                  layer(BF + "bfh1_metal_falling_02.ogg", -6, delay=0.6, pitch=0.9, lp=5000),
                                  layer(BF + "bfh1_metal_falling_04.ogg", -8, delay=0.8, pitch=1.0, lp=5000)))

# ---------------------------------------------------------------- Cavernas: Cristal Vivo (ressonância enorme)
save("rec_cristal_vivo_wake_1", mix(layer(ROAR, 0, pitch=0.6, lp=1200, cut=3.0),
                                    layer(MG + "magical_4.ogg", -8, delay=0.3, pitch=0.5, lp=3000),
                                    layer(BF + "bfh1_glass_falling_02.ogg", -10, delay=1.2, pitch=0.7, lp=5000)))
save("rec_cristal_vivo_phase_1", mix(layer(BF + "bfh1_glass_breaking_06.ogg", 0, pitch=0.55, lp=5000),
                                     layer(ROAR, -4, delay=0.15, pitch=0.75, lp=1600, cut=2.4),
                                     layer(MG + "magical_7_0.ogg", -8, delay=0.5, pitch=0.6, lp=3000)))
save("rec_cristal_vivo_energy_1", mix((fade_in(reverse(layer(MG + "magical_1_0.ogg", 0, pitch=0.6, lp=4000)[0]), 0.4), 0.0)))
save("rec_cristal_vivo_core_1", mix(layer(GLASS_BREAK[0], 0, pitch=0.7, lp=6000),
                                    layer(MG + "magical_6_0.ogg", -6, delay=0.05, pitch=0.8, lp=5000)))
save("rec_cristal_vivo_death_1", mix(layer(ROAR, -2, pitch=0.5, lp=1000, cut=3.5),
                                     layer(BF + "bfh1_glass_breaking_06.ogg", 0, delay=0.5, pitch=0.6, lp=5000),
                                     layer(BF + "bfh1_glass_breaking_03.ogg", -3, delay=1.0, pitch=0.7, lp=5000),
                                     layer(BF + "bfh1_glass_falling_02.ogg", -5, delay=1.6, pitch=0.8, lp=5000),
                                     layer(BF + "bfh1_glass_falling_04.ogg", -7, delay=2.2, pitch=0.9, lp=5000)))
# Mão de Cristal: aviso (rocha e vidro rangendo) e a batida.
save("rec_mao_warn_1", mix(layer(BF + "bfh1_rock_falling_04.ogg", 0, pitch=0.5, lp=1800, cut=0.8),
                           layer(BF + "bfh1_glass_falling_01.ogg", -6, pitch=0.6, lp=4000)))
for i, h in enumerate(HEAVY, 1):
    save(f"rec_mao_slam_{i}", mix(layer(h, 0, pitch=0.5, lp=1600),
                                  layer(BF + "bfh1_glass_breaking_04.ogg", -4, delay=0.02, pitch=0.7, lp=5000),
                                  layer(BF + "bfh1_rock_breaking_01.ogg", -6, delay=0.03, pitch=0.6, lp=2500)))
# Espinhos de cristal subindo do chão (Cristal Vivo) e estilhaço caindo (Lapidário).
for i, g in enumerate(["bfh1_glass_breaking_02", "bfh1_glass_breaking_05"], 1):
    save(f"rec_cristal_spike_{i}", mix(layer(BF + g + ".ogg", 0, pitch=0.75, lp=6000),
                                       layer(C150 + "Earth Spell Impact 1_s07.wav", -6, pitch=0.8, lp=3000, cut=0.9)))
