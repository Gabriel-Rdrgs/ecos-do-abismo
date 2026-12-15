"""Sons das cutscenes (intro, visão) e do despertar da sala 0. Síntese procedural, mesma direção do
gen_sfx.py (denso, grave, abafado). Separado dele para não mudar a semente dos sons antigos.

Uso (na raiz do repositório):
    python3 tools/audio/gen_sfx_cinema.py
Saída: assets/audio/sfx/cine_*.wav e wake_*.wav. Depois rode `godot --headless --path . --import`.
"""
from __future__ import annotations

import os
import sys

import numpy as np

sys.path.insert(0, os.path.dirname(__file__))
import gen_sfx as g  # noqa: E402  (peças básicas: noise, brown, bell, choir, tail...)

g.rng = np.random.default_rng(2112)


def whoosh() -> np.ndarray:
    """Troca de quadro: um sopro grave e longo, como vento passando por uma galeria."""
    d = 2.6
    air = g.sweep_bandpass(g.noise(d), 90, 520, q=1.0) * g.swell(d, 1.1, 1.3)
    low = g.rumble(d, 80) * g.swell(d, 0.9, 1.5) * 0.6
    return g.tail(g.mix(air, low), 1.6, 0.4, 1500)


def heartbeat() -> np.ndarray:
    """Coração do Eco: duas batidas graves e abafadas (tum-tum), com um resto de coro."""
    beat = g.thump(0.45, 70, 34, 0.18) * 1.2
    second = g.thump(0.45, 62, 30, 0.2) * 0.85
    pulse = g.mix(beat, g.at(second, 0.28))
    voices = g.choir(1.6, [55.0, 82.4], "u", 0.3, 1.0) * 0.2
    return g.tail(g.mix(pulse, g.at(voices, 0.1)), 1.0, 0.3, 900)


def flash() -> np.ndarray:
    """Clarão/estilhaço: estrondo, vidro grave se partindo e o coro gritando para longe."""
    d = 3.4
    boom = g.thump(2.0, 60, 20, 1.0) * 1.4
    crack = g.crackle(0.9, 160, 500, 3200) * g.env(0.9, 0.002, 0.5, 3) * 0.7
    glass = g.bell(2.4, 196.0, ratios=(1.0, 2.76, 5.4), decays=(1.0, 0.5, 0.3), amps=(1, 0.5, 0.3), detune=0.01) * 0.35
    scream = g.choir(2.6, [110.0, 116.5, 164.8], "a", 0.05, 2.2) * 0.6
    wind = g.sweep_bandpass(g.noise(d), 900, 120, q=1.2) * g.swell(d, 0.1, 2.5) * 0.5
    return g.tail(g.grit(g.mix(boom, g.pad(crack, d), glass, scream, wind), 1.8), 2.4, 0.45, 1500)


def rumble_fall() -> np.ndarray:
    """Colossos tombando: ronco longo, pedra rolando e um baque bem fundo."""
    d = 4.0
    deep = g.rumble(d, 70) * g.swell(d, 0.6, 2.0) * 1.2
    rocks = g.crackle(d, 45, 300, 1800) * g.swell(d, 0.8, 2.2) * 0.6
    hit = g.at(g.thump(1.6, 48, 18, 0.9) * 1.3, 1.2)
    return g.tail(g.grit(g.mix(deep, rocks, hit), 1.6), 2.0, 0.4, 1200)


def wake_gather() -> np.ndarray:
    """Despertar: ecos vindo de longe para a cinza — sopro que cresce e coro baixinho subindo."""
    d = 2.8
    air = g.sweep_bandpass(g.noise(d), 200, 1100, q=1.6) * g.swell(d, 2.2, 0.5) * 0.6
    voices = g.choir(d, [110.0, 146.8, 164.8], "o", 2.0, 0.6) * 0.5
    return g.tail(g.mix(air, voices), 1.2, 0.4, 1800)


def wake_form() -> np.ndarray:
    """O corpo se forma: baque de alma, sino grave e o ar entrando de uma vez."""
    d = 2.6
    boom = g.thump(1.2, 90, 32, 0.5) * 1.1
    gong = g.bell(d, 110.0, ratios=(1.0, 2.0, 2.98), decays=(1.0, 0.6, 0.35), amps=(1, 0.4, 0.2), detune=0.004) * 0.45
    breath = g.formant(g.noise(0.7), "a") * g.swell(0.7, 0.15, 0.5) * 0.35
    return g.tail(g.mix(boom, gong, g.at(breath, 0.35)), 1.6, 0.4, 1600)


def main() -> None:
    os.makedirs(g.OUT, exist_ok=True)
    g.save("cine_whoosh", whoosh(), -6, soften=2500)
    g.save("cine_heartbeat", heartbeat(), -2, soften=1800)
    g.save("cine_flash", flash(), -1, soften=3200)
    g.save("cine_rumble", rumble_fall(), -2, soften=2200)
    g.save("wake_gather", wake_gather(), -4, soften=3000)
    g.save("wake_form", wake_form(), -2, soften=3000)


if __name__ == "__main__":
    main()
