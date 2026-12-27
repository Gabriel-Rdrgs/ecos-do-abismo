"""Recorta os efeitos gerados pelo dev com IA (assets/source/audio_ia/efeitos/) para o jogo.

O gerador de música devolve uma faixa longa, com uma base tocando o tempo todo; daqui sai só um ataque,
com filtro (tira o grave da base e do tambor) e um decaimento rápido para a base sumir junto.
Saída: assets/audio/sfx/ia_<nome>.wav (mono 44,1 kHz, 16 bits). Imprime a força comparada ao som que substitui.

Uso: python3 tools/audio/build_ia_sfx.py [nome ...]   (sem nomes: refaz todos)
"""
from __future__ import annotations

import os
import sys

import numpy as np

import sfxlib as L

SRC = os.path.join(L.ROOT, "assets", "source", "audio_ia", "efeitos")

# Cada efeito: src (original), start/dur (s), hp (passa-altas Hz, 0 = sem), half_life (s do decaimento exponencial,
# 0 = sem: o som já termina sozinho), fade (s de fade no fim), ref (som antigo, para comparar a força),
# pad (opcional: s de silêncio antes, para o momento forte cair junto com a cena).
# lp (opcional): passa-baixas em Hz, para tirar o brilho de cima.
# Com "parts" (lista de {start, dur, at, fade_in, fade_out}) no lugar de start/dur, junta trechos do original (splice).
CUTS: dict[str, dict] = {
    # S1 (ElevenLabs, 2ª tentativa): um sino redondo em ~300 Hz que toca e some; o arquivo tem 3 s de ressonância,
    # cortado em 0,95 s com fade natural (toca muito: tem que ser curto)
    "ia_pickup": {"src": "S1_pickup_v2.wav", "start": 0.08, "dur": 0.95, "hp": 0.0, "half_life": 0.0,
                  "fade": 0.4, "ref": "pickup"},
    # S2 (ElevenLabs, aprovado pelo dev): som inteiro sem o silêncio do começo; a reverberação some até ~6,6 s
    "ia_item_get": {"src": "S2_item_get_v1.wav", "start": 0.075, "dur": 6.5, "hp": 0.0, "half_life": 0.0,
                    "fade": 1.2, "ref": "item_get"},
    # S3 (ElevenLabs, "un_3", aprovado pelo dev): inspiração lenta (0–2 s), coro e vidro subindo (ápice 5–8 s);
    # a cauda depois de 12,5 s já é quase silêncio. Ao fechar a tela, AbilityGetScreen baixa o som (fade_sound).
    "ia_ability_get": {"src": "S3_ability_get_v3.wav", "start": 0.1, "dur": 12.4, "hp": 0.0, "half_life": 0.0,
                       "fade": 2.5, "ref": "ability_get"},
    # S4 (ElevenLabs, "_3"): o arquivo tem 8 s de raspagem com toques; o trecho 5,965–7,8 começa num estalo (o
    # "Puxar"), raspa e, em 0,80 s, vem a batida mais forte (o machado sai) e o anel da lâmina (~880 Hz) sumindo.
    # WeaponStone.TREMOR_TIME = 0,8 s para a batida cair junto com o machado saindo.
    "ia_weapon_get": {"src": "S4_weapon_get_v3.wav", "start": 5.965, "dur": 1.85, "hp": 0.0, "half_life": 0.0,
                      "fade": 0.5, "ref": "wall_break"},
    # S5 (ElevenLabs, "_2"): 12 s; o sopro cresce de 0,1 a 0,38 s, o fogo pega em 0,38 s e ruge até ~1,1 s, depois
    # brasa baixa. pad 0,2 s: o fogo pegando cai em 0,6 s, a ignição do AmberOffering (FLY_TIME).
    "ia_amber_burn": {"src": "S5_amber_burn_v2.wav", "start": 0.0, "dur": 2.6, "hp": 0.0, "half_life": 0.0,
                      "fade": 1.0, "ref": "amber_burn", "pad": 0.2},
    # S6 (ElevenLabs, 1ª tentativa, "_1", fora do jogo desde a 2ª): 25 s de fogo baixo com roçar de pano espalhado; dois inchaços de coro (9,4–10,9 s, fraco,
    # e 12,1–14,2 s, o "alívio", o mais forte do arquivo). Fica só o segundo: o coro nasce junto com a chama que
    # incha no descanso (Checkpoint._play_flare) e some no fogo baixo.
    # 2ª tentativa (prompt curto): 15 s. 0–4,7 s foley (pano, batidas do joelho em 1,2 / 1,7 / 3,0 s, um suspiro com
    # voz em 3,6–4,0 s), meio segundo de silêncio digital e o coro em 5,65–7,4 s; depois só fogo. Ficam o joelho
    # (3,0 s) e o suspiro, e o coro entra logo em seguida, por cima do fim do suspiro.
    "ia_anchor_rest": {"src": "S6_anchor_rest_v2.wav", "hp": 0.0, "half_life": 0.0, "fade": 1.2, "ref": "anchor_rest",
                       "parts": [{"start": 2.8, "dur": 1.95, "at": 0.0, "fade_out": 0.3},
                                 {"start": 5.55, "dur": 3.05, "at": 1.15}]},
    # S7 (ElevenLabs, "_1"): 6 s. Um sopro de vidro sobe de 0,15 a 2,45 s, em 2,5 s o baque grave (a chegada) e
    # depois um tom de vidro (~850–950 Hz) que some até ~5 s. O jogo toca ao encostar na Sombra: o corte começa
    # 0,3 s antes do baque, só com o fim do sopro.
    # S9 (ElevenLabs, "_2"): 4 s. Estalo de cristal (0–0,05 s), baque grave curto (0,1 s) e um esfarelar agudo
    # (4–5 kHz) até 3,7 s; o tom quente que sobe não veio. O jogo toca na hora da cura (fim dos 0,9 s de uso): fica
    # 1 s, com passa-baixas em 5 kHz para o esfarelar ficar menos chiado.
    "ia_heal": {"src": "S9_heal_v1.wav", "start": 0.0, "dur": 1.0, "hp": 0.0, "lp": 5000.0, "half_life": 0.0,
                "fade": 0.5, "ref": "heal"},
    # S8: as duas gerações vieram como bipe (35 ms em 2,4 kHz, sem brasa). Montado com o que já foi aprovado: o fogo
    # pegando do S5 (estalo em 0,38 s e o crepitar) e, por baixo, o sino quente do S1 uma quinta acima (para não
    # soar igual a pegar item), baixo e curto. Toca na HUD no meio da luta: 0,55 s, sem o grave do fogo (350 Hz).
    "ia_amber_recharge": {"src": "S5_amber_burn_v2.wav", "hp": 350.0, "half_life": 0.0, "fade": 0.25,
                          "ref": "pickup",
                          "parts": [{"start": 0.37, "dur": 0.55, "at": 0.0, "fade_out": 0.3},
                                    {"src": "S1_pickup_v2.wav", "pitch": 1.5, "start": 0.05, "dur": 0.5, "at": 0.01,
                                     "db": -4.0, "fade_out": 0.35}]},
    # --- Combate (C1–C13, ElevenLabs, 21/12; lote do dev). O momento forte vai para o começo: a ação já aconteceu. ---
    # C1 pulo: 0,14–0,46 s é o pé saindo e o pano; o baque forte em 0,8 s é uma aterrissagem e fica de fora.
    "ia_jump": {"src": "C1_jump_v1.wav", "start": 0.14, "dur": 0.32, "hp": 0.0, "half_life": 0.0, "fade": 0.12,
               "ref": "jump"},
    # C2 aterrissar: batida em 0,40 s (91% abaixo de 200 Hz); a versão pesada é a mesma, mais grave e mais longa.
    "ia_land": {"src": "C2_land_v1.wav", "start": 0.385, "dur": 0.55, "hp": 0.0, "half_life": 0.0, "fade": 0.3,
               "ref": "land"},
    "ia_land_heavy": {"src": "C2_land_v1.wav", "hp": 0.0, "half_life": 0.0, "fade": 0.4, "ref": "land_heavy",
                      "parts": [{"src": "C2_land_v1.wav", "pitch": 0.85, "start": 0.45, "dur": 0.9, "at": 0.0}]},
    # C3 esquiva: o sopro de pano começa em 0,04 s e o ápice é 0,28 s; o corte começa em 0,1 (ápice em 0,18).
    "ia_dash": {"src": "C3_dash_v1.wav", "start": 0.1, "dur": 0.6, "hp": 0.0, "half_life": 0.0, "fade": 0.35,
               "ref": "dash"},
    # C4 aparar: lâminas se batendo em 0,08 s, anel agudo (2,5–6 kHz) até ~0,7 s.
    "ia_parry": {"src": "C4_parry_v1.wav", "start": 0.07, "dur": 0.85, "hp": 0.0, "half_life": 0.0, "fade": 0.45,
                "ref": "parry"},
    # C5 (2ª tentativa, "Não aparável"): chiado de ferro em brasa em 0,12–0,3 s e um resto longo; fica o estouro,
    # junto com as duas piscadas laranja (~0,5 s).
    "ia_unparryable": {"src": "C5_unparryable_v2.wav", "start": 0.11, "dur": 0.75, "hp": 0.0, "half_life": 0.0, "fade": 0.35,
                      "ref": "unparryable"},
    # C6 preparo: rangido e zumbido que crescem até 1,32 s (lento demais para 0,16–0,42 s de preparo): fica a subida
    # final, 0,95–1,45 s.
    "ia_heavy_windup": {"src": "C6_heavy_windup_v1.wav", "start": 0.95, "dur": 0.5, "hp": 0.0, "half_life": 0.0, "fade": 0.12,
                       "ref": "heavy_windup"},
    # C6 golpe: sopro pesado de 0,32 a ~1 s.
    "ia_heavy_swing": {"src": "C6_heavy_swing_v1.wav", "start": 0.31, "dur": 0.7, "hp": 0.0, "half_life": 0.0, "fade": 0.35,
                      "ref": "heavy_swing"},
    # C6 acerto: batida grave em 0,10 s com estrondo até ~1,4 s.
    "ia_heavy_hit": {"src": "C6_heavy_hit_v1.wav", "start": 0.09, "dur": 1.25, "hp": 0.0, "half_life": 0.0, "fade": 0.6,
                    "ref": "heavy_hit"},
    # C7 postura quebrada: estalo em 0,04 s e o anel oco que some até ~2 s.
    "ia_posture_break": {"src": "C7_posture_break_v1.wav", "start": 0.03, "dur": 1.7, "hp": 0.0, "half_life": 0.0, "fade": 0.8,
                        "ref": "posture_break"},
    # C9 conjurar: tom de vidro (550–1250 Hz) que floresce devagar até 1,14 s; o corte começa já perto do ápice.
    "ia_cast": {"src": "C9_cast_v1.wav", "start": 0.7, "dur": 1.1, "hp": 0.0, "half_life": 0.0, "fade": 0.6,
               "ref": "cast"},
    # --- 2ª tentativa de C8, C9 (acertar), C10, C11 (prompts novos, 21/12) ---
    # C8 misericórdia: estocada metálica aguda em 0,1 s, baque em 0,2 s, estalo de pedra e oco até ~1,2 s.
    "ia_mercy_strike": {"src": "C8_mercy_strike_v2.wav", "start": 0.06, "dur": 1.6, "hp": 0.0, "half_life": 0.0,
                        "fade": 0.7, "ref": "mercy_strike"},
    # C9 acertar a magia: baque em 0,02 s e cacos de vidro (agudos); outro baque em 0,64 s fica de fora (um só).
    "ia_spell_impact": {"src": "C9_spell_impact_v2.wav", "start": 0.0, "dur": 0.55, "hp": 0.0, "half_life": 0.0,
                        "fade": 0.25, "ref": "spell_impact"},
    # C10 morte: suspiro com voz (0,12 s), corpo no chão (1,1–2,1 s), baque (2,28 s); o silêncio de 2,7–3,65 s sai,
    # e entram metal e cinza se esfarelando (3,7–6,6 s). 5,7 s.
    "ia_player_death": {"src": "C10_player_death_v2.wav", "hp": 0.0, "half_life": 0.0, "fade": 1.0,
                        "ref": "player_death",
                        "parts": [{"start": 0.08, "dur": 2.67, "at": 0.0, "fade_out": 0.2},
                                  {"start": 3.65, "dur": 2.95, "at": 2.75, "fade_in": 0.02}]},
    # C11 volta do espinho: sopro que sobe até 1,15 s, silêncio, pé no chão em 1,48 s. No jogo o Vagante some por
    # 0,35 s (PlayerHazard.return_time): fica o fim do sopro (0,45 s) e o pé cai em 0,35 s, quando ele reaparece.
    "ia_hazard_return": {"src": "C11_hazard_return_v2.wav", "hp": 0.0, "half_life": 0.0, "fade": 0.3,
                         "ref": "hazard_return",
                         "parts": [{"start": 0.75, "dur": 0.45, "at": 0.0, "fade_in": 0.05, "fade_out": 0.08},
                                   {"start": 1.46, "dur": 0.5, "at": 0.35}]},
    # --- Guardião (G1–G8, ElevenLabs, 21/12). G1, G2 e G4 vieram só com ronco grave: esperam uma 2ª tentativa. ---
    # G3 golpe no chão: estrondo em 0,30 s (metade grave, metade médio), some até ~2 s.
    "ia_guardiao_impact": {"src": "G3_guardiao_v1.wav", "start": 0.28, "dur": 1.7, "hp": 0.0, "half_life": 0.0,
                           "fade": 0.8, "ref": "guardiao_impact"},
    # G5 onda de choque: ronco com pedras chacoalhando desde o começo, até ~1,4 s.
    "ia_guardiao_wave": {"src": "G5_guardiao_v1.wav", "start": 0.0, "dur": 1.6, "hp": 0.0, "half_life": 0.0,
                         "fade": 0.5, "ref": "guardiao_wave"},
    # G6 troca de fase: rugido grave e tonal (casca rachando, ~270 Hz) de 0,12 a 1,6 s.
    "ia_guardiao_phase": {"src": "G6_guardiao_v1.wav", "start": 0.1, "dur": 2.3, "hp": 0.0, "half_life": 0.0,
                          "fade": 0.9, "ref": "guardiao_phase"},
    # G7 afundar: rangido de pedra; no jogo ele afunda em 0,6 s e fica 0,7 s escondido: fica 1,5 s.
    "ia_guardiao_sink": {"src": "G7_guardiao_v1.wav", "start": 0.04, "dur": 1.5, "hp": 0.0, "half_life": 0.0,
                         "fade": 0.6, "ref": "guardiao_sink"},
    # G1 preparo (2ª tentativa): pedra rangendo e estalando nos médios, ápice em 0,42 s (o preparo dura 0,5–0,65 s).
    "ia_guardiao_windup": {"src": "G1_guardiao_v2.wav", "start": 0.0, "dur": 0.69, "hp": 0.0, "half_life": 0.0,
                           "fade": 0.15, "ref": "guardiao_windup"},
    # G2 golpe no ar: a 2ª tentativa veio de novo só grave (62–130 Hz). Montado: o golpe forte do Vagante (C6, aprovado)
    # uma quarta abaixo, para ficar enorme, com o grave do G2 por baixo dando peso.
    "ia_guardiao_strike": {"src": "G2_guardiao_v2.wav", "hp": 0.0, "half_life": 0.0, "fade": 0.3, "ref": "guardiao_strike",
                           "parts": [{"src": "C6_heavy_swing_v1.wav", "pitch": 0.75, "start": 0.41, "dur": 0.8, "at": 0.0,
                                      "fade_in": 0.02},
                                     {"start": 0.1, "dur": 0.5, "at": 0.0, "db": -8.0, "fade_out": 0.2}]},
    # G4 carregar energia (2ª tentativa): tom de vidro (~200 Hz e harmônicos) com chiado e estalos subindo, 1 s.
    "ia_guardiao_energy": {"src": "G4_guardiao_v2.wav", "start": 0.0, "dur": 1.0, "hp": 0.0, "half_life": 0.0,
                           "fade": 0.2, "ref": "guardiao_energy"},
    # --- Interface (U1–U4, ElevenLabs, 21/12). Todos com 0,5 s (o mínimo do gerador); o som útil é bem mais curto. ---
    # U1 andar no menu: um tique seco de pedra em 0,06 s (quase só agudo).
    "ia_ui_move": {"src": "U1_ui_move_v1.wav", "start": 0.05, "dur": 0.15, "hp": 0.0, "half_life": 0.0, "fade": 0.08,
                   "ref": "ui_move"},
    # U2 confirmar: um tom de vidro limpo (787 Hz) que some em 0,4 s.
    "ia_ui_confirm": {"src": "U2_ui_confirm_v1.wav", "start": 0.0, "dur": 0.45, "hp": 0.0, "half_life": 0.0,
                      "fade": 0.15, "ref": "ui_confirm"},
    # U3 voltar: veio só uma pancada de 65 Hz (some em caixa de som pequena). Montado: o tique do U1 + o vidro do U2
    # uma quinta abaixo (o "voltar" desce) + a pancada do U3 baixa por baixo.
    "ia_ui_back": {"src": "U3_ui_back_v1.wav", "hp": 0.0, "half_life": 0.0, "fade": 0.12, "ref": "ui_back",
                   "parts": [{"src": "U1_ui_move_v1.wav", "start": 0.05, "dur": 0.1, "at": 0.0, "db": -4.0},
                             {"src": "U2_ui_confirm_v1.wav", "pitch": 0.667, "start": 0.0, "dur": 0.35, "at": 0.0,
                              "fade_out": 0.2},
                             {"start": 0.06, "dur": 0.2, "at": 0.0, "db": -10.0, "fade_out": 0.1}]},
    # U4 abrir o diário: página de pergaminho virando, ápice em 0,34 s.
    "ia_ui_open": {"src": "U4_ui_open_v1.wav", "start": 0.0, "dur": 0.49, "hp": 0.0, "half_life": 0.0, "fade": 0.1,
                   "ref": "ui_open"},
    # --- Vozes (V1–V6, ElevenLabs, 21/12). Entram por cima do preparo que já existe ("with" no AudioManager);
    # o corte põe o ápice da voz perto do golpe. ---
    # V1 esforço do Carrasco: grunhido que cresce até 0,58 s; começa em 0,3 (ápice em 0,28, preparos de 0,15–0,8 s).
    "ia_carrasco_voice": {"src": "V1_carrasco_esforco_v1.wav", "hp": 0.0, "half_life": 0.0, "fade": 0.12,
                          "ref": "rec_carrasco_windup_1",
                          "parts": [{"start": 0.3, "dur": 0.55, "at": 0.0, "fade_in": 0.04}]},
    # V1 morte do Carrasco: gemido pela máscara, armadura, machado e correntes caindo (3,5 s; troca a gravação antiga).
    "ia_carrasco_death": {"src": "V1_carrasco_morte_v1.wav", "start": 0.0, "dur": 3.48, "hp": 0.0, "half_life": 0.0,
                          "fade": 0.8, "ref": "rec_carrasco_death_1"},
    # V2 Lapidário: chiado seco de vidro com estalos que sobe até 0,62 s; começa em 0,3 (ápice em 0,32).
    "ia_lapidario_voice": {"src": "V2_lapidario_v1.wav", "hp": 0.0, "half_life": 0.0, "fade": 0.12,
                           "ref": "rec_lapidario_windup_1",
                           "parts": [{"start": 0.3, "dur": 0.5, "at": 0.0, "fade_in": 0.04}]},
    # V3 Cristal Vivo despertando: gemido de vidro com coro preso dentro, cheio até 1 s e some até 2,5 s.
    "ia_cristal_vivo_wake_voice": {"src": "V3_cristal_vivo_despertar_v1.wav", "start": 0.0, "dur": 2.6, "hp": 0.0,
                                   "half_life": 0.0, "fade": 0.8, "ref": "rec_cristal_vivo_wake_1"},
    # V3 troca de fase: grito agudo de vidro em 0,08 s que vira chiado de cacos até ~1,5 s.
    "ia_cristal_vivo_phase_voice": {"src": "V3_cristal_vivo_fase_v1.wav", "start": 0.04, "dur": 1.6, "hp": 0.0,
                                    "half_life": 0.0, "fade": 0.6, "ref": "rec_cristal_vivo_phase_1"},
    # V4 Eco Retido: sopro sussurrado invertido que cresce até o fim (0,78 s). O preparo dura 0,4 s: ficam os últimos
    # 0,43 s, e o ápice cai no corte.
    "ia_eco_retido_voice": {"src": "V4_eco_retido_v1.wav", "hp": 0.0, "half_life": 0.0, "fade": 0.03,
                            "ref": "rec_eco_retido_windup_1",
                            "parts": [{"start": 0.38, "dur": 0.43, "at": 0.0, "fade_in": 0.08}]},
    # V5 Golem: pedra rangendo e ronco com cacos tinindo, forte logo no começo (o preparo dele dura 0,12 s).
    "ia_golem_voice": {"src": "V5_golem_v1.wav", "start": 0.0, "dur": 1.0, "hp": 0.0, "half_life": 0.0, "fade": 0.35,
                       "ref": "rec_golem_windup_1"},
    # V6 Sombra (Fase 3, ainda sem a luta): respiração invertida e abafada que cresce até o fim (0,78 s).
    "ia_sombra_voice": {"src": "V6_sombra_v1.wav", "hp": 0.0, "half_life": 0.0, "fade": 0.03,
                        "ref": "rec_eco_retido_windup_1",
                        "parts": [{"start": 0.2, "dur": 0.61, "at": 0.0, "fade_in": 0.08}]},
    # V6 Sombra se desfazendo: cinza e sussurro invertido que crescem até um tom de vidro em 1,65 s e somem até 2,3 s.
    "ia_sombra_dissolve": {"src": "V6_sombra_desfazer_v1.wav", "start": 0.4, "dur": 2.05, "hp": 0.0, "half_life": 0.0,
                           "fade": 0.5, "ref": "ia_eco_recover"},
    # G8 morte: desaba no máximo logo no começo e assenta até ~2 s; o arquivo inteiro (3,48 s).
    "ia_guardiao_death": {"src": "G8_guardiao_v1.wav", "start": 0.0, "dur": 3.45, "hp": 0.0, "half_life": 0.0,
                          "fade": 1.2, "ref": "guardiao_death"},
    # C12 parede falsa: 8 s de desabamento; o estalo forte é 1,4 s. Fica 1,36–4,76 s (o entulho já vem junto).
    "ia_wall_break": {"src": "C12_wall_break_v1.wav", "start": 1.36, "dur": 3.4, "hp": 0.0, "half_life": 0.0, "fade": 1.2,
                     "ref": "wall_break"},
    # C13 porta de pedra: raspagem forte de 0,3 a 3,6 s; fica 2,8 s.
    "ia_door_open": {"src": "C13_door_open_v1.wav", "start": 0.2, "dur": 2.8, "hp": 0.0, "half_life": 0.0, "fade": 1.0,
                    "ref": "door_open"},
    "ia_eco_recover": {"src": "S7_eco_recover_v1.mp3", "start": 2.2, "dur": 2.9, "hp": 0.0, "half_life": 0.0,
                       "fade": 1.2, "ref": "eco_recover"},
    # C14 (ElevenLabs, 21/12): golpe leve, 0,49 s, começa no máximo e some em ~0,25 s. Veio 1 só: as 3 variações
    # (o jogo sorteia) são o mesmo som em 3 alturas (0,94 / 1 / 1,06), além do pitch aleatório do AudioManager.
    "ia_swing_1": {"src": "C14_swing_v1.wav", "hp": 0.0, "half_life": 0.0, "fade": 0.15, "ref": "rec_swing_1",
                   "parts": [{"start": 0.0, "dur": 0.45, "at": 0.0}]},
    "ia_swing_2": {"src": "C14_swing_v1.wav", "hp": 0.0, "half_life": 0.0, "fade": 0.15, "ref": "rec_swing_1",
                   "parts": [{"src": "C14_swing_v1.wav", "pitch": 0.94, "start": 0.0, "dur": 0.45, "at": 0.0}]},
    "ia_swing_3": {"src": "C14_swing_v1.wav", "hp": 0.0, "half_life": 0.0, "fade": 0.15, "ref": "rec_swing_1",
                   "parts": [{"src": "C14_swing_v1.wav", "pitch": 1.06, "start": 0.0, "dur": 0.42, "at": 0.0}]},
    # C15 (ElevenLabs): pogo preciso (estalo agudo no começo, some em 0,2 s) e fraco (baque grave em 0,05 s)
    "ia_pogo": {"src": "C15_pogo_v1.wav", "start": 0.0, "dur": 0.45, "hp": 0.0, "half_life": 0.0, "fade": 0.15,
                "ref": "rec_pogo_1"},
    "ia_pogo_soft": {"src": "C15_pogo_soft_v1.wav", "start": 0.04, "dur": 0.42, "hp": 0.0, "half_life": 0.0,
                     "fade": 0.15, "ref": "rec_pogo_soft_1"},
    # C16 (ElevenLabs): Mariposa. Aviso: o chiado sobe até 0,2 s e some em 0,45 s (o aviso do jogo dura 0,5 s).
    # Mergulho: sopro de asa com o máximo em 0,15 s. Morte: 1,2 s de farfalhar e esfarelar, começa em 0,15 s.
    "ia_moth_windup": {"src": "C16_mariposa_aviso_v1.wav", "start": 0.03, "dur": 0.46, "hp": 0.0, "half_life": 0.0,
                       "fade": 0.12, "ref": "rec_moth_windup_1"},
    "ia_moth_dive": {"src": "C16_mariposa_mergulho_v1.wav", "start": 0.04, "dur": 0.45, "hp": 0.0, "half_life": 0.0,
                     "fade": 0.15, "ref": "rec_moth_dive_1"},
    "ia_moth_death": {"src": "C16_mariposa_morte_v1.wav", "start": 0.1, "dur": 1.1, "hp": 0.0, "half_life": 0.0,
                      "fade": 0.3, "ref": "rec_moth_death_1"},
    # C17 (ElevenLabs): laje que vira. Um tinido de corrente fino (~10 kHz) atravessa os três: passa-baixas em 8 kHz.
    # Aviso: 0,6 s, o rangido cresce até 0,3 s (cobre o tremor de 0,55 s). Virar: o máximo em 0,3 s; o corte começa
    # em 0,1 s para a batida cair perto do fim da virada (0,22 s). Voltar: o baque de assentar está em 0,39 s; pad 0,1
    # s para cair perto do fim da volta (0,6 s, com o balanço do TRANS_BACK).
    "ia_slab_creak": {"src": "C17_laje_aviso_v1.wav", "start": 0.0, "dur": 0.6, "hp": 0.0, "lp": 8000.0,
                      "half_life": 0.0, "fade": 0.12, "ref": "slab_creak"},
    "ia_slab_tip": {"src": "C17_laje_vira_v1.wav", "start": 0.1, "dur": 0.9, "hp": 0.0, "lp": 8000.0,
                    "half_life": 0.0, "fade": 0.35, "ref": "rec_slab_tip_1"},
    "ia_slab_return": {"src": "C17_laje_volta_v1.wav", "start": 0.05, "dur": 0.95, "hp": 0.0, "lp": 8000.0,
                       "half_life": 0.0, "fade": 0.35, "ref": "rec_slab_tip_1", "pad": 0.1},
    # C18 (ElevenLabs, 22/12): cristal que cai. Aviso: estalos fortes até 0,25 s e farelo até 0,65 s (cobre o tremor de
    # 0,6 s). Queda: o assobio cresce até 0,33 s; o corte começa em 0,08 s (de 8 tiles a queda dura ~0,45 s).
    # Quebra: começa no máximo; os cacos tilintam até ~0,7 s.
    "ia_cristal_warn": {"src": "C18_cristal_aviso_v1.wav", "start": 0.0, "dur": 0.68, "hp": 0.0, "half_life": 0.0,
                        "fade": 0.1, "ref": "rec_golem_shake_1"},
    "ia_cristal_fall": {"src": "C18_cristal_queda_v1.wav", "start": 0.08, "dur": 0.4, "hp": 0.0, "half_life": 0.0,
                        "fade": 0.08, "ref": "rec_reflexo_appear_1"},
    "ia_cristal_shatter": {"src": "C18_cristal_quebra_v1.wav", "start": 0.0, "dur": 0.98, "hp": 0.0, "half_life": 0.0,
                           "fade": 0.25, "ref": "rec_reflexo_shatter_1"},
    # C19 (ElevenLabs, 22/12): Últimos Ecos. Presença: laço de 4 s; a respiração some em ~2,6 s e volta, então o laço
    # começa nesse silêncio e a emenda do arquivo (fim com começo) fica no meio, cruzada em 60 ms. Levantar: pano e
    # suspiro de 0,05 a 0,65 s. Entrar em você: chega forte em 0 s, a batida do coração em 0,3 s, a ressonância some.
    "ia_eco_presenca": {"src": "C19_eco_presenca_v1.wav", "hp": 0.0, "half_life": 0.0, "fade": 0.02, "ref": "eco_recover",
                        "parts": [{"start": 2.6, "dur": 1.4, "at": 0.0, "fade_out": 0.06},
                                  {"start": 0.0, "dur": 2.6, "at": 1.34, "fade_in": 0.06}]},
    "ia_eco_levanta": {"src": "C19_eco_levanta_v1.wav", "start": 0.04, "dur": 0.72, "hp": 0.0, "half_life": 0.0,
                       "fade": 0.12, "ref": "item_get"},
    "ia_eco_absorve": {"src": "C19_eco_absorve_v1.wav", "start": 0.0, "dur": 1.98, "hp": 0.0, "half_life": 0.0,
                       "fade": 0.5, "ref": "eco_recover"},
    # C20 (ElevenLabs, 22/12): a batida na parede. Uma avulsa e quatro das cinco do outro arquivo, cada uma sozinha.
    "ia_batida_1": {"src": "C20_batida_v1.wav", "start": 0.061, "dur": 0.3, "hp": 0.0, "half_life": 0.0, "fade": 0.08,
                    "ref": "hit_stone"},
    "ia_batida_2": {"src": "C20_batida_v2_quatro.wav", "start": 0.853, "dur": 0.22, "hp": 0.0, "half_life": 0.0, "fade": 0.08,
                    "ref": "hit_stone"},
    "ia_batida_3": {"src": "C20_batida_v2_quatro.wav", "start": 1.076, "dur": 0.22, "hp": 0.0, "half_life": 0.0, "fade": 0.08,
                    "ref": "hit_stone"},
    "ia_batida_4": {"src": "C20_batida_v2_quatro.wav", "start": 1.281, "dur": 0.22, "hp": 0.0, "half_life": 0.0, "fade": 0.08,
                    "ref": "hit_stone"},
    "ia_batida_5": {"src": "C20_batida_v2_quatro.wav", "start": 1.699, "dur": 0.3, "hp": 0.0, "half_life": 0.0, "fade": 0.08,
                    "ref": "hit_stone"},
    # --- Última Vigília (EV1–EV8, ElevenLabs, 22/12; lote do dev) ---
    "ia_vigilia_windup": {"src": "EV1_vigilia_windup_v1.wav", "start": 0.04, "dur": 0.7, "hp": 0.0, "half_life": 0.0, "fade": 0.25,
                     "ref": "rec_partido_windup_1"},
    "ia_vigilia_attack": {"src": "EV2_vigilia_attack_v1.wav", "start": 0.05, "dur": 0.45, "hp": 0.0, "half_life": 0.0, "fade": 0.15,
                     "ref": "rec_partido_attack_1"},
    "ia_vigilia_lanterna_warn": {"src": "EV3_vigilia_lanterna_warn_v1.wav", "start": 0.1, "dur": 0.75, "hp": 0.0, "half_life": 0.0, "fade": 0.2,
                     "ref": "rec_lanterneiro_windup_1"},
    "ia_vigilia_lanterna_slam": {"src": "EV4_vigilia_lanterna_slam_v1.wav", "start": 0.0, "dur": 1.3, "hp": 0.0, "half_life": 0.0, "fade": 0.4,
                     "ref": "rec_lanterneiro_flask_1"},
    "ia_vigilia_acende": {"src": "EV5_vigilia_acende_v1.wav", "start": 0.2, "dur": 1.35, "hp": 0.0, "half_life": 0.0, "fade": 0.3,
                     "ref": "rec_lanterneiro_flask_1"},
    "ia_vigilia_fogo_corte": {"src": "EV6_vigilia_fogo_corte_v1.wav", "start": 0.0, "dur": 0.65, "hp": 0.0, "half_life": 0.0, "fade": 0.2,
                     "ref": "rec_partido_attack_1"},
    "ia_vigilia_voz": {"src": "EV7_vigilia_voz_v1.wav", "start": 0.05, "dur": 0.7, "hp": 0.0, "half_life": 0.0, "fade": 0.2,
                     "ref": "rec_partido_windup_1"},
    "ia_vigilia_death": {"src": "EV8_vigilia_death_v1.wav", "start": 0.06, "dur": 3.9, "hp": 0.0, "half_life": 0.0, "fade": 0.8,
                     "ref": "rec_partido_death_1"},
    # --- Golem Espelhado (EG1–EG5, ElevenLabs, 23/12; lote do dev) ---
    "ia_golem_espelhado_reflete": {"src": "EG1_golem_espelhado_reflete_v1.wav", "start": 0.0, "dur": 0.62, "hp": 0.0, "half_life": 0.0, "fade": 0.2,
                     "ref": "rec_golem_shake_1"},
    # os estalos vão de 0,2 a 0,75 s: começam junto com o aviso (row_windup 0,55 s)
    "ia_golem_espelhado_fileira_warn": {"src": "EG2_golem_espelhado_fileira_warn_v1.wav", "start": 0.19, "dur": 0.6, "hp": 0.0, "half_life": 0.0, "fade": 0.1,
                     "ref": "rec_golem_shake_1"},
    "ia_golem_espelhado_fileira": {"src": "EG3_golem_espelhado_fileira_v1.wav", "start": 0.0, "dur": 0.6, "hp": 0.0, "half_life": 0.0, "fade": 0.2,
                     "ref": "rec_cristal_spike_1"},
    # estoura já no começo: pad = BURST_AT dos visuais, para cair junto com as placas saltando
    "ia_golem_espelhado_quebra": {"src": "EG4_golem_espelhado_quebra_v1.wav", "start": 0.0, "dur": 2.15, "hp": 0.0, "half_life": 0.0, "fade": 0.6,
                     "ref": "rec_golem_death_1", "pad": 0.25},
    "ia_golem_espelhado_slam": {"src": "EG5_golem_espelhado_slam_v1.wav", "start": 0.0, "dur": 1.15, "hp": 0.0, "half_life": 0.0, "fade": 0.3,
                     "ref": "rec_golem_slam_2"},
    # --- Escuta (ES1–ES3, ElevenLabs, 23/12; lote do dev). Vieram bem baixos: o pico em -1 dB nivela os três. ---
    "ia_escuta_conversa": {"src": "ES1_escuta_conversa_v1.wav", "start": 0.0, "dur": 5.6, "hp": 0.0, "half_life": 0.0, "fade": 0.8,
                     "ref": "rec_golem_shake_1"},
    "ia_escuta_medo": {"src": "ES2_escuta_medo_v1.wav", "start": 0.0, "dur": 4.6, "hp": 0.0, "half_life": 0.0, "fade": 0.6,
                     "ref": "rec_golem_shake_1"},
    "ia_escuta_silencio": {"src": "ES3_escuta_silencio_v1.wav", "start": 0.0, "dur": 1.47, "hp": 0.0, "half_life": 0.0, "fade": 0.3,
                     "ref": "rec_golem_shake_1"},
    # --- Marta (MS1–MS4, ElevenLabs, 23/12; lote do dev) ---
    "ia_marta_afina": {"src": "MS1_marta_afina_v1.wav", "start": 0.0, "dur": 1.9, "hp": 0.0, "half_life": 0.0, "fade": 0.5,
                     "ref": "rec_golem_shake_1"},
    "ia_lasca_pega": {"src": "MS2_lasca_pega_v1.wav", "start": 0.0, "dur": 0.8, "hp": 0.0, "half_life": 0.0, "fade": 0.3,
                     "ref": "pickup"},
    "ia_marta_martelo_1": {"src": "MS3_marta_martelo_1.wav", "start": 0.0, "dur": 1.18, "hp": 0.0, "half_life": 0.0, "fade": 0.3,
                     "ref": "rec_golem_shake_1"},
    "ia_marta_martelo_2": {"src": "MS3_marta_martelo_2.wav", "start": 0.0, "dur": 1.18, "hp": 0.0, "half_life": 0.0, "fade": 0.3,
                     "ref": "rec_golem_shake_1"},
    "ia_marta_martelo_3": {"src": "MS3_marta_martelo_3.wav", "start": 0.0, "dur": 1.18, "hp": 0.0, "half_life": 0.0, "fade": 0.3,
                     "ref": "rec_golem_shake_1"},
    # a brasa, em laço de 7 s: o último segundo do original entra por baixo do começo (a MartaForge liga o laço)
    "ia_marta_fornalha": {"src": "MS4_marta_fornalha_v1.wav", "hp": 0.0, "half_life": 0.0, "fade": 0.004, "ref": "rec_golem_shake_1",
                     "parts": [{"start": 0.0, "dur": 7.0, "at": 0.0, "fade_in": 1.0},
                               {"start": 7.0, "dur": 0.99, "at": 0.0, "fade_out": 0.99}]},
    # --- Pântano: inimigos e Rei (ElevenLabs SFX v2, 26/12). Originais em efeitos/pantano/. ---
    "ia_pantano_rei_despertar": {"src": "pantano/PAR1_rei_despertar_v2.wav", "start": 0.0, "dur": 2.678, "hp": 0.0, "half_life": 0.0, "fade": 0.25, "ref": "ia_pantano_inspira"},
    "ia_pantano_rei_incha": {"src": "pantano/PAR2_rei_incha_v2.wav", "start": 0.0, "dur": 0.545, "hp": 0.0, "half_life": 0.0, "fade": 0.12, "ref": "rec_lanterneiro_windup_1"},
    "ia_pantano_rei_chuva": {"src": "pantano/PAR3_rei_chuva_v2.wav", "start": 0.0, "dur": 0.822, "hp": 0.0, "half_life": 0.0, "fade": 0.12, "ref": "rec_lanterneiro_throw_1"},
    # o estalo vem curto; fica o resto do arquivo para o eco de vidro, mesmo baixo
    "ia_pantano_rei_esporo": {"src": "pantano/PAR4_rei_esporo_teal_v1.wav", "start": 0.0, "dur": 0.55, "hp": 0.0, "half_life": 0.0, "fade": 0.15, "ref": "ia_cast"},
    "ia_pantano_rei_raiz_lampejo": {"src": "pantano/PAR5_rei_raiz_lampejo_v2.wav", "start": 0.0, "dur": 0.22, "hp": 0.0, "half_life": 0.0, "fade": 0.06, "ref": "ia_parry"},
    "ia_pantano_rei_raiz": {"src": "pantano/PAR6_rei_raiz_v1.wav", "start": 0.0, "dur": 0.506, "hp": 0.0, "half_life": 0.0, "fade": 0.12, "ref": "wall_break"},
    "ia_pantano_rei_cetro": {"src": "pantano/PAR7_rei_cetro_v2.wav", "start": 0.007, "dur": 0.879, "hp": 0.0, "half_life": 0.0, "fade": 0.12, "ref": "ia_heavy_swing"},
    "ia_pantano_rei_pisao_aviso": {"src": "pantano/PAR8_rei_pisao_aviso_v1.wav", "start": 0.0, "dur": 0.429, "hp": 0.0, "half_life": 0.0, "fade": 0.06, "ref": "rec_golem_windup_1"},
    "ia_pantano_rei_pisao": {"src": "pantano/PAR9_rei_pisao_v1.wav", "start": 0.0, "dur": 0.936, "hp": 0.0, "half_life": 0.0, "fade": 0.12, "ref": "wall_break"},
    "ia_pantano_rei_fase": {"src": "pantano/PAR10_rei_fase_v2.wav", "start": 0.0, "dur": 1.571, "hp": 0.0, "half_life": 0.0, "fade": 0.25, "ref": "ia_pantano_expira"},
    "ia_pantano_rei_neve": {"src": "pantano/PAR11_rei_neve_v1.wav", "start": 0.066, "dur": 4.482, "hp": 0.0, "half_life": 0.0, "fade": 0.25, "ref": "ia_pantano_expira"},
    "ia_pantano_rei_voz": {"src": "pantano/PAR13_rei_voz_v1.wav", "start": 0.0, "dur": 0.82, "hp": 0.0, "half_life": 0.0, "fade": 0.12, "ref": "ia_golem_voice"},
    "ia_pantano_primeira_regua_aviso": {"src": "pantano/PAP1_primeira_regua_aviso_v1.wav", "start": 0.0, "dur": 0.487, "hp": 0.0, "half_life": 0.0, "fade": 0.06, "ref": "ia_vigilia_windup"},
    "ia_pantano_primeira_regua": {"src": "pantano/PAP2_primeira_regua_v2.wav", "start": 0.0, "dur": 0.487, "hp": 0.0, "half_life": 0.0, "fade": 0.06, "ref": "ia_vigilia_attack"},
    "ia_pantano_primeira_pagina": {"src": "pantano/PAP3_primeira_pagina_v1.wav", "start": 0.0, "dur": 0.542, "hp": 0.0, "half_life": 0.0, "fade": 0.12, "ref": "cine_whoosh"},
    "ia_pantano_primeira_livro_aviso": {"src": "pantano/PAP4_primeira_livro_aviso_v1.wav", "start": 0.005, "dur": 0.197, "hp": 0.0, "half_life": 0.0, "fade": 0.06, "ref": "rec_golem_windup_1"},
    "ia_pantano_primeira_devolve": {"src": "pantano/PAP5_primeira_devolve_v2.wav", "start": 0.0, "dur": 0.6, "hp": 0.0, "half_life": 0.0, "fade": 0.12, "ref": "ia_parry"},
    "ia_pantano_primeira_livro_cai": {"src": "pantano/PAP6_primeira_larga_v2.wav", "start": 0.0, "dur": 0.334, "hp": 0.0, "half_life": 0.0, "fade": 0.06, "ref": "land_heavy"},
    "ia_pantano_primeira_voz": {"src": "pantano/PAP7_primeira_voz_v2.wav", "start": 0.0, "dur": 0.581, "hp": 0.0, "half_life": 0.0, "fade": 0.12, "ref": "ia_golem_voice"},
    "ia_pantano_primeira_death": {"src": "pantano/PAP8_primeira_morte_v1.wav", "start": 0.0, "dur": 1.744, "hp": 0.0, "half_life": 0.0, "fade": 0.25, "ref": "rec_oco_death_1"},
    "ia_pantano_libelula_aviso": {"src": "pantano/PAB1_libelula_aviso_v1.wav", "start": 0.0, "dur": 0.469, "hp": 0.0, "half_life": 0.0, "fade": 0.06, "ref": "rec_moth_windup_1"},
    "ia_pantano_libelula_mergulho": {"src": "pantano/PAB2_libelula_mergulho_v1.wav", "start": 0.0, "dur": 0.463, "hp": 0.0, "half_life": 0.0, "fade": 0.06, "ref": "rec_moth_dive_1"},
    "ia_pantano_libelula_death": {"src": "pantano/PAB3_libelula_morte_v1.wav", "start": 0.0, "dur": 1.026, "hp": 0.0, "half_life": 0.0, "fade": 0.12, "ref": "rec_moth_death_1"},
    "ia_pantano_fungo_aviso": {"src": "pantano/PAF1_fungo_aviso_v2.wav", "start": 0.004, "dur": 0.569, "hp": 0.0, "half_life": 0.0, "fade": 0.12, "ref": "rec_lanterneiro_windup_1"},
    "ia_pantano_fungo_cuspe": {"src": "pantano/PAF2_fungo_cuspe_v1.wav", "start": 0.0, "dur": 0.396, "hp": 0.0, "half_life": 0.0, "fade": 0.06, "ref": "rec_lanterneiro_throw_1"},
    "ia_pantano_fungo_poca": {"src": "pantano/PAF3_fungo_poca_v2.wav", "start": 0.0, "dur": 0.544, "hp": 0.0, "half_life": 0.0, "fade": 0.12, "ref": "rec_lanterneiro_flask_1"},
    "ia_pantano_fungo_fecha": {"src": "pantano/PAF4_fungo_fecha_v1.wav", "start": 0.0, "dur": 0.184, "hp": 0.0, "half_life": 0.0, "fade": 0.06, "ref": "ia_pogo_soft"},
    "ia_pantano_fungo_death": {"src": "pantano/PAF5_fungo_morte_v2.wav", "start": 0.0, "dur": 1.287, "hp": 0.0, "half_life": 0.0, "fade": 0.25, "ref": "rec_rubble_1"},
    "ia_pantano_sapo_agacha": {"src": "pantano/PAS1_sapo_agacha_v1.wav", "start": 0.0, "dur": 0.45, "hp": 0.0, "half_life": 0.0, "fade": 0.06, "ref": "rec_golem_windup_1"},
    "ia_pantano_sapo_salto": {"src": "pantano/PAS2_sapo_salto_v2.wav", "start": 0.0, "dur": 0.312, "hp": 0.0, "half_life": 0.0, "fade": 0.06, "ref": "ia_jump"},
    "ia_pantano_sapo_pouso": {"src": "pantano/PAS3_sapo_pouso_v1.wav", "start": 0.0, "dur": 0.467, "hp": 0.0, "half_life": 0.0, "fade": 0.06, "ref": "ia_land_heavy"},
    "ia_pantano_sapo_papo": {"src": "pantano/PAS4_sapo_papo_v2.wav", "start": 0.0, "dur": 0.371, "hp": 0.0, "half_life": 0.0, "fade": 0.06, "ref": "rec_moth_windup_1"},
    "ia_pantano_sapo_lingua": {"src": "pantano/PAS5_sapo_lingua_v2.wav", "start": 0.0, "dur": 0.5, "hp": 0.0, "half_life": 0.0, "fade": 0.12, "ref": "rec_moth_dive_1"},
    "ia_pantano_sapo_death": {"src": "pantano/PAS6_sapo_morte_v1.wav", "start": 0.0, "dur": 1.674, "hp": 0.0, "half_life": 0.0, "fade": 0.25, "ref": "rec_moth_death_1"},
    "ia_pantano_aluno_batida": {"src": "pantano/PAU1_aluno_batida_v2.wav", "start": 0.087, "dur": 0.304, "hp": 0.0, "half_life": 0.0, "fade": 0.06, "ref": "ia_pickup"},
    "ia_pantano_aluno_estocada": {"src": "pantano/PAU2_aluno_estocada_v1.wav", "start": 0.0, "dur": 0.202, "hp": 0.0, "half_life": 0.0, "fade": 0.06, "ref": "rec_lapidario_thrust_1"},
    "ia_pantano_aluno_voz": {"src": "pantano/PAU3_aluno_murmurio_v2.wav", "start": 0.0, "dur": 1.48, "hp": 0.0, "half_life": 0.0, "fade": 0.25, "ref": "ia_golem_voice"},
    "ia_pantano_aluno_death": {"src": "pantano/PAU4_aluno_morte_v2.wav", "start": 0.0, "dur": 2.0, "hp": 0.0, "half_life": 0.0, "fade": 0.25, "ref": "rec_oco_death_1"},
    "ia_pantano_folhas_farfalhar": {"src": "pantano/PAL1_folhas_farfalhar_v2.wav", "start": 0.0, "dur": 0.624, "hp": 0.0, "half_life": 0.0, "fade": 0.12, "ref": "cine_whoosh"},
    "ia_pantano_folhas_tremor": {"src": "pantano/PAL2_folhas_tremor_v1.wav", "start": 0.0, "dur": 0.424, "hp": 0.0, "half_life": 0.0, "fade": 0.06, "ref": "rec_moth_windup_1"},
    "ia_pantano_folhas_rasga": {"src": "pantano/PAL3_folhas_rasga_v2.wav", "start": 0.0, "dur": 0.325, "hp": 0.0, "half_life": 0.0, "fade": 0.06, "ref": "rec_moth_death_1"},
}


