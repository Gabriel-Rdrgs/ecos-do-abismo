"""Sons do golpe pesado (L / RT). Síntese procedural, mesma direção do gen_sfx.py (denso, grave,
abafado). Separado dele para não mudar a semente dos sons antigos.

Uso (na raiz do repositório):
    python3 tools/audio/gen_sfx_pesado.py
Saída: assets/audio/sfx/heavy_*.wav. Depois rode `godot --headless --path . --import`.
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


def main() -> None:
    os.makedirs(g.OUT, exist_ok=True)
    g.save("heavy_windup", heavy_windup(), -4, soften=3500)
    g.save("heavy_swing", heavy_swing(), -3, soften=3000)
    g.save("heavy_hit", heavy_hit(), -2, soften=2600)


if __name__ == "__main__":
    main()
