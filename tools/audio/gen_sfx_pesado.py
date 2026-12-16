"""Sons do golpe pesado (L / RT) e da postura (quebra e golpe de misericórdia). Síntese procedural, mesma direção do gen_sfx.py (denso, grave,
abafado). Separado dele para não mudar a semente dos sons antigos.

Uso (na raiz do repositório):
    python3 tools/audio/gen_sfx_pesado.py
Saída: assets/audio/sfx/heavy_*.wav, posture_break.wav, mercy_strike.wav, parry.wav e unparryable.wav.
(Os novos ficam no fim do main(): assim os antigos saem iguais.) Depois rode `godot --headless --path . --import`.
"""
from __future__ import annotations

import os
import sys

import numpy as np

sys.path.insert(0, os.path.dirname(__file__))
import gen_sfx as g  # noqa: E402

g.rng = np.random.default_rng(1612)


def heavy_windup() -> np.ndarray:
    """Preparo: a lâmina raspa ao subir e o Vagante puxa o ar (curto, ~0,3 s, avisa o golpe)."""
    d = 0.42
    scrape = g.sweep_bandpass(g.noise(d), 700, 2600, q=3.0) * g.swell(d, 0.25, 0.15) * 0.45
    ring = g.bell(d, 392.0, ratios=(1.0, 2.4), decays=(0.6, 0.3), amps=(1, 0.4), detune=0.006) * 0.12
    breath = g.formant(g.noise(0.3), "o") * g.swell(0.3, 0.2, 0.1) * 0.3
    return g.tail(g.mix(scrape, ring, breath), 0.3, 0.25, 2200)


def heavy_swing() -> np.ndarray:
    """O corte: sopro grave e largo, bem mais pesado que o golpe leve."""
    d = 0.5
    air = g.sweep_bandpass(g.noise(d), 1400, 160, q=1.4) * g.env(d, 0.03, 0.35, 2.5)
    low = g.thump(0.4, 110, 45, 0.22) * 0.7
    return g.tail(g.mix(air, low), 0.4, 0.25, 1800)


def heavy_hit() -> np.ndarray:
    """Acerto pesado: baque fundo por baixo do som de acerto normal (toca junto com ele)."""
    boom = g.thump(0.6, 85, 32, 0.28) * 1.3
    crunch = g.crackle(0.25, 260, 300, 2400) * g.env(0.25, 0.002, 0.15, 3) * 0.5
    return g.tail(g.grit(g.mix(boom, g.pad(crunch, 0.6)), 1.6), 0.5, 0.3, 1400)


def posture_break() -> np.ndarray:
    """Postura quebrada: pedra rachando + sino rachado que fica soando (o inimigo está aberto)."""
    d = 0.9
    crack = g.crackle(0.18, 420, 600, 3800) * g.env(0.18, 0.001, 0.12, 2.5) * 0.7
    thud = g.thump(0.35, 140, 60, 0.12) * 0.8
    ring = g.bell(d, 523.0, ratios=(1.0, 2.76, 5.4), decays=(0.8, 0.4, 0.2), amps=(1, 0.5, 0.25), detune=0.012) * 0.3
    return g.tail(g.mix(g.pad(crack, d), g.pad(thud, d), ring), 0.7, 0.3, 3000)


def mercy_strike() -> np.ndarray:
    """Golpe de misericórdia: baque enorme, lâmina atravessando e um eco grave que demora a sumir."""
    d = 1.4
    boom = g.thump(0.9, 70, 26, 0.4) * 1.5
    blade = g.sweep_bandpass(g.noise(0.35), 3200, 500, q=2.0) * g.env(0.35, 0.002, 0.25, 3) * 0.6
    echo = g.bell(d, 98.0, ratios=(1.0, 2.0, 3.01), decays=(1.2, 0.7, 0.4), amps=(1, 0.4, 0.2), detune=0.01) * 0.35
    return g.tail(g.grit(g.mix(g.pad(boom, d), g.pad(blade, d), echo), 1.4), 1.1, 0.4, 1600)


def parry() -> np.ndarray:
    """Parry: lâmina contra lâmina — estalo claro e metal que canta curto (bem mais agudo que o acerto)."""
    d = 0.7
    click = g.crackle(0.05, 900, 2500, 6000) * g.env(0.05, 0.0005, 0.03, 3) * 0.9
    ring = g.bell(d, 1318.0, ratios=(1.0, 1.51, 2.73, 4.1), decays=(0.5, 0.35, 0.2, 0.12),
                  amps=(1, 0.6, 0.35, 0.2), detune=0.004) * 0.5
    body = g.thump(0.2, 260, 120, 0.06) * 0.5
    return g.tail(g.mix(g.pad(click, d), ring, g.pad(body, d)), 0.55, 0.15, 5200)


def unparryable() -> np.ndarray:
    """Golpe que não dá para aparar: um "vuum" grave que sobe e uma brasa chiando (perigo: desvie)."""
    d = 0.55
    rise = g.sweep_bandpass(g.noise(d), 180, 900, q=4.0) * g.swell(d, 0.4, 0.12) * 0.8
    hum = g.bell(d, 147.0, ratios=(1.0, 1.5, 2.0), decays=(0.5, 0.4, 0.3), amps=(1, 0.5, 0.3), detune=0.02) * 0.35
    sizzle = g.crackle(d, 300, 1500, 4500) * g.swell(d, 0.3, 0.1) * 0.25
    return g.tail(g.mix(rise, hum, sizzle), 0.5, 0.2, 2600)


def main() -> None:
    os.makedirs(g.OUT, exist_ok=True)
    g.save("heavy_windup", heavy_windup(), -4, soften=3500)
    g.save("heavy_swing", heavy_swing(), -3, soften=3000)
    g.save("heavy_hit", heavy_hit(), -2, soften=2600)
    g.save("posture_break", posture_break(), -3, soften=3600)
    g.save("mercy_strike", mercy_strike(), -1, soften=2400)
    g.save("parry", parry(), -2, soften=6000)
    g.save("unparryable", unparryable(), -4, soften=3200)


if __name__ == "__main__":
    main()