def splice(x: np.ndarray, parts: list[dict]) -> np.ndarray:
    """Junta trechos do original: cada parte (start, dur) entra em "at" s da saída, com "fade_in"/"fade_out"
    próprios (s); partes que se cruzam somam (o fogo de fundo é o mesmo nas duas, então a emenda some).
    Uma parte pode vir de outro arquivo ("src", com "pitch" opcional: 1,5 = uma quinta acima) e com ganho ("db")."""
    total = max(p["at"] + p["dur"] for p in parts)
    y = np.zeros(int(total * L.SR) + 1)
    for p in parts:
        src = x if "src" not in p else L.load(os.path.join(SRC, p["src"]), p.get("pitch", 1.0))
        seg = src[int(p["start"] * L.SR):int((p["start"] + p["dur"]) * L.SR)].copy() * 10 ** (p.get("db", 0.0) / 20)
        fi, fo = int(p.get("fade_in", 0.0) * L.SR), int(p.get("fade_out", 0.0) * L.SR)
        if fi > 0:
            seg[:fi] *= np.linspace(0, 1, fi)
        if fo > 0:
            seg[-fo:] *= np.linspace(1, 0, fo)
        at = int(p["at"] * L.SR)
        y[at:at + len(seg)] += seg
    return y


def cut(name: str) -> None:
    c = CUTS[name]
    x = L.load(os.path.join(SRC, c["src"]))
    if "parts" in c:
        y = splice(x, c["parts"])
    else:
        y = x[int(c["start"] * L.SR):int((c["start"] + c["dur"]) * L.SR)].copy()
    if c["hp"] > 0.0:
        y = L.highpass(y, c["hp"])
    if c.get("lp", 0.0) > 0.0:
        y = L.lowpass(y, c["lp"])
    env = np.ones(len(y))
    if c["half_life"] > 0.0:
        env = 0.5 ** (np.arange(len(y)) / L.SR / c["half_life"])  # decaimento exponencial
    attack = int(0.003 * L.SR)
    env[:attack] *= np.linspace(0, 1, attack)  # 3 ms de entrada (sem clique)
    fade = int(c["fade"] * L.SR)
    env[-fade:] *= np.linspace(1, 0, fade) ** 2
    y *= env
    y = np.concatenate([np.zeros(int(c.get("pad", 0.0) * L.SR)), y])
    L.save(name, y)  # normaliza o pico em -1 dB; o volume no jogo fica no AudioManager.SOUNDS
    new, old = L.load("sfx:" + name), L.load("sfx:" + c["ref"])
    loud = lambda a: max(20 * np.log10(np.sqrt(np.mean(a[i:i + L.SR // 2] ** 2)) + 1e-12)
                         for i in range(0, max(1, len(a) - L.SR // 2), L.SR // 10))
    print(f"  meio segundo mais forte: novo {loud(new):.1f} dB, antigo ({c['ref']}) {loud(old):.1f} dB")


if __name__ == "__main__":
    for n in (sys.argv[1:] or CUTS):
        cut(n)
