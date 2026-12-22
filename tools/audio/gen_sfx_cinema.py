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


# --- momentos das cutscenes (22/12): provisórios até os gravados por IA chegarem (prompts_audio.md, seção Q)

def eco() -> np.ndarray:
    """Um eco caindo no escuro: gota de vidro longe, com o rabo comprido."""
    f = 1244.5
    drop = g.bell(1.4, f, ratios=(1.0, 2.0, 3.01), decays=(0.7, 0.35, 0.2), amps=(1, 0.25, 0.1), detune=0.002) * 0.5
    return g.tail(g.mix(drop, g.at(drop * 0.35, 0.31)), 2.6, 0.7, 3200)


def cinzel() -> np.ndarray:
    """O martelo de um Colosso no cinzel: estalo de pedra, peso enorme embaixo, lascas."""
    tick = g.crackle(0.12, 260, 1200, 6000) * g.env(0.12, 0.001, 0.08) * 1.2
    ring = g.bell(0.9, 392.0, ratios=(1.0, 2.41, 4.2), decays=(0.4, 0.2, 0.1), amps=(1, 0.6, 0.4), detune=0.006) * 0.35
    body = g.thump(0.8, 95, 38, 0.3) * 1.1
    chips = g.at(g.crackle(0.6, 40, 900, 4500) * g.env(0.6, 0.01, 0.4), 0.12) * 0.45
    return g.tail(g.grit(g.mix(tick, ring, body, chips), 1.5), 2.0, 0.45, 2600)


def coro() -> np.ndarray:
    """Oração de muita gente, longe, sem palavras."""
    d = 6.0
    low = g.choir(d, [98.0, 110.0, 146.8], "o", 1.6, 2.6) * 0.7
    high = g.choir(d, [196.0, 220.0], "a", 2.4, 2.4) * 0.3
    return g.tail(g.mix(low, high), 2.4, 0.5, 1700)


def vozes() -> np.ndarray:
    """Muitas lembranças falando ao mesmo tempo: sopros de fala que se atropelam e crescem."""
    d = 4.0
    parts = []
    for i in range(16):
        v = "aeou"[i % 4]
        dur = float(g.rng.uniform(0.25, 0.7))
        syl = g.formant(g.noise(dur), v, float(g.rng.uniform(0.85, 1.3))) * g.swell(dur, dur * 0.4, dur * 0.5)
        parts.append(g.at(syl * 0.6, float(g.rng.uniform(0.0, d - 0.8))))
    mixed = g.mix(*[g.pad(p, d) for p in parts])
    return g.tail(mixed * np.linspace(0.3, 1.0, len(mixed)), 1.6, 0.55, 3000)


def arranca() -> np.ndarray:
    """Uma lembrança puxada para fora: fio de vidro que estica, some e deixa um suspiro."""
    d = 1.6
    wire = g.sine_sweep(d, 620, 1480, 1.6) * g.swell(d, 1.3, 0.25) * 0.18
    air = g.sweep_bandpass(g.noise(d), 700, 3400, q=3.0) * g.swell(d, 1.35, 0.2) * 0.5
    snap = g.at(g.crackle(0.1, 200, 2000, 7000) * g.env(0.1, 0.001, 0.06), 1.36) * 0.7
    sigh = g.at(g.formant(g.noise(0.9), "a") * g.swell(0.9, 0.2, 0.7) * 0.35, 1.45)
    return g.tail(g.mix(wire, air, snap, sigh), 1.4, 0.45, 3600)


def suga() -> np.ndarray:
    """O ar sugado antes do clarão: cresce e corta seco (o silêncio de um instante vem da cena)."""
    d = 1.6
    t = np.linspace(0, 1, len(g.noise(d)))
    air = g.sweep_bandpass(g.noise(d), 160, 2600, q=1.4) * t ** 2.6 * 1.2
    low = g.rumble(d, 90)[: len(t)] * t ** 2.0 * 0.9
    voices = g.choir(d, [110.0, 116.5], "u", 1.4, 0.05)[: len(t)] * t ** 2 * 0.4
    return g.mix(air, low, voices)


def impacto() -> np.ndarray:
    """Um fragmento da Chama batendo na terra, longe."""
    boom = g.thump(1.6, 70, 24, 0.7) * 1.2
    earth = g.crackle(1.6, 70, 250, 1700) * g.env(1.6, 0.01, 0.9) * 0.6
    fire = g.sweep_bandpass(g.noise(1.4), 1400, 300, q=1.0) * g.env(1.4, 0.02, 0.8) * 0.35
    return g.tail(g.grit(g.mix(boom, earth, fire), 1.6), 2.2, 0.5, 1300)


def portas() -> np.ndarray:
    """Uma porta de vila batendo, e a tranca."""
    wood = g.mix(g.thump(0.4, 150, 62, 0.12) * 1.1, g.bandpass(g.noise(0.4), 180, 900) * g.env(0.4, 0.001, 0.09) * 0.9)
    bolt = g.at(g.crackle(0.14, 180, 900, 3800) * g.env(0.14, 0.001, 0.1) * 0.5, 0.34)
    return g.tail(g.mix(wood, bolt), 1.2, 0.35, 1900)


def grito() -> np.ndarray:
    """O Eco Perfeito grita com todas as bocas: coro que abre dissonante, vidro e terra."""
    d = 3.6
    a = g.choir(d, [220.0, 233.1, 311.1, 329.6], "a", 0.06, 2.9, 0.6) * 1.0
    b = g.choir(d, [440.0, 466.2, 622.3], "e", 0.12, 2.4, 0.7) * 0.5
    c = g.sweep_bandpass(g.noise(d), 2600, 500, q=1.6) * g.swell(d, 0.05, 3.0) * 0.5
    glass = g.crackle(1.6, 120, 1800, 7000) * g.env(1.6, 0.002, 1.0) * 0.5
    return g.tail(g.grit(g.mix(a, b, c, glass), 2.4), 2.6, 0.5, 2800)


def queda() -> np.ndarray:
    """O corpo de um Colosso caindo de joelhos."""
    crack = g.crackle(0.9, 60, 300, 2200) * g.swell(0.9, 0.6, 0.2) * 0.6
    fall = g.at(g.thump(2.0, 58, 18, 1.0) * 1.5, 0.75)
    dust = g.at(g.bandpass(g.noise(2.2), 120, 900) * g.env(2.2, 0.03, 1.5) * 0.45, 0.8)
    return g.tail(g.grit(g.mix(crack, fall, dust), 1.7), 2.4, 0.45, 1300)


def main() -> None:
    os.makedirs(g.OUT, exist_ok=True)
    g.save("cine_whoosh", whoosh(), -6, soften=2500)
    g.save("cine_heartbeat", heartbeat(), -2, soften=1800)
    g.save("cine_flash", flash(), -1, soften=3200)
    g.save("cine_rumble", rumble_fall(), -2, soften=2200)
    g.save("wake_gather", wake_gather(), -4, soften=3000)
    g.save("wake_form", wake_form(), -2, soften=3000)
    for name, sound, peak, soft in [("cine_eco", eco, -8, 5000), ("cine_cinzel", cinzel, -3, 4200),
            ("cine_coro", coro, -5, 3000), ("cine_vozes", vozes, -6, 4200), ("cine_arranca", arranca, -5, 5200),
            ("cine_suga", suga, -3, 4200), ("cine_impacto", impacto, -2, 2600), ("cine_portas", portas, -4, 3400),
            ("cine_grito", grito, -1, 4200), ("cine_queda", queda, -1, 2600)]:
        g.save(name, sound(), peak, soften=soft)

if __name__ == "__main__":
    main()
