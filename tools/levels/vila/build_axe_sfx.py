"""Sons do Machado de Ásper, montados de gravações CC0 que JÁ estão no repositório
(assets/source/terceiros/sons/, as mesmas dos sons da espada; créditos em CREDITS.md). Nada novo baixado.

Uso (na raiz do repositório; precisa de ffmpeg, numpy e scipy):
    python3 tools/levels/vila/build_axe_sfx.py
Saída: assets/audio/sfx/axe_*.wav (mono, 44,1 kHz, 16 bits, pico −1 dB). Depois: godot --headless --path . --import

Direção: o machado é mais lento e mais pesado que a espada. O "swish" fica bem mais grave e longo (a cabeça
pesada cortando o ar) e o acerto é um baque seco de madeira e ferro, sem o tinido de lâmina.
As funções de leitura/mistura são as mesmas de tools/audio/build_rec_combat.py (copiadas: importar aquele
arquivo refaria todos os sons dele).
"""
from __future__ import annotations

import os
import subprocess
import wave

import numpy as np
from scipy import signal

SR = 44100
ROOT = os.path.join(os.path.dirname(__file__), "..", "..", "..")
SRC = os.path.join(ROOT, "assets", "source", "terceiros", "sons")
OUT = os.path.join(ROOT, "assets", "audio", "sfx")


def load(rel: str, pitch: float = 1.0) -> np.ndarray:
    """Lê em mono 44,1 kHz. pitch < 1 deixa mais grave e mais lento. "sfx:nome" = um som do jogo."""
    path = os.path.join(OUT, rel[4:] + ".wav") if rel.startswith("sfx:") else os.path.join(SRC, rel)
    af = f"asetrate={int(SR * pitch)},aresample={SR}" if pitch != 1.0 else "anull"
    out = subprocess.run(["ffmpeg", "-v", "quiet", "-i", path, "-ac", "1", "-ar", str(SR), "-af", af,
                          "-f", "f32le", "-"], capture_output=True, check=True).stdout
    x = np.frombuffer(out, np.float32).astype(np.float64)
    assert len(x) > 0, path
    return x


def trim(x: np.ndarray, start_db: float = -30.0, end_db: float = -48.0, fade: float = 0.03) -> np.ndarray:
    """Corta o silêncio do começo (o golpe sai na hora) e o rabo abaixo de end_db, com fim suave."""
    a = np.abs(x)
    peak = a.max() + 1e-12
    start = max(0, int(np.argmax(a > peak * 10 ** (start_db / 20))) - int(0.002 * SR))
    env = np.convolve(a, np.ones(441) / 441, "same")
    above = np.nonzero(env > peak * 10 ** (end_db / 20))[0]
    end = min(len(x), int(above[-1]) + int(0.01 * SR)) if len(above) else len(x)
    y = x[start:end].copy()
    n = min(len(y), int(fade * SR))
    y[-n:] *= np.linspace(1.0, 0.0, n) ** 2
    return y


def _filter(x: np.ndarray, hz: float, kind: str) -> np.ndarray:
    b, a = signal.butter(2, hz / (SR / 2), kind)
    return signal.lfilter(b, a, x)


def layer(rel: str, db: float = 0.0, delay: float = 0.0, pitch: float = 1.0,
          lp: float | None = None, hp: float | None = None, cut: float | None = None) -> tuple:
    x = trim(load(rel, pitch))
    if cut is not None:
        x = x[: int(cut * SR)].copy()
        n = min(len(x), int(0.04 * SR))
        x[-n:] *= np.linspace(1.0, 0.0, n) ** 2
    if lp:
        x = _filter(x, lp, "low")
    if hp:
        x = _filter(x, hp, "high")
    return x / (np.abs(x).max() + 1e-12) * 10 ** (db / 20), delay


def mix(*layers: tuple) -> np.ndarray:
    n = max(int(d * SR) + len(x) for x, d in layers)
    out = np.zeros(n)
    for x, d in layers:
        out[int(d * SR): int(d * SR) + len(x)] += x
    return out


def save(name: str, x: np.ndarray) -> None:
    x = x / (np.abs(x).max() + 1e-12) * 10 ** (-1 / 20)
    with wave.open(os.path.join(OUT, name + ".wav"), "wb") as w:
        w.setnchannels(1)
        w.setsampwidth(2)
        w.setframerate(SR)
        w.writeframes((x * 32767).astype("<i2").tobytes())
    print(f"{name}: {len(x) / SR:.2f} s")


SW = "oga_swishes/"            # Swishes Sound Pack — artisticdude
PU = "oga_hits_punches/"       # 37 hits/punches — qubodup
RPG = "oga_80_rpg_sfx/"        # 80 CC0 RPG SFX — rubberduck
BF = "oga_breaking_falling/"   # 75 CC0 breaking/falling/hit — rubberduck

# Golpe leve no ar: o swish da espada bem mais grave (a cabeça pesada) + um rangido curto de madeira (o cabo).
for i, (s, w) in enumerate([("swish-5", "wood_02"), ("swish-8", "wood_04")], 1):
    save(f"axe_swing_{i}", mix(layer(SW + s + ".wav", 0, pitch=0.62, lp=3200),
                               layer(SW + s + ".wav", -7, delay=0.06, pitch=0.5, lp=2200),  # o rabo do peso
                               layer(RPG + w + ".ogg", -16, pitch=0.8, lp=2500, hp=200, cut=0.2)))

# Golpe pesado no ar: mais longo e mais grave ainda, sobre o "heavy_swing" sintetizado do jogo (o peso).
save("axe_heavy_swing", mix(layer(SW + "swish-3.wav", 0, pitch=0.5, lp=2400),
                            layer(SW + "swish-9.wav", -8, delay=0.06, pitch=0.45, lp=2000),
                            layer("sfx:heavy_swing", -7)))

# Acerto num inimigo: baque seco (soco grave) + lâmina de ferro entrando em madeira (talho), sem tinido.
for i, (p, w) in enumerate([("hit20", "wood_01"), ("hit34", "wood_03")], 1):
    save(f"axe_hit_{i}", mix(layer(PU + p + ".flac", 0, pitch=0.72, lp=3000, cut=0.4),
                             layer(RPG + w + ".ogg", -5, pitch=0.75, lp=3500, hp=150, cut=0.3),
                             layer(BF + "bfh1_hit_05.ogg", -10, pitch=0.7, lp=2000, cut=0.3)))

# Acerto do pesado: o machado crava (baque fundo de pedra) + o mesmo talho, mais grave.
save("axe_heavy_hit", mix(layer(BF + "bfh1_rock_hit_01.ogg", 0, pitch=0.7, lp=2500, cut=0.6),
                          layer(PU + "hit26.flac", -3, pitch=0.6, lp=1200, cut=0.45),
                          layer(RPG + "wood_01.ogg", -8, pitch=0.65, lp=3000, hp=150, cut=0.3),
                          layer("sfx:heavy_hit", -5)))
