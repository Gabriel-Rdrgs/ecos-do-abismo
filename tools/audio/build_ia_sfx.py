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
    # S6 (ElevenLabs, "_1"): 25 s de fogo baixo com roçar de pano espalhado; dois inchaços de coro (9,4–10,9 s, fraco,
    # e 12,1–14,2 s, o "alívio", o mais forte do arquivo). Fica só o segundo: o coro nasce junto com a chama que
    # incha no descanso (Checkpoint._play_flare) e some no fogo baixo.
    "ia_anchor_rest": {"src": "S6_anchor_rest_v1.wav", "start": 11.95, "dur": 2.95, "hp": 0.0, "half_life": 0.0,
                       "fade": 1.0, "ref": "anchor_rest"},
}


def cut(name: str) -> None:
    c = CUTS[name]
    x = L.load(os.path.join(SRC, c["src"]))
    y = x[int(c["start"] * L.SR):int((c["start"] + c["dur"]) * L.SR)].copy()
    if c["hp"] > 0.0:
        y = L.highpass(y, c["hp"])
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
