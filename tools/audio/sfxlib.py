"""Funções comuns para montar sons a partir de gravações (ffmpeg + numpy + scipy).
Usado por tools/audio/build_rec_enemies.py (e pode ser usado pelos próximos montadores).
Gravações-fonte em assets/source/terceiros/sons/<pacote>/; saída em assets/audio/sfx/.
"""
from __future__ import annotations

import os
import subprocess
import wave

import numpy as np
from scipy import signal

SR = 44100
ROOT = os.path.join(os.path.dirname(__file__), "..", "..")
SRC = os.path.join(ROOT, "assets", "source", "terceiros", "sons")
OUT = os.path.join(ROOT, "assets", "audio", "sfx")


def load(rel: str, pitch: float = 1.0) -> np.ndarray:
    """Lê (qualquer formato) em mono 44,1 kHz. pitch < 1 deixa mais grave e mais lento."""
    path = rel if os.path.isabs(rel) else os.path.join(SRC, rel)
    if rel.startswith("sfx:"):
        path = os.path.join(OUT, rel[4:] + ".wav")
    af = f"asetrate={int(SR * pitch)},aresample={SR}" if pitch != 1.0 else "anull"
    out = subprocess.run(["ffmpeg", "-v", "quiet", "-i", path, "-ac", "1", "-ar", str(SR), "-af", af,
                          "-f", "f32le", "-"], capture_output=True, check=True).stdout
    x = np.frombuffer(out, np.float32).astype(np.float64)
    assert len(x) > 0, path
    return x


def trim(x: np.ndarray, start_db: float = -30.0, end_db: float = -48.0, fade: float = 0.03) -> np.ndarray:
    """Corta o silêncio do começo (deixa 2 ms antes do ataque) e o rabo abaixo de end_db."""
    a = np.abs(x)
    peak = a.max() + 1e-12
    start = max(0, int(np.argmax(a > peak * 10 ** (start_db / 20))) - int(0.002 * SR))
    env = np.convolve(a, np.ones(441) / 441, "same")
    above = np.nonzero(env > peak * 10 ** (end_db / 20))[0]
    end = min(len(x), int(above[-1]) + int(0.01 * SR)) if len(above) else len(x)
    y = x[start:end].copy()
    n = min(len(y), int(fade * SR))
    y[-n:] *= np.linspace(1.0, 0.0, n) ** 2
    y[: int(0.002 * SR)] *= np.linspace(0.0, 1.0, int(0.002 * SR))
    return y


def lowpass(x: np.ndarray, hz: float) -> np.ndarray:
    b, a = signal.butter(2, hz / (SR / 2), "low")
    return signal.lfilter(b, a, x)


def highpass(x: np.ndarray, hz: float) -> np.ndarray:
    b, a = signal.butter(2, hz / (SR / 2), "high")
    return signal.lfilter(b, a, x)


def layer(rel: str, db: float = 0.0, delay: float = 0.0, pitch: float = 1.0,
          lp: float | None = None, hp: float | None = None, cut: float | None = None) -> tuple:
    x = trim(load(rel, pitch))
    if cut is not None:  # encurta (s), com fim suave
        x = x[: int(cut * SR)].copy()
        n = min(len(x), int(0.04 * SR))
        x[-n:] *= np.linspace(1.0, 0.0, n) ** 2
    if lp:
        x = lowpass(x, lp)
    if hp:
        x = highpass(x, hp)
    x = x / (np.abs(x).max() + 1e-12) * 10 ** (db / 20)
    return x, delay


def mix(*layers: tuple) -> np.ndarray:
    n = max(int(d * SR) + len(x) for x, d in layers)
    out = np.zeros(n)
    for x, d in layers:
        i = int(d * SR)
        out[i: i + len(x)] += x
    return out


def save(name: str, x: np.ndarray) -> None:
    x = x / (np.abs(x).max() + 1e-12) * 10 ** (-1 / 20)
    with wave.open(os.path.join(OUT, name + ".wav"), "wb") as w:
        w.setnchannels(1)
        w.setsampwidth(2)
        w.setframerate(SR)
        w.writeframes((x * 32767).astype("<i2").tobytes())
    print(f"{name}: {len(x) / SR:.2f} s")




def echo(x: np.ndarray, taps: list[tuple[float, float]], lp: float | None = 2500.0) -> np.ndarray:
    """O "eco da alma": soma cópias atrasadas (atraso s, ganho dB), cada uma abafada."""
    parts = [(x, 0.0)]
    y = lowpass(x, lp) if lp else x
    for d, db in taps:
        parts.append((y * 10 ** (db / 20), d))
    return mix(*parts)


def reverse(x: np.ndarray) -> np.ndarray:
    return x[::-1].copy()


def fade_in(x: np.ndarray, s: float) -> np.ndarray:
    n = min(len(x), int(s * SR))
    y = x.copy()
    y[:n] *= np.linspace(0.0, 1.0, n) ** 2
    return y


def gain(t: tuple, db: float) -> tuple:
    x, d = t
    return x * 10 ** (db / 20), d
