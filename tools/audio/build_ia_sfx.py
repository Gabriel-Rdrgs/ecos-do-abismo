"""Recorta os efeitos gerados pelo dev com IA (assets/source/audio_ia/efeitos/) para o jogo.

O gerador de música devolve uma faixa longa, com uma base tocando o tempo todo; daqui sai só um ataque,
com filtro (tira o grave da base e do tambor) e um decaimento rápido para a base sumir junto.
Saída: assets/audio/sfx/ia_<nome>.wav (mono 44,1 kHz, 16 bits). Imprime a força comparada ao som que substitui.

Uso: python3 tools/audio/build_ia_sfx.py
"""
from __future__ import annotations

import os

import numpy as np

import sfxlib as L

SRC = os.path.join(L.ROOT, "assets", "source", "audio_ia", "efeitos")

# nome: (original, início s, duração s, passa-altas Hz, meia-vida do decaimento s, som antigo para o pico)
CUTS: dict[str, tuple[str, float, float, float, float, str]] = {
    # S1: o único ataque com brilho de sino (8,08 s); o resto da faixa é tambor grave
    "ia_pickup": ("S1_pickup_the_glass_offering.mp3", 8.075, 0.75, 350.0, 0.16, "pickup"),
}


def cut(name: str) -> None:
    src, start, dur, hp, half_life, ref = CUTS[name]
    x = L.load(os.path.join(SRC, src))
    y = x[int(start * L.SR):int((start + dur) * L.SR)].copy()
    y = L.highpass(y, hp)
    t = np.arange(len(y)) / L.SR
    env = 0.5 ** (t / half_life)                 # decaimento exponencial
    env[: int(0.003 * L.SR)] *= np.linspace(0, 1, int(0.003 * L.SR))  # 3 ms de entrada (sem clique)
    fade = int(0.05 * L.SR)
    env[-fade:] *= np.linspace(1, 0, fade)
    y *= env
    L.save(name, y)  # normaliza o pico em -1 dB; o volume no jogo fica no AudioManager.SOUNDS
    new, old = L.load("sfx:" + name), L.load("sfx:" + ref)
    rms = lambda a: 20 * np.log10(np.sqrt(np.mean(a[: int(0.3 * L.SR)] ** 2)) + 1e-12)
    print(f"  força nos primeiros 0,3 s: novo {rms(new):.1f} dB, antigo ({ref}) {rms(old):.1f} dB")


if __name__ == "__main__":
    for n in CUTS:
        cut(n)
